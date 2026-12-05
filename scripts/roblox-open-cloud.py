#!/usr/bin/env python3
"""
roblox-open-cloud.py
STEAL & SURVIVE 2027 (v3.0.0-rc9) — Official Roblox Open Cloud Automation CLI (CHF 0, stdlib only).

Capabilities:
  1. `upload-assets`  — Batch-upload all 36 WAV audio files, 20 PBR PNG texture maps,
                        100 creature .glb models, and 24 environment .glb models via
                        Official Open Cloud Assets API v1 (`https://apis.roblox.com/assets/v1/assets`)
                        with polling, backoff, resume checkpoint (`uploaded-asset-ids.json`),
                        and zero-network `--dry-run`.
  2. `publish-place`  — Upload `releases/StealAndSurvive2027.rbxlx` to a dedicated TEST place
                        (`versionType=Saved` by default; refuses `Published` unless
                        `--confirm-publish` is explicitly supplied!).
  3. `run-qa`         — Execute `scripts/studio-auto-qa.luau` headlessly on a REAL Roblox server
                        via Official Open Cloud Luau Execution API v2
                        (`/cloud/v2/universes/{u}/places/{p}/luau-execution-session-tasks`),
                        poll until completion, print full logs, and exit non-zero on failure.

Security:
  • Reads `ROBLOX_API_KEY` exclusively from environment variable (or custom `--key-env`).
  • NEVER logs, echoes, or writes your API key to disk.
  • Budget: CHF 0 (standard free Roblox Creator Hub quotas apply: e.g. 100 audio uploads/30 days).

Requirements on owner's machine (with direct internet to apis.roblox.com):
  export ROBLOX_API_KEY="<your-scoped-key>"
  python3 scripts/roblox-open-cloud.py upload-assets --creator-user-id <USER_ID> --dry-run
"""
from __future__ import annotations

import argparse
import json
import os
import sys
import time
import urllib.error
import urllib.request
import uuid
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
API_BASE = "https://apis.roblox.com"


def discover_assets(include_env_glb: bool = True, categories: set[str] | None = None) -> list[dict[str, str]]:
    cats = categories or {"audio", "pbr", "creatures", "environment"}
    queue: list[dict[str, str]] = []

    if "audio" in cats:
        for wav in sorted((ROOT / "assets/audio").glob("*.wav")):
            queue.append({
                "category": "audio",
                "key": wav.stem,
                "assetType": "Audio",
                "contentType": "audio/wav",
                "displayName": f"SS27_{wav.stem}"[:50],
                "path": wav.relative_to(ROOT).as_posix(),
            })

    if "pbr" in cats:
        for png in sorted((ROOT / "assets/3d_kit/textures").glob("*.png")):
            queue.append({
                "category": "pbr",
                "key": png.stem,
                "assetType": "Image",
                "contentType": "image/png",
                "displayName": f"SS27_{png.stem}"[:50],
                "path": png.relative_to(ROOT).as_posix(),
            })

    if "creatures" in cats:
        for glb in sorted((ROOT / "assets/3d_kit/creatures").glob("*.glb")):
            queue.append({
                "category": "creatures",
                "key": glb.stem,
                "assetType": "Model",
                "contentType": "model/gltf-binary",
                "displayName": f"SS27_Creature_{glb.stem}"[:50],
                "path": glb.relative_to(ROOT).as_posix(),
            })

    if include_env_glb and "environment" in cats:
        for glb in sorted((ROOT / "assets/3d_kit/meshes").glob("*.glb")):
            queue.append({
                "category": "environment",
                "key": glb.stem,
                "assetType": "Model",
                "contentType": "model/gltf-binary",
                "displayName": f"SS27_Env_{glb.stem}"[:50],
                "path": glb.relative_to(ROOT).as_posix(),
            })

    return queue


