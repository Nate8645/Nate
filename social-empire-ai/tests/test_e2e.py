import os,sys,time,json,subprocess,urllib.request,unittest
APP=os.path.join(os.path.dirname(__file__),"..","app")
def post(path,obj):
    r=urllib.request.urlopen(urllib.request.Request("http://127.0.0.1:8799"+path,
        data=json.dumps(obj).encode(),headers={"Content-Type":"application/json"}),timeout=5)
    return json.loads(r.read())
def get(path):
    return json.loads(urllib.request.urlopen("http://127.0.0.1:8799"+path,timeout=5).read())
class E2E(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        env=dict(os.environ,PORT="8799",SEAI_DB="/tmp/seai_e2e.db")
        if os.path.exists("/tmp/seai_e2e.db"): os.remove("/tmp/seai_e2e.db")
        cls.p=subprocess.Popen([sys.executable,os.path.join(APP,"server.py")],env=env)
        for _ in range(40):
            try: get("/health"); break
            except Exception: time.sleep(0.1)
    @classmethod
    def tearDownClass(cls):
        cls.p.terminate(); cls.p.wait()
        if os.path.exists("/tmp/seai_e2e.db"): os.remove("/tmp/seai_e2e.db")
    def test_full_workflow(self):
        self.assertTrue(get("/health")["ok"])
        self.assertTrue(post("/api/register",{"email":"e@e.com","password":"password1"})["ok"])
        lg=post("/api/login",{"email":"e@e.com","password":"password1"}); self.assertTrue(lg["ok"])
        g=post("/api/generate",{"topic":"eco coffee","platform":"x","tone":"bold"})
        self.assertLessEqual(len(g["caption"]),280)
        cp=post("/api/posts/create",{"user_id":lg["user_id"],"platform":"bluesky","caption":g["caption"],"hashtags":g["hashtags"]})
        self.assertTrue(cp["ok"])
        self.assertEqual(len(post("/api/posts",{"user_id":lg["user_id"]})["posts"]),1)
        self.assertTrue(post("/api/billing/checkout",{"plan":"pro"})["ok"])
        self.assertTrue(post("/api/bluesky/preview",{"caption":g["caption"],"hashtags":g["hashtags"]})["dry_run"])
        # emergency stop blocks generation
        post("/api/emergency-stop",{"on":True})
        import urllib.error
        try: post("/api/generate",{"topic":"x"}); blocked=False
        except urllib.error.HTTPError as e: blocked=(e.code==423)
        self.assertTrue(blocked)
        post("/api/emergency-stop",{"on":False})
if __name__=="__main__": unittest.main(verbosity=2)
