#!/usr/bin/env python3
"""
generate-3d-assets.py
STEAL & SURVIVE 2027 (v3.0.0-rc3 — ULTIMATE VISUAL REBUILD)

Real procedural 3D asset & seamless PBR texture pipeline powered by:
  • trimesh (MIT)   — triangle mesh construction, normals, validation, OBJ/MTL & GLB export
  • numpy (BSD)     — vectorized procedural geometry, UV mapping & PBR heightfield synthesis
  • Pillow (HPND)   — optimized seamless 512x512 PNG PBR textures & software inspection renders

All generated assets are 100% original, math-generated, commercially permitted (CC0-1.0 /
first-party repo ownership), with zero copyrighted material or unverified external files.

Outputs inside assets/3d_kit/:
  • meshes/<id>.glb   — Binary glTF 2.0 (natively accepted by Roblox Studio 3D Importer!)
  • meshes/<id>.obj   — Wavefront OBJ with UV coordinates & smooth/faceted normals
  • meshes/<id>.mtl   — Companion material definitions
  • textures/<set>_{ALB,NOR,RGH,MTL}.png — 5 seamless 512x512 Roblox SurfaceAppearance sets (20 PNGs)
  • animations/creature_keyframe_clips.json — 7 portable skeletal keyframe clips
  • kit-manifest.json — Automated QA report (verts, tris, bounds, watertight, SHA-256)
  • previews/modular_kit_overview.png — Offline Z-buffered 3D software preview (NOT Studio render)
  • previews/pbr_materials_sheet.png  — Offline PBR map contact sheet
"""

from __future__ import annotations

import hashlib
import json
import logging
import math
from pathlib import Path
from typing import Callable

import numpy as np
import trimesh
from PIL import Image, ImageDraw, ImageFont

logging.getLogger("trimesh").setLevel(logging.CRITICAL)

ROOT = Path(__file__).resolve().parent.parent
KIT_DIR = ROOT / "assets" / "3d_kit"
MESH_DIR = KIT_DIR / "meshes"
TEX_DIR = KIT_DIR / "textures"
ANIM_DIR = KIT_DIR / "animations"
PREV_DIR = KIT_DIR / "previews"

FONT_PATH = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
FONT_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"


# =============================================================================
# 1. Helper primitives & color/UV assignment (100% trimesh + numpy)
# =============================================================================

def rgba(r: int, g: int, b: int, a: int = 255) -> np.ndarray:
    return np.array([r, g, b, a], dtype=np.uint8)


def colorize(mesh: trimesh.Trimesh, col: tuple[int, int, int]) -> trimesh.Trimesh:
    m = mesh.copy()
    c = np.tile(np.array([col[0], col[1], col[2], 255], dtype=np.uint8), (len(m.vertices), 1))
    m.visual = trimesh.visual.ColorVisuals(mesh=m, vertex_colors=c)
    return m


def xform(
    mesh: trimesh.Trimesh,
    pos: tuple[float, float, float] = (0.0, 0.0, 0.0),
    rot_deg: tuple[float, float, float] = (0.0, 0.0, 0.0),
    scale: tuple[float, float, float] = (1.0, 1.0, 1.0),
) -> trimesh.Trimesh:
    m = mesh.copy()
    if scale != (1.0, 1.0, 1.0):
        s = np.diag([scale[0], scale[1], scale[2], 1.0])
        m.apply_transform(s)
    rx, ry, rz = (math.radians(a) for a in rot_deg)
    if rx or ry or rz:
        mat = trimesh.transformations.euler_matrix(rx, ry, rz, axes="sxyz")
        m.apply_transform(mat)
    if pos != (0.0, 0.0, 0.0):
        m.apply_translation(np.array(pos, dtype=np.float64))
    return m


def box(sx: float, sy: float, sz: float, col: tuple[int, int, int], **kw) -> trimesh.Trimesh:
    return xform(colorize(trimesh.creation.box(extents=[sx, sy, sz]), col), **kw)


def cyl_y(r: float, h: float, segs: int, col: tuple[int, int, int], **kw) -> trimesh.Trimesh:
    # trimesh cylinders run along Z; rotate 90 deg around X so Y is up (Roblox/glTF convention!)
    c = trimesh.creation.cylinder(radius=r, height=h, sections=segs)
    c.apply_transform(trimesh.transformations.rotation_matrix(math.pi / 2.0, [1, 0, 0]))
    return xform(colorize(c, col), **kw)


def tapered_cyl_y(
    r_bot: float, r_top: float, h: float, segs: int, col: tuple[int, int, int], **kw
) -> trimesh.Trimesh:
    angles = np.linspace(0.0, 2.0 * math.pi, segs, endpoint=False)
    half = h * 0.5
    bot = np.column_stack([np.cos(angles) * r_bot, np.full(segs, -half), np.sin(angles) * r_bot])
    top = np.column_stack([np.cos(angles) * r_top, np.full(segs, half), np.sin(angles) * r_top])
    c_bot = np.array([[0.0, -half, 0.0]])
    c_top = np.array([[0.0, half, 0.0]])
    verts = np.vstack([bot, top, c_bot, c_top])
    i_cbot = 2 * segs
    i_ctop = 2 * segs + 1
    faces = []
    for i in range(segs):
        j = (i + 1) % segs
        faces.append([i, i + segs, j + segs])
        faces.append([i, j + segs, j])
        faces.append([i_cbot, i, j])
        faces.append([i_ctop, j + segs, i + segs])
    m = trimesh.Trimesh(vertices=verts, faces=np.array(faces, dtype=np.int64), process=True)
    trimesh.repair.fix_normals(m)
    return xform(colorize(m, col), **kw)


def cone_y(r: float, h: float, segs: int, col: tuple[int, int, int], **kw) -> trimesh.Trimesh:
    c = trimesh.creation.cone(radius=r, height=h, sections=segs)
    c.apply_transform(trimesh.transformations.rotation_matrix(-math.pi / 2.0, [1, 0, 0]))
    c.apply_translation([0.0, -h * 0.5, 0.0])
    trimesh.repair.fix_normals(c)
    return xform(colorize(c, col), **kw)


def ico(r: float, subdiv: int, col: tuple[int, int, int], seed: int = 0, jitter: float = 0.0, **kw) -> trimesh.Trimesh:
    s = trimesh.creation.icosphere(subdivisions=subdiv, radius=r)
    if jitter > 0.0:
        rng = np.random.default_rng(seed)
        v = s.vertices.copy()
        scales = 1.0 + rng.uniform(-jitter, jitter, size=(len(v), 1))
        s.vertices = v * scales
        trimesh.repair.fix_normals(s)
    return xform(colorize(s, col), **kw)


def torus_xy(major: float, minor: float, maj_s: int, min_s: int, col: tuple[int, int, int], **kw) -> trimesh.Trimesh:
    t = trimesh.creation.torus(major_radius=major, minor_radius=minor, major_sections=maj_s, minor_sections=min_s)
    return xform(colorize(t, col), **kw)


def combine(parts: list[trimesh.Trimesh]) -> trimesh.Trimesh:
    m = trimesh.util.concatenate(parts)
    # Seat lowest vertex cleanly at Y = 0 for snap-to-ground Roblox import!
    min_y = float(m.bounds[0][1])
    m.apply_translation([0.0, -min_y, 0.0])
    return m


