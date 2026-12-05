#!/usr/bin/env python3
"""
simulate-scale.py
STEAL & SURVIVE 2027 (v2.3.0-rc1 — NEXT GENERATION VISUAL EXPERIENCE)
2026 Official Roblox Quota & Multi-Server Scalability Simulator (100 .. 1,000,000 CCU).

Models against official 2026 Roblox platform documentation:
  • DataStoreService (Unified Open Cloud + Engine API, July 29, 2026):
      - Get/Set/UpdateAsync experience budget: 300 + CCU * multiplier req/min
        (Conservative per-function baseline modeled at 60 + 10 * players/server -> 300 + 10 * CCU RPM)
      - Storage quota: 500 MB + 1 MB * Lifetime Players
  • MemoryStoreService (2026 per-partition & game quotas):
      - Memory quota: 64 KB + 1.2 KB * CCU
      - Request Units (RU): 1,000 + 120 * CCU RU/min
      - Per-key HashMap write throttle: ~5,000 RU/min (2 RU min per UpdateAsync -> <=2,500 writes/min/key)
      - Single-partition SortedMap throttle: ~30,000 RU/min (requires sharded leaderboards at scale!)
  • MessagingService (Unified Open Cloud + Engine API, May 11, 2026):
      - Max payload: 1,024 bytes; max topic length: 80 chars
      - Sent per server: 600 + 240 * players / min
      - Received per topic: 40 + 80 * servers / min
      - Received game-wide: 400 + 200 * servers / min

HONESTY DISCLAIMER:
  These numbers are OFFLINE MATHEMATICAL CAPACITY MODELS — NOT real Roblox 1M CCU load tests!
"""

from __future__ import annotations

import json
import math
import sys

PLAYERS_PER_SERVER = 8  # Active base owners per instance (avg 7.2 at scale)
AVG_FILL = 7.2
AUTOSAVE_INTERVAL_MIN = 4.5  # 240s + avg 30s jitter = 270s
HEARTBEAT_INTERVAL_SEC = 25.0  # Constants.SERVER_HEARTBEAT_INTERVAL_SECONDS
JOIN_LEAVE_RATE_PER_PLAYER_MIN = 0.04  # ~25 min avg session duration
ANNOUNCEMENTS_PER_MIN_GLOBAL = 6.0  # Rate-limited rare drops / global event syncs

# Matches CrossServerService.luau ADAPTIVE_TIERS exactly!
TIERS = [
    ("T1_Standard", 0, 100_000, 1, 64, 25, 1),
    ("T2_FrontPage", 100_001, 500_000, 2, 256, 90, 4),
    ("T3_MillionScale", 500_001, 1_500_000, 2, 512, 240, 8),
    ("T4_HyperScale", 1_500_001, 10_000_000, 4, 2048, 300, 16),
]

CCU_TARGETS = (100, 1_000, 10_000, 100_000, 1_000_000)


def pick_tier(ccu: int):
    for t in TIERS:
        if t[1] <= ccu <= t[2]:
            return t
    return TIERS[-1]