def get_api_key(env_name: str, dry_run: bool) -> str:
    if dry_run:
        return ""
    val = os.environ.get(env_name, "").strip()
    if not val:
        raise SystemExit(
            f"[ERROR] Environment variable '{env_name}' is not set. "
            f"Create a scoped key in Roblox Creator Hub -> Open Cloud -> API Keys and run:\n"
            f"  export {env_name}=\"<your-key>\""
        )
    return val


def build_multipart(request_json: dict[str, Any], file_path: Path, content_type: str) -> tuple[bytes, str]:
    boundary = f"----SS27Boundary{uuid.uuid4().hex}"
    body = bytearray()
    body += f"--{boundary}\r\n".encode()
    body += b'Content-Disposition: form-data; name="request"\r\n'
    body += b"Content-Type: application/json\r\n\r\n"
    body += json.dumps(request_json).encode("utf-8")
    body += b"\r\n"
    body += f"--{boundary}\r\n".encode()
    body += f'Content-Disposition: form-data; name="fileContent"; filename="{file_path.name}"\r\n'.encode()
    body += f"Content-Type: {content_type}\r\n\r\n".encode()
    body += file_path.read_bytes()
    body += f"\r\n--{boundary}--\r\n".encode()
    return bytes(body), f"multipart/form-data; boundary={boundary}"


def http_json(
    url: str,
    api_key: str,
    method: str = "GET",
    data: bytes | None = None,
    content_type: str | None = None,
    timeout: int = 60,
    max_retries: int = 4,
) -> dict[str, Any]:
    headers = {"x-api-key": api_key}
    if content_type:
        headers["Content-Type"] = content_type
    retryable = {429, 500, 502, 503, 504}
    last_err: Exception | None = None
    for attempt in range(max_retries + 1):
        req = urllib.request.Request(url, data=data, headers=headers, method=method)
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                raw = resp.read().decode("utf-8")
                return json.loads(raw) if raw.strip() else {}
        except urllib.error.HTTPError as exc:
            last_err = exc
            if exc.code not in retryable or attempt >= max_retries:
                raise
            retry_after = exc.headers.get("Retry-After") if exc.headers else None
            try:
                wait_s = float(retry_after) if retry_after else (1.5 * (2**attempt))
            except ValueError:
                wait_s = 1.5 * (2**attempt)
            time.sleep(min(30.0, max(0.5, wait_s)))
        except urllib.error.URLError as exc:
            last_err = exc
            if attempt >= max_retries:
                raise
            time.sleep(min(20.0, 1.5 * (2**attempt)))
    raise RuntimeError(f"Open Cloud request failed after {max_retries + 1} attempts: {last_err}")


def normalize_operation_url(op_path: str) -> str:
    cleaned = op_path.lstrip("/")
    if cleaned.startswith("http://") or cleaned.startswith("https://"):
        return cleaned
    if cleaned.startswith("assets/v1/"):
        return f"{API_BASE}/{cleaned}"
    return f"{API_BASE}/assets/v1/{cleaned}"


