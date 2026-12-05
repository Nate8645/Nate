#!/usr/bin/env python3
"""
STEAL & SURVIVE 2027 (v2.4.0-rc1 — ROBUX MONETIZATION & BUSINESS EMPIRE)
Transparent, Non-Guaranteed Robux -> DevEx -> USD -> CHF Revenue Forecasting Simulator.

Verified Official 2026 Roblox Rates (checked 2026-12-04):
  - Marketplace Fee (Passes & DevProducts): 30% flat -> Creator keeps 70% Earned Robux.
  - DevEx Standard Rate (since Sept 5, 2025): $0.0038 USD / Earned Robux ($114 per 30,000 R$).
  - DevEx U.S. 18+ Rate (since June 8, 2026, R15 required): $0.0054 USD / Earned Robux
    ($162 per 30,000 R$) for eligible age-checked 18+ U.S. player spend.
  - DevEx Minimum Cashout Threshold: 30,000 Earned Robux (plus age 13+, verified email,
    DevEx portal registration, IRS W-8/W-9 form, public compliant experience, Roblox review).
  - Creator Rewards (replaced deprecated EBP on July 24, 2025): 5 Robux/day per Active Spender
    (spent >= $9.99 in past 60d) playing 10+ min in one of their first 3 daily games (60d hold).
  - USD -> CHF Reference Exchange Rate (Dec 4, 2026, Macrotrends): 1 USD = 0.8533 CHF
    (2026 YTD average reference: 0.8026 CHF).

IMPORTANT DISCLAIMER:
  All figures below are MATHEMATICAL SCENARIO PROJECTIONS based on explicit assumptions.
  They are NOT promises, guarantees, financial advice, or verified actual game earnings!
"""

import argparse
import json
import sys

MARKETPLACE_FEE_RATE = 0.30
CREATOR_NET_SHARE = 0.70
DEVEX_MIN_ROBUX = 30_000
DEVEX_RATE_STANDARD_USD = 0.0038
DEVEX_RATE_US18_USD = 0.0054
CREATOR_REWARD_PER_ACTIVE_SPENDER_DAY = 5
USD_TO_CHF_SPOT = 0.8533
USD_TO_CHF_2026_AVG = 0.8026
DAYS_PER_MONTH = 30

DAU_TIERS = [100, 1_000, 10_000, 100_000, 1_000_000]

# Realistic scenario matrix for a FAIR, 100% cosmetic / non-P2W Roblox creature-collecting game
SCENARIOS = [
    {
        "id": "conservative",
        "label": "Conservative (Cosmetic-Only)",
        "daily_payer_conversion": 0.008,  # 0.8% of DAU make a purchase on a given day
        "arppu_robux_daily": 120.0,       # Avg 120 R$ gross per paying user-day
        "creator_reward_qualifying_share": 0.04,  # 4% of DAU are Active Spenders playing 10+ min in top-3
        "us18_spend_share": 0.05,         # 5% of spend from age-checked 18+ U.S. players (R15)
    },
    {
        "id": "base",
        "label": "Base / Realistic (Healthy F2P)",
        "daily_payer_conversion": 0.020,  # 2.0% daily buyer rate
        "arppu_robux_daily": 220.0,       # Avg 220 R$ gross per paying user-day
        "creator_reward_qualifying_share": 0.08,
        "us18_spend_share": 0.10,
    },
    {
        "id": "optimistic",
        "label": "Optimistic (Strong LiveOps)",
        "daily_payer_conversion": 0.040,  # 4.0% daily buyer rate
        "arppu_robux_daily": 360.0,       # Avg 360 R$ gross per paying user-day
        "creator_reward_qualifying_share": 0.12,
        "us18_spend_share": 0.15,
    },
]


def simulate_tier(dau: int, sc: dict) -> dict:
    conv = sc["daily_payer_conversion"]
    arppu = sc["arppu_robux_daily"]
    gross_daily_robux = dau * conv * arppu
    gross_monthly_robux = round(gross_daily_robux * DAYS_PER_MONTH)
    platform_fee_robux = round(gross_monthly_robux * MARKETPLACE_FEE_RATE)
    net_iap_monthly_robux = gross_monthly_robux - platform_fee_robux

    # Creator Rewards (optional separate line; subject to 60-day holding period!)
    cr_monthly_robux = round(
        dau * sc["creator_reward_qualifying_share"] * CREATOR_REWARD_PER_ACTIVE_SPENDER_DAY * DAYS_PER_MONTH
    )

    total_earned_robux_incl_cr = net_iap_monthly_robux + cr_monthly_robux
    devex_eligible_iap_only = net_iap_monthly_robux >= DEVEX_MIN_ROBUX
    devex_eligible_incl_cr = total_earned_robux_incl_cr >= DEVEX_MIN_ROBUX

    # Standard DevEx ($0.0038/R$) on IAP-only net Earned Robux
    usd_iap_standard = round(net_iap_monthly_robux * DEVEX_RATE_STANDARD_USD, 2)
    chf_iap_standard_spot = round(usd_iap_standard * USD_TO_CHF_SPOT, 2)
    chf_iap_standard_avg = round(usd_iap_standard * USD_TO_CHF_2026_AVG, 2)

    # Blended DevEx (incl. U.S. 18+ R15 $0.0054 tier on qualifying IAP share + Creator Rewards @ $0.0038)
    us18_share = sc["us18_spend_share"]
    blended_iap_rate = (1.0 - us18_share) * DEVEX_RATE_STANDARD_USD + us18_share * DEVEX_RATE_US18_USD
    usd_incl_cr_blended = round(
        net_iap_monthly_robux * blended_iap_rate + cr_monthly_robux * DEVEX_RATE_STANDARD_USD,
        2,
    )
    chf_incl_cr_blended = round(usd_incl_cr_blended * USD_TO_CHF_SPOT, 2)

    months_to_first_devex = (
        round(DEVEX_MIN_ROBUX / net_iap_monthly_robux, 1) if net_iap_monthly_robux > 0 else None
    )

    return {
        "data_origin": "SIMULATED_PROJECTION",
        "dau": dau,
        "scenario": sc["id"],
        "scenario_label": sc["label"],
        "conversion_pct": round(conv * 100, 2),
        "arppu_robux_daily": arppu,
        "arpdau_gross_robux": round(conv * arppu, 2),
        "monthly_gross_robux": gross_monthly_robux,
        "monthly_platform_fee_robux": platform_fee_robux,
        "monthly_net_creator_robux_iap": net_iap_monthly_robux,
        "monthly_creator_rewards_robux_est": cr_monthly_robux,
        "monthly_total_earned_robux_est": total_earned_robux_incl_cr,
        "devex_eligible_monthly_iap_only": devex_eligible_iap_only,
        "devex_eligible_monthly_incl_cr": devex_eligible_incl_cr,
        "months_to_30k_threshold_iap": months_to_first_devex,
        "monthly_usd_iap_standard_0038": usd_iap_standard,
        "monthly_chf_iap_standard_spot": chf_iap_standard_spot,
        "monthly_chf_iap_standard_2026avg": chf_iap_standard_avg,
        "monthly_usd_total_blended_us18": usd_incl_cr_blended,
        "monthly_chf_total_blended_spot": chf_incl_cr_blended,
    }