def compute_box_uvs(mesh: trimesh.Trimesh) -> np.ndarray:
    """Triplanar box-projection UVs normalized nicely to [0, 1] for clean Roblox textures."""
    v = mesh.vertices
    n = np.abs(mesh.vertex_normals)
    ext = np.maximum(mesh.bounds[1] - mesh.bounds[0], 1e-4)
    vn = (v - mesh.bounds[0]) / ext
    uv = np.zeros((len(v), 2), dtype=np.float32)
    dom = np.argmax(n, axis=1)
    m_x = dom == 0
    m_y = dom == 1
    m_z = dom == 2
    uv[m_x, 0] = vn[m_x, 2]
    uv[m_x, 1] = vn[m_x, 1]
    uv[m_y, 0] = vn[m_y, 0]
    uv[m_y, 1] = vn[m_y, 2]
    uv[m_z, 0] = vn[m_z, 0]
    uv[m_z, 1] = vn[m_z, 1]
    return np.clip(uv, 0.0, 1.0)


def write_obj_with_uv_and_mtl(mesh: trimesh.Trimesh, obj_path: Path, mtl_name: str, texture_alb: str) -> None:
    uvs = compute_box_uvs(mesh)
    v = mesh.vertices
    vn = mesh.vertex_normals
    f = mesh.faces
    vc = mesh.visual.vertex_colors[:, :3].mean(axis=0) / 255.0 if hasattr(mesh.visual, "vertex_colors") else np.array([0.85, 0.85, 0.85])

    lines = [
        f"# STEAL & SURVIVE 2027 — Original Modular 3D Asset ({obj_path.stem})",
        "# License: CC0-1.0 / First-Party Original Procedural Geometry",
        f"mtllib {mtl_name}",
        f"o {obj_path.stem}",
        f"usemtl mat_{obj_path.stem}",
    ]
    for row in v:
        lines.append(f"v {row[0]:.4f} {row[1]:.4f} {row[2]:.4f}")
    for row in uvs:
        lines.append(f"vt {row[0]:.4f} {row[1]:.4f}")
    for row in vn:
        lines.append(f"vn {row[0]:.4f} {row[1]:.4f} {row[2]:.4f}")
    for tri in f:
        a, b, c = int(tri[0]) + 1, int(tri[1]) + 1, int(tri[2]) + 1
        lines.append(f"f {a}/{a}/{a} {b}/{b}/{b} {c}/{c}/{c}")
    obj_path.write_text("\n".join(lines) + "\n", encoding="utf-8")

    mtl_path = obj_path.with_suffix(".mtl")
    mtl_text = "\n".join([
        f"# Material for {obj_path.stem}",
        f"newmtl mat_{obj_path.stem}",
        f"Kd {vc[0]:.3f} {vc[1]:.3f} {vc[2]:.3f}",
        "Ka 0.150 0.150 0.150",
        "Ks 0.250 0.250 0.250",
        "Ns 48.0",
        "d 1.0",
        "illum 2",
        f"map_Kd ../textures/{texture_alb}",
    ]) + "\n"
    mtl_path.write_text(mtl_text, encoding="utf-8")


# =============================================================================
# 2. 24 Original Stylized Low-Poly Modular 3D Asset Builders
# =============================================================================

IVORY = (236, 232, 220)
CREAM = (224, 214, 196)
SLATE = (66, 78, 102)
GOLD = (242, 194, 68)
TEAL = (52, 194, 222)
WOOD = (138, 92, 56)
BARK = (112, 76, 48)
SAND_L = (238, 196, 124)
SAND_D = (196, 144, 76)
ICE_L = (196, 238, 252)
ICE_M = (110, 196, 236)
SNOW = (236, 246, 254)
PINE = (58, 122, 118)
LEAF_D = (52, 148, 86)
LEAF_M = (84, 192, 108)
LEAF_L = (136, 218, 124)
CORAL = (238, 108, 118)
BASALT = (56, 46, 78)
VOID_D = (92, 58, 148)
VOID_M = (168, 92, 232)
VOID_L = (222, 144, 252)
ROCK = (132, 138, 146)
STONE = (176, 178, 174)


def build_nexus_archway() -> trimesh.Trimesh:
    parts = []
    for s in (-1, 1):
        parts.append(box(1.5, 0.7, 1.5, SLATE, pos=(s * 3.0, 0.35, 0)))
        parts.append(tapered_cyl_y(0.55, 0.44, 4.6, 10, IVORY, pos=(s * 3.0, 3.0, 0)))
        parts.append(box(1.3, 0.45, 1.3, GOLD, pos=(s * 3.0, 5.5, 0)))
    for i in range(9):
        a = math.pi * (i / 8.0)
        x = math.cos(a) * 3.0
        y = 5.6 + math.sin(a) * 2.5
        parts.append(box(1.05, 0.72, 1.15, IVORY if i % 2 == 0 else TEAL, pos=(x, y, 0), rot_deg=(0, 0, math.degrees(a) - 90)))
    parts.append(ico(0.55, 1, GOLD, pos=(0, 8.65, 0)))
    return combine(parts)


def build_nexus_fountain() -> trimesh.Trimesh:
    parts = [
        tapered_cyl_y(3.4, 3.65, 0.72, 14, IVORY, pos=(0, 0.36, 0)),
        cyl_y(3.15, 0.14, 14, TEAL, pos=(0, 0.79, 0)),
        tapered_cyl_y(0.85, 0.6, 1.9, 10, CREAM, pos=(0, 1.65, 0)),
        tapered_cyl_y(1.85, 2.08, 0.46, 12, IVORY, pos=(0, 2.75, 0)),
        cyl_y(1.78, 0.14, 12, TEAL, pos=(0, 3.06, 0)),
        tapered_cyl_y(0.45, 0.3, 1.35, 10, CREAM, pos=(0, 3.7, 0)),
        tapered_cyl_y(0.9, 1.1, 0.36, 10, GOLD, pos=(0, 4.45, 0)),
        ico(0.48, 1, TEAL, pos=(0, 5.18, 0)),
    ]
    return combine(parts)


def build_nexus_lamp_post() -> trimesh.Trimesh:
    parts = [
        tapered_cyl_y(0.48, 0.32, 0.65, 8, STONE, pos=(0, 0.325, 0)),
        tapered_cyl_y(0.16, 0.11, 3.8, 8, SLATE, pos=(0, 2.5, 0)),
        cyl_y(0.24, 0.16, 8, GOLD, pos=(0, 4.35, 0)),
        box(1.1, 0.12, 0.12, SLATE, pos=(0.4, 4.35, 0)),
        ico(0.32, 1, (255, 232, 138), pos=(0.88, 4.02, 0)),
        cone_y(0.38, 0.26, 8, SLATE, pos=(0.88, 4.42, 0)),
    ]
    return combine(parts)


def build_nexus_park_bench() -> trimesh.Trimesh:
    parts = []
    for s in (-1.15, 1.15):
        parts.append(box(0.18, 0.68, 0.72, SLATE, pos=(s, 0.34, 0)))
        parts.append(box(0.16, 0.78, 0.14, SLATE, pos=(s, 0.96, 0.30), rot_deg=(-14, 0, 0)))
    for z in (-0.22, 0.0, 0.22):
        parts.append(box(2.8, 0.11, 0.18, WOOD, pos=(0, 0.70, z)))
    for y in (0.96, 1.22):
        parts.append(box(2.8, 0.18, 0.10, WOOD, pos=(0, y, 0.32 + (y - 0.96) * 0.24), rot_deg=(-14, 0, 0)))
    return combine(parts)


