"""CLAUDE OMNI WORLD — OMNI CORE (deterministic, stdlib only, CHF 0).
Employees are persistent logical identities (DB rows), NOT live LLM processes.
Free-first routing policy lives here; the core itself needs no AI inference."""
from __future__ import annotations
import sqlite3, json, time, os, hashlib

DB = os.getenv("OMNI_DB", ":memory:")

DEPARTMENTS = ["Executive Management","Strategic Intelligence","Business Development","Market Research",
"Artificial Intelligence","Software Engineering","Web Development","Mobile Development","Game Development",
"Automation","Robotics Research","Data Science","Machine Learning","Cybersecurity","Infrastructure",
"Cloud Engineering","DevOps","Quality Assurance","Product Management","UI Design","UX Design","Graphic Design",
"3D Modeling","Architecture","City Planning","Animation","Video Production","Audio Production","Content Creation",
"Social Media","Digital Marketing","SEO","E-Commerce","Shopify Development","SaaS Development","Sales",
"Customer Support","Finance","Accounting","Risk Management","Legal and Compliance","Human Resources","Recruitment",
"Education","AI Research","Scientific Research","Technology Discovery","GitHub Research","MCP Engineering",
"Skill Engineering","Plugin Engineering","Agent Engineering","Workflow Engineering","Browser Automation",
"Knowledge Management","Communications","Innovation","International Expansion","Performance Optimization",
"Autonomous Evolution"]

MODES = ["BUILD","REBUILD","FIX","RESEARCH","INVENT","EXECUTE","BUSINESS","OPTIMIZE","VERIFY","EVOLVE",
"CONNECT","RECOVER","CITY","LEARN","DEPLOY","AUDIT","CONTINUE","PLAN"]
# modes that change state and are blocked during emergency stop / need approval
MUTATING = {"BUILD","REBUILD","FIX","EXECUTE","BUSINESS","EVOLVE","CITY","CONNECT"}
APPROVAL_MODES = {"DEPLOY","BUSINESS","CONNECT"}  # consequential/external

FIRST = ["Nova","Atlas","Vega","Orion","Luna","Iris","Kai","Mira","Zane","Juno"]
LAST  = ["Vogt","Keller","Brun","Meier","Roth","Suter","Frei","Baur","Graf","Steub"]

ROLES = [  # (count, title, department)
 (1,"Master Brain","Strategic Intelligence"),
 (1,"CEO","Executive Management"),
 (8,"Executive Leader","Executive Management"),
 (20,"Department Manager",None),
 (40,"Specialist",None),
 (10,"Personal Assistant","Communications"),
 (10,"Researcher","AI Research"),
 (5,"Developer","Software Engineering"),
 (5,"Security Specialist","Cybersecurity"),
]

def connect(db=None):
    c=sqlite3.connect(db or DB); c.row_factory=sqlite3.Row; return c

def init_db(conn):
    conn.executescript("""
    CREATE TABLE IF NOT EXISTS departments(id INTEGER PRIMARY KEY, name TEXT UNIQUE, lead TEXT, metrics TEXT);
    CREATE TABLE IF NOT EXISTS employees(id TEXT PRIMARY KEY, name TEXT UNIQUE, title TEXT, department TEXT,
       supervisor TEXT, personality TEXT, appearance TEXT, xp INTEGER DEFAULT 0, level INTEGER DEFAULT 1,
       status TEXT, perms TEXT, created REAL);
    CREATE TABLE IF NOT EXISTS tasks(id INTEGER PRIMARY KEY, title TEXT, department TEXT, assignee TEXT,
       priority INTEGER, status TEXT, deps TEXT, outcome TEXT, created REAL, completed REAL);
    CREATE TABLE IF NOT EXISTS tech_registry(id INTEGER PRIMARY KEY, name TEXT, category TEXT, source TEXT,
       license TEXT, status TEXT, department TEXT, purpose TEXT);
    CREATE TABLE IF NOT EXISTS inventions(id INTEGER PRIMARY KEY, name TEXT, stage TEXT, repair_attempts INTEGER DEFAULT 0, created REAL);
    CREATE TABLE IF NOT EXISTS messages(id INTEGER PRIMARY KEY, sender TEXT, recipient TEXT, channel TEXT, body TEXT, ts REAL);
    CREATE TABLE IF NOT EXISTS decisions(id INTEGER PRIMARY KEY, actor TEXT, decision TEXT, rationale TEXT, requires_approval INTEGER, ts REAL);
    CREATE TABLE IF NOT EXISTS settings(k TEXT PRIMARY KEY, v TEXT);
    """); conn.commit()

