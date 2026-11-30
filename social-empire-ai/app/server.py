"""SOCIAL EMPIRE AI web layer (Python stdlib only; zero deps). Wraps core.py.
No external posting; Stripe is test-mode stub. Emergency-stop blocks generation."""
import json, os, sys
from http.server import BaseHTTPRequestHandler, HTTPServer
sys.path.insert(0, os.path.dirname(__file__))
import core, billing, bluesky

DBFILE = os.getenv("SEAI_DB", "/tmp/seai.db")
_conn = core.connect(DBFILE); core.init_db(_conn)

def _json(h, code, obj):
    b = json.dumps(obj).encode(); h.send_response(code)
    h.send_header("Content-Type", "application/json"); h.send_header("Content-Length", str(len(b)))
    h.end_headers(); h.wfile.write(b)

class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def _body(self):
        n = int(self.headers.get("Content-Length") or 0)
        return json.loads(self.rfile.read(n) or b"{}") if n else {}
    def do_GET(self):
        if self.path == "/health": return _json(self, 200, {"ok": True, "service": "social-empire-ai",
            "emergency_stop": core.is_stopped(_conn)})
        if self.path == "/": return _json(self, 200, {"name": "SOCIAL EMPIRE AI", "status": "mvp"})
        _json(self, 404, {"error": "not_found"})
    def do_POST(self):
        try: d = self._body()
        except Exception: return _json(self, 400, {"error": "bad_json"})
        p = self.path
        if p == "/api/register": return _json(self, 200, core.register(_conn, d.get("email"), d.get("password","")))
        if p == "/api/login":    return _json(self, 200, core.login(_conn, d.get("email"), d.get("password","")))
        if p == "/api/generate":
            if core.is_stopped(_conn): return _json(self, 423, {"error": "emergency_stop_active"})
            return _json(self, 200, core.generate_content(d.get("topic",""), d.get("platform","instagram"), d.get("tone","professional")))
        if p == "/api/posts":    return _json(self, 200, {"posts": core.list_posts(_conn, d.get("user_id"))})
        if p == "/api/posts/create":
            return _json(self, 200, core.create_post(_conn, d.get("user_id"), d.get("platform"),
                         d.get("caption",""), d.get("hashtags",[]), d.get("scheduled_at")))
        if p == "/api/billing/checkout": return _json(self, 200, billing.create_checkout(d.get("plan","pro")))
        if p == "/api/bluesky/preview":  return _json(self, 200, bluesky.preview(d.get("caption",""), d.get("hashtags",[])))
        if p == "/api/emergency-stop":   return _json(self, 200, core.set_emergency_stop(_conn, bool(d.get("on"))))
        _json(self, 404, {"error": "not_found"})

def serve(port=8787):
    HTTPServer(("127.0.0.1", port), H).serve_forever()
if __name__ == "__main__":
    serve(int(os.getenv("PORT", "8787")))
