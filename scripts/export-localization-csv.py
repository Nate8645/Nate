#!/usr/bin/env python3
"""
STEAL & SURVIVE 2027 (v2.5.0-rc1) — Roblox LocalizationTable CSV Exporter & Verifier.
Executes src/shared/Config/Localization.luau via the real Luau 0.748 CLI VM and writes
localization/StealAndSurvive2027_RobloxLocalization.csv (UTF-8, RFC-4180, 13 languages).
"""

import argparse
import csv
import io
import os
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_PATH = os.path.join(ROOT, "localization", "StealAndSurvive2027_RobloxLocalization.csv")
LOC_LUAU = os.path.join(ROOT, "src", "shared", "Config", "Localization.luau")

REQUIRED_LOCALES = ["de", "fr", "es", "pt", "it", "tr", "pl", "sq", "ar", "ja", "ko", "id"]


def generate_csv() -> str:
    tmp = os.path.join(ROOT, ".tmp_loc_export.luau")
    runner = (
        'local Loc = require("./src/shared/Config/Localization")\n'
        'print(Loc.ExportRobloxCsv())\n'
    )
    with open(tmp, "w", encoding="utf-8") as tf:
        tf.write(runner)
    try:
        proc = subprocess.run(["luau", tmp], cwd=ROOT, capture_output=True, text=True)
        if proc.returncode != 0:
            raise RuntimeError(f"luau failed: {proc.stderr or proc.stdout}")
        return proc.stdout.strip() + "\n"
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)


def validate_csv(content: str) -> tuple[int, list[str]]:
    reader = csv.DictReader(io.StringIO(content))
    fields = reader.fieldnames or []
    for req in ["Key", "Context", "Example", "Source"] + REQUIRED_LOCALES:
        assert req in fields, f"Missing CSV column: {req}"
    rows = list(reader)
    assert len(rows) >= 32, f"Expected >= 32 localized keys, got {len(rows)}"
    for r in rows:
        assert r["Key"] and r["Source"], f"Empty key/source in row: {r}"
        for loc in REQUIRED_LOCALES:
            assert r[loc] and len(r[loc].strip()) > 0, f"Empty translation {loc} for key {r['Key']}"
    return len(rows), fields


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true", help="Verify exported CSV matches Localization.luau")
    args = parser.parse_args()

    csv_text = generate_csv()
    row_count, fields = validate_csv(csv_text)

    if args.check:
        if not os.path.exists(OUT_PATH):
            print(f"[export-localization-csv] ERROR: {OUT_PATH} missing. Run without --check first.", file=sys.stderr)
            return 1
        with open(OUT_PATH, "r", encoding="utf-8") as f:
            existing = f.read()
        if existing != csv_text:
            print("[export-localization-csv] ERROR: CSV is out of date with Localization.luau.", file=sys.stderr)
            return 1
        print(f"[export-localization-csv] OK — verified {row_count} keys x {len(REQUIRED_LOCALES)+1} languages.")
        return 0

    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    with open(OUT_PATH, "w", encoding="utf-8", newline="\n") as f:
        f.write(csv_text)
    print(f"[export-localization-csv] Wrote {OUT_PATH} ({row_count} keys, {len(REQUIRED_LOCALES)+1} languages, {len(csv_text.encode('utf-8'))} bytes).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