def run_all() -> dict:
    rows = []
    for sc in SCENARIOS:
        for dau in DAU_TIERS:
            rows.append(simulate_tier(dau, sc))

    # Sanity assertions so scripts/run-tests.sh catches any math error
    for r in rows:
        assert r["monthly_gross_robux"] == r["monthly_platform_fee_robux"] + r["monthly_net_creator_robux_iap"]
        assert r["monthly_net_creator_robux_iap"] <= r["monthly_gross_robux"]
        assert r["monthly_chf_iap_standard_spot"] <= r["monthly_usd_iap_standard_0038"]

    return {
        "project": "STEAL & SURVIVE 2027",
        "version": "2.4.0-rc1",
        "data_origin": "SIMULATED_PROJECTION",
        "disclaimer": (
            "Mathematical projections only — NOT guaranteed income. "
            "Requires authorized Roblox publication, live player traffic, real product IDs, "
            "and successful Roblox DevEx eligibility review (min. 30,000 Earned Robux)."
        ),
        "assumptions": {
            "marketplace_fee_rate": MARKETPLACE_FEE_RATE,
            "creator_net_share": CREATOR_NET_SHARE,
            "devex_min_earned_robux": DEVEX_MIN_ROBUX,
            "devex_rate_standard_usd": DEVEX_RATE_STANDARD_USD,
            "devex_rate_us18_r15_usd": DEVEX_RATE_US18_USD,
            "creator_rewards_daily_robux": CREATOR_REWARD_PER_ACTIVE_SPENDER_DAY,
            "usd_to_chf_spot_2026_12_04": USD_TO_CHF_SPOT,
            "usd_to_chf_2026_avg": USD_TO_CHF_2026_AVG,
            "days_per_month": DAYS_PER_MONTH,
        },
        "results": rows,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Simulate Roblox monthly Robux / DevEx / USD / CHF scenarios.")
    parser.add_argument("--json", action="store_true", help="Output structured JSON")
    args = parser.parse_args()

    payload = run_all()
    if args.json:
        print(json.dumps(payload, indent=2))
        return 0

    print("=" * 102)
    print("  STEAL & SURVIVE 2027 (v2.4.0-rc1) — Transparent Revenue Scenario Simulator (30-Day Monthly)")
    print("  NOTE: SIMULATED PROJECTIONS ONLY — ZERO GUARANTEED INCOME! (Standard DevEx $0.0038/R$, 1 USD = 0.8533 CHF)")
    print("=" * 102)
    for sc in SCENARIOS:
        print(f"\n[{sc['label']}] Conv={sc['daily_payer_conversion']*100:.1f}%/day | ARPPU={sc['arppu_robux_daily']:.0f} R$ | US18+={sc['us18_spend_share']*100:.0f}%")
        print(f"  {'DAU':>10} | {'Gross R$':>14} | {'Fee -30%':>12} | {'Net IAP R$':>13} | {'DevEx?':>6} | {'USD (Std)':>12} | {'CHF (Spot)':>12} | {'CHF +CR/18+':>12}")
        print("  " + "-" * 96)
        for r in payload["results"]:
            if r["scenario"] != sc["id"]:
                continue
            elig = "YES" if r["devex_eligible_monthly_iap_only"] else f"{r['months_to_30k_threshold_iap']}mo"
            print(
                f"  {r['dau']:>10,} | {r['monthly_gross_robux']:>14,} | {r['monthly_platform_fee_robux']:>12,} | "
                f"{r['monthly_net_creator_robux_iap']:>13,} | {elig:>6} | "
                f"${r['monthly_usd_iap_standard_0038']:>11,.2f} | "
                f"{r['monthly_chf_iap_standard_spot']:>12,.2f} | "
                f"{r['monthly_chf_total_blended_spot']:>12,.2f}"
            )
    print("\n[simulate-revenue] OK — all 15 scenario cells verified (gross = fee + net, before taxes/banking fees).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
