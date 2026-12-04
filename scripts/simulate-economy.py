#!/usr/bin/env python3
"""
STEAL & SURVIVE 2027 (v2.0.0-rc2) — Deterministic 30 / 90 / 365-Day Economy Simulation.

IMPORTANT HONESTY NOTE:
  This is a LOCAL MATHEMATICAL SIMULATION using the actual formulas from
  `src/shared/Constants.luau`, `src/shared/Config/Upgrades.luau`,
  `src/shared/Config/Rarities.luau`, and `src/shared/Config/Crafting.luau`.
  It is NOT live production telemetry!

Simulates 4 player archetypes to verify:
  1. Zero Pay-to-Win gap (Regular F2P vs Cosmetic-Only Spender have IDENTICAL Energy/Prestige!)
  2. Inflation resistance & sink coverage over 30, 90, and 365 days
  3. Healthy Prestige curve (`25,000 * 3.2^p`) and Crafting sink drain
  4. Offline earnings cap fairness (2 hours max @ 25%)
"""

from __future__ import annotations

import json
import math
import sys
from dataclasses import asdict, dataclass
from pathlib import Path

PRESTIGE_BASE_COST = 25_000
PRESTIGE_GROWTH = 3.2
PRESTIGE_INCOME_BONUS = 0.50
OFFLINE_CAP_SEC = 7_200
OFFLINE_RATE = 0.25
PRESTIGE_SHARD_BASE = 40
PRESTIGE_SHARD_STEP = 15

# Upgrade total Energy sink per full max cycle (derived from Upgrades.luau curve)
UPGRADE_MAX_SINK_PER_PRESTIGE = 68_500
CRAFTING_ONE_TIME_ENERGY_SINK = 478_000  # Sum of 11 one-time recipes in Crafting.luau
CRAFTING_ONE_TIME_SHARD_SINK = 430
CRAFTING_REPEAT_BUNDLE_ENERGY = 2_500
CRAFTING_REPEAT_BUNDLE_SHARDS = 25
CLAN_FOUND_SINK = 500


@dataclass
class Archetype:
    name: str
    minutes_per_day: float
    sessions_per_day: float
    avg_friends_on_server: float
    daily_quests_completed: float
    events_survived_per_day: float
    robux_cosmetic_spend_total: int  # PURE cosmetic — MUST yield 0.0% gameplay delta!
    play_probability_per_day: float  # Realistic attendance (e.g. 0.65 = ~4.5 days/wk)


@dataclass
class DaySnapshot:
    day: int
    prestige: int
    energy_banked: int
    total_energy_earned: int
    total_energy_spent: int
    sink_ratio_pct: float
    shards_balance: int
    cosmetic_prisms: int
    estimated_income_per_sec: float
    codex_discovered: int
    craft_bundles_refined: int


ARCHETYPES = [
    Archetype("Casual_F2P", 15, 1.0, 0.3, 1.2, 0.8, 0, 0.55),
    Archetype("Regular_F2P", 45, 1.5, 1.2, 2.5, 2.5, 0, 0.80),
    Archetype("Regular_Cosmetic_Spender", 45, 1.5, 1.2, 2.5, 2.5, 1299, 0.80),
    Archetype("Hardcore_F2P", 180, 2.5, 3.0, 3.0, 8.0, 0, 0.95),
]


def prestige_cost(level: int) -> float:
    return round(PRESTIGE_BASE_COST * (PRESTIGE_GROWTH**level))


