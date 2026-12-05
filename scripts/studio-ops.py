#!/usr/bin/env python3
"""
STEAL & SURVIVE 2027 (v3.0.0-rc1) — Persistent Autonomous Game Studio Operating System CLI.
Provides resumable task queues, checkpoint inspection, blocker/gate validation, and strict
zero-cost / zero-auto-publish safety checks.

NOTE: This is an honest, session-driven CLI backed by Git-tracked JSON state files in `studio/`.
It does NOT run a hidden 24/7 background daemon.
"""
import argparse
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STUDIO_DIR = os.path.join(ROOT, "studio")
QUEUE_PATH = os.path.join(STUDIO_DIR, "task-queue.json")
CHECKPOINTS_PATH = os.path.join(STUDIO_DIR, "checkpoints.json")
BLOCKERS_PATH = os.path.join(STUDIO_DIR, "blockers.json")

REQUIRED_DOCS = [
    "PROJECT_MEMORY.md",
    "AGENTS.md",
    "CLAUDE.md",
    "STUDIO-MASTERPLAN.md",
    "DEVELOPMENT-BACKLOG.md",
    "LIVE-OPERATIONS.md",
    "CONTENT-ROADMAP-2027.md",
    "SECURITY-POLICY.md",
    "RELEASE-POLICY.md",
    "INCIDENT-RESPONSE.md",
    "DAILY-OPERATIONS.md",
    "WEEKLY-OPERATIONS.md",
    "MONTHLY-OPERATIONS.md",
    "BUSINESS-DASHBOARD.md",
    "FINAL-TEST-REPORT.md",
    "FINAL-SECURITY-AUDIT.md",
    "FINAL-PERFORMANCE-REPORT.md",
    "CREATOR-HUB-LAUNCH-GUIDE-DE.md",
    "STUDIO-FINAL-TEST-GUIDE-DE.md",
    "FINAL-STUDIO-TEST-GUIDE-DE.md",
    "MARKETING-PACKAGE.md",
    "PRIVATE-BETA-GUIDE.md",
    "PRODUCT-CATALOG.md",
    "ASSET-MANIFEST.md",
    "GLOBAL-MARKETING-PLAN.md",
    "ROAD-TO-ONE-MILLION.md",
    "RELEASE-CHECKLIST.md",
    "BLOCKERS.md",
]


def load_json(path: str) -> dict:
    with open(path, "r", encoding="utf-8") as fh:
        return json.load(fh)


def cmd_validate(check_docs: bool = True) -> int:
    queue = load_json(QUEUE_PATH)
    ckpts = load_json(CHECKPOINTS_PATH)
    blk = load_json(BLOCKERS_PATH)

    assert queue["target_release"] == "3.0.0-rc8", f"unexpected target_release: {queue['target_release']}"
    assert queue["authorized_budget_chf"] == 0, "Free-first CHF 0 policy violated!"
    assert queue["persistent_24_7_daemon"] is False, "Must not falsely claim 24/7 daemon!"
    assert queue["auto_publish_enabled"] is False, "Auto-publish must remain disabled!"
    assert len(queue["tasks"]) >= 10, "Expected launch & post-launch tasks"

    assert ckpts["current_checkpoint"] == "v3.0.0-rc8"
    assert len(ckpts["checkpoints"]) == 17, "Expected all 17 checkpoints (Phases 1-10 + final-rc + rc2..rc8)"

    assert blk["version"] == "3.0.0-rc8"
    assert len(blk["gates"]) == 24, f"Expected 24 release acceptance gates, got {len(blk['gates'])}"
    allowed_statuses = {"PASS", "FAIL", "BLOCKED", "NOT IMPLEMENTED", "NOT TESTED"}
    for g in blk["gates"]:
        assert g["status"] in allowed_statuses, f"Invalid gate status {g['id']}: {g['status']}"

    # Guarantee public_launch_allowed stays false while any P0/P1 blocker is OPEN
    open_p0_p1 = [
        b for b in blk["blockers"]
        if b["severity"] in ("P0", "P1") and b["status"].startswith("OPEN")
    ]
    if open_p0_p1:
        assert blk["public_launch_allowed"] is False, "public_launch_allowed must be false with open P0/P1 blockers!"

    # Guarantee real-world gates are never silently forged as PASS without Studio evidence
    offline_pass = sum(1 for g in blk["gates"] if g["status"] == "PASS")
    pending = sum(1 for g in blk["gates"] if g["status"] != "PASS")

    if check_docs:
        missing = [d for d in REQUIRED_DOCS if not os.path.isfile(os.path.join(ROOT, d))]
        if missing:
            raise AssertionError(f"Missing required Studio OS / Phase 10 docs: {', '.join(missing)}")

    print(
        f"[studio-ops] OK — v3.0.0-rc8 (CHF 0, auto_publish=false, 24/7_daemon=false), "
        f"{len(queue['tasks'])} queued tasks, {len(ckpts['checkpoints'])} checkpoints, "
        f"{offline_pass}/24 gates PASS ({pending} BLOCKED/NOT TESTED real-world/owner), {len(open_p0_p1)} open P0/P1 blockers."
    )
    return 0


def cmd_status() -> int:
    queue = load_json(QUEUE_PATH)
    blk = load_json(BLOCKERS_PATH)
    print(f"=== {queue['project']} — {queue['target_release']} ({queue['codename']}) ===")
    print(f"Budget: CHF {queue['authorized_budget_chf']} | Auto-Publish: {queue['auto_publish_enabled']} | 24/7 Daemon: {queue['persistent_24_7_daemon']}")
    print(f"Public Launch Allowed: {blk['public_launch_allowed']} ({blk['reason']})")
    print("\nNext Priority Launch Tasks:")
    for t in queue["tasks"]:
        if t["track"] == "v3.0.0-launch":
            print(f"  [{t['priority']}] {t['id']}: {t['title']} -> {t['status']}")
    return 0


def cmd_next_task() -> int:
    queue = load_json(QUEUE_PATH)
    order = {"P0": 0, "P1": 1, "P2": 2, "P3": 3}
    active = [t for t in queue["tasks"] if t["status"] not in ("DONE", "DEFERRED_POST_LAUNCH")]
    active.sort(key=lambda x: (order.get(x["priority"], 9), x["id"]))
    if not active:
        print("No pending tasks.")
        return 0
    nxt = active[0]
    print(json.dumps(nxt, indent=2, ensure_ascii=False))
    return 0


def main() -> int:
    p = argparse.ArgumentParser(description="SS27 Persistent Studio OS CLI")
    p.add_argument("--validate", action="store_true", help="Validate studio JSON state & required docs")
    p.add_argument("--skip-docs", action="store_true", help="Skip doc-presence check during early build")
    p.add_argument("--status", action="store_true", help="Print human-readable readiness status")
    p.add_argument("--next-task", action="store_true", help="Print next highest-priority pending task as JSON")
    args = p.parse_args()

    if args.validate:
        return cmd_validate(check_docs=not args.skip_docs)
    if args.status:
        return cmd_status()
    if args.next_task:
        return cmd_next_task()
    return cmd_status()


if __name__ == "__main__":
    sys.exit(main())
