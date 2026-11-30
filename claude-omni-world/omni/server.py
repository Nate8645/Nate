"""OMNI WORLD Command Center backend — stdlib http.server, CHF 0, no deps.

Serves the mobile PWA and a small JSON API so OWNER commands create REAL tasks
in the DB (not a decorative dashboard). App-layer auth = owner PIN (env
OMNI_OWNER_PIN); transport security (HTTPS) belongs to the hosting layer and is
documented, not faked. No external calls here except the Kimi worker path.
"""

from __future__ import annotations
import os, json, sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import omni, orchestrate as orch, continuation as cont, supervisor as sup

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB = os.path.join(HERE, "omni.db")
PIN = os.getenv("OMNI_OWNER_PIN", "omni-dev")
STATIC = {
    "/": "dashboard.html",
    "/dashboard.html": "dashboard.html",
    "/manifest.json": "manifest.json",
    "/sw.js": "sw.js",
}
CT = {"html": "text/html", "json": "application/json", "js": "application/javascript"}


def _conn():
    c = omni.connect(DB)
    omni.init_db(c)
    omni.seed(c)
    sup.init_supervisor(c)
    return c


def state(c):
    return {
        "operator": cont.operator(c),
        "claude_status": sup.claude_status(c),
        "kimi_status": sup.kimi_status(c),
        "emergency_stop": omni.is_stopped(c),
        "counts": omni.counts(c),
        "heartbeat": sup.last_heartbeat(c),
        "transitions": sup.transitions(c)[-5:],
        "recent_tasks": [
            dict(r)
            for r in c.execute(
                "SELECT id,title,status,assignee FROM tasks ORDER BY id DESC LIMIT 12"
            )
        ],
    }


class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def _send(self, code, body, ctype="json"):
        b = body if isinstance(body, bytes) else json.dumps(body).encode()
        self.send_response(code)
        self.send_header("Content-Type", CT[ctype])
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(b)

    def _authed(self):
        return self.headers.get("X-Owner-Pin") == PIN

    def do_GET(self):
        path = self.path.split("?")[0]
        if path in STATIC:
            fp = os.path.join(HERE, STATIC[path])
            if os.path.exists(fp):
                ext = fp.rsplit(".", 1)[-1]
                return self._send(
                    200, open(fp, "rb").read(), ext if ext in CT else "html"
                )
            return self._send(404, {"error": "not found"})
        if path == "/api/state":
            if not self._authed():
                return self._send(401, {"error": "unauthorized"})
            c = _conn()
            return self._send(200, state(c))
        return self._send(404, {"error": "not found"})

    def do_POST(self):
        if not self._authed():
            return self._send(401, {"error": "unauthorized"})
        n = int(self.headers.get("Content-Length") or 0)
        try:
            data = json.loads(self.rfile.read(n) or b"{}")
        except Exception:
            return self._send(400, {"error": "bad json"})
        c = _conn()
        path = self.path.split("?")[0]

        if path == "/api/command":  # OWNER -> REAL tasks
            goal = (data.get("goal") or "").strip()
            if not goal:
                return self._send(400, {"error": "empty goal"})
            ids = orch.master_brain_decompose(c, goal)
            orch.ceo_assign(c, ids)
            return self._send(
                200, {"ok": True, "goal": goal, "task_ids": [i[0] for i in ids]}
            )
        if path == "/api/model":  # manual model switch
            op = data.get("operator")
            if op == "claude":
                sup.confirm_handback(c)
            elif op == "kimi":
                sup.set_claude_status(c, "unavailable", evidence="manual-switch")
            else:
                return self._send(400, {"error": "operator must be claude|kimi"})
            return self._send(200, {"ok": True, "operator": cont.operator(c)})
        if path == "/api/estop":
            omni.set_stop(c, bool(data.get("on")))
            return self._send(200, {"ok": True, "emergency_stop": omni.is_stopped(c)})
        if path == "/api/worker/run":  # run Kimi worker (dry by default)
            r = sup.supervise_once(
                c, live=bool(data.get("live")), max_tasks=int(data.get("max", 3))
            )
            return self._send(200, {"ok": True, "result": r})
        return self._send(404, {"error": "not found"})


def serve(port=8787):
    srv = ThreadingHTTPServer(("127.0.0.1", port), H)
    print(f"OMNI Command Center on http://127.0.0.1:{port} (PIN via OMNI_OWNER_PIN)")
    srv.serve_forever()


if __name__ == "__main__":
    serve(int(os.getenv("OMNI_PORT", "8787")))
