#!/usr/bin/env python3
"""
generate-flagship-creatures.py
STEAL & SURVIVE 2027 (v3.0.0-rc3.1 — COMPLETE VISUAL PROTOTYPE)

Generates 10 original, stylized, low-poly, UV-mapped flagship creature 3D models
using trimesh (MIT) + numpy (BSD) + Pillow (HPND) — CHF 0, CC0-1.0 / first-party.

The 10 flagship species match the exact first 10 IDs in src/shared/Config/Creatures.luau:
  1. volt_pup     (Voltpup     — Common,   Nexus,       fox)
  2. moss_hopper  (Mosshopper  — Common,   VerdantDome, beetle)
  3. pebble_core  (Pebblecore  — Common,   SolarSpire,  geode)
  4. glow_fin     (Glowfin     — Uncommon, CryoVault,   koi)
  5. spark_owl    (Sparkowl    — Uncommon, Nexus,       owl)
  6. frost_mite   (Frostmite   — Uncommon, CryoVault,   crab)
  7. amber_lynx   (Amberlynx   — Rare,     SolarSpire,  fox)
  8. vine_drake   (Vinedrake   — Rare,     VerdantDome, dragon)
  9. prism_jelly  (Prismjelly  — Rare,     CryoVault,   jelly)
 10. prism_fox    (Prismfox    — Epic,     CryoVault,   fox)

Outputs:
  • assets/3d_kit/creatures/<id>.glb  (Binary glTF 2.0 — direct Roblox Studio 3D Import!)
  • assets/3d_kit/creatures/<id>.obj  (Wavefront OBJ with triplanar UVs & normals)
  • assets/3d_kit/creatures/<id>.mtl  (Companion material definitions)
  • assets/3d_kit/creatures-manifest.json
  • assets/3d_kit/previews/flagship_10_creatures_overview.png (Offline software preview)
"""

from __future__ import annotations

import hashlib
import importlib.util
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
CREATURE_DIR = KIT_DIR / "creatures"
PREV_DIR = KIT_DIR / "previews"

# Reuse clean trimesh helpers & software renderer from generate-3d-assets.py
_spec = importlib.util.spec_from_file_location("g3d", ROOT / "scripts" / "generate-3d-assets.py")
assert _spec and _spec.loader
g3d = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(g3d)

ico = g3d.ico
box = g3d.box
cyl_y = g3d.cyl_y
tapered_cyl_y = g3d.tapered_cyl_y
cone_y = g3d.cone_y
combine = g3d.combine

WHITE = (252, 253, 255)
DARK_EYE = (18, 24, 42)
BLUSH = (255, 148, 178)
CREAM = (248, 242, 224)
GOLD = (255, 212, 68)


def add_expressive_eyes(
    parts: list[trimesh.Trimesh],
    cx: float,
    cy: float,
    cz: float,
    spacing: float,
    r: float,
    iris_col: tuple[int, int, int],
    blush_col: tuple[int, int, int] = BLUSH,
) -> None:
    """Rounded layered cartoon eyes (sclera rim + vivid iris + dark pupil + twin catchlights + blush)."""
    for s in (-1, 1):
        ex = cx + s * spacing
        parts.append(ico(r * 1.12, 1, DARK_EYE, pos=(ex, cy, cz), scale=(1.0, 1.12, 0.34)))
        parts.append(ico(r * 0.88, 1, iris_col, pos=(ex, cy - r * 0.02, cz + r * 0.28), scale=(0.94, 1.04, 0.28)))
        parts.append(ico(r * 0.50, 1, DARK_EYE, pos=(ex, cy, cz + r * 0.50), scale=(0.88, 0.98, 0.22)))
        parts.append(ico(r * 0.24, 1, WHITE, pos=(ex + s * r * 0.14 + r * 0.10, cy + r * 0.24, cz + r * 0.68), scale=(1.0, 1.0, 0.35)))
        parts.append(ico(r * 0.12, 1, WHITE, pos=(ex - r * 0.16, cy - r * 0.20, cz + r * 0.66), scale=(1.0, 1.0, 0.35)))
        parts.append(ico(r * 0.44, 1, blush_col, pos=(ex + s * r * 0.96, cy - r * 0.72, cz - r * 0.04), scale=(1.35, 0.62, 0.32)))