def build_nexus_market_stall() -> trimesh.Trimesh:
    parts = [
        box(3.8, 1.1, 1.6, WOOD, pos=(0, 0.55, 0)),
        box(4.1, 0.18, 1.9, IVORY, pos=(0, 1.18, 0)),
    ]
    for sx in (-1.75, 1.75):
        for sz in (-0.68, 0.68):
            h = 2.1 if sz > 0 else 1.75
            parts.append(cyl_y(0.10, h, 6, SLATE, pos=(sx, 1.25 + h * 0.5, sz)))
    for i in range(6):
        x = -1.75 + i * 0.70
        col = TEAL if i % 2 == 0 else IVORY
        parts.append(box(0.68, 0.14, 2.35, col, pos=(x, 3.22, 0), rot_deg=(12, 0, 0)))
    parts.append(box(0.65, 0.48, 0.55, GOLD, pos=(-1.1, 1.50, 0)))
    parts.append(ico(0.28, 1, CORAL, pos=(0.6, 1.52, 0.1)))
    parts.append(ico(0.22, 1, LEAF_M, pos=(1.05, 1.46, -0.1)))
    return combine(parts)


def build_nexus_portal_ring() -> trimesh.Trimesh:
    parts = [
        box(5.8, 0.6, 2.2, SLATE, pos=(0, 0.3, 0)),
        box(4.8, 0.32, 1.8, GOLD, pos=(0, 0.76, 0)),
        torus_xy(2.65, 0.38, 18, 8, IVORY, pos=(0, 3.45, 0)),
        torus_xy(2.15, 0.16, 18, 6, TEAL, pos=(0, 3.45, 0)),
    ]
    for a_deg in (0, 60, 120, 180):
        a = math.radians(a_deg)
        parts.append(ico(0.32, 1, GOLD, pos=(math.cos(a) * 2.95, 3.45 + math.sin(a) * 2.95, 0)))
    return combine(parts)


def build_solar_pyramid_shrine() -> trimesh.Trimesh:
    parts = []
    for i in range(5):
        w = 6.0 - i * 1.05
        parts.append(box(w, 0.75, w, SAND_L if i % 2 == 0 else SAND_D, pos=(0, 0.375 + i * 0.75, 0)))
    parts.append(cone_y(1.15, 1.4, 4, GOLD, pos=(0, 5.05, 0), rot_deg=(0, 45, 0)))
    for s in range(4):
        parts.append(box(1.5, 0.42, 0.58, CREAM, pos=(0, 0.21 + s * 0.42, 3.15 - s * 0.52)))
    return combine(parts)


def build_solar_palm_tree() -> trimesh.Trimesh:
    parts = []
    cx, cy = 0.0, 0.0
    for i in range(6):
        tilt = i * 5.0
        parts.append(tapered_cyl_y(0.42 - i * 0.04, 0.36 - i * 0.04, 0.95, 7, BARK if i % 2 == 0 else WOOD, pos=(cx, cy + 0.45, 0), rot_deg=(0, 0, -tilt)))
        cx += math.sin(math.radians(tilt)) * 0.78
        cy += math.cos(math.radians(tilt)) * 0.85
    for k in range(6):
        ang = k * 60.0
        rad = math.radians(ang)
        parts.append(ico(0.65, 1, LEAF_M if k % 2 == 0 else LEAF_L, pos=(cx + math.cos(rad) * 1.35, cy + 0.22, math.sin(rad) * 1.35), rot_deg=(18 * math.sin(rad), -ang, -18 * math.cos(rad)), scale=(1.9, 0.28, 0.65)))
    for k in range(3):
        rad = math.radians(k * 120)
        parts.append(ico(0.24, 1, (148, 98, 42), pos=(cx + math.cos(rad) * 0.36, cy - 0.15, math.sin(rad) * 0.36)))
    return combine(parts)


def build_solar_sandstone_pillar() -> trimesh.Trimesh:
    return combine([
        box(1.7, 0.6, 1.7, SAND_D, pos=(0, 0.3, 0)),
        tapered_cyl_y(0.62, 0.50, 3.8, 8, SAND_L, pos=(0, 2.5, 0)),
        cyl_y(0.68, 0.28, 8, GOLD, pos=(0, 3.8, 0)),
        box(1.6, 0.5, 1.6, SAND_D, pos=(0, 4.65, 0)),
        ico(0.48, 1, GOLD, pos=(0, 5.45, 0)),
    ])


def build_solar_sun_obelisk() -> trimesh.Trimesh:
    return combine([
        box(2.2, 0.6, 2.2, SAND_D, pos=(0, 0.3, 0)),
        tapered_cyl_y(0.95, 0.48, 4.8, 4, SAND_L, pos=(0, 3.0, 0), rot_deg=(0, 45, 0)),
        cone_y(0.62, 1.25, 4, GOLD, pos=(0, 6.02, 0), rot_deg=(0, 45, 0)),
        torus_xy(1.05, 0.12, 14, 6, GOLD, pos=(0, 4.6, 0), rot_deg=(90, 0, 0)),
    ])


def build_cryo_crystal_cluster() -> trimesh.Trimesh:
    specs = [
        (0.0, 0.0, 0.65, 3.6, (0, 0, 0), ICE_L),
        (0.85, 0.25, 0.48, 2.5, (8, 20, -22), ICE_M),
        (-0.78, 0.35, 0.44, 2.2, (-12, -15, 24), ICE_M),
        (0.22, -0.78, 0.40, 1.9, (22, 10, 8), SNOW),
        (-0.45, -0.55, 0.35, 1.5, (-20, 30, 16), ICE_L),
    ]
    parts = [ico(1.3, 1, SNOW, seed=11, jitter=0.12, pos=(0, 0.2, 0), scale=(1.2, 0.38, 1.1))]
    for x, z, r, h, rot, col in specs:
        parts.append(tapered_cyl_y(r, r * 0.72, h * 0.72, 6, col, pos=(x, h * 0.36, z), rot_deg=rot))
        parts.append(cone_y(r * 0.74, h * 0.42, 6, SNOW, pos=(x, h * 0.85, z), rot_deg=rot))
    return combine(parts)


def build_cryo_frosted_pine() -> trimesh.Trimesh:
    parts = [tapered_cyl_y(0.45, 0.25, 1.8, 7, BARK, pos=(0, 0.9, 0))]
    for i in range(4):
        y = 1.9 + i * 1.15
        r = 2.05 - i * 0.38
        parts.append(cone_y(r, 1.65, 8, PINE, pos=(0, y + 0.55, 0), rot_deg=(0, i * 22, 0)))
        parts.append(cone_y(r * 0.86, 0.55, 8, SNOW, pos=(0, y + 1.18, 0), rot_deg=(0, i * 22, 0)))
    return combine(parts)


def build_cryo_ice_arch() -> trimesh.Trimesh:
    parts = []
    for s in (-1, 1):
        parts.append(tapered_cyl_y(0.95, 0.65, 3.8, 6, ICE_M, pos=(s * 2.5, 1.9, 0), rot_deg=(0, 0, s * 10)))
    for i in range(5):
        a = math.pi * (0.15 + 0.70 * i / 4.0)
        parts.append(tapered_cyl_y(0.62, 0.54, 1.45, 6, ICE_L if i % 2 == 0 else SNOW, pos=(math.cos(a) * 2.4, 3.6 + math.sin(a) * 2.1, 0), rot_deg=(0, 0, math.degrees(a))))
    return combine(parts)