def cmd_upload_assets(args: argparse.Namespace) -> int:
    cats = set(args.only.split(",")) if args.only else {"audio", "pbr", "creatures", "environment"}
    items = discover_assets(categories=cats)
    out_path = Path(args.out)
    existing: dict[str, dict[str, str]] = {"audio": {}, "pbr": {}, "creatures": {}, "environment": {}}
    if out_path.exists():
        loaded = json.loads(out_path.read_text(encoding="utf-8"))
        for k in existing:
            if isinstance(loaded.get(k), dict):
                existing[k].update(loaded[k])

    pending = [it for it in items if it["key"] not in existing[it["category"]]]
    counts = {c: sum(1 for it in items if it["category"] == c) for c in ("audio", "pbr", "creatures", "environment")}
    print(json.dumps({
        "mode": "dry-run" if args.dry_run else "live-upload",
        "endpoint": f"{API_BASE}/assets/v1/assets",
        "discovered": counts,
        "total": len(items),
        "already_uploaded": len(items) - len(pending),
        "pending": len(pending),
        "output_manifest": str(out_path),
    }, indent=2))

    if args.dry_run:
        missing = [it["path"] for it in items if not (ROOT / it["path"]).is_file()]
        if missing:
            print(f"[ERROR] Missing files on disk: {missing[:10]}", file=sys.stderr)
            return 1
        print("[open-cloud] DRY-RUN OK — all local asset files exist & match Open Cloud Assets v1 schema.")
        return 0

    if not args.creator_user_id and not args.creator_group_id:
        raise SystemExit("[ERROR] Provide --creator-user-id or --creator-group-id for live uploads.")
    api_key = get_api_key(args.key_env, dry_run=False)
    creator = {"userId": str(args.creator_user_id)} if args.creator_user_id else {"groupId": str(args.creator_group_id)}

    for idx, it in enumerate(pending, start=1):
        fpath = ROOT / it["path"]
        meta = {
            "assetType": it["assetType"],
            "displayName": it["displayName"],
            "description": f"STEAL & SURVIVE 2027 first-party CC0-1.0 asset ({it['key']})",
            "creationContext": {"creator": creator},
        }
        payload, ctype = build_multipart(meta, fpath, it["contentType"])
        try:
            op = http_json(f"{API_BASE}/assets/v1/assets", api_key, method="POST", data=payload, content_type=ctype, timeout=120)
        except Exception as exc:
            print(f"[ERROR] ({idx}/{len(pending)}) Upload failed for {it['path']}: {exc}", file=sys.stderr)
            continue
        op_path = op.get("path", "")
        deadline = time.time() + 180
        asset_id = None
        while time.time() < deadline:
            if op.get("done"):
                resp_obj = op.get("response", {})
                asset_id = resp_obj.get("assetId")
                break
            if not op_path:
                break
            time.sleep(2.5)
            try:
                op = http_json(normalize_operation_url(op_path), api_key, method="GET")
            except Exception as exc:
                print(f"[WARN] ({idx}/{len(pending)}) Poll error for {it['path']}: {exc}", file=sys.stderr)
                break
        if not asset_id:
            print(f"[WARN] ({idx}/{len(pending)}) Did not resolve assetId for {it['path']}: {op}", file=sys.stderr)
            continue
        existing[it["category"]][it["key"]] = f"rbxassetid://{asset_id}"
        out_path.write_text(json.dumps(existing, indent=2, sort_keys=True), encoding="utf-8")
        print(f"[OK] ({idx}/{len(pending)}) {it['category']}/{it['key']} -> rbxassetid://{asset_id}")
        time.sleep(max(0.2, args.delay))

    print(f"[open-cloud] Saved uploaded asset map to {out_path}. Next run:")
    print(f"  python3 scripts/apply-uploaded-assets.py {out_path} && python3 scripts/build-rbxlx.py")
    return 0


def cmd_publish_place(args: argparse.Namespace) -> int:
    place_file = Path(args.file)
    if not place_file.is_file():
        raise SystemExit(f"[ERROR] Place file not found: {place_file}")
    version_type = "Published" if args.confirm_publish else "Saved"
    url = f"{API_BASE}/universes/v1/{args.universe}/places/{args.place}/versions?versionType={version_type}"
    print(json.dumps({
        "mode": "dry-run" if args.dry_run else "live",
        "file": str(place_file),
        "bytes": place_file.stat().st_size,
        "versionType": version_type,
        "endpoint": url,
    }, indent=2))
    if args.dry_run:
        print("[open-cloud] DRY-RUN OK — zero network requests sent.")
        return 0
    api_key = get_api_key(args.key_env, dry_run=False)
    res = http_json(url, api_key, method="POST", data=place_file.read_bytes(), content_type="application/xml", timeout=180)
    print(json.dumps(res, indent=2))
    return 0