def build_fox_base(
    prim: tuple[int, int, int],
    sec: tuple[int, int, int],
    acc: tuple[int, int, int],
    belly: tuple[int, int, int],
    iris: tuple[int, int, int],
    tail_count: int = 1,
    has_mane: bool = False,
    crown_mode: str = "bolt",
) -> trimesh.Trimesh:
    parts = [
        # Chubby rounded torso + soft belly patch
        ico(0.95, 2, prim, pos=(0, 1.05, -0.15), scale=(0.98, 0.86, 1.24)),
        ico(0.76, 1, belly, pos=(0, 0.94, 0.22), scale=(0.88, 0.76, 0.92)),
        # Expressive oversized stylized head (Adopt Me / Pet Sim 99 silhouette ratio!)
        ico(0.92, 2, prim, pos=(0, 1.92, 0.68), scale=(1.08, 0.94, 1.0)),
        # Soft muzzle + cute button nose
        ico(0.38, 1, belly, pos=(0, 1.72, 1.48), scale=(1.15, 0.72, 0.78)),
        ico(0.14, 1, DARK_EYE, pos=(0, 1.82, 1.76), scale=(1.2, 0.75, 0.75)),
    ]
    # 4 plump stubby paws
    for sx in (-0.50, 0.50):
        for sz in (-0.78, 0.48):
            parts.append(tapered_cyl_y(0.24, 0.20, 0.76, 8, sec, pos=(sx, 0.42, sz)))
            parts.append(ico(0.24, 1, belly, pos=(sx, 0.14, sz + 0.10), scale=(1.0, 0.62, 1.18)))
    # Tall sculpted twin ears with bright inner triangles
    for s in (-1, 1):
        parts.append(cone_y(0.36, 0.95, 6, prim, pos=(s * 0.56, 2.72, 0.58), rot_deg=(10, 0, -s * 22)))
        parts.append(cone_y(0.22, 0.64, 6, acc, pos=(s * 0.56, 2.66, 0.69), rot_deg=(12, 0, -s * 22)))
    # Fluffy collar / mane
    if has_mane:
        for k in range(6):
            a = math.radians(k * 60)
            parts.append(ico(0.34, 1, belly, pos=(math.cos(a) * 0.62, 1.48, 0.48 + math.sin(a) * 0.48)))
    else:
        parts.append(ico(0.68, 1, acc, pos=(0, 1.44, 0.45), scale=(1.12, 0.36, 1.05)))
        parts.append(ico(0.18, 1, GOLD, pos=(0, 1.32, 1.14)))
    # Crown / forehead ornament
    if crown_mode == "bolt":
        parts.append(cone_y(0.18, 0.52, 4, acc, pos=(0, 2.78, 0.96), rot_deg=(24, 45, 0)))
    elif crown_mode == "sun":
        parts.append(ico(0.24, 1, GOLD, pos=(0, 2.48, 1.42), scale=(1.0, 1.0, 0.45)))
    elif crown_mode == "tiara":
        for ox, oy, r in ((-0.32, 2.72, 0.18), (0, 2.94, 0.24), (0.32, 2.72, 0.18)):
            parts.append(cone_y(r, r * 2.6, 5, WHITE, pos=(ox, oy, 0.95), rot_deg=(14, 0, -ox * 25)))
    # Fluffy multi-puff tail(s)
    if tail_count == 1:
        parts.append(ico(0.54, 1, prim, pos=(0, 1.42, -1.32), scale=(0.82, 0.95, 1.25)))
        parts.append(ico(0.46, 1, acc, pos=(0, 1.88, -1.86), scale=(0.85, 1.08, 1.15)))
    else:
        for ang in (-34, 0, 34):
            rad = math.radians(ang)
            tx = math.sin(rad) * 1.15
            tz = -1.25 - math.cos(rad) * 0.55
            parts.append(ico(0.46, 1, prim, pos=(tx * 0.72, 1.48, tz + 0.32), scale=(0.75, 0.95, 1.25)))
            parts.append(ico(0.42, 1, WHITE, pos=(tx * 1.15, 2.02, tz - 0.18), scale=(0.72, 1.15, 1.05)))
    add_expressive_eyes(parts, 0.0, 2.00, 1.48, 0.36, 0.21, iris)
    return combine(parts)