def build_cryo_research_dome() -> trimesh.Trimesh:
    s = ico(2.7, 2, SNOW, pos=(0, 1.6, 0), scale=(1.0, 0.72, 1.0))
    return combine([
        cyl_y(3.1, 0.65, 12, SLATE, pos=(0, 0.325, 0)),
        cyl_y(2.75, 1.2, 12, IVORY, pos=(0, 1.2, 0)),
        s,
        box(1.6, 1.5, 1.2, SLATE, pos=(0, 1.1, 2.55)),
        cyl_y(0.14, 1.5, 6, ICE_M, pos=(0.8, 3.9, 0)),
        ico(0.42, 1, TEAL, pos=(0.8, 4.75, 0), scale=(1.4, 0.5, 1.4)),
    ])


def build_verdant_canopy_tree() -> trimesh.Trimesh:
    parts = [
        tapered_cyl_y(0.75, 0.42, 3.4, 8, BARK, pos=(0, 1.7, 0)),
        tapered_cyl_y(0.28, 0.18, 1.6, 6, BARK, pos=(-0.75, 3.1, 0.2), rot_deg=(0, 0, 32)),
        tapered_cyl_y(0.28, 0.18, 1.6, 6, BARK, pos=(0.72, 3.2, -0.2), rot_deg=(0, 0, -28)),
        ico(1.75, 1, LEAF_D, seed=1, jitter=0.08, pos=(0, 4.1, 0), scale=(1.15, 0.85, 1.15)),
        ico(1.35, 1, LEAF_M, seed=2, jitter=0.08, pos=(-1.25, 3.7, 0.45)),
        ico(1.32, 1, LEAF_M, seed=3, jitter=0.08, pos=(1.2, 3.8, -0.4)),
        ico(1.25, 1, LEAF_L, seed=4, jitter=0.08, pos=(0.25, 4.95, 0.55)),
        ico(1.10, 1, LEAF_L, seed=5, jitter=0.08, pos=(-0.45, 4.75, -0.75)),
    ]
    return combine(parts)


def build_verdant_giant_mushroom() -> trimesh.Trimesh:
    parts = [
        tapered_cyl_y(0.76, 0.46, 2.9, 10, CREAM, pos=(0, 1.45, 0)),
        ico(2.25, 2, CORAL, pos=(0, 3.05, 0), scale=(1.12, 0.52, 1.12)),
    ]
    for a_deg in (0, 60, 120, 180, 240, 300):
        rad = math.radians(a_deg)
        parts.append(ico(0.42, 1, IVORY, pos=(math.cos(rad) * 1.48, 3.92, math.sin(rad) * 1.48), scale=(1.0, 0.42, 1.0)))
    parts.append(ico(0.48, 1, IVORY, pos=(0.15, 4.24, -0.10), scale=(1.0, 0.36, 1.0)))
    return combine(parts)


def build_verdant_arched_bridge() -> trimesh.Trimesh:
    parts = []
    n = 9
    for i in range(n):
        u = (i / (n - 1)) * 2.0 - 1.0
        z = u * 3.6
        y = 0.25 + (1.0 - u * u) * 1.25
        pitch = math.degrees(math.atan2(-2.0 * u * 1.25, 3.6))
        parts.append(box(3.1, 0.28, 0.94, WOOD if i % 2 == 0 else BARK, pos=(0, y, z), rot_deg=(pitch, 0, 0)))
        for s in (-1.48, 1.48):
            parts.append(box(0.24, 0.28, 0.98, STONE, pos=(s, y + 0.08, z), rot_deg=(pitch, 0, 0)))
            if i % 2 == 0:
                parts.append(box(0.24, 1.18, 0.24, STONE, pos=(s, y + 0.68, z)))
            if i < n - 1:
                u2 = ((i + 1) / (n - 1)) * 2.0 - 1.0
                z2 = u2 * 3.6
                y2 = 0.25 + (1.0 - u2 * u2) * 1.25
                rp = math.degrees(math.atan2(y2 - y, z2 - z))
                parts.append(box(0.16, 0.16, 0.96, WOOD, pos=(s, (y + y2) * 0.5 + 1.18, (z + z2) * 0.5), rot_deg=(-rp, 0, 0)))
    return combine(parts)


def build_verdant_ruin_arch() -> trimesh.Trimesh:
    return combine([
        box(1.3, 3.4, 1.2, STONE, pos=(-2.1, 1.7, 0)),
        box(1.3, 2.6, 1.2, STONE, pos=(2.1, 1.3, 0)),
        box(1.35, 1.0, 1.25, ROCK, pos=(2.05, 3.05, 0.05), rot_deg=(0, 6, -4)),
        box(5.6, 0.85, 1.3, STONE, pos=(-0.1, 3.85, 0), rot_deg=(0, 0, 2)),
        ico(0.75, 1, LEAF_M, seed=21, jitter=0.1, pos=(-1.6, 4.35, 0.2), scale=(1.4, 0.55, 0.9)),
        ico(0.62, 1, LEAF_L, seed=22, jitter=0.1, pos=(1.1, 4.28, -0.15), scale=(1.2, 0.5, 0.85)),
    ])


def build_void_crystal_spire() -> trimesh.Trimesh:
    return combine([
        ico(1.6, 1, BASALT, seed=31, jitter=0.16, pos=(0, 0.45, 0), scale=(1.1, 0.48, 1.1)),
        tapered_cyl_y(0.75, 0.32, 4.6, 6, VOID_D, pos=(0, 2.5, 0)),
        cone_y(0.35, 1.6, 6, VOID_L, pos=(0, 5.6, 0)),
        tapered_cyl_y(0.42, 0.18, 2.7, 6, VOID_M, pos=(1.05, 1.4, 0.3), rot_deg=(8, 0, -24)),
        tapered_cyl_y(0.38, 0.16, 2.4, 6, VOID_M, pos=(-0.95, 1.3, -0.35), rot_deg=(-10, 0, 22)),
    ])


def build_void_basalt_arch() -> trimesh.Trimesh:
    parts = [
        tapered_cyl_y(0.95, 0.62, 4.2, 6, BASALT, pos=(-2.4, 2.1, 0), rot_deg=(0, 0, -8)),
        tapered_cyl_y(0.95, 0.62, 4.2, 6, BASALT, pos=(2.4, 2.1, 0), rot_deg=(0, 0, 8)),
        box(5.4, 0.9, 1.1, BASALT, pos=(0, 4.45, 0)),
        ico(0.65, 1, VOID_L, pos=(0, 5.45, 0), scale=(0.65, 1.35, 0.65)),
    ]
    return combine(parts)


def build_void_twisted_tree() -> trimesh.Trimesh:
    parts = []
    for i in range(5):
        ang = i * 28.0
        parts.append(tapered_cyl_y(0.55 - i * 0.07, 0.46 - i * 0.07, 0.9, 6, BASALT, pos=(math.sin(math.radians(ang)) * 0.35, 0.45 + i * 0.82, math.cos(math.radians(ang)) * 0.25), rot_deg=(8, ang, -10)))
    for k, (px, py, pz, r, col) in enumerate([
        (0.0, 4.4, 0.0, 1.15, VOID_D),
        (-1.2, 3.9, 0.4, 0.85, VOID_M),
        (1.15, 4.1, -0.35, 0.82, VOID_M),
        (0.2, 5.2, 0.5, 0.68, VOID_L),
    ]):
        parts.append(ico(r, 1, col, seed=40 + k, jitter=0.14, pos=(px, py, pz)))
    return combine(parts)


