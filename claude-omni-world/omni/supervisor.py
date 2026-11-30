"""Independent supervisor for CLAUDE OMNI WORLD — automatic Claude<->Kimi handover.

HONEST design note: a process cannot magically observe Claude's own rate-limit
from the outside. This supervisor therefore reacts to EXPLICIT, verifiable
signals, and records every transition with its evidence:
  1. a status written to the DB (settings 'claude_status') by whoever knows
     (the harness/hook, or Claude itself before stopping),
  2. a sentinel file (CLAUDE_UNAVAILABLE / CLAUDE_AVAILABLE) on disk,
  3. classification of a real provider error payload passed to classify_*.
When a signal says Claude is unavailable/rate-limited/terminated, the supervisor
flips the operator to Kimi, prevents duplicate execution via a worker lease, and
runs authorized tasks through omni.continuation (no Claude in the loop). When
Claude returns, it prepares a MANUAL, verified handback (auto-reactivation of a
Claude session from here is NOT supported — we do not fake it).

Deterministic, stdlib only, CHF 0, no paid fallback.
"""

from __future__ import annotations
import os, json, time

try:
    from . import omni, continuation as cont
except ImportError:
    import omni, continuation as cont

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HANDBACK = os.path.join(HERE, "HANDBACK.json")
SENTINEL_DOWN = os.path.join(HERE, "CLAUDE_UNAVAILABLE")
SENTINEL_UP = os.path.join(HERE, "CLAUDE_AVAILABLE")

CLAUDE_STATES = {"available", "rate_limited", "unavailable", "terminated", "unknown"}
KIMI_STATES = {"available", "rate_limited", "unavailable"}
DOWN = {"rate_limited", "unavailable", "terminated"}


def init_supervisor(conn):
    conn.execute("""CREATE TABLE IF NOT EXISTS transitions(
        id INTEGER PRIMARY KEY, ts REAL, from_op TEXT, to_op TEXT,
        reason TEXT, evidence TEXT)""")
    conn.commit()


# ---------- settings helpers ----------
def _get(conn, k, default=None):
    r = conn.execute("SELECT v FROM settings WHERE k=?", (k,)).fetchone()
    return r["v"] if r else default


def _set(conn, k, v):
    conn.execute(
        "INSERT INTO settings(k,v) VALUES(?,?) ON CONFLICT(k) DO UPDATE SET v=excluded.v",
        (k, str(v)),
    )
    conn.commit()


def record_transition(conn, from_op, to_op, reason, evidence=""):
    init_supervisor(conn)
    conn.execute(
        "INSERT INTO transitions(ts,from_op,to_op,reason,evidence) VALUES(?,?,?,?,?)",
        (time.time(), from_op, to_op, reason, str(evidence)[:400]),
    )
    conn.commit()


def transitions(conn):
    init_supervisor(conn)
    return [dict(r) for r in conn.execute("SELECT * FROM transitions ORDER BY id")]


# ---------- signal classification (from real error payloads) ----------
def classify_claude_error(payload) -> str:
    """Map a real provider error to a Claude status. Evidence-based, no guessing."""
    s = json.dumps(payload).lower() if not isinstance(payload, str) else payload.lower()
    if "429" in s or "rate" in s or "overloaded" in s or "quota" in s or "limit" in s:
        return "rate_limited"
    if "terminated" in s or ("session" in s and ("end" in s or "closed" in s)):
        return "terminated"
    if "401" in s or "403" in s or "unavailable" in s or "503" in s or "500" in s:
        return "unavailable"
    return "unknown"


def classify_kimi_error(payload) -> str:
    s = json.dumps(payload).lower() if not isinstance(payload, str) else payload.lower()
    if "429" in s or "rate" in s or "quota" in s or "limit" in s:
        return "rate_limited"
    if "network" in s or "timed out" in s or "timeout" in s or "500" in s or "503" in s:
        return "unavailable"
    return "unknown"


# ---------- status read/write ----------
def claude_status(conn) -> str:
    if os.path.exists(SENTINEL_DOWN):
        return "unavailable"
    if os.path.exists(SENTINEL_UP):
        return "available"
    return _get(conn, "claude_status", "available")


def kimi_status(conn) -> str:
    return _get(conn, "kimi_status", "available")


def set_claude_status(conn, status, evidence="") -> dict:
    assert status in CLAUDE_STATES, f"bad claude status {status}"
    prev_op = cont.operator(conn)
    _set(conn, "claude_status", status)
    if status in DOWN and prev_op != "kimi":
        cont.set_operator(conn, "kimi")
        record_transition(conn, "claude", "kimi", f"claude_{status}", evidence)
        return {"operator": "kimi", "handover": True, "reason": f"claude_{status}"}
    if status == "available" and prev_op == "kimi":
        # Claude back: do NOT auto-seize; prepare a manual handback instead.
        _set(conn, "handback_ready", "1")
        return {"operator": "kimi", "handback_ready": True}
    return {"operator": cont.operator(conn)}