def build_volt_pup() -> trimesh.Trimesh:
    return build_fox_base((34, 212, 238), (28, 52, 88), (255, 212, 64), CREAM, (255, 216, 68), tail_count=1, crown_mode="bolt")


def build_amber_lynx() -> trimesh.Trimesh:
    return build_fox_base((255, 172, 48), (168, 92, 28), (255, 242, 142), CREAM, (68, 186, 236), tail_count=1, has_mane=True, crown_mode="sun")


def build_prism_fox() -> trimesh.Trimesh:
    return build_fox_base((120, 238, 255), (68, 146, 212), WHITE, (232, 248, 255), (214, 132, 255), tail_count=3, has_mane=True, crown_mode="tiara")


def build_moss_hopper() -> trimesh.Trimesh:
    prim, sec, acc = (62, 218, 128), (32, 98, 64), (188, 255, 110)
    parts = [
        ico(1.12, 2, sec, pos=(0, 0.92, -0.05), scale=(1.08, 0.78, 1.24)),
        # Twin glossy rounded leaf-shell wing halves (lifted cleanly above dark body shell)
        ico(0.86, 1, prim, pos=(-0.48, 1.38, -0.18), rot_deg=(8, -10, 18), scale=(0.78, 0.72, 1.28)),
        ico(0.86, 1, prim, pos=(0.48, 1.38, -0.18), rot_deg=(8, 10, -18), scale=(0.78, 0.72, 1.28)),
        # Dewdrop pearl spots on shell
        ico(0.20, 1, acc, pos=(-0.58, 1.72, -0.35)),
        ico(0.20, 1, acc, pos=(0.58, 1.72, -0.35)),
        ico(0.15, 1, WHITE, pos=(-0.48, 1.62, 0.28)),
        ico(0.15, 1, WHITE, pos=(0.48, 1.62, 0.28)),
        # Cute round head + forehead sprout bud
        ico(0.72, 2, prim, pos=(0, 1.02, 1.05), scale=(1.12, 0.88, 0.92)),
        tapered_cyl_y(0.08, 0.06, 0.55, 6, sec, pos=(0, 1.82, 1.02)),
        ico(0.26, 1, acc, pos=(-0.22, 2.08, 1.02), rot_deg=(0, 0, 28), scale=(1.35, 0.45, 0.78)),
        ico(0.26, 1, acc, pos=(0.22, 2.08, 1.02), rot_deg=(0, 0, -28), scale=(1.35, 0.45, 0.78)),
    ]
    for s in (-1, 1):
        # Antennae with glowing orbs
        parts.append(tapered_cyl_y(0.06, 0.04, 0.58, 6, sec, pos=(s * 0.34, 1.74, 1.32), rot_deg=(28, 0, -s * 18)))
        parts.append(ico(0.14, 1, acc, pos=(s * 0.44, 2.02, 1.50)))
        for z in (-0.62, 0.0, 0.58):
            parts.append(ico(0.24, 1, sec, pos=(s * 1.05, 0.34, z), scale=(1.2, 0.72, 0.85)))
    add_expressive_eyes(parts, 0.0, 1.12, 1.62, 0.32, 0.19, (255, 224, 88))
    return combine(parts)