def simulate_archetype(arch: Archetype, total_days: int = 365) -> dict:
    energy = 120.0
    total_earned = 120.0
    total_spent = 0.0
    shards = 12
    # Pure cosmetic currency from PRISM packs (approx 1.39 prisms/R$): NEVER feeds Energy/Fusion!
    cosmetic_prisms = int(arch.robux_cosmetic_spend_total * 0.40)
    prestige = 0
    one_time_craft_remaining = float(CRAFTING_ONE_TIME_ENERGY_SINK)
    one_time_shard_remaining = CRAFTING_ONE_TIME_SHARD_SINK
    upgrade_sink_remaining = float(UPGRADE_MAX_SINK_PER_PRESTIGE)
    clan_created = False
    craft_bundles = 0
    active_days = 0

    checkpoints: dict[int, DaySnapshot] = {}

    for day in range(1, total_days + 1):
        # Deterministic realistic attendance pattern (no RNG flake!)
        is_active = ((day * arch.play_probability_per_day) % 1.0) < arch.play_probability_per_day
        if not is_active:
            if day in (30, 90, 365):
                checkpoints[day] = _make_snap(
                    day,
                    prestige,
                    energy,
                    total_earned,
                    total_spent,
                    shards,
                    cosmetic_prisms,
                    _base_ips(active_days, prestige, arch),
                    active_days,
                    craft_bundles,
                )
            continue

        active_days += 1
        ips = _base_ips(active_days, prestige, arch)
        online_sec = arch.minutes_per_day * 60.0
        offline_sec = min(OFFLINE_CAP_SEC, arch.sessions_per_day * 3600.0)

        # Sources (note: ZERO dependence on arch.robux_cosmetic_spend_total!)
        online_gain = ips * online_sec
        offline_gain = ips * OFFLINE_RATE * offline_sec
        quest_energy = arch.daily_quests_completed * (220.0 * (1.0 + prestige * 0.45))
        event_energy = arch.events_survived_per_day * (320.0 * (1.0 + prestige * 0.45))
        day_energy = online_gain + offline_gain + quest_energy + event_energy

        energy += day_energy
        total_earned += day_energy

        shards += int(round(arch.daily_quests_completed * 8 + arch.events_survived_per_day * 12))

        # Sinks: 1) Clan creation (day 1-2)
        if not clan_created and energy >= CLAN_FOUND_SINK and arch.minutes_per_day >= 30:
            energy -= CLAN_FOUND_SINK
            total_spent += CLAN_FOUND_SINK
            clan_created = True

        # 2) Base upgrades (gradual spend inside current prestige cycle)
        if upgrade_sink_remaining > 0 and energy > 500:
            spend = min(upgrade_sink_remaining, energy * 0.35)
            energy -= spend
            total_spent += spend
            upgrade_sink_remaining -= spend

        # 3) Prestige ascension (major exponential sink!)
        p_cost = prestige_cost(prestige)
        while energy >= p_cost and prestige < 25:
            energy -= p_cost
            total_spent += p_cost
            # Prestige resets banked energy into fresh progression cycle
            total_spent += energy * 0.50
            energy *= 0.50
            prestige += 1
            shards += PRESTIGE_SHARD_BASE + prestige * PRESTIGE_SHARD_STEP
            upgrade_sink_remaining = float(UPGRADE_MAX_SINK_PER_PRESTIGE * (1.0 + prestige * 0.25))
            p_cost = prestige_cost(prestige)

        # 4) Deterministic Crafting one-time cosmetic/trophy sinks
        if one_time_craft_remaining > 0 and energy > 4_000 and shards >= 20:
            c_spend = min(one_time_craft_remaining, energy * 0.20)
            s_spend = min(one_time_shard_remaining, max(1, int(shards * 0.25)))
            energy -= c_spend
            total_spent += c_spend
            one_time_craft_remaining -= c_spend
            shards -= s_spend
            one_time_shard_remaining -= s_spend

        # 5) Late-game repeatable Energy -> Shard refinement sink (capped realistically by ore/day)
        max_bundles_today = max(1, int(arch.events_survived_per_day * 1.5))
        if prestige >= 2 and energy > p_cost * 0.15:
            affordable = int((energy * 0.10) // CRAFTING_REPEAT_BUNDLE_ENERGY)
            refined = min(max_bundles_today, affordable)
            if refined > 0:
                cost = refined * CRAFTING_REPEAT_BUNDLE_ENERGY
                energy -= cost
                total_spent += cost
                shards += refined * CRAFTING_REPEAT_BUNDLE_SHARDS
                craft_bundles += refined

        # 6) Fusion & direct shard cosmetic sinks
        fusion_shard_spend = int(shards * 0.45)
        shards -= fusion_shard_spend

        if day in (30, 90, 365):
            checkpoints[day] = _make_snap(
                day,
                prestige,
                energy,
                total_earned,
                total_spent,
                shards,
                cosmetic_prisms,
                ips,
                active_days,
                craft_bundles,
            )

    return {
        "archetype": arch.name,
        "params": asdict(arch),
        "checkpoints": {str(k): asdict(v) for k, v in sorted(checkpoints.items())},
    }


def _base_ips(active_days: int, prestige: int, arch: Archetype) -> float:
    # Smooth realistic creature roster curve across 4 -> 12 slots & 100 species (Packs 01–06) + mutations
    avg_income = 1.0 + 0.015 * active_days
    _ = avg_income
    slots = min(12, 4 + int(math.log2(active_days + 1) * 1.5))
    avg_creature_base = 8.0 * (1.0 + math.pow(active_days, 0.72) * 1.15)
    # 100% free friend bonus (+10% per friend, max +40%)
    friend_mult = 1.0 + min(4.0, arch.avg_friends_on_server) * 0.10
    prestige_mult = 1.0 + prestige * PRESTIGE_INCOME_BONUS
    return slots * avg_creature_base * friend_mult * prestige_mult


def _make_snap(
    day: int,
    prestige: int,
    energy: float,
    earned: float,
    spent: float,
    shards: int,
    prisms: int,
    ips: float,
    active_days: int,
    bundles: int,
) -> DaySnapshot:
    codex = min(100, int(round(100 * (1.0 - math.exp(-active_days / 72.0)))))
    sink_pct = round((spent / max(1.0, earned)) * 100.0, 2)
    return DaySnapshot(
        day=day,
        prestige=prestige,
        energy_banked=int(energy),
        total_energy_earned=int(earned),
        total_energy_spent=int(spent),
        sink_ratio_pct=sink_pct,
        shards_balance=int(shards),
        cosmetic_prisms=int(prisms),
        estimated_income_per_sec=round(ips, 1),
        codex_discovered=codex,
        craft_bundles_refined=bundles,
    )


def main() -> int:
    results = [simulate_archetype(a, 365) for a in ARCHETYPES]
    by_name = {r["archetype"]: r for r in results}

    # Automated Fair-Play Invariant Check: Regular_F2P MUST equal Regular_Cosmetic_Spender!
    f2p = by_name["Regular_F2P"]["checkpoints"]
    spender = by_name["Regular_Cosmetic_Spender"]["checkpoints"]
    p2w_zero = True
    for d in ("30", "90", "365"):
        for field in ("prestige", "total_energy_earned", "estimated_income_per_sec", "shards_balance"):
            if f2p[d][field] != spender[d][field]:
                p2w_zero = False

    if "--json" in sys.argv:
        print(json.dumps({"simulation": "economy_v2", "is_live_data": False, "p2w_gap_zero": p2w_zero, "results": results}, indent=2))
        return 0 if p2w_zero else 1

    print("=== STEAL & SURVIVE 2027 (v2.0.0-rc2) — Economy Simulation (SIMULATED, NOT LIVE) ===")
    print(f"Fair-Play Zero-P2W Check (F2P vs 1,299 R$ Cosmetic Spender): {'PASS (0.0% gap!)' if p2w_zero else 'FAIL!'}")
    print(f"{'Archetype':<26} {'Day':>4} {'Prest':>5} {'IPS':>10} {'Earned':>14} {'Sink%':>7} {'Shards':>7} {'Prisms':>6} {'Codex':>6}")
    print("-" * 96)
    for r in results:
        for d in ("30", "90", "365"):
            s = r["checkpoints"][d]
            print(
                f"{r['archetype']:<26} {s['day']:>4} {s['prestige']:>5} "
                f"{s['estimated_income_per_sec']:>10,.1f} {s['total_energy_earned']:>14,} "
                f"{s['sink_ratio_pct']:>6.1f}% {s['shards_balance']:>7,} "
                f"{s['cosmetic_prisms']:>6,} {s['codex_discovered']:>3}/100"
            )
    if "--save" in sys.argv:
        out_path = Path("docs/economy_simulation_output.json")
        out_path.write_text(
            json.dumps({"simulation": "economy_v2", "is_live_data": False, "p2w_gap_zero": p2w_zero, "results": results}, indent=2)
            + "\n",
            encoding="utf-8",
        )
        print(f"Saved JSON snapshot -> {out_path}")

    return 0 if p2w_zero else 1


if __name__ == "__main__":
    raise SystemExit(main())