def build_void_floating_island() -> trimesh.Trimesh:
    return combine([
        cone_y(2.8, 3.2, 7, BASALT, pos=(0, 1.6, 0), rot_deg=(180, 0, 0)),
        cyl_y(2.9, 0.55, 7, VOID_D, pos=(0, 3.35, 0)),
        tapered_cyl_y(0.4, 0.12, 1.6, 6, VOID_L, pos=(0.9, 4.3, 0.4), rot_deg=(0, 0, -12)),
        ico(0.65, 1, BASALT, seed=55, jitter=0.15, pos=(-1.1, 3.9, -0.5)),
    ])


def build_stylized_boulder_cluster() -> trimesh.Trimesh:
    return combine([
        ico(1.45, 1, ROCK, seed=71, jitter=0.14, pos=(0, 0.9, 0), scale=(1.2, 0.78, 1.05)),
        ico(0.95, 1, STONE, seed=72, jitter=0.15, pos=(1.35, 0.55, 0.45), scale=(1.1, 0.72, 0.95)),
        ico(0.72, 1, ROCK, seed=73, jitter=0.14, pos=(-1.05, 0.42, -0.55)),
    ])


def build_creature_habitat_nest() -> trimesh.Trimesh:
    parts = [cyl_y(2.5, 0.35, 12, LEAF_M, pos=(0, 0.175, 0))]
    for i in range(12):
        rad = (i / 12.0) * 2.0 * math.pi
        parts.append(ico(0.55, 1, STONE if i % 2 == 0 else ROCK, seed=80 + i, jitter=0.10, pos=(math.cos(rad) * 2.35, 0.42, math.sin(rad) * 2.35), scale=(1.1, 0.68, 0.95)))
    parts.append(ico(0.52, 1, GOLD, pos=(-0.45, 0.62, 0.2), scale=(0.82, 1.15, 0.82)))
    parts.append(ico(0.42, 1, TEAL, pos=(0.55, 0.54, -0.25), scale=(0.82, 1.15, 0.82)))
    return combine(parts)


ASSET_SPECS: list[tuple[str, str, str, Callable[[], trimesh.Trimesh]]] = [
    ("nexus_archway", "CentralNexus", "nexus_marble_tile_ALB.png", build_nexus_archway),
    ("nexus_fountain", "CentralNexus", "nexus_marble_tile_ALB.png", build_nexus_fountain),
    ("nexus_lamp_post", "CentralNexus", "nexus_marble_tile_ALB.png", build_nexus_lamp_post),
    ("nexus_park_bench", "CentralNexus", "nexus_marble_tile_ALB.png", build_nexus_park_bench),
    ("nexus_market_stall", "CentralNexus", "nexus_marble_tile_ALB.png", build_nexus_market_stall),
    ("nexus_portal_ring", "CentralNexus", "nexus_marble_tile_ALB.png", build_nexus_portal_ring),
    ("solar_pyramid_shrine", "SolarSpire", "solar_sandstone_carved_ALB.png", build_solar_pyramid_shrine),
    ("solar_palm_tree", "SolarSpire", "solar_sandstone_carved_ALB.png", build_solar_palm_tree),
    ("solar_sandstone_pillar", "SolarSpire", "solar_sandstone_carved_ALB.png", build_solar_sandstone_pillar),
    ("solar_sun_obelisk", "SolarSpire", "solar_sandstone_carved_ALB.png", build_solar_sun_obelisk),
    ("cryo_crystal_cluster", "CryoVault", "cryo_glacier_ice_ALB.png", build_cryo_crystal_cluster),
    ("cryo_frosted_pine", "CryoVault", "cryo_glacier_ice_ALB.png", build_cryo_frosted_pine),
    ("cryo_ice_arch", "CryoVault", "cryo_glacier_ice_ALB.png", build_cryo_ice_arch),
    ("cryo_research_dome", "CryoVault", "cryo_glacier_ice_ALB.png", build_cryo_research_dome),
    ("verdant_canopy_tree", "VerdantDome", "verdant_meadow_stone_ALB.png", build_verdant_canopy_tree),
    ("verdant_giant_mushroom", "VerdantDome", "verdant_meadow_stone_ALB.png", build_verdant_giant_mushroom),
    ("verdant_arched_bridge", "VerdantDome", "verdant_meadow_stone_ALB.png", build_verdant_arched_bridge),
    ("verdant_ruin_arch", "VerdantDome", "verdant_meadow_stone_ALB.png", build_verdant_ruin_arch),
    ("void_crystal_spire", "VoidCaldera", "void_obsidian_rune_ALB.png", build_void_crystal_spire),
    ("void_basalt_arch", "VoidCaldera", "void_obsidian_rune_ALB.png", build_void_basalt_arch),
    ("void_twisted_tree", "VoidCaldera", "void_obsidian_rune_ALB.png", build_void_twisted_tree),
    ("void_floating_island", "VoidCaldera", "void_obsidian_rune_ALB.png", build_void_floating_island),
    ("stylized_boulder_cluster", "Shared", "verdant_meadow_stone_ALB.png", build_stylized_boulder_cluster),
    ("creature_habitat_nest", "Shared", "verdant_meadow_stone_ALB.png", build_creature_habitat_nest),
]


# =============================================================================
# 3. Seamless Procedural 512x512 PBR Texture Generator (_ALB/_NOR/_RGH/_MTL)
# =============================================================================

def tileable_fbm(n: int, octaves: int, seed: int) -> np.ndarray:
    """Periodic (100% seamlessly tileable) fractional Brownian motion via FFT/cosine grids."""
    rng = np.random.default_rng(seed)
    acc = np.zeros((n, n), dtype=np.float32)
    amp = 1.0
    norm = 0.0
    y, x = np.mgrid[0:n, 0:n].astype(np.float32) / n
    for o in range(octaves):
        freq = 2 ** (o + 1)
        g = rng.random((freq, freq)).astype(np.float32)
        gx = (x * freq) % freq
        gy = (y * freq) % freq
        x0 = np.floor(gx).astype(np.int32)
        y0 = np.floor(gy).astype(np.int32)
        x1 = (x0 + 1) % freq
        y1 = (y0 + 1) % freq
        fx = gx - x0
        fy = gy - y0
        ux = fx * fx * (3.0 - 2.0 * fx)
        uy = fy * fy * (3.0 - 2.0 * fy)
        v00 = g[y0, x0]
        v10 = g[y0, x1]
        v01 = g[y1, x0]
        v11 = g[y1, x1]
        val = (v00 * (1 - ux) + v10 * ux) * (1 - uy) + (v01 * (1 - ux) + v11 * ux) * uy
        acc += val * amp
        norm += amp
        amp *= 0.5
    return acc / norm


def height_to_normal(h: np.ndarray, strength: float = 4.0) -> np.ndarray:
    """OpenGL-convention seamless tangent-space normal map (Roblox SurfaceAppearance standard)."""
    dx = (np.roll(h, -1, axis=1) - np.roll(h, 1, axis=1)) * strength
    dy = (np.roll(h, -1, axis=0) - np.roll(h, 1, axis=0)) * strength
    nx, ny, nz = -dx, dy, np.ones_like(h)
    inv = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz)
    rgb = np.stack([(nx * inv * 0.5 + 0.5), (ny * inv * 0.5 + 0.5), (nz * inv * 0.5 + 0.5)], axis=-1)
    return np.clip(rgb * 255.0, 0, 255).astype(np.uint8)


def save_png(arr: np.ndarray, path: Path) -> None:
    mode = "RGB" if arr.ndim == 3 else "L"
    Image.fromarray(arr, mode=mode).save(path, format="PNG", optimize=True, compress_level=9)


