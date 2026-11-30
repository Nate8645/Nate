"""NVIDIA Build client for Kimi K3.1 Pro — stdlib only, CHF 0, no paid fallback.

Independence: this module calls ONLY NVIDIA Build (integrate.api.nvidia.com).
It never imports or calls any Anthropic/Claude endpoint, so the continuation
engine built on top of it keeps running when no Claude session is active.

Key handling: read from env NVIDIA_API_KEY / NVIDIA_BUILD_API_KEY if present,
otherwise send a dummy bearer — in the managed container the proxy injects the
real key for integrate.api.nvidia.com and replaces the dummy. The key is never
logged or persisted here.
"""

from __future__ import annotations
import os, json, time, urllib.request, urllib.error

BASE = "https://integrate.api.nvidia.com/v1/chat/completions"
MODEL = "moonshotai/kimi-k3.1-pro"
COST = "free"  # verified free-tier on NVIDIA Build; no paid fallback anywhere


class KimiError(RuntimeError):
    pass


def _key() -> str:
    return (
        os.getenv("NVIDIA_API_KEY")
        or os.getenv("NVIDIA_BUILD_API_KEY")
        or "DUMMY-PROXY-INJECTED"
    )


def available(timeout: int = 20) -> bool:
    """Read-only liveness check against the models endpoint (free)."""
    req = urllib.request.Request(
        "https://integrate.api.nvidia.com/v1/models",
        headers={"Authorization": f"Bearer {_key()}"},
    )
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            return r.status == 200
    except Exception:
        return False


def chat(
    messages,
    max_tokens: int = 2048,
    temperature: float = 0.0,
    timeout: int = 120,
    base_url: str = BASE,
    retries: int = 2,
    backoff: float = 3.0,
) -> dict:
    """One Kimi completion. Returns {ok, content, finish, usage, error}.

    Guardrail: refuses any base_url that is not NVIDIA Build, so this path can
    never silently fall back to a paid provider.
    """
    if not base_url.startswith("https://integrate.api.nvidia.com/"):
        raise KimiError(
            f"blocked non-NVIDIA endpoint (paid fallback forbidden): {base_url}"
        )
    body = json.dumps(
        {
            "model": MODEL,
            "messages": messages,
            # Kimi is a reasoning model: a small budget yields empty content, so keep headroom.
            "max_tokens": max(max_tokens, 1024),
            "temperature": temperature,
        }
    ).encode()
    req = urllib.request.Request(
        base_url,
        data=body,
        method="POST",
        headers={
            "Content-Type": "application/json",
            "Authorization": f"Bearer {_key()}",
        },
    )
    # Bounded automatic retry: ONLY for transient network/TLS/timeout errors.
    # HTTP errors (e.g. 429 rate-limit) are returned immediately so the supervisor
    # can pause cleanly. No paid fallback ever; same NVIDIA endpoint on every try.
    last = None
    for attempt in range(retries + 1):
        try:
            with urllib.request.urlopen(req, timeout=timeout) as r:
                d = json.loads(r.read().decode())
            break
        except urllib.error.HTTPError as e:
            return {
                "ok": False,
                "error": f"http_{e.code}",
                "detail": e.read()[:300].decode("utf-8", "replace"),
            }
        except Exception as e:  # network/TLS/timeout -> retry with backoff
            last = str(e)[:200]
            if attempt < retries:
                time.sleep(backoff * (attempt + 1))
                continue
            return {
                "ok": False,
                "error": "network",
                "detail": last,
                "attempts": attempt + 1,
            }
    ch = (d.get("choices") or [{}])[0]
    content = ((ch.get("message") or {}).get("content") or "").strip()
    return {
        "ok": bool(content),
        "content": content,
        "finish": ch.get("finish_reason"),
        "usage": d.get("usage"),
        "model": d.get("model"),
        "cost": COST,
    }


def ask(prompt: str, system: str | None = None, **kw) -> dict:
    msgs = ([{"role": "system", "content": system}] if system else []) + [
        {"role": "user", "content": prompt}
    ]
    return chat(msgs, **kw)
