import os, sys, unittest
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "app"))
import core
class T(unittest.TestCase):
    def setUp(self):
        self.c = core.connect(":memory:"); core.init_db(self.c)
    def test_register_and_dup(self):
        self.assertTrue(core.register(self.c,"a@b.com","password1")["ok"])
        self.assertEqual(core.register(self.c,"a@b.com","password1")["error"],"email_exists")
        self.assertEqual(core.register(self.c,"bad","password1")["error"],"invalid_email")
        self.assertEqual(core.register(self.c,"c@d.com","short")["error"],"weak_password")
    def test_login(self):
        core.register(self.c,"x@y.com","password1")
        self.assertTrue(core.login(self.c,"x@y.com","password1")["ok"])
        self.assertFalse(core.login(self.c,"x@y.com","wrongpass")["ok"])
    def test_generate_platform_limits(self):
        g = core.generate_content("sustainable coffee subscription","x","bold")
        self.assertLessEqual(len(g["caption"]), 280)
        self.assertLessEqual(len(g["hashtags"]), 3)
        self.assertTrue(all(h.startswith("#") for h in g["hashtags"]))
        self.assertEqual(g["route"]["cost"],"free")
    def test_posts_crud(self):
        uid = core.register(self.c,"p@q.com","password1")["user_id"]
        self.assertEqual(core.create_post(self.c, uid, "instagram", "hi", ["#a"])["status"],"draft")
        self.assertEqual(core.create_post(self.c, uid, "mars", "hi", [])["error"],"unknown_platform")
        self.assertEqual(len(core.list_posts(self.c, uid)), 1)
    def test_emergency_stop(self):
        self.assertFalse(core.is_stopped(self.c))
        core.set_emergency_stop(self.c, True)
        self.assertTrue(core.is_stopped(self.c))
if __name__ == "__main__":
    unittest.main(verbosity=2)
