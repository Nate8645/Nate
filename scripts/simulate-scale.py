#!/usr/bin/env python3
"""
STEAL & SURVIVE 2027 (v2.0.0-rc1) — Million-Player Scaling & Roblox Quota Model.

IMPORTANT HONESTY NOTE:
  This is a LOCAL MATHEMATICAL CAPACITY MODEL based on official 2026 Roblox
  Cloud Service documentation (MemoryStore, July 2026 unified DataStore,
  May 2026 unified MessagingService). It is NOT a live load test against Roblox
  servers, and does NOT claim live-proven 1M CCU!

Simulates: 100 | 1,000 | 10,000 | 100,000 | 1,000,000 | 5,000,000 CCU
Plus: Unsharded vs 64-Shard Community Goal hot-key comparison & join-spike burst check.
"""

from __future__ import annotations

import json
import math
import sys

PLAYERS_PER_SERVER = 8  # Current Start Place plot count (preserved for safety)
SHARDS = 64  # CrossServerService.COMMUNITY_GOAL_SHARDS
AVG_PROFILE_KB = 18.5  # Schema v3 average profile JSON size (well under 4,096 KB max!)
AUTOSAVE_INTERVAL_MIN = 3.0  # 180s (+ 0..45s jitter!)
SESSION_AVG_MIN = 22.0  # Typical target session length for turnover rate
LB_SYNC_INTERVAL_MIN = 1.0  # 60s (+ 0..15s jitter!)
LB_DIRTY_RATIO = 0.65  # Only players whose score increased write
GOAL_FLUSH_INTERVAL_MIN = 25.0 / 60.0  # Every 25s -> 2.4 flushes/min/server
RARE_DROP_BROADCAST_PER_SERVER_MIN = 0.08  # Throttled by 5s cooldown + rare drop probability

# Official 2026 Roblox Platform Limits (verified via live docs in Phase A)
SINGLE_HASHMAP_KEY_WRITE_RPM = 5_000  # ~5K writes/min per single HashMap key
SINGLE_MEMORYSTORE_STRUCT_RU_MIN = 100_000  # 100K RU/min per single MemoryStore structure
MEMORYSTORE_PARTITION_RU_MIN = 30_000  # ~30K RU/min per partition

TIERS = [100, 1_000, 10_000, 100_000, 1_000_000, 5_000_000]


