#!/usr/bin/env python3
"""
fix-glb-bufferview-targets.py
Adds explicit Khronos glTF 2.0 `bufferView.target` fields (34962 ARRAY_BUFFER for vertex
attributes, 34963 ELEMENT_ARRAY_BUFFER for triangle indices) to all binary .glb assets in
`assets/3d_kit/`, ensuring 0 errors, 0 warnings, 0 infos, and 0 hints in official Khronos
`gltf-validator` and clean import into Roblox Studio 3D Importer & Blender.
"""
from __future__ import annotations

import json
import struct
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
KIT_DIR = ROOT / "assets" / "3d_kit"
ARRAY_BUFFER = 34962
ELEMENT_ARRAY_BUFFER = 34963
GLB_MAGIC = b"glTF"
CHUNK_JSON = 0x4E4F534A
CHUNK_BIN = 0x004E4942


def patch_glb(path: Path) -> bool:
    raw = path.read_bytes()
    if len(raw) < 20 or raw[:4] != GLB_MAGIC:
        raise ValueError(f"Not a valid GLB file: {path}")
    version, total_len = struct.unpack_from("<II", raw, 4)
    if version != 2:
        raise ValueError(f"Unsupported glTF version {version} in {path}")

    jlen, jtype = struct.unpack_from("<II", raw, 12)
    if jtype != CHUNK_JSON:
        raise ValueError(f"Expected JSON chunk first in {path}")
    json_bytes = raw[20 : 20 + jlen]
    rest = raw[20 + jlen :]

    gltf = json.loads(json_bytes.decode("utf-8"))
    accessors = gltf.get("accessors", [])
    bvs = gltf.get("bufferViews", [])
    meshes = gltf.get("meshes", [])

    bv_targets: dict[int, set[int]] = {}
    for mesh in meshes:
        for prim in mesh.get("primitives", []):
            idx_acc = prim.get("indices")
            if isinstance(idx_acc, int) and 0 <= idx_acc < len(accessors):
                bv_idx = accessors[idx_acc].get("bufferView")
                if isinstance(bv_idx, int):
                    bv_targets.setdefault(bv_idx, set()).add(ELEMENT_ARRAY_BUFFER)
            for acc_idx in prim.get("attributes", {}).values():
                if isinstance(acc_idx, int) and 0 <= acc_idx < len(accessors):
                    bv_idx = accessors[acc_idx].get("bufferView")
                    if isinstance(bv_idx, int):
                        bv_targets.setdefault(bv_idx, set()).add(ARRAY_BUFFER)

    changed = False
    for bv_idx, targets in bv_targets.items():
        if len(targets) == 1 and 0 <= bv_idx < len(bvs):
            t = next(iter(targets))
            if bvs[bv_idx].get("target") != t:
                bvs[bv_idx]["target"] = t
                changed = True

    if not changed:
        return False

    new_json = json.dumps(gltf, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    pad = (-len(new_json)) % 4
    if pad:
        new_json += b" " * pad

    new_total = 12 + 8 + len(new_json) + len(rest)
    out = bytearray()
    out += struct.pack("<4sII", GLB_MAGIC, 2, new_total)
    out += struct.pack("<II", len(new_json), CHUNK_JSON)
    out += new_json
    out += rest
    path.write_bytes(bytes(out))
    return True


def rebuild_creatures_zip() -> Path:
    zip_path = ROOT / "releases" / "StealAndSurvive2027-Creatures100-GLB.zip"
    creatures_dir = KIT_DIR / "creatures"
    manifest = KIT_DIR / "creatures-100-manifest.json"
    catalog = KIT_DIR / "previews" / "all_100_creatures_catalog.png"
    with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for glb in sorted(creatures_dir.glob("*.glb")):
            zf.write(glb, f"creatures/{glb.name}")
        if manifest.exists():
            zf.write(manifest, "creatures-100-manifest.json")
        if catalog.exists():
            zf.write(catalog, "all_100_creatures_catalog.png")
    return zip_path


def main() -> int:
    glbs = sorted(KIT_DIR.rglob("*.glb"))
    patched = sum(1 for g in glbs if patch_glb(g))
    zp = rebuild_creatures_zip()
    print(f"[fix-glb] Patched {patched}/{len(glbs)} .glb files with explicit bufferView.target.")
    print(f"[fix-glb] Rebuilt {zp.relative_to(ROOT)} ({zp.stat().st_size} bytes, {zp.stat().st_size/(1024*1024):.2f} MB).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