def seed(conn):
    if conn.execute("SELECT COUNT(*) c FROM departments").fetchone()["c"]==0:
        conn.executemany("INSERT INTO departments(name,lead,metrics) VALUES(?,?,?)",
            [(d,None,json.dumps({"tasks_done":0})) for d in DEPARTMENTS]); conn.commit()
    if conn.execute("SELECT COUNT(*) c FROM employees").fetchone()["c"]==0:
        rows=[]; i=0
        # active 100
        flat=[]
        for cnt,title,dept in ROLES:
            for _ in range(cnt): flat.append((title,dept))
        for idx,(title,dept) in enumerate(flat):
            d = dept or DEPARTMENTS[idx % len(DEPARTMENTS)]
            name=f"{FIRST[idx//10 % 10]} {LAST[idx % 10]}"
            eid=f"EMP-{idx+1:05d}"
            sup = None if title in ("Master Brain",) else ("EMP-00001" if title=="CEO" else "EMP-00002")
            appear=json.dumps({"hue":(idx*37)%360,"seed":eid})
            perms=json.dumps({"self_grant":False,"deploy":False,"spend":False})
            rows.append((eid,name,title,d,sup,f"persona-{idx%7}",appear,0,1,"active",perms,time.time()))
        # archived 9900
        for k in range(100,10000):
            name=f"{FIRST[k//1000 % 10]} {LAST[k % 10]} #{k+1}"
            rows.append((f"EMP-{k+1:05d}",name,"Reserve",DEPARTMENTS[k%len(DEPARTMENTS)],"EMP-00002",
                         f"persona-{k%7}",json.dumps({"hue":(k*37)%360}),0,1,"archived",
                         json.dumps({"self_grant":False}),time.time()))
        conn.executemany("""INSERT INTO employees(id,name,title,department,supervisor,personality,appearance,xp,level,status,perms,created)
            VALUES(?,?,?,?,?,?,?,?,?,?,?,?)""",rows); conn.commit()

def counts(conn):
    e=conn.execute("SELECT status,COUNT(*) c FROM employees GROUP BY status").fetchall()
    cmap={r["status"]:r["c"] for r in e}
    return {"active":cmap.get("active",0),"archived":cmap.get("archived",0),
            "departments":conn.execute("SELECT COUNT(*) c FROM departments").fetchone()["c"],
            "modes":len(MODES),
            "tasks":{r["status"]:r["c"] for r in conn.execute("SELECT status,COUNT(*) c FROM tasks GROUP BY status")},
            "tech":conn.execute("SELECT COUNT(*) c FROM tech_registry").fetchone()["c"],
            "inventions":conn.execute("SELECT COUNT(*) c FROM inventions").fetchone()["c"]}

# ---- task scheduler ----
def enqueue(conn,title,department,priority=5,deps=None):
    cur=conn.execute("INSERT INTO tasks(title,department,priority,status,deps,created) VALUES(?,?,?,?,?,?)",
        (title,department,priority,"queued",json.dumps(deps or []),time.time())); conn.commit(); return cur.lastrowid
def _deps_met(conn,deps):
    for d in deps:
        r=conn.execute("SELECT status FROM tasks WHERE id=?",(d,)).fetchone()
        if not r or r["status"]!="done": return False
    return True
def next_task(conn):
    for r in conn.execute("SELECT * FROM tasks WHERE status='queued' ORDER BY priority DESC, id ASC"):
        if _deps_met(conn,json.loads(r["deps"])): return dict(r)
    return None
def assign(conn,task_id,employee_id):
    conn.execute("UPDATE tasks SET assignee=?,status='in_progress' WHERE id=?",(employee_id,task_id)); conn.commit()