def build_pebble_core() -> trimesh.Trimesh:
    prim, sec, acc = (148, 168, 192), (76, 88, 112), (255, 178, 72)
    parts = [
        ico(1.18, 1, prim, seed=101, jitter=0.07, pos=(0, 1.48, 0), scale=(1.08, 0.98, 1.02)),
        # Carved dark basalt belly band
        cyl_y(1.06, 0.32, 10, sec, pos=(0, 1.05, 0)),
        # Golden crystal crown sprouting from top
        cone_y(0.36, 1.15, 6, acc, pos=(0, 2.86, 0)),
        cone_y(0.26, 0.82, 6, GOLD, pos=(-0.48, 2.62, 0.12), rot_deg=(8, 0, 24)),
        cone_y(0.26, 0.82, 6, GOLD, pos=(0.48, 2.62, -0.08), rot_deg=(-6, 0, -24)),
        # Orbiting floating pebble mittens
        ico(0.36, 1, sec, seed=102, jitter=0.08, pos=(-1.55, 1.32, 0.25)),
        ico(0.36, 1, sec, seed=103, jitter=0.08, pos=(1.55, 1.32, 0.25)),
        ico(0.22, 1, acc, pos=(-1.55, 1.62, 0.25)),
        ico(0.22, 1, acc, pos=(1.55, 1.62, 0.25)),
        # Stubby little rock feet
        ico(0.36, 1, sec, pos=(-0.48, 0.26, 0.15), scale=(1.05, 0.65, 1.2)),
        ico(0.36, 1, sec, pos=(0.48, 0.26, 0.15), scale=(1.05, 0.65, 1.2)),
    ]
    add_expressive_eyes(parts, 0.0, 1.62, 1.08, 0.38, 0.22, acc)
    return combine(parts)


def build_glow_fin() -> trimesh.Trimesh:
    prim, sec, acc = (64, 232, 255), (34, 128, 186), (255, 128, 212)
    parts = [
        ico(0.96, 2, prim, pos=(0, 1.25, 0.22), scale=(0.86, 0.92, 1.48)),
        ico(0.76, 1, WHITE, pos=(0, 0.98, 0.42), scale=(0.78, 0.66, 1.25)),
        # Koi spotted crown patch
        ico(0.46, 1, acc, pos=(0, 1.98, 0.62), scale=(1.0, 0.45, 1.0)),
        # Flowing dorsal fin crest
        ico(0.55, 1, acc, pos=(0, 2.18, -0.22), scale=(0.24, 0.92, 1.35)),
        # Ribbon pectoral fins
        ico(0.68, 1, acc, pos=(-0.98, 1.12, 0.45), rot_deg=(0, 22, -26), scale=(1.25, 0.22, 0.72)),
        ico(0.68, 1, acc, pos=(0.98, 1.12, 0.45), rot_deg=(0, -22, 26), scale=(1.25, 0.22, 0.72)),
        # Twin graceful fan tail lobes
        ico(0.78, 1, acc, pos=(-0.32, 1.56, -1.55), rot_deg=(24, -18, 0), scale=(0.30, 1.15, 1.25)),
        ico(0.78, 1, sec, pos=(0.32, 0.98, -1.55), rot_deg=(-22, 18, 0), scale=(0.30, 1.05, 1.22)),
        # Cute whiskers & pearl bubble crown
        ico(0.16, 1, WHITE, pos=(-0.48, 1.02, 1.56), scale=(1.9, 0.35, 0.35)),
        ico(0.16, 1, WHITE, pos=(0.48, 1.02, 1.56), scale=(1.9, 0.35, 0.35)),
        ico(0.20, 1, (218, 248, 255), pos=(0.55, 2.52, 0.35)),
        ico(0.14, 1, (218, 248, 255), pos=(-0.42, 2.72, 0.15)),
    ]
    add_expressive_eyes(parts, 0.0, 1.36, 1.42, 0.38, 0.20, (255, 148, 222))
    return combine(parts)


