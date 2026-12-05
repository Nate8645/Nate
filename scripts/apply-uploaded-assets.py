#!/usr/bin/env python3
"""
apply-uploaded-assets.py
STEAL & SURVIVE 2027 (v3.0.0-rc8) — Safely injects genuine uploaded `rbxassetid://<digits>`
IDs from `uploaded-asset-ids.json` into:
  • `src/shared/Config/AudioConfig.luau`       (36 WAV sound keys)
  • `src/shared/Config/MeshAssetCatalog.luau`  (100 creature GLBs, 24 env GLBs, 20 PBR PNG maps)

Never invents or hardcodes IDs. Strictly validates `^rbxassetid://[1-9][0-9]*$`.
Run `--self-test` to verify parsing & patching on isolated temporary copies without mutating `src/`.
"""
from __future__ import annotations

import argparse
import json
import re
import shutil
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
AUDIO_CFG = ROOT / "src/shared/Config/AudioConfig.luau"
MESH_CFG = ROOT / "src/shared/Config/MeshAssetCatalog.luau"
VALID_ID = re.compile(r"^rbxassetid://[1-9]\d*$")

PBR_SUFFIX_TO_FIELD = {
    "_ALB": "ColorMapId",
    "_NOR": "NormalMapId",
    "_RGH": "RoughnessMapId",
    "_MTL": "MetalnessMapId",
}


def validate_id(val: str, label: str) -> str:
    if not isinstance(val, str) or not VALID_ID.match(val):
        raise ValueError(f"Invalid Roblox asset ID for {label}: {val!r} (expected rbxassetid://<digits>)")
    return val


def patch_block_field(text: str, key: str, field: str, rbx_id: str) -> tuple[str, bool]:
    pat = re.compile(
        rf"(^\t{re.escape(key)}\s*=\s*\{{[\s\S]*?^\t\t{re.escape(field)}\s*=\s*)(?:nil|\"rbxassetid://\d+\")([^\n]*)",
        re.M,
    )
    m = pat.search(text)
    if not m:
        return text, False
    replacement = f'{m.group(1)}"{rbx_id}", -- UPLOADED_VERIFIED'
    return text[: m.start()] + replacement + text[m.end() :], True


def apply_mapping(mapping: dict, audio_path: Path, mesh_path: Path, dry_run: bool = False) -> dict[str, int]:
    audio_txt = audio_path.read_text(encoding="utf-8")
    mesh_txt = mesh_path.read_text(encoding="utf-8")
    counts = {"audio": 0, "creatures": 0, "environment": 0, "pbr": 0}

    for k, v in (mapping.get("audio") or {}).items():
        rid = validate_id(v, f"audio.{k}")
        audio_txt, ok = patch_block_field(audio_txt, k, "AssetId", rid)
        if ok:
            counts["audio"] += 1

    for k, v in (mapping.get("creatures") or {}).items():
        rid = validate_id(v, f"creatures.{k}")
        mesh_txt, ok = patch_block_field(mesh_txt, k, "MeshAssetId", rid)
        if ok:
            counts["creatures"] += 1

    for k, v in (mapping.get("environment") or {}).items():
        rid = validate_id(v, f"environment.{k}")
        mesh_txt, ok = patch_block_field(mesh_txt, k, "MeshAssetId", rid)
        if ok:
            counts["environment"] += 1

    for k, v in (mapping.get("pbr") or {}).items():
        rid = validate_id(v, f"pbr.{k}")
        for suffix, field in PBR_SUFFIX_TO_FIELD.items():
            if k.endswith(suffix):
                set_id = k[: -len(suffix)]
                mesh_txt, ok = patch_block_field(mesh_txt, set_id, field, rid)
                if ok:
                    counts["pbr"] += 1
                break

    if not dry_run:
        audio_path.write_text(audio_txt, encoding="utf-8")
        mesh_path.write_text(mesh_txt, encoding="utf-8")
    return counts


def run_self_test() -> int:
    with tempfile.TemporaryDirectory() as td:
        tmp_audio = Path(td) / "AudioConfig.luau"
        tmp_mesh = Path(td) / "MeshAssetCatalog.luau"
        shutil.copy2(AUDIO_CFG, tmp_audio)
        shutil.copy2(MESH_CFG, tmp_mesh)
        sample = {
            "audio": {"ui_click": "rbxassetid://999", "rare_discovery_fanfare": "rbxassetid://998"},
            "creatures": {"volt_pup": "rbxassetid://997", "prism_fox": "rbxassetid://996"},
            "environment": {"nexus_fountain": "rbxassetid://995"},
            "pbr": {"nexus_marble_tile_ALB": "rbxassetid://994", "cryo_glacier_ice_NOR": "rbxassetid://993"},
        }
        res = apply_mapping(sample, tmp_audio, tmp_mesh, dry_run=False)
        assert res == {"audio": 2, "creatures": 2, "environment": 1, "pbr": 2}, f"Unexpected counts: {res}"
        assert 'AssetId = "rbxassetid://999"' in tmp_audio.read_text(encoding="utf-8")
        assert 'MeshAssetId = "rbxassetid://997"' in tmp_mesh.read_text(encoding="utf-8")
        assert 'ColorMapId = "rbxassetid://994"' in tmp_mesh.read_text(encoding="utf-8")
        print(f"[apply-uploaded-assets] SELF-TEST PASS (isolated temp copies): {res}")
    return 0


def main() -> int:
    p = argparse.ArgumentParser(description="Apply verified uploaded Roblox Asset IDs to SS27 Luau configs")
    p.add_argument("manifest", nargs="?", help="Path to uploaded-asset-ids.json")
    p.add_argument("--dry-run", action="store_true")
    p.add_argument("--self-test", action="store_true")
    args = p.parse_args()

    if args.self_test:
        return run_self_test()
    if not args.manifest:
        p.error("Provide path to uploaded-asset-ids.json or run --self-test")
    mapping = json.loads(Path(args.manifest).read_text(encoding="utf-8"))
    counts = apply_mapping(mapping, AUDIO_CFG, MESH_CFG, dry_run=args.dry_run)
    print(f"[apply-uploaded-assets] {'DRY-RUN' if args.dry_run else 'APPLIED'}: {counts}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
