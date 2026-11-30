"""Independent Kimi continuation engine for CLAUDE OMNI WORLD.

Purpose: when Claude (Opus 4.8) hits its usage limit, hand over cleanly and let
Kimi K3.1 Pro (NVIDIA Build, free) keep doing AUTHORIZED routine development on
its own. Nothing here calls Claude/Anthropic — the only model path is
omni.kimi_client -> NVIDIA Build. Deterministic, stdlib only, CHF 0.

What Kimi may do independently (authorized, low-risk, no external side effects):
  research / document / content / learn tasks already queued in the DB.
What Kimi may NEVER do (hard guardrails in code):
  deploy/publish, spend, self-grant permissions, run while emergency-stop is on,
  or touch consequential APPROVAL modes. Those stay gated for a human/Claude.

State that survives handover (preserved, not restarted):
  SQLite DB (employees, tasks, tech_registry, inventions, messages, decisions,
  settings), the HANDOVER.json checkpoint, COOPERATION-LOG.md, and git state.
"""

from __future__ import annotations
import os, json, time, subprocess

try:  # works as package (omni.continuation) ...
    from . import omni
except ImportError:  # ... and flat (sys.path includes the omni/ dir)
    import omni

try:
    from . import kimi_client
except Exception:  # pragma: no cover - import guard
    try:
        import kimi_client
    except Exception:
        kimi_client = None

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CHECKPOINT = os.path.join(HERE, "HANDOVER.json")
COOP_LOG = os.path.join(HERE, "COOPERATION-LOG.md")

# task types Kimi is authorized to continue without Claude
AUTHORIZED = {"research", "document", "content", "learn"}
# task types that must stay with Claude / deterministic scripts / a human
RESERVED = {"build", "design", "decision", "deploy", "security"}


def _git_head() -> str | None:
    try:
        return (
            subprocess.check_output(
                ["git", "rev-parse", "HEAD"], cwd=HERE, stderr=subprocess.DEVNULL
            )
            .decode()
            .strip()
        )
    except Exception:
        return None


def task_type(title: str) -> str:
    """Parse the '[type] ...' tag that orchestrate.master_brain_decompose writes,
    with a keyword fallback for free-form titles."""
    t = (title or "").strip().lower()
    if t.startswith("[") and "]" in t:
        return t[1 : t.index("]")].strip()
    for kw in (
        "research",
        "document",
        "content",
        "learn",
        "build",
        "design",
        "test",
        "deploy",
        "security",
    ):
        if kw in t:
            return kw
    return "other"


# ---------------- handover (Claude -> Kimi) ----------------
def set_operator(conn, who: str):
    conn.execute(
        "INSERT INTO settings(k,v) VALUES('operator',?) "
        "ON CONFLICT(k) DO UPDATE SET v=excluded.v",
        (who,),
    )
    conn.commit()


def operator(conn) -> str:
    r = conn.execute("SELECT v FROM settings WHERE k='operator'").fetchone()
    return r["v"] if r else "claude"


def request_handover(
    conn, reason: str = "claude_usage_limit", path: str = CHECKPOINT
) -> dict:
    """Snapshot everything Kimi needs to continue, flip the operator to kimi, persist."""
    pending = [
        dict(r)
        for r in conn.execute(
            "SELECT id,title,department,assignee,status FROM tasks "
            "WHERE status IN ('queued','in_progress') ORDER BY priority DESC, id ASC"
        )
    ]
    authorized_ids = [t["id"] for t in pending if task_type(t["title"]) in AUTHORIZED]
    cp = {
        "schema": 1,
        "reason": reason,
        "handover_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "from": "claude-opus-4.8",
        "to": "kimi-k3.1-pro",
        "operator": "kimi",
        "git_head": _git_head(),
        "counts": omni.counts(conn),
        "emergency_stop": omni.is_stopped(conn),
        "pending_tasks": pending,
        "kimi_authorized_task_ids": authorized_ids,
        "reserved_for_claude": [
            t["id"] for t in pending if t["id"] not in authorized_ids
        ],
        "memory": {
            "cooperation_log": "COOPERATION-LOG.md",
            "project_state": "PROJECT-STATE.json",
            "mission": "MASTER-MISSION.md",
            "roadmap": "ROADMAP.md",
        },
        "guardrails": {
            "chf": 0,
            "paid_fallback": False,
            "deploy": False,
            "publish": False,
            "self_grant": False,
            "provider": "nvidia_kimi_free",
        },
    }
    set_operator(conn, "kimi")
    conn.execute(
        "INSERT INTO decisions(actor,decision,rationale,requires_approval,ts) VALUES(?,?,?,?,?)",
        (
            "EMP-00001",
            f"handover to kimi ({reason})",
            f"{len(authorized_ids)} authorized tasks preserved",
            0,
            time.time(),
        ),
    )
    conn.commit()
    with open(path, "w") as f:
        json.dump(cp, f, indent=2)
    return cp


# ---------------- recovery (fresh Kimi process, no Claude) ----------------
def load_checkpoint(path: str = CHECKPOINT) -> dict | None:
    if not os.path.exists(path):
        return None
    with open(path) as f:
        return json.load(f)