def build_spark_owl() -> trimesh.Trimesh:
    prim, sec, acc = (126, 172, 255), (54, 78, 142), (255, 224, 96)
    parts = [
        # Plump round storybook owl body
        ico(1.16, 2, prim, pos=(0, 1.42, 0), scale=(1.02, 1.14, 0.98)),
        ico(0.86, 1, CREAM, pos=(0, 1.14, 0.58), scale=(0.88, 0.90, 0.68)),
        # Curved golden beak
        cone_y(0.24, 0.46, 5, acc, pos=(0, 1.62, 1.16), rot_deg=(98, 0, 0)),
        # Tail fan behind
        ico(0.56, 1, sec, pos=(0, 0.72, -1.05), rot_deg=(-28, 0, 0), scale=(1.1, 0.26, 0.95)),
    ]
    for s in (-1, 1):
        # Expressive ear tufts + feathered wings + tiny golden feet
        parts.append(cone_y(0.30, 0.78, 5, acc, pos=(s * 0.68, 2.58, 0.15), rot_deg=(8, 0, -s * 28)))
        parts.append(ico(0.76, 1, sec, pos=(s * 1.14, 1.36, -0.05), rot_deg=(0, 0, -s * 18), scale=(0.42, 1.15, 0.85)))
        parts.append(ico(0.32, 1, acc, pos=(s * 0.44, 0.18, 0.28), scale=(0.92, 0.48, 1.25)))
        # Golden facial spectacle ring frame
        parts.append(ico(0.34, 1, CREAM, pos=(s * 0.40, 1.84, 0.92), scale=(1.1, 1.1, 0.35)))
    add_expressive_eyes(parts, 0.0, 1.84, 1.02, 0.40, 0.22, acc)
    return combine(parts)


def build_frost_mite() -> trimesh.Trimesh:
    prim, sec, acc = (148, 240, 255), (72, 152, 204), (236, 250, 255)
    parts = [
        ico(1.18, 2, prim, pos=(0, 0.96, 0), scale=(1.22, 0.78, 1.04)),
        ico(0.96, 1, acc, pos=(0, 1.56, -0.06), scale=(1.10, 0.54, 0.94)),
        # Faceted icicle brow spines
        cone_y(0.22, 0.76, 6, acc, pos=(0, 2.18, -0.10)),
        cone_y(0.18, 0.58, 6, prim, pos=(-0.44, 1.98, 0.05), rot_deg=(0, 0, 22)),
        cone_y(0.18, 0.58, 6, prim, pos=(0.44, 1.98, 0.05), rot_deg=(0, 0, -22)),
    ]
    for s in (-1, 1):
        # Oversized rounded mitten claws!
        parts.append(ico(0.56, 1, sec, pos=(s * 1.48, 0.92, 0.86), scale=(0.95, 0.82, 1.18)))
        parts.append(ico(0.32, 1, acc, pos=(s * 1.32, 1.06, 1.22)))
        for z in (-0.52, 0.0, 0.48):
            parts.append(tapered_cyl_y(0.14, 0.08, 0.62, 6, sec, pos=(s * 1.32, 0.36, z), rot_deg=(0, 0, s * 28)))
    add_expressive_eyes(parts, 0.0, 1.06, 1.12, 0.42, 0.21, (54, 186, 246))
    return combine(parts)


def build_vine_drake() -> trimesh.Trimesh:
    prim, sec, acc = (38, 224, 142), (24, 118, 82), (168, 255, 198)
    parts = [
        # Cute baby dragon torso + cream belly plates
        ico(0.98, 2, prim, pos=(0, 1.18, -0.10), scale=(0.94, 0.96, 1.24)),
        ico(0.74, 1, CREAM, pos=(0, 1.05, 0.28), scale=(0.82, 0.86, 0.85)),
        # Head + rounded dragon snout
        ico(0.86, 2, prim, pos=(0, 2.18, 0.62), scale=(1.02, 0.92, 1.06)),
        ico(0.46, 1, prim, pos=(0, 1.98, 1.44), scale=(1.12, 0.68, 0.90)),
        ico(0.10, 1, sec, pos=(-0.18, 2.12, 1.82)),
        ico(0.10, 1, sec, pos=(0.18, 2.12, 1.82)),
        # Sweeping segmented tail + blossom bud tip
        ico(0.46, 1, prim, pos=(0, 0.92, -1.28), scale=(0.82, 0.82, 1.25)),
        ico(0.34, 1, sec, pos=(0, 1.24, -1.96), scale=(0.75, 0.78, 1.25)),
        ico(0.42, 1, (255, 138, 178), pos=(0, 1.62, -2.42)),
    ]
    for s in (-1, 1):
        # Curved cream horns
        parts.append(cone_y(0.22, 0.82, 6, CREAM, pos=(s * 0.48, 2.98, 0.36), rot_deg=(-28, 0, -s * 22)))
        # Double-layered leaf wings!
        parts.append(ico(0.96, 1, sec, pos=(s * 1.48, 1.82, -0.25), rot_deg=(12, -s * 18, s * 28), scale=(1.35, 0.22, 0.82)))
        parts.append(ico(0.76, 1, acc, pos=(s * 1.38, 1.92, -0.22), rot_deg=(12, -s * 18, s * 28), scale=(1.15, 0.16, 0.62)))
        # Sturdy paws
        for sz in (-0.68, 0.42):
            parts.append(tapered_cyl_y(0.28, 0.22, 0.78, 7, sec, pos=(s * 0.56, 0.42, sz)))
    add_expressive_eyes(parts, 0.0, 2.26, 1.34, 0.36, 0.21, GOLD)
    return combine(parts)


