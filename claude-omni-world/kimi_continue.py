#!/usr/bin/env python3
"""CLAUDE OMNI WORLD — independent Kimi continuation entrypoint.

Runs WITHOUT any Claude session. Use it on the Windows package, a cron/trigger,
or here in the container. The only model it talks to is Kimi K3.1 Pro on NVIDIA
Build (free). CHF 0, no paid fallback, no deploy, no self-grant.

Usage:
  python3 kimi_continue.py --handover [--reason R]   # Claude hands over, writes checkpoint
  python3 kimi_continue.py                            # recover + run authorized tasks (dry)
  python3 kimi_continue.py --live --max 3             # recover + run via real Kimi calls
  python3 kimi_continue.py --status                   # show operator + checkpoint summary

The DB is a real file (default: omni.db) so task queue + memory survive restarts.
"""

import os, sys, json, time, argparse

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from omni import omni as core  # noqa: E402
from omni import continuation as cont  # noqa: E402
from omni import supervisor as sup  # noqa: E402

STATE = os.path.join(HERE, "state.json")


def ensure_db(path):
    conn = core.connect(path)
    core.init_db(conn)
    core.seed(conn)
    return conn


def refresh_state(conn):
    try:
        s = json.load(open(STATE))
    except Exception:
        s = {}
    c = core.counts(conn)
    s.update(
        {
            "updated": time.strftime("%Y-%m-%d"),
            "source": "real DB",
            "employees_active": c["active"],
            "employees_archived": c["archived"],
            "departments": c["departments"],
            "modes": c["modes"],
            "tasks": c["tasks"],
            "tech_records": c["tech"],
            "inventions": c["inventions"],
            "operator": cont.operator(conn),
            "emergency_stop": core.is_stopped(conn),
        }
    )
    json.dump(s, open(STATE, "w"), indent=2)
    return s


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--db", default=os.path.join(HERE, "omni.db"))
    ap.add_argument("--handover", action="store_true")
    ap.add_argument("--reason", default="claude_usage_limit")
    ap.add_argument("--live", action="store_true")
    ap.add_argument("--max", type=int, default=5)
    ap.add_argument("--status", action="store_true")
    ap.add_argument(
        "--supervise",
        action="store_true",
        help="run one supervised cycle (auto Claude->Kimi handover)",
    )
    ap.add_argument(
        "--set-claude-status",
        dest="claude_status",
        choices=["available", "rate_limited", "unavailable", "terminated"],
        help="inject a verified Claude availability signal",
    )
    ap.add_argument("--handback-prepare", action="store_true")
    ap.add_argument("--handback-confirm", action="store_true")
    a = ap.parse_args()

    conn = ensure_db(a.db)
    sup.init_supervisor(conn)

    if a.claude_status:
        out = sup.set_claude_status(conn, a.claude_status, evidence="cli-signal")
        print(json.dumps({"claude_status": a.claude_status, **out}, indent=2))
        return
    if a.handback_prepare:
        print(json.dumps(sup.prepare_handback(conn), indent=2))
        return
    if a.handback_confirm:
        print(json.dumps(sup.confirm_handback(conn), indent=2))
        return
    if a.supervise:
        r = sup.supervise_once(conn, live=a.live, max_tasks=a.max)
        refresh_state(conn)
        print(
            json.dumps(
                {
                    "supervise": r,
                    "operator": cont.operator(conn),
                    "claude_status": sup.claude_status(conn),
                    "transitions": sup.transitions(conn)[-5:],
                },
                indent=2,
            )
        )
        return

    if a.status:
        cp = cont.load_checkpoint()
        print(
            json.dumps(
                {
                    "operator": cont.operator(conn),
                    "emergency_stop": core.is_stopped(conn),
                    "checkpoint": (
                        {
                            k: cp.get(k)
                            for k in (
                                "reason",
                                "handover_at",
                                "git_head",
                                "kimi_authorized_task_ids",
                            )
                        }
                        if cp
                        else None
                    ),
                    "counts": core.counts(conn),
                },
                indent=2,
            )
        )
        return

    if a.handover:
        cp = cont.request_handover(conn, reason=a.reason)
        refresh_state(conn)
        print(
            json.dumps(
                {
                    "handover": True,
                    "operator": "kimi",
                    "reason": cp["reason"],
                    "authorized_tasks": len(cp["kimi_authorized_task_ids"]),
                    "checkpoint": cont.CHECKPOINT,
                },
                indent=2,
            )
        )
        return

    # default: recover + run as Kimi, independent of Claude
    rec = cont.recover(conn)
    if not rec.get("ok"):
        rec = {"ok": True, "resume_tasks": [], "note": "no_checkpoint_proceeding"}
    summary = cont.run_until_idle(conn, max_tasks=a.max, live=a.live)
    state = refresh_state(conn)
    print(
        json.dumps(
            {
                "mode": "live" if a.live else "dry",
                "operator": cont.operator(conn),
                "recover": {k: rec.get(k) for k in ("reason", "git_head", "note")},
                "run": {
                    "completed": summary["completed"],
                    "skipped": summary["skipped"],
                    "stopped_reason": summary["stopped_reason"],
                },
                "tasks_now": state.get("tasks"),
                "cost_chf": 0,
            },
            indent=2,
        )
    )


if __name__ == "__main__":
    main()
