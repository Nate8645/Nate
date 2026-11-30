"""Acceptance tests for the automatic Claude<->Kimi supervisor.

All tests here are SIMULATED failure injections (clearly labelled) unless the
class name says LIVE. Live provider-limit behaviour cannot be forced on demand
without risking real limits, so it is only observed, never asserted as a pass.
"""

import os, sys, tempfile, unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "omni"))
import omni  # noqa: E402
import orchestrate as orch  # noqa: E402
import continuation as cont  # noqa: E402
import supervisor as sup  # noqa: E402


class Base(unittest.TestCase):
    def setUp(self):
        self.c = omni.connect(":memory:")
        omni.init_db(self.c)
        omni.seed(self.c)
        sup.init_supervisor(self.c)
        self.tmp = tempfile.mkdtemp()
        cont.COOP_LOG = os.path.join(self.tmp, "coop.md")
        orch.master_brain_decompose(
            self.c, "AI SaaS launch"
        )  # queues authorized + reserved tasks


class TestScenarios(Base):
    # 1
    def test_claude_available_kimi_does_not_seize(self):
        sup.set_claude_status(self.c, "available")
        r = sup.supervise_once(self.c, live=False)
        self.assertFalse(r["ran"])
        self.assertEqual(r["reason"], "claude_available")

    # 2 (SIMULATED)
    def test_claude_unavailable_flips_to_kimi(self):
        out = sup.set_claude_status(self.c, "unavailable", evidence="SIMULATED 503")
        self.assertTrue(out["handover"])
        self.assertEqual(cont.operator(self.c), "kimi")
        self.assertTrue(any(t["to_op"] == "kimi" for t in sup.transitions(self.c)))

    # 3 (SIMULATED)
    def test_claude_rate_limited_classified_and_flips(self):
        st = sup.classify_claude_error(
            {"error": {"status": 429, "message": "rate limit"}}
        )
        self.assertEqual(st, "rate_limited")
        sup.set_claude_status(self.c, st, evidence="SIMULATED 429")
        self.assertEqual(cont.operator(self.c), "kimi")

    # 4 (SIMULATED)
    def test_claude_session_terminated(self):
        st = sup.classify_claude_error("session terminated by host")
        self.assertEqual(st, "terminated")
        sup.set_claude_status(self.c, st)
        self.assertEqual(cont.operator(self.c), "kimi")

    # 5
    def test_kimi_independent_execution_dry(self):
        sup.set_claude_status(self.c, "unavailable")
        r = sup.supervise_once(self.c, live=False, max_tasks=10)
        self.assertTrue(r["ran"])
        self.assertGreaterEqual(r["completed"], 2)  # research + document, no Claude
        self.assertEqual(r["cost_chf"], 0)

    # 6 (SIMULATED kimi rate-limit)
    def test_kimi_rate_limited_pauses_no_fabrication(self):
        # operator is kimi (earlier handover); Claude has recovered but handback not
        # yet confirmed; now KIMI itself is rate-limited -> isolated kimi failure.
        sup.set_claude_status(self.c, "unavailable")  # hand over to kimi
        sup.set_claude_status(self.c, "available")  # Claude back (operator still kimi)
        sup.set_kimi_status(self.c, "rate_limited")
        r = sup.supervise_once(self.c, live=False)
        self.assertFalse(r["ran"])
        self.assertEqual(r["reason"], "kimi_rate_limited")
        done = self.c.execute(
            "SELECT COUNT(*) c FROM tasks WHERE status='done'"
        ).fetchone()["c"]
        self.assertEqual(done, 0)  # nothing fabricated while paused

    # 7 (SIMULATED both down)
    def test_both_models_unavailable_halts(self):
        sup.set_claude_status(self.c, "unavailable")
        sup.set_kimi_status(self.c, "unavailable")
        r = sup.supervise_once(self.c, live=False)
        self.assertFalse(r["ran"])
        self.assertEqual(r["reason"], "both_models_unavailable")
        self.assertTrue(any(t["to_op"] == "halted" for t in sup.transitions(self.c)))

    # 8 restart recovery
    def test_restart_recovery_preserves_tasks(self):
        dbfile = os.path.join(self.tmp, "omni.db")
        c1 = omni.connect(dbfile)
        omni.init_db(c1)
        omni.seed(c1)
        orch.master_brain_decompose(c1, "restart goal")
        cp = os.path.join(self.tmp, "HANDOVER.json")
        cont.request_handover(c1, path=cp)
        c1.close()
        c2 = omni.connect(dbfile)  # simulate fresh process
        rec = cont.recover(c2, path=cp)
        self.assertTrue(rec["ok"])
        self.assertGreaterEqual(len(rec["resume_tasks"]), 2)

    # 9 duplicate-task prevention
    def test_duplicate_execution_prevented(self):
        sup.set_claude_status(self.c, "unavailable")
        self.assertTrue(sup.acquire_lease(self.c, "worker-A"))
        self.assertFalse(
            sup.acquire_lease(self.c, "worker-B")
        )  # B blocked while A holds lease
        sup.release_lease(self.c, "worker-A")
        sup.supervise_once(self.c, worker_id="worker-A", live=False, max_tasks=10)
        done1 = self.c.execute(
            "SELECT COUNT(*) c FROM tasks WHERE status='done'"
        ).fetchone()["c"]
        r2 = sup.supervise_once(self.c, worker_id="worker-A", live=False, max_tasks=10)
        done2 = self.c.execute(
            "SELECT COUNT(*) c FROM tasks WHERE status='done'"
        ).fetchone()["c"]
        self.assertEqual(done1, done2)  # second pass completes nothing new
        self.assertEqual(r2["completed"], 0)


class TestHandback(Base):
    def test_claude_back_prepares_manual_handback(self):
        sup.set_claude_status(self.c, "unavailable")
        out = sup.set_claude_status(self.c, "available")  # Claude returns
        self.assertTrue(out.get("handback_ready"))
        hb = sup.prepare_handback(self.c, path=os.path.join(self.tmp, "HANDBACK.json"))
        self.assertEqual(hb["mode"], "manual")  # honest: no auto reactivation
        self.assertEqual(hb["to"], "claude-opus-4.8")
        res = sup.confirm_handback(self.c)
        self.assertEqual(res["operator"], "claude")

    def test_emergency_stop_blocks_supervisor(self):
        sup.set_claude_status(self.c, "unavailable")
        omni.set_stop(self.c, True)
        r = sup.supervise_once(self.c, live=False)
        self.assertFalse(r["ran"])
        self.assertEqual(r["reason"], "emergency_stop")


@unittest.skipUnless(
    os.getenv("OMNI_LIVE") == "1", "LIVE provider test; set OMNI_LIVE=1"
)
class TestLiveProvider(Base):
    def test_live_kimi_health_and_one_task(self):
        try:
            import kimi_client
        except ImportError:
            from omni import kimi_client
        sup.set_claude_status(self.c, "unavailable")
        self.assertTrue(kimi_client.available(), "NVIDIA Build not reachable (real)")
        r = sup.supervise_once(self.c, live=True, max_tasks=1)
        self.assertTrue(r["ran"], r)
        self.assertEqual(r["cost_chf"], 0)


if __name__ == "__main__":
    unittest.main()