def generate_pbr_sets(size: int = 256) -> list[dict]:
    # 256x256 seamless stylized PBR maps stay super crisp on Roblox while keeping SourceKit compact (<64 MB)!
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32) / size
    sets_meta = []

    def emit(name: str, alb: np.ndarray, h: np.ndarray, rgh: np.ndarray, mtl: np.ndarray, n_str: float):
        nor = height_to_normal(h, n_str)
        paths = {
            "ALB": TEX_DIR / f"{name}_ALB.png",
            "NOR": TEX_DIR / f"{name}_NOR.png",
            "RGH": TEX_DIR / f"{name}_RGH.png",
            "MTL": TEX_DIR / f"{name}_MTL.png",
        }
        save_png(np.clip(alb, 0, 255).astype(np.uint8), paths["ALB"])
        save_png(nor, paths["NOR"])
        save_png(np.clip(rgh * 255, 0, 255).astype(np.uint8), paths["RGH"])
        save_png(np.clip(mtl * 255, 0, 255).astype(np.uint8), paths["MTL"])
        sets_meta.append({
            "id": name,
            "resolution": f"{size}x{size}",
            "seamless": True,
            "files": {k: str(v.relative_to(ROOT)) for k, v in paths.items()},
        })

    # 1) Nexus Marble Tile (ivory marble + subtle gold vein + beveled grout)
    n1 = tileable_fbm(size, 4, 101)
    gx = np.minimum((xx * 4) % 1.0, 1.0 - (xx * 4) % 1.0)
    gy = np.minimum((yy * 4) % 1.0, 1.0 - (yy * 4) % 1.0)
    grout = np.clip(np.minimum(gx, gy) / 0.045, 0.0, 1.0)
    vein = np.exp(-((np.sin((xx + yy) * math.pi * 4 + n1 * 3.2)) ** 2) * 28.0) * 0.28
    alb = np.stack([
        232 - (1 - grout) * 48 + vein * 14 + (n1 - 0.5) * 14,
        228 - (1 - grout) * 44 + vein * 2 + (n1 - 0.5) * 14,
        216 - (1 - grout) * 34 - vein * 26 + (n1 - 0.5) * 12,
    ], axis=-1)
    emit("nexus_marble_tile", alb, grout * 0.8 + n1 * 0.2, 0.24 + (1 - grout) * 0.55 + n1 * 0.1, vein * 0.85, 5.0)

    # 2) Solar Sandstone Carved (warm golden ashlar bricks + horizontal strata)
    n2 = tileable_fbm(size, 4, 202)
    row = np.floor(yy * 6) % 2
    bx = (xx * 3 + row * 0.5) % 1.0
    by = (yy * 6) % 1.0
    brick = np.clip(np.minimum(np.minimum(bx, 1 - bx), np.minimum(by, 1 - by) * 0.55) / 0.035, 0.0, 1.0)
    strata = np.sin(yy * math.pi * 24 + n2 * 2.5) * 0.5 + 0.5
    alb = np.stack([
        214 + strata * 22 + (n2 - 0.5) * 18 - (1 - brick) * 54,
        166 + strata * 20 + (n2 - 0.5) * 16 - (1 - brick) * 48,
        96 + strata * 14 + (n2 - 0.5) * 14 - (1 - brick) * 32,
    ], axis=-1)
    emit("solar_sandstone_carved", alb, brick * 0.72 + strata * 0.14 + n2 * 0.14, 0.68 + (1 - brick) * 0.22, np.zeros_like(n2), 6.0)

    # 3) Cryo Glacier Ice (faceted Voronoi-like shimmer + low roughness)
    n3 = tileable_fbm(size, 4, 303)
    facet = np.abs(np.sin(xx * math.pi * 6 + n3 * 4.0) * np.cos(yy * math.pi * 6 - n3 * 3.5))
    alb = np.stack([
        148 + facet * 78 + n3 * 22,
        208 + facet * 38 + n3 * 12,
        242 + facet * 12,
    ], axis=-1)
    emit("cryo_glacier_ice", alb, facet * 0.65 + n3 * 0.35, 0.14 + (1 - facet) * 0.28, np.full_like(n3, 0.08), 4.5)

    # 4) Verdant Meadow Stone (lush emerald moss around rounded stepping pebbles)
    n4 = tileable_fbm(size, 4, 404)
    st = np.sin(xx * math.pi * 8 + n4 * 1.4) * np.sin(yy * math.pi * 8 - n4 * 1.2)
    is_stone = np.clip((st - 0.18) * 3.2, 0.0, 1.0)
    alb = np.stack([
        72 * (1 - is_stone) + 178 * is_stone + (n4 - 0.5) * 20,
        168 * (1 - is_stone) + 184 * is_stone + (n4 - 0.5) * 22,
        86 * (1 - is_stone) + 168 * is_stone + (n4 - 0.5) * 16,
    ], axis=-1)
    emit("verdant_meadow_stone", alb, is_stone * 0.65 + n4 * 0.35, 0.82 - is_stone * 0.28, np.zeros_like(n4), 5.5)

    # 5) Void Obsidian Rune (dark carved basalt with luminous amethyst inlaid seams)
    n5 = tileable_fbm(size, 4, 505)
    grid = np.minimum(np.abs(np.sin(xx * math.pi * 6 + yy * math.pi * 3)), np.abs(np.sin(yy * math.pi * 6 - xx * math.pi * 3)))
    rune = np.exp(-(grid ** 2) * 140.0)
    alb = np.stack([
        52 + (n5 - 0.5) * 16 + rune * 148,
        40 + (n5 - 0.5) * 14 + rune * 54,
        78 + (n5 - 0.5) * 20 + rune * 162,
    ], axis=-1)
    emit("void_obsidian_rune", alb, (1 - rune) * 0.7 + n5 * 0.3, 0.42 - rune * 0.25 + n5 * 0.14, rune * 0.72, 6.0)

    return sets_meta


# =============================================================================
# 4. Portable Skeletal Keyframe Animation Data
# =============================================================================

