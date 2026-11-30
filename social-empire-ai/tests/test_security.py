import os,sys,unittest
sys.path.insert(0, os.path.join(os.path.dirname(__file__),"..","app")); import core
class S(unittest.TestCase):
    def setUp(self): self.c=core.connect(":memory:"); core.init_db(self.c)
    def test_pw_not_plaintext(self):
        core.register(self.c,"s@s.com","password1")
        row=self.c.execute("SELECT pw,salt FROM users WHERE email='s@s.com'").fetchone()
        self.assertNotEqual(row["pw"],"password1"); self.assertTrue(row["salt"])
        self.assertEqual(len(row["pw"]),64)  # sha256 hex
    def test_sql_injection_safe(self):
        r=core.register(self.c,"x@x.com'; DROP TABLE users;--","password1")
        self.assertFalse(r["ok"])  # invalid email, parameterized -> table intact
        self.assertTrue(core.register(self.c,"ok@ok.com","password1")["ok"])
    def test_emergency_stop_flag(self):
        core.set_emergency_stop(self.c,True); self.assertTrue(core.is_stopped(self.c))
class P(unittest.TestCase):
    def test_persistence(self):
        db="/tmp/seai_persist_test.db"
        if os.path.exists(db): os.remove(db)
        c1=core.connect(db); core.init_db(c1); uid=core.register(c1,"p@p.com","password1")["user_id"]; c1.close()
        c2=core.connect(db); r=core.login(c2,"p@p.com","password1"); c2.close(); os.remove(db)
        self.assertTrue(r["ok"]); self.assertEqual(r["user_id"],uid)
if __name__=="__main__": unittest.main(verbosity=2)