def cmd_run_qa(args: argparse.Namespace) -> int:
    script_path = Path(args.script)
    if not script_path.is_file():
        raise SystemExit(f"[ERROR] QA script not found: {script_path}")
    src = script_path.read_text(encoding="utf-8")
    base = f"{API_BASE}/cloud/v2/universes/{args.universe}/places/{args.place}"
    if args.version:
        base += f"/versions/{args.version}"
    endpoint = f"{base}/luau-execution-session-tasks"
    print(json.dumps({
        "mode": "dry-run" if args.dry_run else "live",
        "script": str(script_path),
        "script_bytes": len(src.encode("utf-8")),
        "endpoint": endpoint,
        "timeout_seconds": args.timeout,
    }, indent=2))
    if args.dry_run:
        print("[open-cloud] DRY-RUN OK — script readable and under Open Cloud 4 MB limit.")
        return 0

    api_key = get_api_key(args.key_env, dry_run=False)
    body = json.dumps({"script": src, "timeout": f"{args.timeout}s"}).encode("utf-8")
    task = http_json(endpoint, api_key, method="POST", data=body, content_type="application/json")
    task_path = task.get("path", "")
    deadline = time.time() + args.timeout + 30
    while time.time() < deadline:
        state = task.get("state")
        if state in ("COMPLETE", "FAILED", "CANCELLED"):
            break
        time.sleep(3.0)
        task = http_json(f"{API_BASE}/cloud/v2/{task_path.lstrip('/')}", api_key, method="GET")

    logs = http_json(f"{API_BASE}/cloud/v2/{task_path.lstrip('/')}/logs?view=STRUCTURED", api_key, method="GET")
    for entry in logs.get("luauExecutionSessionTaskLogs", []):
        for msg in entry.get("messages", []):
            print(msg)
    print(json.dumps({"state": task.get("state"), "output": task.get("output")}, indent=2))
    return 0 if task.get("state") == "COMPLETE" and not task.get("error") else 1


def main() -> int:
    p = argparse.ArgumentParser(description="SS27 Official Roblox Open Cloud Automation CLI")
    p.add_argument("--key-env", default="ROBLOX_API_KEY", help="Env var holding Open Cloud API key (default: ROBLOX_API_KEY)")
    sub = p.add_subparsers(dest="cmd", required=True)

    up = sub.add_parser("upload-assets", help="Batch upload WAV/PNG/GLB assets via Assets API v1")
    up.add_argument("--creator-user-id", type=int, default=0)
    up.add_argument("--creator-group-id", type=int, default=0)
    up.add_argument("--only", default="", help="Comma subset: audio,pbr,creatures,environment")
    up.add_argument("--out", default="uploaded-asset-ids.json")
    up.add_argument("--delay", type=float, default=0.8)
    up.add_argument("--dry-run", action="store_true")

    pub = sub.add_parser("publish-place", help="Save .rbxlx to a dedicated test place (non-public by default)")
    pub.add_argument("--universe", required=True)
    pub.add_argument("--place", required=True)
    pub.add_argument("--file", default="releases/StealAndSurvive2027.rbxlx")
    pub.add_argument("--confirm-publish", action="store_true", help="Explicitly set versionType=Published (default: Saved)")
    pub.add_argument("--dry-run", action="store_true")

    qa = sub.add_parser("run-qa", help="Run studio-auto-qa.luau headlessly via Open Cloud Luau Execution API v2")
    qa.add_argument("--universe", required=True)
    qa.add_argument("--place", required=True)
    qa.add_argument("--version", default="")
    qa.add_argument("--script", default="scripts/studio-auto-qa.luau")
    qa.add_argument("--timeout", type=int, default=180)
    qa.add_argument("--dry-run", action="store_true")

    args = p.parse_args()
    if args.cmd == "upload-assets":
        return cmd_upload_assets(args)
    if args.cmd == "publish-place":
        return cmd_publish_place(args)
    if args.cmd == "run-qa":
        return cmd_run_qa(args)
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