def build_prism_jelly() -> trimesh.Trimesh:
    prim, sec, acc = (96, 206, 255), (164, 128, 255), (255, 184, 246)
    parts = [
        ico(1.24, 2, prim, pos=(0, 2.15, 0), scale=(1.16, 0.88, 1.16)),
        # Scalloped pastel frill skirt around bell rim
        ico(0.28, 1, GOLD, pos=(0, 3.24, 0)),
    ]
    for i in range(8):
        a = (i / 8.0) * 2 * math.pi
        col = acc if i % 2 == 0 else sec
        parts.append(ico(0.42, 1, col, pos=(math.cos(a) * 1.18, 1.56, math.sin(a) * 1.18), scale=(0.92, 0.58, 0.92)))
    for i in range(5):
        a = (i / 5.0) * 2 * math.pi
        col = acc if i % 2 == 0 else prim
        tx, tz = math.cos(a) * 0.65, math.sin(a) * 0.65
        parts.append(tapered_cyl_y(0.14, 0.08, 1.25, 6, col, pos=(tx, 0.86, tz)))
        parts.append(ico(0.20, 1, WHITE, pos=(tx, 0.20, tz)))
    add_expressive_eyes(parts, 0.0, 2.18, 1.28, 0.38, 0.22, acc)
    return combine(parts)


FLAGSHIP_SPECS: list[tuple[str, str, str, str, Callable[[], trimesh.Trimesh]]] = [
    ("volt_pup", "Voltpup", "Common", "Nexus", build_volt_pup),
    ("moss_hopper", "Mosshopper", "Common", "VerdantDome", build_moss_hopper),
    ("pebble_core", "Pebblecore", "Common", "SolarSpire", build_pebble_core),
    ("glow_fin", "Glowfin", "Uncommon", "CryoVault", build_glow_fin),
    ("spark_owl", "Sparkowl", "Uncommon", "Nexus", build_spark_owl),
    ("frost_mite", "Frostmite", "Uncommon", "CryoVault", build_frost_mite),
    ("amber_lynx", "Amberlynx", "Rare", "SolarSpire", build_amber_lynx),
    ("vine_drake", "Vinedrake", "Rare", "VerdantDome", build_vine_drake),
    ("prism_jelly", "Prismjelly", "Rare", "CryoVault", build_prism_jelly),
    ("prism_fox", "Prismfox", "Epic", "CryoVault", build_prism_fox),
]


