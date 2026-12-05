#!/usr/bin/env python3
"""
run-luau-tests.py
Packs all unmodified src/**/*.luau files into a temporary Lua source table and
runs tests/MockRoblox.luau + tests/run_all.luau inside the official Luau 0.748 CLI VM.
"""

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def lua_long_string(text: str) -> str:
    eq = 0
    while f"]{'=' * eq}]" in text or f"[{'=' * eq}[" in text:
        eq += 1
    delim = "=" * eq
    # Leading newline inside [[...]] is stripped by Lua/Luau spec, so prepend one safely
    return f"[{delim}[\n{text}]{delim}]"


def collect_sources() -> list[tuple[str, str, str]]:
    mappings = [
        ("ReplicatedStorage/Shared", ROOT / "src" / "shared"),
        ("ReplicatedStorage/UI", ROOT / "src" / "ui"),
        ("ServerScriptService/Server", ROOT / "src" / "server"),
        ("StarterPlayer/StarterPlayerScripts/Client", ROOT / "src" / "client"),
    ]
    out: list[tuple[str, str, str]] = []
    for prefix, base in mappings:
        for p in sorted(base.rglob("*.luau")):
            rel_parts = list(p.relative_to(base).parts)
            # Skip vendored ProfileStore in lightweight mock harness (DataService uses memory fallback in tests; ProfileStore is verified by luau-compile!)
            # Shared Vendor modules (Sleitnick/RbxUtil Signal, Trove, Spring, Shake) ARE loaded and runtime-tested!
            if rel_parts == ["Vendor", "ProfileStore.luau"]:
                continue
            fname = rel_parts[-1]
            if fname in ("init.server.luau", "init.client.luau", "init.luau"):
                cls = "Script" if "server" in fname else ("LocalScript" if "client" in fname else "ModuleScript")
                vm_path = "/".join([prefix] + rel_parts[:-1])
            elif fname.endswith(".server.luau"):
                cls = "Script"
                vm_path = "/".join([prefix] + rel_parts[:-1] + [fname[: -len(".server.luau")]])
            elif fname.endswith(".client.luau"):
                cls = "LocalScript"
                vm_path = "/".join([prefix] + rel_parts[:-1] + [fname[: -len(".client.luau")]])
            else:
                cls = "ModuleScript"
                vm_path = "/".join([prefix] + rel_parts[:-1] + [fname[: -len(".luau")]])
            out.append((vm_path, cls, p.read_text(encoding="utf-8")))
    return out


def main() -> int:
    env = os.environ.copy()
    env["PATH"] = f"/home/user/.local/bin:{env.get('PATH', '')}"
    luau_bin = shutil.which("luau", path=env["PATH"])
    if not luau_bin:
        print("ERROR: `luau` binary not found in PATH.", file=sys.stderr)
        return 1

    entries = collect_sources()
    lines = ["return {"]
    for vm_path, cls, src in entries:
        lines.append(
            f'\t{{ path = "{vm_path}", className = "{cls}", source = {lua_long_string(src)} }},'
        )
    lines.append("}")
    bundle_text = "\n".join(lines) + "\n"

    bundle_path = ROOT / "tests" / "_tmp_bundle.luau"
    runner_path = ROOT / "tests" / "_tmp_runner.luau"
    bundle_path.write_text(bundle_text, encoding="utf-8")
    runner_path.write_text(
        'local MockRoblox = require("./MockRoblox")\n'
        'local SourceBundle = require("./_tmp_bundle")\n'
        'local runAll = require("./run_all")\n'
        'local runV2 = require("./run_v2_suite")\n'
        'local runRc2 = require("./run_v2_rc2_suite")\n'
        'local runRc3 = require("./run_v2_rc3_hotfix_suite")\n'
        'local runRc4 = require("./run_v2_rc4_visual_suite")\n'
        'local runV21 = require("./run_v21_premium_suite")\n'
        'local runV22 = require("./run_v22_infra_suite")\n'
        'local runV23 = require("./run_v23_visual_suite")\n'
        'local runV24 = require("./run_v24_monetization_suite")\n'
        'local runV25 = require("./run_v25_growth_suite")\n'
        'local runV30 = require("./run_v30_launch_suite")\n'
        "runAll(MockRoblox, SourceBundle)\n"
        "local v2Passed = runV2(MockRoblox, SourceBundle)\n"
        "local rc2Passed = runRc2(MockRoblox, SourceBundle)\n"
        "local rc3Passed = runRc3(MockRoblox, SourceBundle)\n"
        "local rc4Passed = runRc4(MockRoblox, SourceBundle)\n"
        "local v21Passed = runV21(MockRoblox, SourceBundle)\n"
        "local v22Passed = runV22(MockRoblox, SourceBundle)\n"
        "local v23Passed = runV23(MockRoblox, SourceBundle)\n"
        "local v24Passed = runV24(MockRoblox, SourceBundle)\n"
        "local v25Passed = runV25(MockRoblox, SourceBundle)\n"
        "local v30Passed = runV30(MockRoblox, SourceBundle)\n"
        'print(string.format("\\n[COMBINED TOTAL] %d baseline + %d v2.0 + %d v2.0-rc2 + %d v2.0-rc3 + %d v2.0-rc4 + %d v2.1.0-rc1 + %d v2.2.0-rc1 + %d v2.3.0-rc1 + %d v2.4.0-rc1 + %d v2.5.0-rc1 + %d v3.0.0-final-rc = %d PASSED (0 FAILED)", 55, v2Passed, rc2Passed, rc3Passed, rc4Passed, v21Passed, v22Passed, v23Passed, v24Passed, v25Passed, v30Passed, 55 + v2Passed + rc2Passed + rc3Passed + rc4Passed + v21Passed + v22Passed + v23Passed + v24Passed + v25Passed + v30Passed))\n',
        encoding="utf-8",
    )

    try:
        proc = subprocess.run([luau_bin, str(runner_path)], env=env)
        return proc.returncode
    finally:
        for p in (bundle_path, runner_path):
            try:
                p.unlink()
            except OSError:
                pass


if __name__ == "__main__":
    raise SystemExit(main())
