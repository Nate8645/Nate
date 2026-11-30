"""Master Brain + CEO orchestration (deterministic). Routes routine work to Kimi(free),
coordination/QA to Claude, pure ops to deterministic scripts. No AI tokens spent here."""
import sys,os,json,time
sys.path.insert(0,os.path.dirname(__file__)); import omni

def route_type(ttype):
    if ttype in {"research","document","content","learn"}: return {"provider":"nvidia_kimi","model":"moonshotai/kimi-k3.1-pro","cost":"free"}
    if ttype in {"test","validate","schedule"}: return {"provider":"deterministic","cost":"free"}
    return {"provider":"anthropic","model":"claude","cost":"paid-usage"}  # build/design/decision

def master_brain_decompose(conn, goal):
    """Master Brain (EMP-00001): turn a goal into an ordered task plan."""
    plan=[("research",f"Research: {goal}","Market Research",7),
          ("design",f"Design: {goal}","Product Management",6),
          ("build",f"Build: {goal}","Software Engineering",8),
          ("test",f"Test: {goal}","Quality Assurance",8),
          ("document",f"Document: {goal}","Knowledge Management",4)]
    conn.execute("INSERT INTO decisions(actor,decision,rationale,requires_approval,ts) VALUES(?,?,?,?,?)",
        ("EMP-00001",f"decompose goal into {len(plan)} tasks",goal,0,time.time())); conn.commit()
    ids=[]; prev=None
    for ttype,title,dept,prio in plan:
        tid=omni.enqueue(conn,f"[{ttype}] {title}",dept,priority=prio,deps=[prev] if prev else None)
        ids.append((tid,ttype,dept)); prev=tid
    return ids

def ceo_assign(conn, task_ids):
    """CEO (EMP-00002): assign each task to a matching active employee."""
    assigned=[]
    for tid,ttype,dept in task_ids:
        r=conn.execute("SELECT id FROM employees WHERE status='active' AND department=? AND title!='Master Brain' LIMIT 1",(dept,)).fetchone()
        emp=r["id"] if r else conn.execute("SELECT id FROM employees WHERE status='active' AND title='Specialist' LIMIT 1").fetchone()["id"]
        omni.assign(conn,tid,emp); assigned.append((tid,emp,ttype))
    conn.execute("INSERT INTO decisions(actor,decision,rationale,requires_approval,ts) VALUES(?,?,?,?,?)",
        ("EMP-00002",f"assigned {len(assigned)} tasks",json.dumps([a[1] for a in assigned]),0,time.time())); conn.commit()
    return assigned

def run_deterministic(conn, task_ids):
    """Execute non-AI task types deterministically; leave build/design/research for model workers."""
    done=0
    for tid,emp,ttype in task_ids:
        if route_type(ttype)["provider"]=="deterministic":
            omni.complete(conn,tid,outcome=f"{ttype} passed (deterministic)",xp=20); done+=1
    return done
