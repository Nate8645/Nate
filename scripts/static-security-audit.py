#!/usr/bin/env python3
"""
static-security-audit.py
STEAL & SURVIVE 2027 (v2.0.0-rc3) — Automated static security, backdoor & real-Roblox API scanner.
Checks:
  1. All first-party Luau files in src/ for security anti-patterns & deprecated globals
  2. All vendored third-party Luau files in src/*/Vendor/ for backdoor/dynamic-load tokens
  3. Cross-file integrity of every Remotes.Names.<Key> reference against src/shared/Net/Remotes.luau
  4. Cross-file integrity of client controller method calls inside src/client/init.client.luau
  5. Single-variable `local x = pcall(function() return ... end)` traps that discard pcall's result
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "src"

RULES = [
    ("NO_LOADSTRING", "ERROR", re.compile(r"\bloadstring\s*\("), "Dynamic loadstring execution is forbidden."),
    ("NO_GETFENV", "ERROR", re.compile(r"\b(getfenv|setfenv)\s*\("), "Environment manipulation disables Luau optimizations & introduces backdoor risks."),
    ("NO_NUMERIC_REQUIRE", "ERROR", re.compile(r"\brequire\s*\(\s*(0[xX][0-9a-fA-F]+|\d+)"), "External numeric require(assetId) is strictly forbidden."),
    ("NO_INSERT_SERVICE", "ERROR", re.compile(r"\bInsertService\b|\bLoadAsset\s*\(|\bGetObjects\s*\("), "Dynamic external asset insertion is forbidden."),
    ("NO_HTTP_GET", "ERROR", re.compile(r"\bHttpGet(Async)?\s*\("), "Dynamic HttpGet remote code download is forbidden."),
    ("NO_DEPRECATED_WAIT", "WARN", re.compile(r"(?<![.\w:])wait\s*\("), "Use task.wait() instead of deprecated wait()."),
    ("NO_DEPRECATED_SPAWN", "WARN", re.compile(r"(?<![.\w:])spawn\s*\("), "Use task.spawn() instead of deprecated spawn()."),
    ("NO_DEPRECATED_DELAY", "WARN", re.compile(r"(?<![.\w:])delay\s*\("), "Use task.delay() instead of deprecated delay()."),
    ("NO_HARDCODED_SECRET", "ERROR", re.compile(r"(ghp_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{20,}|x-api-key[\"']?\s*[:=]\s*[\"'][^\"']{10,})", re.I), "Possible hardcoded secret / API key detected!"),
    ("NO_HTTP_POST_URL", "WARN", re.compile(r"https?://(?!create\.roblox\.com|github\.com)", re.I), "Unexpected external URL inside game source."),
    ("NO_FAKE_RBXASSETID", "ERROR", re.compile(r"rbxassetid://[1-9]\d{4,}"), "Hardcoded asset ID found — verify provenance or keep nil placeholder until Creator Hub upload."),
]

VENDOR_CRITICAL_RULES = [
    ("VENDOR_NO_LOADSTRING", re.compile(r"\bloadstring\s*\(")),
    ("VENDOR_NO_GETFENV", re.compile(r"\b(getfenv|setfenv)\s*\(")),
    ("VENDOR_NO_NUMERIC_REQUIRE", re.compile(r"\brequire\s*\(\s*(0[xX][0-9a-fA-F]+|\d+)")),
    ("VENDOR_NO_INSERT_SERVICE", re.compile(r"\bInsertService\b|\bLoadAsset\s*\(|\bGetObjects\s*\(")),
    ("VENDOR_NO_HTTP_GET", re.compile(r"\bHttpGet(Async)?\s*\(")),
]


def strip_comments(text: str) -> str:
    """Strip Luau block comments and single-line comments for reliable multi-line scans."""
    no_block = re.sub(r"--\[(=*)\[.*?\]\1\]", "", text, flags=re.S)
    return "\n".join(re.split(r"(?<!-)--(?!\[)", ln, maxsplit=1)[0] for ln in no_block.splitlines())


def main() -> int:
    errors = 0
    warnings = 0
    scanned = 0
    vendor_scanned = 0

    # Load authoritative Remotes.Names table
    remotes_path = SRC_DIR / "shared" / "Net" / "Remotes.luau"
    remotes_src = strip_comments(remotes_path.read_text(encoding="utf-8"))
    defined_remote_keys = set(re.findall(r"\b([A-Za-z0-9_]+)\s*=\s*\"[A-Za-z0-9_]+\"", remotes_src))

    for path in sorted(SRC_DIR.rglob("*.luau")):
        rel = path.relative_to(ROOT).as_posix()
        raw_text = path.read_text(encoding="utf-8")

        if rel.startswith("src/server/Vendor/") or rel.startswith("src/shared/Vendor/"):
            vendor_scanned += 1
            clean_vendor = strip_comments(raw_text)
            for rule_id, pat in VENDOR_CRITICAL_RULES:
                for m in pat.finditer(clean_vendor):
                    ln = clean_vendor[:m.start()].count("\n") + 1
                    print(f"[ERROR] {rel}:{ln} ({rule_id}): Forbidden token '{m.group(0)}' inside vendor module!")
                    errors += 1
            continue

        scanned += 1
        lines = raw_text.splitlines()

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

            # Verify every Remotes.Names.<Key> reference exists in Remotes.luau
            for rm in re.finditer(r"\bRemotes\.Names\.([A-Za-z0-9_]+)\b", code_part):
                key = rm.group(1)
                if key not in defined_remote_keys:
                    print(
                        f"[ERROR] {rel}:{idx} (INVALID_REMOTE_NAME): "
                        f"Remotes.Names.{key} is not defined in Remotes.luau!"
                    )
                    errors += 1

        # Catch single-variable `local ok = pcall(function() ... return expr end)` bug pattern
        clean_src = strip_comments(raw_text)
        for pm in re.finditer(r"\blocal\s+([A-Za-z0-9_]+)\s*=\s*pcall\s*\(\s*function\s*\(\s*\)(.*?)\bend\s*\)", clean_src, re.S):
            body = pm.group(2)
            if re.search(r"\breturn\s+\S", body):
                ln = clean_src[:pm.start()].count("\n") + 1
                print(
                    f"[ERROR] {rel}:{ln} (PCALL_DROPPED_RETURN): "
                    f"`local {pm.group(1)} = pcall(function() ... return ... end)` discards pcall's 2nd return value!"
                )
                errors += 1

        # Verify Monetization.luau has zero fake nonzero IDs before creator configures them
        if rel == "src/shared/Config/Monetization.luau":
            fake_ids = re.findall(r"(GamePassId|ProductId)\s*=\s*([1-9]\d*)", clean_src)
            if fake_ids:
                print(f"[WARN] {rel}: Nonzero monetization IDs detected: {fake_ids} — confirm these are REAL Creator Hub IDs!")
                warnings += 1

    # Cross-file client controller method integrity check (prevents nil-method Studio crashes!)
    ctrl_defs: dict[str, set[str]] = {}
    for cpath in sorted((SRC_DIR / "client" / "Controllers").glob("*.luau")):
        mod = cpath.stem
        csrc = strip_comments(cpath.read_text(encoding="utf-8"))
        ctrl_defs[mod] = set(re.findall(rf"\bfunction\s+{re.escape(mod)}\.([A-Za-z0-9_]+)\s*(?:<[^>]+>)?\s*\(", csrc))

    client_entry = SRC_DIR / "client" / "init.client.luau"
    client_clean = strip_comments(client_entry.read_text(encoding="utf-8"))
    for mod, fns in ctrl_defs.items():
        for cm in re.finditer(rf"\b{re.escape(mod)}\.([A-Za-z0-9_]+)\s*\(", client_clean):
            fn = cm.group(1)
            if fn not in fns:
                ln = client_clean[:cm.start()].count("\n") + 1
                print(
                    f"[ERROR] src/client/init.client.luau:{ln} (MISSING_CLIENT_METHOD): "
                    f"{mod}.{fn}() does not exist!"
                )
                errors += 1

    print(
        f"[static-security-audit] Scanned {scanned} first-party + {vendor_scanned} vendor .luau files "
        f"(+{len(defined_remote_keys)} remote keys, {len(ctrl_defs)} client controllers) -> "
        f"{errors} errors, {warnings} warnings."
    )

    if "--audit-rbxlx" in sys.argv:
        import xml.etree.ElementTree as ET
        rbxlx_path = ROOT / "releases" / "StealAndSurvive2027.rbxlx"
        if not rbxlx_path.exists():
            print(f"[ERROR] Missing {rbxlx_path} for --audit-rbxlx check!")
            return 1
        tree = ET.parse(rbxlx_path)
        root_el = tree.getroot()
        xml_scripts = 0
        xml_errors = 0
        for item in root_el.iter("Item"):
            cls = item.attrib.get("class", "")
            if cls in ("Script", "LocalScript", "ModuleScript"):
                xml_scripts += 1
                sname = "unnamed"
                src_text = ""
                props = item.find("Properties")
                if props is not None:
                    for ch in props:
                        if ch.attrib.get("name") == "Name" and ch.text:
                            sname = ch.text
                        elif ch.attrib.get("name") == "Source" and ch.text:
                            src_text = ch.text
                clean_xml_src = strip_comments(src_text)
                for rule_id, pat in VENDOR_CRITICAL_RULES:
                    m = pat.search(clean_xml_src)
                    if m:
                        print(
                            f"[ERROR] rbxlx:{cls}:{sname} ({rule_id}): "
                            f"Forbidden token '{m.group(0)}' inside packaged XML script!"
                        )
                        xml_errors += 1
                m_asset = re.search(r"rbxassetid://[1-9]\d{4,}", clean_xml_src)
                if m_asset:
                    print(
                        f"[ERROR] rbxlx:{cls}:{sname} (NO_FAKE_RBXASSETID): "
                        f"Hardcoded asset '{m_asset.group(0)}' inside packaged XML!"
                    )
                    xml_errors += 1
        print(
            f"[static-security-audit] Packaged XML audit: {rbxlx_path.name} "
            f"({xml_scripts} embedded scripts) -> {xml_errors} errors."
        )
        errors += xml_errors

    return 1 if errors > 0 else 0


if __name__ == "__main__":
    raise SystemExit(main())