def main() -> int:
    CREATURE_DIR.mkdir(parents=True, exist_ok=True)
    PREV_DIR.mkdir(parents=True, exist_ok=True)

    records = []
    built: list[tuple[str, str, str, trimesh.Trimesh]] = []
    total_tris = 0
    total_verts = 0

    for cid, cname, rarity, biome, builder in FLAGSHIP_SPECS:
        m = builder()
        assert np.isfinite(m.vertices).all(), f"NaN verts in {cid}"
        glb = CREATURE_DIR / f"{cid}.glb"
        obj = CREATURE_DIR / f"{cid}.obj"
        m.export(glb)
        g3d.write_obj_with_uv_and_mtl(m, obj, f"{cid}.mtl", "nexus_marble_tile_ALB.png")
        nv, nf = int(len(m.vertices)), int(len(m.faces))
        total_verts += nv
        total_tris += nf
        dims = [round(float(m.bounds[1][k] - m.bounds[0][k]), 3) for k in range(3)]
        records.append({
            "id": cid,
            "name": cname,
            "rarity": rarity,
            "biome": biome,
            "vertices": nv,
            "triangles": nf,
            "dimensions_studs_ref": dims,
            "status": "EXPORTED_PENDING_STUDIO_IMPORT",
            "in_engine_luau_status": "INTEGRATED_IN_RBXLX",
            "license": "CC0-1.0 / First-Party Original",
            "glb": str(glb.relative_to(ROOT)),
            "glb_bytes": glb.stat().st_size,
            "glb_sha256": hashlib.sha256(glb.read_bytes()).hexdigest(),
            "obj": str(obj.relative_to(ROOT)),
            "mtl": str(obj.with_suffix(".mtl").relative_to(ROOT)),
        })
        built.append((cid, f"{cname} [{rarity}]", rarity, m))

    # Render 5x2 Z-sorted contact sheet
    cols, rows = 5, 2
    tw, th = 260, 250
    hdr = 58
    sheet = Image.new("RGB", (cols * tw, hdr + rows * th), (22, 34, 58))
    sd = ImageDraw.Draw(sheet)
    ft = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 19)
    fs = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 12)
    fl = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 12)

    sd.text((16, 10), "STEAL & SURVIVE 2027 (v3.0.0-rc3.1) — First 10 Flagship Stylized Creatures (GLB + OBJ)", fill=(252, 252, 248), font=ft)
    sd.text((16, 36), f"OFFLINE 3D MESH SOFTWARE PREVIEW (NOT a Roblox Studio render)  |  Total: {total_tris:,} tris, {total_verts:,} verts  |  CC0 / First-Party", fill=(176, 222, 252), font=fs)

    rarity_bg = {
        "Common": ((226, 242, 252), (196, 222, 240)),
        "Uncommon": ((220, 248, 232), (184, 230, 206)),
        "Rare": ((254, 240, 212), (242, 214, 168)),
        "Epic": ((236, 220, 254), (202, 180, 240)),
    }
    for idx, (cid, label, rarity, m) in enumerate(built):
        r, c = divmod(idx, cols)
        bt, bb = rarity_bg[rarity]
        tile = g3d.render_mesh_tile(m, tw - 8, th - 30, bt, bb)
        x0, y0 = c * tw + 4, hdr + r * th + 4
        sheet.paste(tile, (x0, y0))
        sd.rectangle([x0, y0 + th - 30, x0 + tw - 8, y0 + th - 4], fill=(28, 42, 68))
        sd.text((x0 + 8, y0 + th - 24), f"{label} ({len(m.faces)}t)", fill=(248, 250, 255), font=fl)

    out_prev = PREV_DIR / "flagship_10_creatures_overview.png"
    sheet.save(out_prev, format="PNG", optimize=True, compress_level=9)

    manifest = {
        "schema": "ss27-flagship-creatures-v1",
        "version": "3.0.0-rc3.1",
        "license": "CC0-1.0 / First-Party Original",
        "total_flagship_creatures": len(records),
        "total_vertices": total_verts,
        "total_triangles": total_tris,
        "preview": str(out_prev.relative_to(ROOT)),
        "creatures": records,
    }
    (KIT_DIR / "creatures-manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    total_kb = sum(p.stat().st_size for p in CREATURE_DIR.glob("*") if p.is_file()) / 1024.0
    print(f"[generate-flagship-creatures] Exported {len(records)} creatures (GLB+OBJ+MTL, {total_tris:,} tris, {total_verts:,} verts, {total_kb:.1f} KB) -> {out_prev.name}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