def recover(conn, path: str = CHECKPOINT) -> dict:
    """Restore resume state from checkpoint, verifying it against the live DB.
    Returns the authorized task ids that are still not done."""
    cp = load_checkpoint(path)
    if not cp:
        return {"ok": False, "error": "no_checkpoint"}
    resume = []
    for tid in cp.get("kimi_authorized_task_ids", []):
        r = conn.execute(
            "SELECT id,title,status FROM tasks WHERE id=?", (tid,)
        ).fetchone()
        if r and r["status"] != "done":
            resume.append(dict(r))
    set_operator(conn, "kimi")
    return {
        "ok": True,
        "operator": operator(conn),
        "reason": cp.get("reason"),
        "git_head": cp.get("git_head"),
        "resume_tasks": resume,
        "emergency_stop": omni.is_stopped(conn),
        "guardrails": cp.get("guardrails"),
    }


# ---------------- authorization guard ----------------
def authorized(conn, task: dict) -> tuple[bool, str]:
    if omni.is_stopped(conn):
        return False, "emergency_stop_active"
    tt = task_type(task.get("title", ""))
    if tt not in AUTHORIZED:
        return False, f"reserved_task_type:{tt}"
    # assignee permission guard: Kimi never acts for an employee that could deploy/spend/self-grant
    emp = task.get("assignee")
    if emp:
        r = conn.execute("SELECT perms FROM employees WHERE id=?", (emp,)).fetchone()
        if r and r["perms"]:
            p = json.loads(r["perms"])
            if p.get("deploy") or p.get("spend") or p.get("self_grant"):
                return False, "assignee_has_privileged_perms"
    return True, "ok"


def _next_authorized(conn) -> dict | None:
    for r in conn.execute(
        "SELECT * FROM tasks WHERE status IN ('queued','in_progress') "
        "ORDER BY (status='in_progress') DESC, priority DESC, id ASC"
    ):
        task = dict(r)
        ok, _ = authorized(conn, task)
        if ok:
            return task
    return None


def _log_coop(line: str):
    try:
        with open(COOP_LOG, "a") as f:
            f.write(f"\n- {time.strftime('%Y-%m-%d %H:%M')} · {line}")
    except Exception:
        pass


# ---------------- the Kimi worker (no Claude in the loop) ----------------
def kimi_worker_step(conn, live: bool = False, task: dict | None = None) -> dict:
    """Execute ONE authorized routine task via Kimi (live) or deterministically (dry).
    Writes the outcome back into the DB and advances state. Returns a result dict."""
    task = task or _next_authorized(conn)
    if not task:
        return {"ok": False, "idle": True, "reason": "no_authorized_task"}
    ok, why = authorized(conn, task)
    if not ok:
        return {"ok": False, "skipped": True, "task_id": task["id"], "reason": why}
    if task["status"] == "queued":  # pick it up
        row = conn.execute(
            "SELECT id FROM employees WHERE status='active' AND title='Researcher' LIMIT 1"
        ).fetchone()
        emp = task.get("assignee") or (row["id"] if row else "EMP-00001")
        omni.assign(conn, task["id"], emp)
        task["assignee"] = emp

    tt = task_type(task["title"])
    prompt = (
        f"You are a worker in the CLAUDE OMNI WORLD autonomous company, continuing a "
        f"'{tt}' task without any Claude session active. Task: {task['title']}. "
        f"Produce a concise, concrete result (max ~120 words), German or English. "
        f"Do not deploy, spend money, or request permissions."
    )
    system = "You are Kimi K3.1 Pro operating under CHF 0 / no-paid-fallback / no-deploy guardrails."

    if live:
        if kimi_client is None:
            return {
                "ok": False,
                "task_id": task["id"],
                "reason": "kimi_client_unavailable",
            }
        res = kimi_client.ask(prompt, system=system, max_tokens=2048, timeout=150)
        if not res.get("ok"):
            return {
                "ok": False,
                "task_id": task["id"],
                "reason": "kimi_call_failed",
                "detail": res,
            }
        outcome = res["content"][:1000]
        usage = res.get("usage")
        source = f"kimi:{res.get('model')}"
    else:
        outcome = f"[dry] {tt} result for: {task['title']}"
        usage = None
        source = "dry-deterministic"

    omni.complete(conn, task["id"], outcome=outcome, xp=15)
    omni.send(
        conn,
        sender="EMP-00001-kimi",
        recipient="OWNER",
        body=f"[{tt}] {task['title']} -> done ({source})",
        channel="continuation",
    )
    conn.execute(
        "INSERT INTO decisions(actor,decision,rationale,requires_approval,ts) VALUES(?,?,?,?,?)",
        (
            "kimi-k3.1-pro",
            f"completed task {task['id']} ({tt})",
            source,
            0,
            time.time(),
        ),
    )
    conn.commit()
    _log_coop(f"KIMI(independent) completed task {task['id']} [{tt}] via {source}")
    return {
        "ok": True,
        "task_id": task["id"],
        "type": tt,
        "outcome": outcome,
        "usage": usage,
        "source": source,
        "cost_chf": 0,
    }


def run_until_idle(conn, max_tasks: int = 5, live: bool = False) -> dict:
    """Loop the Kimi worker until idle, budget hit, or emergency stop."""
    completed, skipped, log = 0, 0, []
    for _ in range(max_tasks):
        if omni.is_stopped(conn):
            return {
                "completed": completed,
                "skipped": skipped,
                "stopped_reason": "emergency_stop",
                "log": log,
            }
        r = kimi_worker_step(conn, live=live)
        if r.get("idle"):
            return {
                "completed": completed,
                "skipped": skipped,
                "stopped_reason": "idle",
                "log": log,
            }
        if r.get("ok"):
            completed += 1
        else:
            skipped += 1
        log.append(r)
    return {
        "completed": completed,
        "skipped": skipped,
        "stopped_reason": "budget",
        "log": log,
    }
