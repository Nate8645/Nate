"""Real HTTP tests for the Command Center backend (owner commands -> real tasks)."""

import os, sys, json, tempfile, threading, time, unittest, urllib.request, urllib.error

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "omni"))

PIN = "test-pin"
os.environ["OMNI_OWNER_PIN"] = PIN
os.environ["OMNI_DB"] = os.path.join(tempfile.mkdtemp(), "omni.db")
import server  # noqa: E402

server.DB = os.environ["OMNI_DB"]
from http.server import ThreadingHTTPServer  # noqa: E402

PORT = 8799
BASE = f"http://127.0.0.1:{PORT}"


def req(method, path, body=None, pin=PIN):
    data = json.dumps(body).encode() if body is not None else None
    r = urllib.request.Request(BASE + path, data=data, method=method)
    if pin:
        r.add_header("X-Owner-Pin", pin)
    if data:
        r.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(r, timeout=5) as resp:
            return resp.status, json.loads(resp.read().decode())
    except urllib.error.HTTPError as e:
        return e.code, json.loads(e.read().decode())


class TestServer(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.srv = ThreadingHTTPServer(("127.0.0.1", PORT), server.H)
        cls.t = threading.Thread(target=cls.srv.serve_forever, daemon=True)
        cls.t.start()
        time.sleep(0.3)

    @classmethod
    def tearDownClass(cls):
        cls.srv.shutdown()

    def test_auth_required(self):
        code, _ = req("GET", "/api/state", pin=None)
        self.assertEqual(code, 401)

    def test_state_ok(self):
        code, d = req("GET", "/api/state")
        self.assertEqual(code, 200)
        self.assertIn("operator", d)
        self.assertIn("counts", d)

    def test_owner_command_creates_real_tasks(self):
        code, d = req("POST", "/api/command", {"goal": "launch iPhone pilot"})
        self.assertEqual(code, 200)
        self.assertTrue(d["ok"])
        self.assertGreaterEqual(len(d["task_ids"]), 3)  # real queued tasks
        _, s = req("GET", "/api/state")
        ids_in_state = {t["id"] for t in s["recent_tasks"]}
        self.assertTrue(set(d["task_ids"]) & ids_in_state)

    def test_emergency_stop_toggle(self):
        code, d = req("POST", "/api/estop", {"on": True})
        self.assertEqual(code, 200)
        self.assertTrue(d["emergency_stop"])
        req("POST", "/api/estop", {"on": False})

    def test_manual_model_switch(self):
        code, d = req("POST", "/api/model", {"operator": "kimi"})
        self.assertEqual(code, 200)
        self.assertEqual(d["operator"], "kimi")
        code, d = req("POST", "/api/model", {"operator": "claude"})
        self.assertEqual(d["operator"], "claude")

    def test_bad_command_rejected(self):
        code, d = req("POST", "/api/command", {"goal": ""})
        self.assertEqual(code, 400)


if __name__ == "__main__":
    unittest.main()