def set_kimi_status(conn, status, evidence=""):
    assert status in KIMI_STATES, f"bad kimi status {status}"
    _set(conn, "kimi_status", status)


# ---------- worker lease (duplicate-execution prevention) ----------
def acquire_lease(conn, worker_id, ttl=300) -> bool:
    now = time.time()
    raw = _get(conn, "worker_lease")
    if raw:
        try:
            cur = json.loads(raw)
            if cur.get("worker") != worker_id and (now - cur.get("ts", 0)) < ttl:
                return False  # another worker holds a live lease
        except Exception:
            pass
    _set(conn, "worker_lease", json.dumps({"worker": worker_id, "ts": now}))
    return True


def release_lease(conn, worker_id):
    raw = _get(conn, "worker_lease")
    if raw:
        try:
            if json.loads(raw).get("worker") == worker_id:
                conn.execute("DELETE FROM settings WHERE k='worker_lease'")
                conn.commit()
        except Exception:
            pass


def heartbeat(conn, worker_id):
    _set(conn, "hb_ts", time.time())
    _set(conn, "hb_worker", worker_id)


def last_heartbeat(conn):
    v = _get(conn, "hb_ts")
    return float(v) if v else None


# ---------- the supervised step ----------
def supervise_once(conn, worker_id="kimi-worker-1", live=False, max_tasks=5) -> dict:
    """One supervised cycle. Returns a precise outcome; never fabricates work."""
    init_supervisor(conn)
    if omni.is_stopped(conn):
        return {
            "ran": False,
            "reason": "emergency_stop",
            "operator": cont.operator(conn),
        }

    cst = claude_status(conn)
    if cst == "available" and cont.operator(conn) != "kimi":
        return {"ran": False, "reason": "claude_available", "operator": "claude"}

    # Claude is down (or operator already kimi): Kimi must carry on. Check Kimi health.
    if live:
        try:
            from . import kimi_client
        except ImportError:
            import kimi_client
        set_kimi_status(conn, "available" if kimi_client.available() else "unavailable")
    kst = kimi_status(conn)
    if kst in DOWN:
        if cst in DOWN:
            record_transition(
                conn,
                cont.operator(conn),
                "halted",
                "both_models_down",
                f"claude={cst},kimi={kst}",
            )
            return {
                "ran": False,
                "reason": "both_models_unavailable",
                "operator": cont.operator(conn),
            }
        return {"ran": False, "reason": f"kimi_{kst}", "operator": cont.operator(conn)}

    if not acquire_lease(conn, worker_id):
        return {
            "ran": False,
            "reason": "lease_held_by_other",
            "operator": cont.operator(conn),
        }

    heartbeat(conn, worker_id)
    summary = cont.run_until_idle(conn, max_tasks=max_tasks, live=live)
    # live kimi failure mid-run -> classify and record, don't fabricate
    for step in summary.get("log", []):
        if step.get("reason") == "kimi_call_failed":
            st = classify_kimi_error(step.get("detail", {}))
            set_kimi_status(conn, st if st in KIMI_STATES else "unavailable")
            record_transition(conn, "kimi", "kimi", f"kimi_{st}", step.get("detail"))
            break
    release_lease(conn, worker_id)
    return {
        "ran": True,
        "operator": "kimi",
        "worker": worker_id,
        "completed": summary["completed"],
        "skipped": summary["skipped"],
        "stopped_reason": summary["stopped_reason"],
        "cost_chf": 0,
    }


# ---------- handback (Kimi -> Claude), honest + manual ----------
def prepare_handback(conn, path=HANDBACK) -> dict:
    """When Claude is available again, snapshot latest state for a verified MANUAL
    handback. Auto-reactivating a Claude session from here is not supported."""
    cp = {
        "schema": 1,
        "prepared_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "from": "kimi-k3.1-pro",
        "to": "claude-opus-4.8",
        "mode": "manual",  # honest: no automatic Claude reactivation
        "counts": omni.counts(conn),
        "operator_now": cont.operator(conn),
        "open_tasks": [
            dict(r)
            for r in conn.execute(
                "SELECT id,title,status FROM tasks WHERE status IN ('queued','in_progress') ORDER BY id"
            )
        ],
        "recent_transitions": transitions(conn)[-10:],
        "git_head": cont._git_head(),
    }
    with open(path, "w") as f:
        json.dump(cp, f, indent=2)
    record_transition(conn, "kimi", "claude", "handback_prepared(manual)", path)
    return cp


def confirm_handback(conn) -> dict:
    """A human/Claude confirms resumption; flip operator back to Claude."""
    cont.set_operator(conn, "claude")
    _set(conn, "claude_status", "available")
    conn.execute("DELETE FROM settings WHERE k='handback_ready'")
    conn.commit()
    record_transition(conn, "kimi", "claude", "handback_confirmed", "")
    return {"operator": "claude"}
