#!/usr/bin/env python3
"""
static-security-audit.py
STEAL & SURVIVE 2027 — Automated static security & Roblox anti-pattern scanner.
Checks all first-party Luau files in src/ (excluding vendored third-party code).
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "src"

RULES = [
    ("NO_LOADSTRING", "ERROR", re.compile(r"\bloadstring\s*\("), "Dynamic loadstring execution is forbidden."),
    ("NO_GETFENV", "ERROR", re.compile(r"\b(getfenv|setfenv)\s*\("), "Environment manipulation disables Luau optimizations & introduces security risks."),
    ("NO_DEPRECATED_WAIT", "WARN", re.compile(r"(?<![.\w:])wait\s*\("), "Use task.wait() instead of deprecated wait()."),
    ("NO_DEPRECATED_SPAWN", "WARN", re.compile(r"(?<![.\w:])spawn\s*\("), "Use task.spawn() instead of deprecated spawn()."),
    ("NO_DEPRECATED_DELAY", "WARN", re.compile(r"(?<![.\w:])delay\s*\("), "Use task.delay() instead of deprecated delay()."),
    ("NO_HARDCODED_SECRET", "ERROR", re.compile(r"(ghp_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{20,}|x-api-key[\"']?\s*[:=]\s*[\"'][^\"']{10,})", re.I), "Possible hardcoded secret / API key detected!"),
    ("NO_HTTP_POST_URL", "WARN", re.compile(r"https?://(?!create\.roblox\.com|github\.com)", re.I), "Unexpected external URL inside game source."),
    ("NO_FAKE_RBXASSETID", "ERROR", re.compile(r"rbxassetid://[1-9]\d{4,}"), "Hardcoded asset ID found — verify provenance or keep nil placeholder until Creator Hub upload."),
]

def main() -> int:
    errors = 0
    warnings = 0
    scanned = 0

    for path in sorted(SRC_DIR.rglob("*.luau")):
        rel = path.relative_to(ROOT).as_posix()
        if rel.startswith("src/server/Vendor/") or rel.startswith("src/shared/Vendor/"):
            continue
        scanned += 1
        lines = path.read_text(encoding="utf-8").splitlines()

        # Verify strict mode header
        if not lines or lines[0].strip() != "--!strict":
            print(f"[WARN] {rel}:1 — Missing `--!strict` directive at top of file.")
            warnings += 1

        in_block_comment = False
        for idx, line in enumerate(lines, start=1):
            stripped = line.strip()
            if stripped.startswith("--[["):
                in_block_comment = True
            if in_block_comment:
                if "]]" in stripped:
                    in_block_comment = False
                continue
            code_part = re.split(r"(?<!-)--(?!\[)", line, maxsplit=1)[0]
            for rule_id, severity, pattern, msg in RULES:
                if pattern.search(code_part):
                    print(f"[{severity}] {rel}:{idx} ({rule_id}): {msg}")
                    if severity == "ERROR":
                        errors += 1
                    else:
                        warnings += 1

        # Verify Monetization.luau has zero fake nonzero IDs before creator configures them
        if rel == "src/shared/Config/Monetization.luau":
            text = "\n".join(lines)
            fake_ids = re.findall(r"(GamePassId|ProductId)\s*=\s*([1-9]\d*)", text)
            if fake_ids:
                print(f"[WARN] {rel}: Nonzero monetization IDs detected: {fake_ids} — confirm these are REAL Creator Hub IDs!")
                warnings += 1

    print(f"[static-security-audit] Scanned {scanned} first-party .luau files -> {errors} errors, {warnings} warnings.")
    return 1 if errors > 0 else 0


if __name__ == "__main__":
    raise SystemExit(main())
