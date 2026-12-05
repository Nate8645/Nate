#!/usr/bin/env python3
"""
import-studio-results.py
STEAL & SURVIVE 2027 (v3.0.0-rc9) — Real Roblox Studio Output Log Importer (CHF 0, stdlib only).

Reads all `.txt` / `.log` files saved by the owner in `windows-rc9-qa-kit/results/`,
extracts real JSON payloads emitted by:
  - `[SS27-AUTO-QA-JSON]`   (scripts/studio-auto-qa.luau)
  - `[SS27-CLIENT-QA-JSON]` (scripts/studio-visual-mobile-gamepad-qa.luau)
  - `[SS27-DS-QA-JSON]`     (scripts/studio-datastore-qa.luau)
  - `[SS27-PERF-JSON]`      (scripts/studio-perf-benchmark.luau)
and writes `windows-rc9-qa-kit/results/PARSED-SUMMARY.md` showing exact verified gate states.
"""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path
from typing import Any

TAGS = {
    "auto_qa": r"\[SS27-AUTO-QA-JSON\]\s*(\{.*\})",
    "client_qa": r"\[SS27-CLIENT-QA-JSON\]\s*(\{.*\})",
    "datastore_qa": r"\[SS27-DS-QA-JSON\]\s*(\{.*\})",
    "perf_bench": r"\[SS27-PERF-JSON\]\s*(\{.*\})",
}


def parse_directory(results_dir: Path) -> dict[str, list[dict[str, Any]]]:
    found: dict[str, list[dict[str, Any]]] = {k: [] for k in TAGS}
    if not results_dir.is_dir():
        return found
    for fpath in sorted(results_dir.glob("*")):
        if fpath.suffix.lower() not in {".txt", ".log", ".json"}:
            continue
        if fpath.name.startswith("TEMPLATE-") or fpath.name == "README.txt":
            continue
        text = fpath.read_text(encoding="utf-8", errors="replace")
        for kind, pat in TAGS.items():
            for match in re.finditer(pat, text):
                try:
                    obj = json.loads(match.group(1))
                    obj["_source_file"] = fpath.name
                    found[kind].append(obj)
                except json.JSONDecodeError:
                    pass
    return found


def render_summary(parsed: dict[str, list[dict[str, Any]]]) -> str:
    lines = [
        "# Parsed Real Roblox Studio QA Results — `v3.0.0-rc9`",
        "",
        "| Stream | Captured Logs | Status |",
        "|---|---:|---|",
    ]
    for kind, rows in parsed.items():
        status = f"CAPTURED ({len(rows)})" if rows else "MISSING (NOT YET RUN)"
        lines.append(f"| `{kind}` | {len(rows)} | {status} |")

    lines.append("")
    if parsed["auto_qa"]:
        lines.append("## Server Auto-QA (`studio-auto-qa.luau`)")
        for r in parsed["auto_qa"]:
            lines.append(
                f"- `{r['_source_file']}`: **{r.get('passed', 0)} PASS / {r.get('failed', 0)} FAIL / "
                f"{r.get('warnings', 0)} WARN** | `place_id={r.get('place_id')}` | `players={r.get('players')}` | `is_studio={r.get('is_studio')}`"
            )
        lines.append("")

    if parsed["client_qa"]:
        lines.append("## Client Visual / Mobile / Gamepad QA (`studio-visual-mobile-gamepad-qa.luau`)")
        for r in parsed["client_qa"]:
            fps = r.get("fps", {})
            lines.append(
                f"- `{r['_source_file']}` (`{r.get('viewport')}`): **{r.get('passed', 0)} PASS / {r.get('failed', 0)} FAIL** | "
                f"Touch=`{r.get('touch_enabled')}` Gamepad=`{r.get('gamepad_enabled')}` | "
                f"avgFPS=`{fps.get('avg')}` minFPS=`{fps.get('min')}` memMB=`{r.get('memory_mb')}`"
            )
        lines.append("")

    if parsed["datastore_qa"]:
        lines.append("## Isolated Live DataStore QA (`studio-datastore-qa.luau`)")
        for r in parsed["datastore_qa"]:
            lines.append(
                f"- `{r['_source_file']}`: **`{r.get('status')}`** ({r.get('passed', 0)} PASS / {r.get('failed', 0)} FAIL) | "
                f"`place_id={r.get('place_id')}` | store=`{r.get('isolated_store', 'n/a')}`"
            )
        lines.append("")

    if parsed["perf_bench"]:
        lines.append("## Windows 11 Hardware Performance (`studio-perf-benchmark.luau`)")
        lines.append("| File | Viewport | Quality | Players | Parts | Avg FPS | 1% Low | Min FPS | Avg ms | Peak Mem MB |")
        lines.append("|---|---|---|---:|---:|---:|---:|---:|---:|---:|")
        for r in parsed["perf_bench"]:
            lines.append(
                f"| `{r['_source_file']}` | `{r.get('viewport')}` | `{r.get('quality_level')}` | "
                f"{r.get('players_in_server')} | {r.get('workspace_parts')} | "
                f"**{r.get('fps_avg')}** | {r.get('fps_p1_low')} | {r.get('fps_min')} | "
                f"{r.get('frametime_avg_ms')} | {r.get('memory_peak_mb')} |"
            )
        lines.append("")

    lines.append("## Next Step")
    lines.append("Send `PARSED-SUMMARY.md` + your screenshots / manual check notes back to Arena to update `G01–G24` with real evidence.")
    return "\n".join(lines) + "\n"


def main() -> int:
    ap = argparse.ArgumentParser(description="Parse real Roblox Studio QA logs for STEAL & SURVIVE 2027 RC9.")
    ap.add_argument("--dir", default="windows-rc9-qa-kit/results", help="Folder containing saved Studio Output logs.")
    ap.add_argument("--dry-run", action="store_true", help="Print summary to stdout without writing file.")
    args = ap.parse_args()

    rdir = Path(args.dir)
    parsed = parse_directory(rdir)
    md = render_summary(parsed)
    if args.dry_run:
        print(md)
        return 0
    rdir.mkdir(parents=True, exist_ok=True)
    out = rdir / "PARSED-SUMMARY.md"
    out.write_text(md, encoding="utf-8")
    total = sum(len(v) for v in parsed.values())
    print(f"[import-studio-results] Parsed {total} JSON payload(s) from {rdir} -> {out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