def generate_animation_clips() -> Path:
    clips = {
        "schema": "ss27-creature-anim-v1",
        "license": "CC0-1.0 / First-Party Original",
        "fps": 30,
        "bones": ["Root", "Head", "WingL", "WingR", "LegFL", "LegFR", "LegBL", "LegBR", "Tail"],
        "clips": {
            "idle": {
                "duration": 2.0,
                "loop": True,
                "keyframes": [
                    {"t": 0.0, "Root": [0, 0.0, 0, 0, 0, 0], "Head": [2, -8, 0], "WingL": [0, 0, 6], "WingR": [0, 0, -6], "Tail": [0, -10, 0]},
                    {"t": 1.0, "Root": [0, 0.18, 0, 2, 0, 0], "Head": [-2, 10, 0], "WingL": [0, 0, -6], "WingR": [0, 0, 6], "Tail": [2, 10, 0]},
                    {"t": 2.0, "Root": [0, 0.0, 0, 0, 0, 0], "Head": [2, -8, 0], "WingL": [0, 0, 6], "WingR": [0, 0, -6], "Tail": [0, -10, 0]},
                ],
            },
            "walking": {
                "duration": 0.8,
                "loop": True,
                "keyframes": [
                    {"t": 0.0, "Root": [0, 0.0, 0, 4, 0, 2], "LegFL": [24, 0, 0], "LegBR": [24, 0, 0], "LegFR": [-24, 0, 0], "LegBL": [-24, 0, 0], "Tail": [0, 14, 0]},
                    {"t": 0.2, "Root": [0, 0.22, 0, 4, 0, 0], "LegFL": [0, 0, 0], "LegBR": [0, 0, 0], "LegFR": [0, 0, 0], "LegBL": [0, 0, 0], "Tail": [3, 0, 0]},
                    {"t": 0.4, "Root": [0, 0.0, 0, 4, 0, -2], "LegFL": [-24, 0, 0], "LegBR": [-24, 0, 0], "LegFR": [24, 0, 0], "LegBL": [24, 0, 0], "Tail": [0, -14, 0]},
                    {"t": 0.6, "Root": [0, 0.22, 0, 4, 0, 0], "LegFL": [0, 0, 0], "LegBR": [0, 0, 0], "LegFR": [0, 0, 0], "LegBL": [0, 0, 0], "Tail": [3, 0, 0]},
                    {"t": 0.8, "Root": [0, 0.0, 0, 4, 0, 2], "LegFL": [24, 0, 0], "LegBR": [24, 0, 0], "LegFR": [-24, 0, 0], "LegBL": [-24, 0, 0], "Tail": [0, 14, 0]},
                ],
            },
            "running": {
                "duration": 0.48,
                "loop": True,
                "keyframes": [
                    {"t": 0.0, "Root": [0, 0.0, 0, 10, 0, 4], "LegFL": [36, 0, 0], "LegBR": [36, 0, 0], "LegFR": [-36, 0, 0], "LegBL": [-36, 0, 0], "WingL": [0, 0, 28], "WingR": [0, 0, -28]},
                    {"t": 0.24, "Root": [0, 0.42, 0, 6, 0, -4], "LegFL": [-36, 0, 0], "LegBR": [-36, 0, 0], "LegFR": [36, 0, 0], "LegBL": [36, 0, 0], "WingL": [0, 0, -28], "WingR": [0, 0, 28]},
                    {"t": 0.48, "Root": [0, 0.0, 0, 10, 0, 4], "LegFL": [36, 0, 0], "LegBR": [36, 0, 0], "LegFR": [-36, 0, 0], "LegBL": [-36, 0, 0], "WingL": [0, 0, 28], "WingR": [0, 0, -28]},
                ],
            },
            "flying": {
                "duration": 0.9,
                "loop": True,
                "keyframes": [
                    {"t": 0.0, "Root": [0, 0.4, 0, 5, 0, 0], "WingL": [0, 0, 32], "WingR": [0, 0, -32], "Tail": [-6, 0, 0]},
                    {"t": 0.45, "Root": [0, 1.05, 0, -4, 0, 0], "WingL": [0, 0, -28], "WingR": [0, 0, 28], "Tail": [8, 0, 0]},
                    {"t": 0.9, "Root": [0, 0.4, 0, 5, 0, 0], "WingL": [0, 0, 32], "WingR": [0, 0, -32], "Tail": [-6, 0, 0]},
                ],
            },
            "following": {
                "duration": 0.6,
                "loop": True,
                "keyframes": [
                    {"t": 0.0, "Root": [0, 0.1, 0, 7, 0, 3], "WingL": [0, 0, 24], "WingR": [0, 0, -24], "Tail": [4, 18, 0]},
                    {"t": 0.3, "Root": [0, 0.38, 0, 7, 0, -3], "WingL": [0, 0, -22], "WingR": [0, 0, 22], "Tail": [4, -18, 0]},
                    {"t": 0.6, "Root": [0, 0.1, 0, 7, 0, 3], "WingL": [0, 0, 24], "WingR": [0, 0, -24], "Tail": [4, 18, 0]},
                ],
            },
            "celebration": {
                "duration": 1.0,
                "loop": False,
                "keyframes": [
                    {"t": 0.0, "Root": [0, 0.0, 0, 0, 0, 0], "Head": [0, 0, 0]},
                    {"t": 0.45, "Root": [0, 0.95, 0, -10, 180, 0], "Head": [-12, 0, 0]},
                    {"t": 1.0, "Root": [0, 0.0, 0, 0, 360, 0], "Head": [0, 0, 0]},
                ],
            },
            "sleeping": {
                "duration": 3.0,
                "loop": True,
                "keyframes": [
                    {"t": 0.0, "Root": [0, -0.22, 0, 10, 0, 2], "Head": [18, 8, 6]},
                    {"t": 1.5, "Root": [0, -0.14, 0, 12, 0, -2], "Head": [20, 6, 8]},
                    {"t": 3.0, "Root": [0, -0.22, 0, 10, 0, 2], "Head": [18, 8, 6]},
                ],
            },
        },
    }
    out = ANIM_DIR / "creature_keyframe_clips.json"
    out.write_text(json.dumps(clips, indent=2) + "\n", encoding="utf-8")
    return out


# =============================================================================
# 5. Real Software-Shaded 3D Inspection Renderer (Painter's algorithm on actual tris)
# =============================================================================

def render_mesh_tile(mesh: trimesh.Trimesh, w: int, h: int, bg_top=(224, 240, 254), bg_bot=(196, 222, 244)) -> Image.Image:
    # Subtle sky gradient background
    grad = np.linspace(0.0, 1.0, h, dtype=np.float32)[:, None, None]
    bg = (np.array(bg_top, dtype=np.float32) * (1 - grad) + np.array(bg_bot, dtype=np.float32) * grad).astype(np.uint8)
    img = Image.fromarray(np.broadcast_to(bg, (h, w, 3)).copy(), mode="RGB")
    draw = ImageDraw.Draw(img)

    v = mesh.vertices.copy()
    center = (mesh.bounds[0] + mesh.bounds[1]) * 0.5
    span = float(np.max(mesh.bounds[1] - mesh.bounds[0]))
    v = (v - center) / max(span, 1e-4)

    # Isometric-ish 3/4 view (yaw 35 deg, pitch 24 deg)
    ry = math.radians(35.0)
    rx = math.radians(24.0)
    cy, sy = math.cos(ry), math.sin(ry)
    cx, sx = math.cos(rx), math.sin(rx)
    x1 = v[:, 0] * cy + v[:, 2] * sy
    z1 = -v[:, 0] * sy + v[:, 2] * cy
    y2 = v[:, 1] * cx - z1 * sx
    z2 = v[:, 1] * sx + z1 * cx

    scale = min(w, h) * 0.72
    px = w * 0.5 + x1 * scale
    py = h * 0.53 - y2 * scale

    tris = mesh.faces
    p0 = np.stack([x1[tris[:, 0]], y2[tris[:, 0]], z2[tris[:, 0]]], axis=1)
    p1 = np.stack([x1[tris[:, 1]], y2[tris[:, 1]], z2[tris[:, 1]]], axis=1)
    p2 = np.stack([x1[tris[:, 2]], y2[tris[:, 2]], z2[tris[:, 2]]], axis=1)
    fn = np.cross(p1 - p0, p2 - p0)
    fn_len = np.linalg.norm(fn, axis=1, keepdims=True)
    fn = fn / np.maximum(fn_len, 1e-6)

    light = np.array([0.45, 0.78, 0.44], dtype=np.float64)
    light /= np.linalg.norm(light)
    ndotl = np.clip(fn @ light, 0.0, 1.0)
    shade = 0.42 + 0.58 * ndotl

    depths = (z2[tris[:, 0]] + z2[tris[:, 1]] + z2[tris[:, 2]]) / 3.0
    order = np.argsort(depths)

    vcols = mesh.visual.vertex_colors[:, :3].astype(np.float64)
    for fi in order:
        if fn[fi, 2] < -0.05:
            continue
        i0, i1, i2 = tris[fi]
        base = (vcols[i0] + vcols[i1] + vcols[i2]) / 3.0
        c = np.clip(base * shade[fi], 0, 255).astype(np.int32)
        draw.polygon(
            [(float(px[i0]), float(py[i0])), (float(px[i1]), float(py[i1])), (float(px[i2]), float(py[i2]))],
            fill=(int(c[0]), int(c[1]), int(c[2])),
        )
    return img


