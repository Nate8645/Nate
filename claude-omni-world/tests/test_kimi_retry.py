"""Deterministic tests for bounded automatic retry in kimi_client.chat (no network)."""

import os, sys, io, socket, unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "omni"))
import kimi_client  # noqa: E402


class FakeResp:
    def __init__(self, payload):
        self._b = payload.encode()

    def __enter__(self):
        return self

    def __exit__(self, *a):
        return False

    def read(self):
        return self._b


class TestRetry(unittest.TestCase):
    def setUp(self):
        self._orig = kimi_client.urllib.request.urlopen

    def tearDown(self):
        kimi_client.urllib.request.urlopen = self._orig

    def test_recovers_after_transient_timeouts(self):
        calls = {"n": 0}
        ok = (
            '{"choices":[{"message":{"content":"OK"},"finish_reason":"stop"}],'
            '"model":"moonshotai/kimi-k3.1-pro","usage":{"total_tokens":5}}'
        )

        def flaky(req, timeout=0):
            calls["n"] += 1
            if calls["n"] <= 2:
                raise socket.timeout("read operation timed out")
            return FakeResp(ok)

        kimi_client.urllib.request.urlopen = flaky
        r = kimi_client.chat([{"role": "user", "content": "x"}], retries=2, backoff=0)
        self.assertTrue(r["ok"], r)
        self.assertEqual(r["content"], "OK")
        self.assertEqual(calls["n"], 3)  # 2 failures + 1 success

    def test_gives_up_after_bounded_retries(self):
        calls = {"n": 0}

        def always_timeout(req, timeout=0):
            calls["n"] += 1
            raise socket.timeout("read operation timed out")

        kimi_client.urllib.request.urlopen = always_timeout
        r = kimi_client.chat([{"role": "user", "content": "x"}], retries=2, backoff=0)
        self.assertFalse(r["ok"])
        self.assertEqual(r["error"], "network")
        self.assertEqual(r["attempts"], 3)  # bounded: initial + 2 retries
        self.assertEqual(calls["n"], 3)

    def test_http_error_not_retried(self):
        calls = {"n": 0}
        import urllib.error

        def http429(req, timeout=0):
            calls["n"] += 1
            raise urllib.error.HTTPError(
                kimi_client.BASE,
                429,
                "Too Many Requests",
                {},
                io.BytesIO(b"rate limit"),
            )

        kimi_client.urllib.request.urlopen = http429
        r = kimi_client.chat([{"role": "user", "content": "x"}], retries=2, backoff=0)
        self.assertFalse(r["ok"])
        self.assertEqual(r["error"], "http_429")
        self.assertEqual(calls["n"], 1)  # rate-limit returned immediately, no retry


if __name__ == "__main__":
    unittest.main()
