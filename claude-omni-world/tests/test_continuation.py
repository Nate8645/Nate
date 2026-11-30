"""Tests for the independent Kimi continuation system (handover + recovery + worker).

Dry tests need no network. The LIVE smoke test runs only when OMNI_LIVE=1 and
proves Kimi K3.1 Pro completes one real task with no Claude in the loop.
"""

import os, sys, tempfile, unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "omni"))
import omni  # noqa: E402
import orchestrate as orch  # noqa: E402
import continuation as cont  # noqa: E402
import kimi_client  # noqa: E402


class Base(unittest.TestCase):
    def setUp(self):
        self.c = omni.connect(":memory:")
        omni.init_db(self.c)
        omni.seed(self.c)
        self.tmp = tempfile.mkdtemp()
        self.cp = os.path.join(self.tmp, "HANDOVER.json")
        cont.COOP_LOG = os.path.join(self.tmp, "coop.md")  # isolate side effects
        # realistic queue: Master Brain decomposes a goal (research/document authorized; build/design reserved)
        self.ids = orch.master_brain_decompose(self.c, "AI SaaS launch")


class TestHandover(Base):
    def test_handover_writes_checkpoint_and_flips_operator(self):
        cp = cont.request_handover(self.c, reason="claude_usage_limit", path=self.cp)
        self.assertTrue(os.path.exists(self.cp))
        self.assertEqual(cont.operator(self.c), "kimi")
        self.assertGreaterEqual(
            len(cp["kimi_authorized_task_ids"]), 2
        )  # research + document
        self.assertEqual(cp["guardrails"]["chf"], 0)
        self.assertFalse(cp["guardrails"]["paid_fallback"])

    def test_recover_restores_pending_authorized(self):
        cont.request_handover(self.c, path=self.cp)
        rec = cont.recover(self.c, path=self.cp)
        self.assertTrue(rec["ok"])
        self.assertEqual(rec["operator"], "kimi")
        self.assertTrue(all(t["status"] != "done" for t in rec["resume_tasks"]))
        self.assertGreaterEqual(len(rec["resume_tasks"]), 2)

    def test_recover_without_checkpoint(self):
        rec = cont.recover(self.c, path=os.path.join(self.tmp, "nope.json"))
        self.assertFalse(rec["ok"])


class TestWorker(Base):
    def test_dry_worker_completes_authorized_task(self):
        before = self.c.execute(
            "SELECT COUNT(*) c FROM tasks WHERE status='done'"
        ).fetchone()["c"]
        r = cont.kimi_worker_step(self.c, live=False)
        self.assertTrue(r["ok"], r)
        self.assertIn(r["type"], cont.AUTHORIZED)
        self.assertEqual(r["cost_chf"], 0)
        after = self.c.execute(
            "SELECT COUNT(*) c FROM tasks WHERE status='done'"
        ).fetchone()["c"]
        self.assertEqual(after, before + 1)
        # outcome + owner message + decision persisted
        msg = self.c.execute(
            "SELECT COUNT(*) c FROM messages WHERE recipient='OWNER' AND channel='continuation'"
        ).fetchone()["c"]
        self.assertGreaterEqual(msg, 1)

    def test_authorized_guard_rejects_reserved_type(self):
        build = self.c.execute(
            "SELECT * FROM tasks WHERE title LIKE '%[build]%'"
        ).fetchone()
        ok, why = cont.authorized(self.c, dict(build))
        self.assertFalse(ok)
        self.assertTrue(why.startswith("reserved_task_type"))

    def test_emergency_stop_halts_run(self):
        omni.set_stop(self.c, True)
        s = cont.run_until_idle(self.c, max_tasks=3, live=False)
        self.assertEqual(s["stopped_reason"], "emergency_stop")
        self.assertEqual(s["completed"], 0)

    def test_run_until_idle_dry(self):
        s = cont.run_until_idle(self.c, max_tasks=10, live=False)
        self.assertGreaterEqual(s["completed"], 2)  # research + document at least
        self.assertIn(s["stopped_reason"], ("idle", "budget"))


class TestGuards(unittest.TestCase):
    def test_client_refuses_non_nvidia_endpoint(self):
        with self.assertRaises(kimi_client.KimiError):
            kimi_client.chat(
                [{"role": "user", "content": "x"}],
                base_url="https://api.anthropic.com/v1/messages",
            )

    def test_no_claude_dependency_in_model_path(self):
        self.assertTrue(
            kimi_client.BASE.startswith("https://integrate.api.nvidia.com/")
        )
        self.assertEqual(kimi_client.MODEL, "moonshotai/kimi-k3.1-pro")
        self.assertEqual(kimi_client.COST, "free")
        src = (
            open(
                os.path.join(os.path.dirname(__file__), "..", "omni", "continuation.py")
            )
            .read()
            .lower()
        )
        self.assertNotIn("import anthropic", src)  # no Claude SDK dependency
        self.assertNotIn("api.anthropic.com", src)  # no Claude endpoint call
        ksrc = (
            open(
                os.path.join(os.path.dirname(__file__), "..", "omni", "kimi_client.py")
            )
            .read()
            .lower()
        )
        self.assertNotIn("import anthropic", ksrc)
        self.assertNotIn("api.anthropic.com", ksrc)
        self.assertIn("integrate.api.nvidia.com", ksrc)


@unittest.skipUnless(
    os.getenv("OMNI_LIVE") == "1", "set OMNI_LIVE=1 for live Kimi smoke test"
)
class TestLiveKimi(Base):
    def test_real_kimi_completes_one_task_without_claude(self):
        self.assertTrue(kimi_client.available(), "NVIDIA Build not reachable")
        r = cont.kimi_worker_step(self.c, live=True)
        self.assertTrue(r["ok"], r)
        self.assertTrue(r["source"].startswith("kimi:"))
        self.assertGreater(len(r["outcome"]), 10)
        self.assertEqual(r["cost_chf"], 0)


if __name__ == "__main__":
    unittest.main()