def main() -> int:
    for d in (MESH_DIR, TEX_DIR, ANIM_DIR, PREV_DIR):
        d.mkdir(parents=True, exist_ok=True)

    tex_meta = generate_pbr_sets(size=256)
    anim_path = generate_animation_clips()

    mesh_records = []
    built_meshes: list[tuple[str, str, trimesh.Trimesh]] = []
    total_tris = 0
    total_verts = 0

    for asset_id, biome, alb_tex, builder in ASSET_SPECS:
        m = builder()
        assert np.isfinite(m.vertices).all(), f"NaN vertices in {asset_id}"
        assert len(m.faces) > 0, f"Empty mesh {asset_id}"

        glb_path = MESH_DIR / f"{asset_id}.glb"
        obj_path = MESH_DIR / f"{asset_id}.obj"
        m.export(glb_path)
        write_obj_with_uv_and_mtl(m, obj_path, f"{asset_id}.mtl", alb_tex)

        glb_sha = hashlib.sha256(glb_path.read_bytes()).hexdigest()
        bmin, bmax = m.bounds[0].tolist(), m.bounds[1].tolist()
        dims = [round(bmax[k] - bmin[k], 3) for k in range(3)]
        n_v, n_f = int(len(m.vertices)), int(len(m.faces))
        total_verts += n_v
        total_tris += n_f

        mesh_records.append({
            "id": asset_id,
            "biome": biome,
            "vertices": n_v,
            "triangles": n_f,
            "dimensions_studs_ref": dims,
            "watertight": bool(m.is_watertight),
            "license": "CC0-1.0 / First-Party Original",
            "glb": str(glb_path.relative_to(ROOT)),
            "glb_bytes": glb_path.stat().st_size,
            "glb_sha256": glb_sha,
            "obj": str(obj_path.relative_to(ROOT)),
            "mtl": str(obj_path.with_suffix(".mtl").relative_to(ROOT)),
            "pbr_albedo": f"assets/3d_kit/textures/{alb_tex}",
        })
        built_meshes.append((asset_id, biome, m))

    # Render real offline 3D contact sheet (6 x 4 grid = all 24 generated meshes!)
    cols, rows = 6, 4
    tw, th = 220, 200
    header_h = 56
    sheet = Image.new("RGB", (cols * tw, header_h + rows * th), (24, 34, 54))
    sd = ImageDraw.Draw(sheet)
    try:
        f_title = ImageFont.truetype(FONT_BOLD, 20)
        f_sub = ImageFont.truetype(FONT_PATH, 12)
        f_lbl = ImageFont.truetype(FONT_BOLD, 11)
    except Exception:
        f_title = f_sub = f_lbl = ImageFont.load_default()

    sd.text((16, 10), "STEAL & SURVIVE 2027 (v3.0.0-rc3) — 24 Original Modular 3D Assets (trimesh GLB + OBJ)", fill=(246, 250, 255), font=f_title)
    sd.text((16, 34), f"OFFLINE 3D MESH SOFTWARE PREVIEW (NOT a Roblox Studio render)  |  Total: {total_tris:,} tris, {total_verts:,} verts  |  CC0 / First-Party", fill=(168, 208, 244), font=f_sub)

    biome_bg = {
        "CentralNexus": ((226, 242, 255), (198, 224, 244)),
        "SolarSpire": ((255, 242, 214), (244, 216, 168)),
        "CryoVault": ((226, 246, 255), (186, 224, 246)),
        "VerdantDome": ((220, 248, 228), (182, 228, 196)),
        "VoidCaldera": ((226, 214, 248), (188, 170, 226)),
        "Shared": ((236, 242, 246), (208, 218, 226)),
    }
    for idx, (asset_id, biome, m) in enumerate(built_meshes):
        r, c = divmod(idx, cols)
        bt, bb = biome_bg.get(biome, biome_bg["Shared"])
        tile = render_mesh_tile(m, tw - 6, th - 26, bt, bb)
        x0, y0 = c * tw + 3, header_h + r * th + 3
        sheet.paste(tile, (x0, y0))
        sd.rectangle([x0, y0 + th - 26, x0 + tw - 6, y0 + th - 4], fill=(28, 38, 60))
        sd.text((x0 + 6, y0 + th - 22), f"{asset_id} ({len(m.faces)}t)", fill=(236, 244, 255), font=f_lbl)

    kit_prev = PREV_DIR / "modular_kit_overview.png"
    sheet.save(kit_prev, format="PNG", optimize=True, compress_level=9)

    # Render PBR materials sheet (5 rows x 4 maps: ALB, NOR, RGH, MTL)
    pw = 150
    psheet = Image.new("RGB", (4 * pw + 210, 48 + 5 * (pw + 8)), (22, 30, 46))
    pd = ImageDraw.Draw(psheet)
    pd.text((14, 10), "5 Seamless Procedural PBR Sets — Roblox SurfaceAppearance (_ALB / _NOR / _RGH / _MTL)", fill=(246, 250, 255), font=f_lbl)
    for ci, ch_name in enumerate(("ALBEDO (_ALB)", "NORMAL (_NOR)", "ROUGHNESS (_RGH)", "METALNESS (_MTL)")):
        pd.text((208 + ci * pw + 10, 30), ch_name, fill=(168, 212, 248), font=f_lbl)
    for ri, meta in enumerate(tex_meta):
        y0 = 48 + ri * (pw + 8)
        pd.text((14, y0 + pw // 2 - 8), meta["id"], fill=(240, 246, 255), font=f_lbl)
        for ci, key in enumerate(("ALB", "NOR", "RGH", "MTL")):
            im = Image.open(ROOT / meta["files"][key]).convert("RGB").resize((pw - 8, pw - 8))
            psheet.paste(im, (206 + ci * pw, y0))
    pbr_prev = PREV_DIR / "pbr_materials_sheet.png"
    psheet.save(pbr_prev, format="PNG", optimize=True, compress_level=9)

    manifest = {
        "schema": "ss27-3d-kit-v1",
        "version": "3.0.0-rc3",
        "generator": "scripts/generate-3d-assets.py (trimesh + numpy + Pillow)",
        "license": "CC0-1.0 / First-Party Original",
        "total_meshes": len(mesh_records),
        "total_vertices": total_verts,
        "total_triangles": total_tris,
        "total_pbr_sets": len(tex_meta),
        "total_pbr_textures": len(tex_meta) * 4,
        "roblox_import_note": "Import .glb files directly via Roblox Studio Home -> Import 3D, or run scripts/blender_export_fbx.py in free Blender 4.x for .blend/.fbx.",
        "meshes": mesh_records,
        "pbr_sets": tex_meta,
        "animations": str(anim_path.relative_to(ROOT)),
        "previews": [str(kit_prev.relative_to(ROOT)), str(pbr_prev.relative_to(ROOT))],
    }
    (KIT_DIR / "kit-manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")

    total_bytes = sum(p.stat().st_size for p in KIT_DIR.rglob("*") if p.is_file())
    print(
        f"[generate-3d-assets] Generated {len(mesh_records)} modular meshes (GLB+OBJ+MTL, {total_tris:,} tris, {total_verts:,} verts), "
        f"{len(tex_meta)*4} seamless PBR PNGs, 7 keyframe anim clips & 2 software previews -> {total_bytes/1024:.1f} KB total."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