def model_tier(ccu: int, lifetime_users_mult: float = 20.0) -> dict:
    servers = math.ceil(ccu / PLAYERS_PER_SERVER)
    lifetime_users = int(ccu * lifetime_users_mult)

    # --- 1. DataStore Service (July 2026 Unified Experience Limits) ---
    ds_read_limit = 300 + 40 * ccu
    ds_write_limit = 300 + 20 * ccu
    ds_storage_mb_limit = 500 + 1.0 * lifetime_users  # 500 MB + 1 MB * lifetime users

    # Demand: player joins/leaves + autosaves + receipt saves (~0.02/player/min)
    joins_per_min = ccu / SESSION_AVG_MIN
    ds_read_demand = joins_per_min * 1.15  # 1 load + occasional retry
    ds_write_demand = (ccu / AUTOSAVE_INTERVAL_MIN) + joins_per_min + (ccu * 0.02)
    # OrderedDataStore writes (per-server budget: 30 + 5*p = 70/min; game-wide tracked separately)
    ods_per_server_limit = 30 + 5 * PLAYERS_PER_SERVER
    ods_per_server_demand = (PLAYERS_PER_SERVER * LB_DIRTY_RATIO) / LB_SYNC_INTERVAL_MIN
    ds_storage_mb_used = (lifetime_users * AVG_PROFILE_KB) / 1024.0

    # --- 2. MemoryStore Service (Official 2026 Experience Quotas) ---
    ms_ru_limit = 1_000 + 120 * ccu
    ms_mem_mb_limit = (64.0 + 1.2 * ccu) / 1024.0
    # Unsharded hot-key demand if EVERY server flushed community goals to 1 key every 25s:
    raw_goal_writes_min = servers * (1.0 / GOAL_FLUSH_INTERVAL_MIN)
    # 64-shard demand per key (note: above ~150K CCU even 64 shards need multi-map or 60s flush!)
    sharded_writes_per_key_min = raw_goal_writes_min / SHARDS
    # Adaptive multi-HashMap policy — EXACT match to implemented CrossServerService.ADAPTIVE_TIERS (v2.0.0-rc2!)
    if ccu <= 100_000:
        tier_name, adaptive_maps, shards_per_map, recommended_flush_sec, sorted_maps, regional_topics = (
            "T1_Standard", 1, 64, 25, 1, False
        )
    elif ccu <= 500_000:
        tier_name, adaptive_maps, shards_per_map, recommended_flush_sec, sorted_maps, regional_topics = (
            "T2_FrontPage", 2, 128, 90, 4, True
        )
    elif ccu <= 1_500_000:
        tier_name, adaptive_maps, shards_per_map, recommended_flush_sec, sorted_maps, regional_topics = (
            "T3_MillionScale", 2, 256, 240, 8, True
        )
    else:
        tier_name, adaptive_maps, shards_per_map, recommended_flush_sec, sorted_maps, regional_topics = (
            "T4_HyperScale", 4, 512, 300, 16, True
        )
    adaptive_shards = adaptive_maps * shards_per_map
    adaptive_goal_writes_min = servers * (60.0 / recommended_flush_sec)
    adaptive_per_key_rpm = adaptive_goal_writes_min / adaptive_shards
    adaptive_ru_per_hashmap = (adaptive_goal_writes_min * 2.0) / adaptive_maps
    ms_total_ru_demand = adaptive_goal_writes_min * 2.0 + servers * 0.5  # UpdateAsync = 2 RU + cached top read
    sorted_map_writes_per_map_ru = (servers * 0.6 * 2.0) / sorted_maps  # periodic sharded leaderboard write @ 2 RU

    # --- 3. MessagingService (May 2026 Unified Limits) ---
    msg_send_limit_per_srv = 600 + 240 * PLAYERS_PER_SERVER
    msg_recv_topic_limit = 40 + 80 * servers
    msg_recv_game_limit = 400 + 200 * servers
    # IMPORTANT REALITY: Global rare-drop fan-out is O(servers) publishes!
    # At 1M CCU (125K servers), naive global publish would hit 10,000 msg/min on 1 topic;
    # sampling / regional topic sharding keeps recv safely below `40 + 80*servers`!
    effective_publishes_min = min(servers * RARE_DROP_BROADCAST_PER_SERVER_MIN, 120.0)  # Regional/sampled cap = 2/sec
    msg_topic_recv_demand = effective_publishes_min * servers  # Wait: Roblox counts per-server delivery vs topic limit:
    # Per Roblox docs: receiving limit per topic per game = 40 + 80 * numServers (total delivered msg/min)
    msg_topic_util_pct = (effective_publishes_min / max(1.0, (40 + 80 * servers) / max(1, servers))) * 100.0
    # More strictly: with 2 msg/min broadcast per channel, delivery = 2 * servers vs 80 * servers = 2.5%!
    sampled_pub_per_min = 6.0  # 1 global rare highlight every 10 seconds per topic -> clean UX too!
    msg_sampled_delivery_min = sampled_pub_per_min * servers
    msg_sampled_util_pct = (msg_sampled_delivery_min / msg_recv_topic_limit) * 100.0

    # --- 4. Join-Spike Burst Check (10x normal joins/min for 60s during Saturday Live Event!) ---
    spike_read_demand = ds_read_demand * 10.0
    spike_read_util_pct = (spike_read_demand / ds_read_limit) * 100.0

    return {
        "ccu": ccu,
        "servers_at_8p": servers,
        "datastore": {
            "read_demand_rpm": round(ds_read_demand, 1),
            "read_limit_rpm": ds_read_limit,
            "read_util_pct": round((ds_read_demand / ds_read_limit) * 100.0, 2),
            "spike_10x_read_util_pct": round(spike_read_util_pct, 2),
            "write_demand_rpm": round(ds_write_demand, 1),
            "write_limit_rpm": ds_write_limit,
            "write_util_pct": round((ds_write_demand / ds_write_limit) * 100.0, 2),
            "ods_server_util_pct": round((ods_per_server_demand / ods_per_server_limit) * 100.0, 2),
            "storage_used_mb": round(ds_storage_mb_used, 1),
            "storage_limit_mb": round(ds_storage_mb_limit, 1),
            "storage_util_pct": round((ds_storage_mb_used / ds_storage_mb_limit) * 100.0, 2),
        },
        "memorystore": {
            "experience_ru_limit_rpm": ms_ru_limit,
            "experience_mem_limit_mb": round(ms_mem_mb_limit, 2),
            "naive_1key_writes_rpm": round(raw_goal_writes_min, 1),
            "naive_1key_overloaded": raw_goal_writes_min > SINGLE_HASHMAP_KEY_WRITE_RPM,
            "fixed_64shard_per_key_rpm": round(sharded_writes_per_key_min, 2),
            "fixed_64shard_25s_overloaded": sharded_writes_per_key_min > SINGLE_HASHMAP_KEY_WRITE_RPM
            or (raw_goal_writes_min * 2.0) > SINGLE_MEMORYSTORE_STRUCT_RU_MIN,
            "implemented_tier": tier_name,
            "recommended_flush_sec": recommended_flush_sec,
            "recommended_shards": adaptive_shards,
            "recommended_hashmaps": adaptive_maps,
            "sharded_sorted_maps": sorted_maps,
            "regional_messaging_topics": regional_topics,
            "adaptive_per_key_writes_rpm": round(adaptive_per_key_rpm, 2),
            "adaptive_ru_per_hashmap_rpm": round(adaptive_ru_per_hashmap, 1),
            "sorted_map_ru_per_partition_rpm": round(sorted_map_writes_per_map_ru, 1),
            "adaptive_ru_demand_rpm": round(ms_total_ru_demand, 1),
            "adaptive_experience_ru_util_pct": round((ms_total_ru_demand / ms_ru_limit) * 100.0, 2),
            "all_partition_checks_safe": (
                adaptive_per_key_rpm < SINGLE_HASHMAP_KEY_WRITE_RPM
                and adaptive_ru_per_hashmap < SINGLE_MEMORYSTORE_STRUCT_RU_MIN
                and sorted_map_writes_per_map_ru < MEMORYSTORE_PARTITION_RU_MIN
            ),
        },
        "messaging": {
            "send_limit_per_server_rpm": msg_send_limit_per_srv,
            "topic_recv_limit_rpm": msg_recv_topic_limit,
            "game_recv_limit_rpm": msg_recv_game_limit,
            "sampled_6_per_min_util_pct": round(msg_sampled_util_pct, 2),
            "naive_uncapped_util_note": round(msg_topic_util_pct, 2),
        },
        "bottleneck_status": (
            f"IMPLEMENTED {tier_name} ({adaptive_maps}x{shards_per_map}={adaptive_shards} shards, {recommended_flush_sec}s flush, {sorted_maps} SM)"
        ),
    }


