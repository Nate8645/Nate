import os,sys,unittest
sys.path.insert(0,os.path.join(os.path.dirname(__file__),"..","omni")); import omni, orchestrate as orch
class O(unittest.TestCase):
    def setUp(self): self.c=omni.connect(":memory:"); omni.init_db(self.c); omni.seed(self.c)
    def test_master_brain_and_ceo(self):
        ids=orch.master_brain_decompose(self.c,"international AI SaaS")
        self.assertEqual(len(ids),5)
        a=orch.ceo_assign(self.c,ids)
        self.assertTrue(all(e for _,e,_ in a))
        # first task has no deps -> in_progress + assignee set
        r=self.c.execute("SELECT assignee,status FROM tasks WHERE id=?",(ids[0][0],)).fetchone()
        self.assertTrue(r["assignee"]); self.assertEqual(r["status"],"in_progress")
        # decisions recorded by brain + ceo
        self.assertEqual(self.c.execute("SELECT COUNT(*) c FROM decisions").fetchone()["c"],2)
    def test_routing(self):
        self.assertEqual(orch.route_type("research")["cost"],"free")
        self.assertEqual(orch.route_type("test")["provider"],"deterministic")
        self.assertEqual(orch.route_type("build")["provider"],"anthropic")
    def test_deterministic_exec(self):
        ids=orch.master_brain_decompose(self.c,"g"); a=orch.ceo_assign(self.c,ids)
        self.assertGreaterEqual(orch.run_deterministic(self.c,a),1)  # the 'test' task
if __name__=="__main__": unittest.main(verbosity=2)
