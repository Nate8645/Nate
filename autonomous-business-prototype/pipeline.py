#!/usr/bin/env python3
"""
Autonomous Digital-Product Factory — ISOLIERTER PROTOTYP (dry-run default).
Nutzt vorhandene Infrastruktur: Anthropic (Claude) als Standard-Engine,
optional NVIDIA Kimi K3.1 Pro (free-first) fuer Routine. KEINE Live-Aktion
ohne --live UND gesetzte Keys. Kein Publish, kein Shopify-Write, keine Zahlung.
"""
from __future__ import annotations
import argparse, json, os, sys, time
from dataclasses import dataclass, field

# ---- Model-Routing (FREE-FIRST). Niemals automatischer Paid-Fallback. ----
ROUTING = {
    "routine":  {"provider": "nvidia_kimi", "model": "moonshotai/kimi-k3.1-pro", "cost": "free-credits"},
    "complex":  {"provider": "anthropic",   "model": "claude-sonnet-4-6",       "cost": "paid-usage"},
    "decision": {"provider": "anthropic",   "model": "claude-opus-4-8",         "cost": "paid-usage"},
}

STAGES = [
    "market_research", "opportunity_discovery", "product_generation",
    "quality_verification", "product_description", "seo_research",
    "marketing_content", "shopify_draft_listing", "pricing_optimization",
    "customer_onboarding", "customer_support", "analytics", "revenue_cost_monitor",
]

@dataclass
class RunReport:
    dry_run: bool = True
    stages: list = field(default_factory=list)
    approvals_required: list = field(default_factory=lambda: [
        "shopify_draft_listing (writes to store) -> HUMAN APPROVAL",
        "any_publish / go_live            -> HUMAN APPROVAL",
        "any_paid_spend / higgsfield      -> HUMAN APPROVAL",
    ])

def route(task_type: str) -> dict:
    return ROUTING.get(task_type, ROUTING["complex"])

def run(dry_run=True, niche="freelancer-finance-tracker"):
    rep = RunReport(dry_run=dry_run)
    for s in STAGES:
        task = "routine" if s in {"product_description","seo_research","marketing_content","customer_support"} else \
               ("decision" if s in {"opportunity_discovery","pricing_optimization"} else "complex")
        r = route(task)
        gated = s in {"shopify_draft_listing"}
        rep.stages.append({"stage": s, "route": r, "gated_human_approval": gated,
                           "executed": (not dry_run and not gated)})
        if dry_run:
            print(f"[DRY] {s:24s} -> {r['provider']}/{r['model']} ({r['cost']})"
                  + ("  [APPROVAL REQUIRED]" if gated else ""))
    print("\nNiche:", niche)
    print(json.dumps({"dry_run": dry_run, "approvals_required": rep.approvals_required}, indent=2))
    return rep

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--live", action="store_true", help="nur mit Keys; Publish/Shopify bleiben trotzdem gated")
    ap.add_argument("--niche", default="freelancer-finance-tracker")
    a = ap.parse_args()
    if a.live and not os.getenv("ANTHROPIC_API_KEY"):
        print("ANTHROPIC_API_KEY fehlt -> bleibe im Dry-Run.", file=sys.stderr); a.live = False
    run(dry_run=not a.live, niche=a.niche)