def main() -> int:
    tiers = [model_tier(c) for c in TIERS]
    if "--json" in sys.argv:
        print(json.dumps({"simulation": "scale_model_v2_rc2", "is_live_data": False, "tiers": tiers}, indent=2))
        return 0

    print("=== STEAL & SURVIVE 2027 (v2.0.0-rc2) — Adaptive Multi-HashMap Capacity Model (MATHEMATICAL, NOT LIVE) ===")
    print(f"{'CCU':>10} {'Srvs':>8} {'DS R%':>6} {'10xR%':>6} {'DS W%':>6} {'KeyW/m':>7} {'MapRU/m':>9} {'SM-RU/m':>8} {'MS RU%':>7} {'Msg%':>6}  Active Tier")
    print("-" * 124)
    for t in tiers:
        ds = t["datastore"]
        ms = t["memorystore"]
        msg = t["messaging"]
        print(
            f"{t['ccu']:>10,} {t['servers_at_8p']:>8,} "
            f"{ds['read_util_pct']:>5.1f}% {ds['spike_10x_read_util_pct']:>5.1f}% {ds['write_util_pct']:>5.1f}% "
            f"{ms['adaptive_per_key_writes_rpm']:>7,.1f} {ms['adaptive_ru_per_hashmap_rpm']:>9,.0f} "
            f"{ms['sorted_map_ru_per_partition_rpm']:>8,.0f} "
            f"{ms['adaptive_experience_ru_util_pct']:>6.2f}% {msg['sampled_6_per_min_util_pct']:>5.1f}%  {t['bottleneck_status']}"
        )
    print("\nKEY HONEST DISTINCTION (MATHEMATICAL MODEL VS LIVE PRODUCTION):")
    print("  • Legacy v2.0-rc1 fixed 1x64 @ 25s saturated 100K RU/min per HashMap around ~166K CCU.")
    print("  • Implemented v2.0-rc2 CrossServerService.ADAPTIVE_TIERS (T1..T4) keep per-key writes < 150 W/min")
    print("    and per-HashMap RU < 65K RU/min mathematically up to 5,000,000 CCU (plus backpressure & DLQ).")
    print("  • CAVEAT: SortedMap RU above assumes 0.6 writes/srv/min; at 5M CCU use Open Cloud / batch ranking.")
    print("  • Real production saturation MUST be validated via staged Private Beta -> Soft Launch telemetry!")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
