"""SOCIAL EMPIRE AI - MVP core (stdlib only). Free-first, no paid fallback.
Posting to real platforms is NOT performed here (requires per-platform OAuth apps)."""
from __future__ import annotations
import sqlite3, hashlib, hmac, secrets, json, re, time, os

DB = os.getenv("SEAI_DB", ":memory:")

PLATFORM_LIMITS = {
    "instagram": {"caption": 2200, "hashtags": 10},
    "x":         {"caption": 280,  "hashtags": 3},
    "linkedin":  {"caption": 3000, "hashtags": 5},
    "tiktok":    {"caption": 2200, "hashtags": 8},
    "facebook":  {"caption": 5000, "hashtags": 5},
    "youtube":   {"caption": 5000, "hashtags": 8},
    "pinterest": {"caption": 500,  "hashtags": 8},
    "threads":   {"caption": 500,  "hashtags": 5},
    "bluesky":   {"caption": 300,  "hashtags": 3},
}

def connect(db=None):
    c = sqlite3.connect(db or DB); c.row_factory = sqlite3.Row; return c

def init_db(conn):
    conn.executescript("""
    CREATE TABLE IF NOT EXISTS users(id INTEGER PRIMARY KEY, email TEXT UNIQUE, salt TEXT, pw TEXT, created REAL);
    CREATE TABLE IF NOT EXISTS posts(id INTEGER PRIMARY KEY, user_id INTEGER, platform TEXT, caption TEXT,
        hashtags TEXT, scheduled_at REAL, status TEXT, created REAL);
    CREATE TABLE IF NOT EXISTS settings(k TEXT PRIMARY KEY, v TEXT);
    """); conn.commit()

def _hash(pw, salt):
    return hashlib.pbkdf2_hmac("sha256", pw.encode(), salt.encode(), 120000).hex()

def register(conn, email, pw):
    email = (email or "").strip().lower()
    if not re.match(r"^[^@\s;\'\"]+@[^@\s;\'\"]+\.[^@\s;\'\"]+$", email): return {"ok": False, "error": "invalid_email"}
    if len(pw or "") < 8: return {"ok": False, "error": "weak_password"}
    salt = secrets.token_hex(16)
    try:
        cur = conn.execute("INSERT INTO users(email,salt,pw,created) VALUES(?,?,?,?)",
                           (email, salt, _hash(pw, salt), time.time())); conn.commit()
        return {"ok": True, "user_id": cur.lastrowid}
    except sqlite3.IntegrityError:
        return {"ok": False, "error": "email_exists"}

def login(conn, email, pw):
    r = conn.execute("SELECT * FROM users WHERE email=?", ((email or "").strip().lower(),)).fetchone()
    if r and hmac.compare_digest(r["pw"], _hash(pw, r["salt"])):
        return {"ok": True, "user_id": r["id"], "token": secrets.token_urlsafe(24)}
    return {"ok": False, "error": "bad_credentials"}

def route_task(task_type):
    routine = {"caption", "hashtags", "repetitive", "content"}
    if task_type in routine:
        return {"provider": "nvidia_kimi", "model": "moonshotai/kimi-k3.1-pro", "cost": "free"}
    return {"provider": "deterministic", "model": "builtin", "cost": "free"}

STOPWORDS = {"the","a","an","and","or","to","of","for","in","on","with","your","you","our"}

def generate_content(topic, platform="instagram", tone="professional"):
    platform = platform.lower()
    lim = PLATFORM_LIMITS.get(platform, PLATFORM_LIMITS["instagram"])
    topic = (topic or "").strip() or "your brand"
    hooks = {"professional": f"How {topic} drives real results.",
             "casual": f"Let's talk about {topic}",
             "bold": f"Stop ignoring {topic}."}
    hook = hooks.get(tone, hooks["professional"])
    caption = f"{hook} Here is what matters and one step you can take today."[:lim["caption"]]
    words = [w.lower() for w in re.findall(r"[A-Za-z0-9]+", topic) if w.lower() not in STOPWORDS]
    base = words + ["marketing", "growth", "content", "ai", "socialmedia"]
    seen, tags = set(), []
    for w in base:
        if w not in seen:
            seen.add(w); tags.append("#" + w)
        if len(tags) >= lim["hashtags"]: break
    return {"platform": platform, "tone": tone, "caption": caption, "hashtags": tags,
            "caption_len": len(caption), "limit": lim, "route": route_task("caption")}

def create_post(conn, user_id, platform, caption, hashtags, scheduled_at=None, status="draft"):
    if platform.lower() not in PLATFORM_LIMITS: return {"ok": False, "error": "unknown_platform"}
    cur = conn.execute("INSERT INTO posts(user_id,platform,caption,hashtags,scheduled_at,status,created) VALUES(?,?,?,?,?,?,?)",
                       (user_id, platform.lower(), caption, json.dumps(hashtags), scheduled_at,
                        status if scheduled_at else "draft", time.time())); conn.commit()
    return {"ok": True, "post_id": cur.lastrowid, "status": status if scheduled_at else "draft"}

def list_posts(conn, user_id):
    return [dict(r) for r in conn.execute("SELECT * FROM posts WHERE user_id=? ORDER BY created DESC", (user_id,))]

def set_emergency_stop(conn, on):
    conn.execute("INSERT INTO settings(k,v) VALUES('emergency_stop',?) ON CONFLICT(k) DO UPDATE SET v=excluded.v",
                 ("1" if on else "0",)); conn.commit()
    return {"ok": True, "emergency_stop": bool(on)}

def is_stopped(conn):
    r = conn.execute("SELECT v FROM settings WHERE k='emergency_stop'").fetchone()
    return bool(r and r["v"] == "1")