def complete(conn,task_id,outcome="ok",xp=10):
    r=conn.execute("SELECT assignee,department FROM tasks WHERE id=?",(task_id,)).fetchone()
    conn.execute("UPDATE tasks SET status='done',outcome=?,completed=? WHERE id=?",(outcome,time.time(),task_id))
    if r and r["assignee"]:
        conn.execute("UPDATE employees SET xp=xp+?, level=MIN(10000, 1+(xp+?)/100) WHERE id=?",(xp,xp,r["assignee"]))
    if r and r["department"]:
        conn.execute("UPDATE departments SET metrics=json_set(COALESCE(metrics,'{}'),'$.tasks_done',"
                     "COALESCE(json_extract(metrics,'$.tasks_done'),0)+1) WHERE name=?",(r["department"],))
    conn.commit()

# ---- tech registry ----
VALID_STATUS={"DISCOVERED","VERIFIED","SELECTED","INSTALLED","TESTED","INTEGRATED","ACTIVE","DEFERRED","REJECTED","BLOCKED"}
def tech_add(conn,name,category,source,license_,status="DISCOVERED",department=None,purpose=""):
    if status not in VALID_STATUS: return {"ok":False,"error":"bad_status"}
    cur=conn.execute("INSERT INTO tech_registry(name,category,source,license,status,department,purpose) VALUES(?,?,?,?,?,?,?)",
        (name,category,source,license_,status,department,purpose)); conn.commit(); return {"ok":True,"id":cur.lastrowid}
def tech_search(conn,q):
    return [dict(r) for r in conn.execute("SELECT * FROM tech_registry WHERE name LIKE ? OR category LIKE ?",(f"%{q}%",f"%{q}%"))]

# ---- infinity forge ----
STAGES=["RESEARCH","DESIGN","BUILD","TEST","SECURITY_REVIEW","VERIFY","INTEGRATED"]
def invent(conn,name):
    cur=conn.execute("INSERT INTO inventions(name,stage,created) VALUES(?,?,?)",(name,"RESEARCH",time.time())); conn.commit(); return cur.lastrowid
def advance(conn,inv_id,passed=True):
    r=conn.execute("SELECT stage,repair_attempts FROM inventions WHERE id=?",(inv_id,)).fetchone()
    if not r: return {"ok":False}
    st=r["stage"]; i=STAGES.index(st)
    if passed and i<len(STAGES)-1:
        conn.execute("UPDATE inventions SET stage=? WHERE id=?",(STAGES[i+1],inv_id))
    elif not passed:
        if r["repair_attempts"]>=3:
            conn.execute("UPDATE inventions SET stage='REJECTED' WHERE id=?",(inv_id,))
        else:
            conn.execute("UPDATE inventions SET repair_attempts=repair_attempts+1 WHERE id=?",(inv_id,))
    conn.commit()
    return dict(conn.execute("SELECT * FROM inventions WHERE id=?",(inv_id,)).fetchone())

# ---- communication ----
def send(conn,sender,recipient,body,channel="dm"):
    conn.execute("INSERT INTO messages(sender,recipient,channel,body,ts) VALUES(?,?,?,?,?)",
        (sender,recipient,channel,body,time.time())); conn.commit()
def inbox(conn,recipient):
    return [dict(r) for r in conn.execute("SELECT * FROM messages WHERE recipient=? ORDER BY ts",(recipient,))]

# ---- emergency stop + modes ----
def set_stop(conn,on): conn.execute("INSERT INTO settings(k,v) VALUES('stop',?) ON CONFLICT(k) DO UPDATE SET v=excluded.v",("1" if on else "0",)); conn.commit()
def is_stopped(conn):
    r=conn.execute("SELECT v FROM settings WHERE k='stop'").fetchone(); return bool(r and r["v"]=="1")
def run_mode(conn,mode,args=None):
    if mode not in MODES: return {"ok":False,"error":"unknown_mode"}
    if is_stopped(conn) and mode in MUTATING: return {"ok":False,"error":"emergency_stop_active","mode":mode}
    action={"ok":True,"mode":mode,"args":args or {},"requires_approval":mode in APPROVAL_MODES,
            "route":route(mode)}
    return action

# ---- free-first routing policy ----
def route(mode):
    routine={"RESEARCH","LEARN","CONTINUE","OPTIMIZE"}
    if mode in routine: return {"provider":"nvidia_kimi","model":"moonshotai/kimi-k3.1-pro","cost":"free"}
    if mode in {"AUDIT","VERIFY","PLAN"}: return {"provider":"deterministic","cost":"free"}
    return {"provider":"anthropic","model":"claude","cost":"paid-usage"}