def model_ccu(ccu: int) -> dict:
    servers = max(1, math.ceil(ccu / AVG_FILL))
    tier_name, _, _, hmaps, total_shards, flush_sec, sm_shards = pick_tier(ccu)

    # 1. DataStoreService RPM (ProfileStore session-locked load + save + autosave + shutdown)
    ds_quota_rpm = 300 + 10 * ccu  # conservative baseline (UpdateAsync pool)
    ds_autosave_rpm = ccu / AUTOSAVE_INTERVAL_MIN
    ds_join_leave_rpm = ccu * JOIN_LEAVE_RATE_PER_PLAYER_MIN * 2.0  # load + end session
    ds_used_rpm = ds_autosave_rpm + ds_join_leave_rpm
    ds_util_pct = (ds_used_rpm / ds_quota_rpm) * 100.0

    # 2. MemoryStoreService RU/min + Memory KB + Per-Key HashMap Hot-Spot Check
    ms_ru_quota = 1_000 + 120 * ccu
    # Each server flushes 1 batched community-goal delta per flush_sec (2 RU UpdateAsync)
    ms_goal_writes_per_min = servers * (60.0 / flush_sec)
    ms_goal_ru = ms_goal_writes_per_min * 2.0
    # Each server publishes 1 sharded heartbeat every 25s (at >=100K CCU regional sampling every 60s)
    hb_interval = HEARTBEAT_INTERVAL_SEC if ccu <= 10_000 else (45.0 if ccu <= 100_000 else 90.0)
    ms_hb_ru = servers * (60.0 / hb_interval) * 2.0
    # Cached leaderboard reads (1 cached pull per server per 60s -> 1 RU)
    ms_lb_ru = servers * 1.5
    ms_ru_used = ms_goal_ru + ms_hb_ru + ms_lb_ru
    ms_ru_util_pct = (ms_ru_used / ms_ru_quota) * 100.0

    # Per-key HashMap write RU/min (official limit ~5,000 RU/min per key!)
    per_key_ru_min = (ms_goal_writes_per_min / total_shards) * 2.0
    per_key_util_pct = (per_key_ru_min / 5_000.0) * 100.0

    # MemoryStore RAM (KB): 64 KB + 1.2 KB * CCU
    ms_mem_quota_kb = 64.0 + 1.2 * ccu
    # Server entry ~0.35 KB + shard entry ~0.25 KB + leaderboard entries
    ms_mem_used_kb = servers * 0.35 + total_shards * 0.25 + sm_shards * 80.0
    ms_mem_util_pct = (ms_mem_used_kb / ms_mem_quota_kb) * 100.0

    # SortedMap single-partition check (~30,000 RU/min per partition)
    sm_writes_per_min = (ccu * 0.08)  # 1 periodic rank push per active player per ~12.5 min
    sm_ru_per_shard = (sm_writes_per_min / sm_shards) * 1.5
    sm_util_pct = (sm_ru_per_shard / 30_000.0) * 100.0

    # 3. MessagingService (May 2026 unified limits: recv/topic = 40 + 80 * servers)
    msg_topic_recv_quota = 40 + 80 * servers
    # Each broadcast fans out 1 receive per subscribed server!
    msg_topic_recv_used = ANNOUNCEMENTS_PER_MIN_GLOBAL * servers
    msg_util_pct = (msg_topic_recv_used / msg_topic_recv_quota) * 100.0

    # Risk status
    max_util = max(ds_util_pct, ms_ru_util_pct, per_key_util_pct, ms_mem_util_pct, sm_util_pct, msg_util_pct)
    status = "SAFE" if max_util < 65.0 else ("WATCH" if max_util < 85.0 else "BOTTLENECK")

    return {
        "ccu": ccu,
        "servers": servers,
        "tier": tier_name,
        "hashmaps": hmaps,
        "goal_shards": total_shards,
        "flush_sec": flush_sec,
        "heartbeat_sec": hb_interval,
        "sortedmap_shards": sm_shards,
        "ds_util_pct": round(ds_util_pct, 2),
        "ms_ru_util_pct": round(ms_ru_util_pct, 2),
        "per_key_ru_min": round(per_key_ru_min, 1),
        "per_key_util_pct": round(per_key_util_pct, 2),
        "ms_mem_util_pct": round(ms_mem_util_pct, 2),
        "sm_partition_util_pct": round(sm_util_pct, 2),
        "msg_topic_util_pct": round(msg_util_pct, 2),
        "status": status,
    }


def main() -> int:
    as_json = "--json" in sys.argv
    rows = [model_ccu(c) for c in CCU_TARGETS]
    all_safe = all(r["status"] in ("SAFE", "WATCH") for r in rows)

    if as_json:
        print(json.dumps({"ok": all_safe, "disclaimer": "Offline 2026 quota model, not live production test", "rows": rows}, indent=2))
        return 0 if all_safe else 1

    print("=" * 116)
    print("  STEAL & SURVIVE 2027 (v2.3.0-rc1) — 2026 Official Roblox Quota Scalability Model (100 .. 1,000,000 CCU)")
    print("  DISCLAIMER: Offline mathematical model (NOT verified live 1M CCU production traffic!)")
    print("=" * 116)
    print(
        f"{'CCU':>10} {'Servers':>9} {'Tier':<16} {'Shards':>6} {'Flush':>6} "
        f"{'DS%':>7} {'MS-RU%':>7} {'KeyRU':>7} {'Mem%':>7} {'SM-Part%':>9} {'Msg%':>7} {'Status':>8}"
    )
    print("-" * 116)
    for r in rows:
        print(
            f"{r['ccu']:>10,} {r['servers']:>9,} {r['tier']:<16} {r['goal_shards']:>6} {r['flush_sec']:>5}s "
            f"{r['ds_util_pct']:>6.1f}% {r['ms_ru_util_pct']:>6.1f}% {r['per_key_ru_min']:>7.1f} "
            f"{r['ms_mem_util_pct']:>6.1f}% {r['sm_partition_util_pct']:>8.1f}% {r['msg_topic_util_pct']:>6.1f}% "
            f"{r['status']:>8}"
        )
    print("-" * 116)
    print("Key Thresholds: DataStore RPM <=85% | MemoryStore RU <=85% | HashMap Key <=5,000 RU/min | SortedMap <=30,000 RU/min")
    print(f"Storage Model (July 2026): 10M lifetime players -> 500 MB + 10,000,000 MB (~10 TB) quota; avg profile ~14 KB (~140 GB = 1.4%)")
    print(f"OVERALL MODEL RESULT: {'PASS (No Hard Quota Bottleneck with Adaptive Tiers T1-T3)' if all_safe else 'BOTTLENECK DETECTED'}")
    return 0 if all_safe else 1


if __name__ == "__main__":
    raise SystemExit(main())
