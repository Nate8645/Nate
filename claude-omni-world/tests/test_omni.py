import os,sys,unittest
sys.path.insert(0,os.path.join(os.path.dirname(__file__),"..","omni")); import omni
class T(unittest.TestCase):
    def setUp(self):
        self.c=omni.connect(":memory:"); omni.init_db(self.c); omni.seed(self.c)
    def test_population(self):
        cn=omni.counts(self.c)
        self.assertEqual(cn["active"],100); self.assertEqual(cn["archived"],9900)
        self.assertEqual(cn["departments"],60); self.assertEqual(cn["modes"],18)
        self.assertEqual(self.c.execute("SELECT COUNT(DISTINCT id) c FROM employees").fetchone()["c"],10000)
        self.assertEqual(self.c.execute("SELECT title FROM employees WHERE id='EMP-00001'").fetchone()["title"],"Master Brain")
        self.assertEqual(self.c.execute("SELECT title FROM employees WHERE id='EMP-00002'").fetchone()["title"],"CEO")
    def test_unique_names(self):
        self.assertEqual(self.c.execute("SELECT COUNT(DISTINCT name) c FROM employees").fetchone()["c"],10000)
    def test_task_lifecycle_and_xp(self):
        t1=omni.enqueue(self.c,"spec","Software Engineering",priority=9)
        t2=omni.enqueue(self.c,"dep","Software Engineering",priority=9,deps=[t1])
        nt=omni.next_task(self.c); self.assertEqual(nt["id"],t1)  # dep not met -> t1 first
        omni.assign(self.c,t1,"EMP-00050"); omni.complete(self.c,t1,xp=150)
        self.assertEqual(omni.next_task(self.c)["id"],t2)  # dep met now
        xp=self.c.execute("SELECT xp,level FROM employees WHERE id='EMP-00050'").fetchone()
        self.assertEqual(xp["xp"],150); self.assertEqual(xp["level"],2)
    def test_tech_registry(self):
        self.assertTrue(omni.tech_add(self.c,"three.js","3d","github.com/mrdoob/three.js","MIT","VERIFIED")["ok"])
        self.assertFalse(omni.tech_add(self.c,"x","y","z","w","NONSENSE")["ok"])
        self.assertEqual(len(omni.tech_search(self.c,"three")),1)
    def test_forge_pipeline(self):
        i=omni.invent(self.c,"auto-seo-skill")
        for _ in range(6): omni.advance(self.c,i,True)
        self.assertEqual(omni.advance(self.c,i,True)["stage"],"INTEGRATED")
        j=omni.invent(self.c,"flaky"); 
        for _ in range(4): omni.advance(self.c,j,False)
        self.assertEqual(self.c.execute("SELECT stage FROM inventions WHERE id=?",(j,)).fetchone()["stage"],"REJECTED")
    def test_comms(self):
        omni.send(self.c,"EMP-00002","EMP-00050","Research 5 businesses")
        self.assertEqual(len(omni.inbox(self.c,"EMP-00050")),1)
    def test_modes_and_stop(self):
        self.assertEqual(len(omni.MODES),18)
        self.assertTrue(omni.run_mode(self.c,"PLAN")["ok"])
        self.assertTrue(omni.run_mode(self.c,"DEPLOY")["requires_approval"])
        omni.set_stop(self.c,True)
        self.assertEqual(omni.run_mode(self.c,"BUILD")["error"],"emergency_stop_active")
        self.assertTrue(omni.run_mode(self.c,"AUDIT")["ok"])  # non-mutating allowed
    def test_no_self_grant(self):
        perms=self.c.execute("SELECT perms FROM employees WHERE id='EMP-00003'").fetchone()["perms"]
        import json; self.assertFalse(json.loads(perms)["self_grant"])
if __name__=="__main__": unittest.main(verbosity=2)
