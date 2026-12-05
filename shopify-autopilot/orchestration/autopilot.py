#!/usr/bin/env python3
"""Shopify-Autopilot — persistente Orchestrierung (nur Python-Stdlib, keine Kosten).

Funktionen: persistente Task-Queue (queue.json), Agentenkommunikation (messages.log),
Checkpoints (checkpoints/) + Recovery nach Unterbrechung. Zustaende sind Dateien im Repo.

Nutzung:
  autopilot.py seed | status | list [--status S]
  autopilot.py add <owner> "<task>" "<dod>" [--goal "KPI"] [--prio N]
  autopilot.py claim <id> <agent> | done <id> ["note"] | block <id> "Grund"
  autopilot.py msg <from> <to> "<nachricht>"
  autopilot.py checkpoint ["label"] | recover
"""
import json, os, sys, datetime, shutil

ROOT = os.path.dirname(os.path.abspath(__file__))
QUEUE = os.path.join(ROOT, "queue.json")
MSGS = os.path.join(ROOT, "messages.log")
CKPT = os.path.join(ROOT, "checkpoints")
SEED = os.path.join(ROOT, "seed_tasks.json")

def now(): return datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
def _load():
    if not os.path.exists(QUEUE): return {"version":1,"updated":now(),"tasks":[]}
    return json.load(open(QUEUE, encoding="utf-8"))
def _save(db):
    db["updated"]=now(); tmp=QUEUE+".tmp"
    json.dump(db, open(tmp,"w",encoding="utf-8"), indent=2, ensure_ascii=False)
    os.replace(tmp, QUEUE)
def _next_id(db): return max([t["id"] for t in db["tasks"]], default=0)+1
def _log(line):
    open(MSGS,"a",encoding="utf-8").write(f"{now()} | {line}\n")
def _find(db,tid):
    for t in db["tasks"]:
        if t["id"]==int(tid): return t
    raise SystemExit(f"Task #{tid} nicht gefunden")

def cmd_seed(_):
    db=_load()
    if not os.path.exists(SEED): print("seed_tasks.json fehlt"); return
    seeds=json.load(open(SEED,encoding="utf-8"))
    existing={(t["owner"],t["task"]) for t in db["tasks"]}; added=0
    for s in seeds:
        if (s["owner"],s["task"]) in existing: continue
        db["tasks"].append({"id":_next_id(db),"owner":s["owner"],"task":s["task"],
            "dod":s.get("dod",""),"goal":s.get("goal",""),"prio":s.get("prio",3),
            "status":"OPEN","claimed_by":None,"result":None,"created":now(),"updated":now()})
        added+=1
    _save(db); _log(f"SEED | {added} Aufgaben geladen")
    print(f"seed: {added} neue Aufgaben, gesamt {len(db['tasks'])}")
def cmd_add(a):
    owner,task,dod=a[0],a[1],a[2]; goal=""; prio=3
    if "--goal" in a: goal=a[a.index("--goal")+1]
    if "--prio" in a: prio=int(a[a.index("--prio")+1])
    db=_load(); tid=_next_id(db)
    db["tasks"].append({"id":tid,"owner":owner,"task":task,"dod":dod,"goal":goal,
        "prio":prio,"status":"OPEN","claimed_by":None,"result":None,"created":now(),"updated":now()})
    _save(db); _log(f"ADD #{tid} | {owner} | {task}"); print(f"hinzugefuegt #{tid}")
def cmd_claim(a):
    db=_load(); t=_find(db,a[0]); t["status"]="IN_PROGRESS"; t["claimed_by"]=a[1]; t["updated"]=now()
    _save(db); _log(f"CLAIM #{t['id']} | {a[1]}"); print(f"#{t['id']} -> IN_PROGRESS ({a[1]})")
def cmd_done(a):
    db=_load(); t=_find(db,a[0]); t["status"]="DONE"; t["result"]=(a[1] if len(a)>1 else ""); t["updated"]=now()
    _save(db); _log(f"DONE #{t['id']} | {t.get('result','')}"); print(f"#{t['id']} -> DONE")
def cmd_block(a):
    db=_load(); t=_find(db,a[0]); t["status"]="BLOCKED"; t["result"]=a[1]; t["updated"]=now()
    _save(db); _log(f"BLOCKED #{t['id']} | {a[1]}"); print(f"#{t['id']} -> BLOCKED")
def cmd_list(a):
    db=_load(); flt=a[a.index("--status")+1] if "--status" in a else None
    for t in sorted(db["tasks"], key=lambda x:(x["prio"],x["id"])):
        if flt and t["status"]!=flt: continue
        print(f"[{t['status']:11}] #{t['id']:<2} P{t['prio']} | {t['owner']:<28} | {t['task']}")
def cmd_msg(a): _log(f"MSG {a[0]} -> {a[1]} | {a[2]}"); print("gesendet")
def cmd_checkpoint(a):
    os.makedirs(CKPT, exist_ok=True)
    label=(a[0] if a else "manual").replace(" ","_")
    ts=datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    dst=os.path.join(CKPT,f"{ts}_{label}.json")
    json.dump(_load(), open(dst,"w",encoding="utf-8"), indent=2, ensure_ascii=False)
    json.dump({"last":os.path.basename(dst),"at":now()}, open(os.path.join(CKPT,"LATEST.json"),"w",encoding="utf-8"), indent=2)
    _log(f"CHECKPOINT | {os.path.basename(dst)}"); print(f"checkpoint: {os.path.basename(dst)}")
def cmd_recover(_):
    ptr=os.path.join(CKPT,"LATEST.json")
    if not os.path.exists(ptr): raise SystemExit("kein Checkpoint vorhanden")
    last=json.load(open(ptr))["last"]; shutil.copy(os.path.join(CKPT,last), QUEUE)
    _log(f"RECOVER | aus {last}"); print(f"wiederhergestellt aus {last}")
def cmd_status(_):
    db=_load(); c={}
    for t in db["tasks"]: c[t["status"]]=c.get(t["status"],0)+1
    print("Queue-Status:", dict(sorted(c.items())), "| gesamt", len(db["tasks"]), "| aktualisiert", db["updated"])

CMDS={"seed":cmd_seed,"add":cmd_add,"list":cmd_list,"claim":cmd_claim,"done":cmd_done,
      "block":cmd_block,"msg":cmd_msg,"checkpoint":cmd_checkpoint,"recover":cmd_recover,"status":cmd_status}
if __name__=="__main__":
    if len(sys.argv)<2 or sys.argv[1] not in CMDS: print(__doc__); sys.exit(0)
    CMDS[sys.argv[1]](sys.argv[2:])
