"""Bluesky (AT-Protocol) — DRY-RUN only. Does not authenticate or post.
Real posting needs an app password (not provided) + com.atproto.repo.createRecord."""
def preview(caption, hashtags):
    text = (caption or "").strip()
    tags = " ".join(hashtags or [])
    full = (text + ("\n" + tags if tags else "")).strip()
    return {"ok": True, "dry_run": True, "would_post": full[:300], "chars": len(full[:300]),
            "limit": 300, "within_limit": len(full) <= 300,
            "note": "DRY-RUN: no network, no auth, nothing posted."}
