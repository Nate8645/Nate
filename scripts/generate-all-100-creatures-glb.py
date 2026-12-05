#!/usr/bin/env python3
"""
generate-all-100-creatures-glb.py
STEAL & SURVIVE 2027 (v3.0.0-rc5 — FINAL VISUAL TRANSFORMATION: RC4 + RC5)

Parses ALL 100 creature definitions directly from:
  • src/shared/Config/Creatures.luau (20)
  • src/shared/Config/CreaturePacks/Pack02..06.luau (80)

Builds 100 original, optimized, low-poly, vertex-colored stylized 3D `.glb` (glTF 2.0)
models using trimesh (MIT) + numpy (BSD) + Pillow (HPND) — CHF 0, CC0-1.0 / first-party.
Covers all 24 body shapes + deterministic unique per-species headgear, collar/mane,
tail/wing/orbit, facial eye-mood & rarity presentation (zero simple recolor clones!).

Keeps the 10 flagship creatures (volt_pup..prism_fox) exported via
generate-flagship-creatures.py and generates lean, optimized `.glb` files for the
remaining 90 species (no bloated `.obj` duplicates -> stays safely under GitHub's
file-size limits!).

Outputs:
  • assets/3d_kit/creatures/<id>.glb          (all 100 species)
  • assets/3d_kit/creatures-100-manifest.json (full 100-species metadata + SHA-256)
  • assets/3d_kit/previews/all_100_creatures_catalog.png (10x10 offline software sheet)
  • releases/StealAndSurvive2027-Creatures100-GLB.zip (dedicated split GLB pack!)
"""

from __future__ import annotations

import hashlib
import importlib.util
import json
import logging
import math
import re
import zipfile
from pathlib import Path

import numpy as np
import trimesh
from PIL import Image, ImageDraw, ImageFont

logging.getLogger("trimesh").setLevel(logging.CRITICAL)

ROOT = Path(__file__).resolve().parent.parent
KIT_DIR = ROOT / "assets" / "3d_kit"
CREATURE_DIR = KIT_DIR / "creatures"
PREV_DIR = KIT_DIR / "previews"
RELEASE_DIR = ROOT / "releases"

_spec = importlib.util.spec_from_file_location("g3d", ROOT / "scripts" / "generate-3d-assets.py")
assert _spec and _spec.loader
g3d = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(g3d)

ico = g3d.ico


def box(dims: tuple[float, float, float], col: tuple[int, int, int], **kw) -> trimesh.Trimesh:
    return g3d.box(dims[0], dims[1], dims[2], col, **kw)


cyl_y = g3d.cyl_y
tapered_cyl_y = g3d.tapered_cyl_y
cone_y = g3d.cone_y
combine = g3d.combine

WHITE = (252, 253, 255)
DARK = (18, 24, 42)
BLUSH = (255, 146, 178)
CREAM = (248, 242, 224)
GOLD = (255, 212, 68)
SNOW = (238, 248, 255)

RARITY_ORDER = {
    "Common": 1,
    "Uncommon": 2,
    "Rare": 3,
    "Epic": 4,
    "Legendary": 5,
    "Mythic": 6,
    "Divine": 7,
    "Secret": 8,
    "Celestial": 9,
    "Transcendent": 10,
}

HEADGEAR_NAMES = [
    "curved_horns", "sprout_bud", "crystal_tiara", "sun_disc",
    "feather_plume", "antenna_orbs", "winged_ears", "knight_crest",
]
COLLAR_NAMES = [
    "fluffy_mane", "bell_scarf", "armor_plates", "pearl_necklace",
    "leaf_cape", "snow_cap", "astral_beads", "cream_rosette",
]
BACK_NAMES = [
    "triple_tail", "double_wings", "ribbon_fin", "float_mittens",
    "blossom_tail", "crystal_spines", "bubble_halo", "scallop_frill",
]
MOOD_NAMES = [
    "cheerful", "heroic", "dreamy", "playful", "noble",
    "guardian", "cozy", "mystic", "starstruck", "wise",
]

FLAGSHIP_IDS = {
    "volt_pup", "moss_hopper", "pebble_core", "glow_fin", "spark_owl",
    "frost_mite", "amber_lynx", "vine_drake", "prism_jelly", "prism_fox",
}


def clamp_rgb(c: tuple[float, float, float]) -> tuple[int, int, int]:
    return (int(max(0, min(255, c[0]))), int(max(0, min(255, c[1]))), int(max(0, min(255, c[2]))))


def tint(c: tuple[int, int, int], factor: float) -> tuple[int, int, int]:
    if factor >= 1.0:
        f = factor - 1.0
        return clamp_rgb((c[0] + (255 - c[0]) * f, c[1] + (255 - c[1]) * f, c[2] + (255 - c[2]) * f))
    return clamp_rgb((c[0] * factor, c[1] * factor, c[2] * factor))


def stable_hash(s: str) -> int:
    h = 2166136261
    for ch in s.encode("utf-8"):
        h = ((h ^ ch) * 16777619) & 0xFFFFFFFF
    return h


def parse_all_100_creatures() -> list[dict]:
    files = [ROOT / "src" / "shared" / "Config" / "Creatures.luau"] + sorted(
        (ROOT / "src" / "shared" / "Config" / "CreaturePacks").glob("*.luau")
    )
    out = []
    seen = set()
    pat = re.compile(
        r'Id\s*=\s*"([^"]+)".*?Name\s*=\s*"([^"]+)".*?Rarity\s*=\s*"([^"]+)".*?'
        r'Biome\s*=\s*"([^"]+)".*?BodyShape\s*=\s*"([^"]+)".*?'
        r'PrimaryColor\s*=\s*\{\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\}.*?'
        r'SecondaryColor\s*=\s*\{\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\}.*?'
        r'AccentColor\s*=\s*\{\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\}',
        re.S,
    )
    for f in files:
        text = f.read_text(encoding="utf-8")
        for m in pat.finditer(text):
            cid = m.group(1)
            if cid in seen:
                continue
            seen.add(cid)
            out.append({
                "id": cid,
                "name": m.group(2),
                "rarity": m.group(3),
                "biome": m.group(4),
                "shape": m.group(5),
                "primary": (int(m.group(6)), int(m.group(7)), int(m.group(8))),
                "secondary": (int(m.group(9)), int(m.group(10)), int(m.group(11))),
                "accent": (int(m.group(12)), int(m.group(13)), int(m.group(14))),
                "source_file": str(f.relative_to(ROOT)),
            })
    assert len(out) == 100, f"Expected 100 creatures, got {len(out)}"
    return out


def add_eyes(
    parts: list[trimesh.Trimesh],
    cy: float,
    cz: float,
    sp: float,
    r: float,
    iris: tuple[int, int, int],
    mood_idx: int,
    prim: tuple[int, int, int],
) -> None:
    """Lean low-poly layered cartoon eyes (subdiv 0/1) with 10 distinct mood treatments."""
    for s in (-1, 1):
        ex = s * sp
        parts.append(ico(r * 1.12, 0, DARK, pos=(ex, cy, cz), scale=(1.0, 1.12, 0.34)))
        parts.append(ico(r * 0.88, 0, iris, pos=(ex, cy, cz + r * 0.28), scale=(0.94, 1.02, 0.28)))
        parts.append(ico(r * 0.50, 0, DARK, pos=(ex, cy, cz + r * 0.48), scale=(0.86, 0.94, 0.22)))
        parts.append(ico(r * 0.24, 0, WHITE, pos=(ex + r * 0.14, cy + r * 0.22, cz + r * 0.64), scale=(1.0, 1.0, 0.35)))
        # Mood accents (brows, sleepy lids, glasses, star-spark, blush)
        if mood_idx in (1, 5):  # heroic / guardian angled brow
            parts.append(box((r * 1.5, r * 0.32, r * 0.32), tint(prim, 0.55), pos=(ex, cy + r * 1.15, cz + r * 0.25), rot_deg=(0, 0, -s * 18)))
        elif mood_idx == 2:  # dreamy half-lid
            parts.append(box((r * 1.9, r * 0.48, r * 0.42), tint(prim, 1.25), pos=(ex, cy + r * 0.72, cz + r * 0.35)))
        elif mood_idx == 4:  # noble upper lash
            parts.append(cone_y(r * 0.28, r * 0.65, 4, DARK, pos=(ex + s * r * 0.95, cy + r * 0.72, cz + r * 0.22), rot_deg=(0, 0, -s * 55)))
        elif mood_idx == 9:  # wise golden spectacle ring
            parts.append(ico(r * 1.38, 0, GOLD, pos=(ex, cy, cz - r * 0.04), scale=(1.08, 1.08, 0.22)))
        elif mood_idx in (0, 3, 6, 8):  # extra sparkle catchlight
            parts.append(ico(r * 0.14, 0, WHITE, pos=(ex - r * 0.16, cy - r * 0.18, cz + r * 0.62)))
        # Cute blush cheek
        parts.append(ico(r * 0.42, 0, BLUSH, pos=(ex + s * r * 0.92, cy - r * 0.68, cz), scale=(1.3, 0.58, 0.3)))
    if mood_idx == 7:  # mystic third-eye gem
        parts.append(ico(r * 0.52, 0, iris, pos=(0, cy + r * 1.65, cz + r * 0.08), scale=(0.8, 1.2, 0.45)))


def build_creature_mesh(c: dict, hg_idx: int, col_idx: int, back_idx: int, mood_idx: int) -> trimesh.Trimesh:
    p, s, a = c["primary"], c["secondary"], c["accent"]
    belly = tint(p, 1.55) if sum(p) < 520 else CREAM
    sh = c["shape"]
    r_ord = RARITY_ORDER.get(c["rarity"], 1)
    parts: list[trimesh.Trimesh] = []

    # Default anchors for head ornament, collar, back/tail, eyes
    head_top = (0.0, 2.72, 0.58)
    collar_pos = (0.0, 1.42, 0.42)
    tail_pos = (0.0, 1.35, -1.25)
    eye_y, eye_z, eye_sp, eye_r = 1.98, 1.42, 0.36, 0.20

    if sh in ("fox", "lion", "sphinx", "stag", "mammoth"):
        body_sx = 1.18 if sh == "mammoth" else (1.06 if sh == "lion" else 0.94)
        body_sy = 1.04 if sh == "mammoth" else 0.86
        parts.append(ico(0.92, 1, p, pos=(0, 1.05, -0.15), scale=(body_sx, body_sy, 1.26)))
        parts.append(ico(0.72, 1, belly, pos=(0, 0.94, 0.20), scale=(body_sx * 0.85, 0.72, 0.88)))
        hx, hy, hz = 0.0, (2.15 if sh == "stag" else 1.92), 0.68
        parts.append(ico(0.88, 1, p, pos=(hx, hy, hz), scale=(1.06, 0.92, 0.98)))
        parts.append(ico(0.36, 0, belly, pos=(0, hy - 0.22, hz + 0.74), scale=(1.15, 0.68, 0.78)))
        parts.append(ico(0.14, 0, DARK, pos=(0, hy - 0.12, hz + 0.98)))
        leg_h = 1.05 if sh == "stag" else 0.74
        for sx in (-0.48 * body_sx, 0.48 * body_sx):
            for sz in (-0.76, 0.46):
                parts.append(tapered_cyl_y(0.24, 0.19, leg_h, 6, s, pos=(sx, leg_h * 0.5, sz)))
                parts.append(ico(0.23, 0, belly, pos=(sx, 0.13, sz + 0.08), scale=(1.0, 0.58, 1.15)))
        for side in (-1, 1):
            parts.append(cone_y(0.32, 0.86, 5, p, pos=(side * 0.54, hy + 0.76, hz - 0.06), rot_deg=(10, 0, -side * 22)))
        if sh == "mammoth":
            # Curved trunk & twin ivory tusks!
            parts.append(tapered_cyl_y(0.24, 0.14, 1.05, 6, p, pos=(0, 1.38, 1.62), rot_deg=(48, 0, 0)))
            for side in (-1, 1):
                parts.append(cone_y(0.14, 0.85, 5, CREAM, pos=(side * 0.48, 1.56, 1.68), rot_deg=(65, 0, side * 14)))
        elif sh == "stag":
            for side in (-1, 1):
                parts.append(tapered_cyl_y(0.10, 0.05, 1.15, 5, a, pos=(side * 0.46, 3.25, 0.52), rot_deg=(-12, 0, -side * 28)))
                parts.append(tapered_cyl_y(0.07, 0.03, 0.58, 4, a, pos=(side * 0.78, 3.45, 0.58), rot_deg=(10, 0, -side * 58)))
        elif sh == "sphinx":
            parts.append(box((1.55, 0.92, 0.45), GOLD, pos=(0, 2.02, 0.42)))
            for side in (-1, 1):
                parts.append(ico(0.75, 0, a, pos=(side * 1.15, 1.52, -0.18), rot_deg=(8, 0, side * 24), scale=(1.2, 0.22, 0.72)))
        elif sh == "lion":
            for k in range(7):
                ang = (k / 7.0) * 2 * math.pi
                parts.append(ico(0.38, 0, a, pos=(math.cos(ang) * 0.78, hy + math.sin(ang) * 0.68, hz - 0.15)))
        head_top, collar_pos, tail_pos = (0, hy + 0.88, hz), (0, 1.42, 0.44), (0, 1.36, -1.25)
        eye_y, eye_z = hy + 0.06, hz + 0.78

    elif sh in ("owl", "phoenix", "griffin", "moth"):
        parts.append(ico(1.06, 1, p, pos=(0, 1.38, 0), scale=(0.98, 1.08, 1.02 if sh == "owl" else 1.18)))
        parts.append(ico(0.78, 1, belly, pos=(0, 1.15, 0.45), scale=(0.84, 0.86, 0.65)))
        if sh in ("griffin", "phoenix"):
            parts.append(ico(0.76, 1, p, pos=(0, 2.22, 0.52), scale=(0.98, 0.92, 0.96)))
            parts.append(cone_y(0.22, 0.52, 5, GOLD, pos=(0, 2.08, 1.28), rot_deg=(95, 0, 0)))
            eye_y, eye_z, head_top = 2.30, 1.18, (0, 3.02, 0.46)
        else:
            if sh == "owl":
                parts.append(cone_y(0.22, 0.44, 5, GOLD, pos=(0, 1.56, 1.08), rot_deg=(96, 0, 0)))
            eye_y, eye_z, head_top = 1.76, 0.96, (0, 2.54, 0.08)
        wing_span = 1.48 if sh in ("phoenix", "moth") else 1.18
        for side in (-1, 1):
            parts.append(ico(0.84, 0, s, pos=(side * wing_span, 1.52, -0.10), rot_deg=(12, -side * 16, side * (22 if sh != "owl" else -16)), scale=(1.25 if sh != "owl" else 0.42, 0.24 if sh != "owl" else 1.1, 0.92)))
            parts.append(ico(0.58, 0, a, pos=(side * (wing_span * 0.92), 1.62, -0.05), rot_deg=(12, -side * 16, side * (22 if sh != "owl" else -16)), scale=(1.0 if sh != "owl" else 0.28, 0.18 if sh != "owl" else 0.82, 0.66)))
            parts.append(ico(0.28, 0, GOLD, pos=(side * 0.42, 0.20, 0.25), scale=(0.9, 0.48, 1.2)))
        collar_pos, tail_pos = (0, 1.66, 0.35), (0, 1.12, -1.25)

    elif sh in ("dragon", "wyrm", "serpent"):
        if sh == "dragon":
            parts.append(ico(0.96, 1, p, pos=(0, 1.18, -0.10), scale=(0.92, 0.94, 1.24)))
            parts.append(ico(0.72, 0, belly, pos=(0, 1.04, 0.26), scale=(0.80, 0.82, 0.84)))
            parts.append(ico(0.84, 1, p, pos=(0, 2.16, 0.62), scale=(1.0, 0.90, 1.06)))
            parts.append(ico(0.44, 0, p, pos=(0, 1.98, 1.38), scale=(1.1, 0.64, 0.88)))
            for side in (-1, 1):
                parts.append(ico(0.92, 0, s, pos=(side * 1.46, 1.82, -0.22), rot_deg=(12, -side * 18, side * 26), scale=(1.32, 0.20, 0.82)))
                parts.append(cone_y(0.20, 0.78, 5, CREAM, pos=(side * 0.44, 2.94, 0.34), rot_deg=(-26, 0, -side * 22)))
                for sz in (-0.64, 0.42):
                    parts.append(tapered_cyl_y(0.26, 0.20, 0.76, 6, s, pos=(side * 0.54, 0.40, sz)))
            eye_y, eye_z, head_top, tail_pos = 2.24, 1.30, (0, 3.04, 0.56), (0, 1.08, -1.35)
        else:
            # S-curved floating wyrm / serpent coils!
            for k in range(5):
                t_val = k / 4.0
                sx_off = math.sin(t_val * math.pi * 1.8) * 0.72
                sy_off = 0.75 + math.cos(t_val * math.pi) * 0.55 + (1 - t_val) * 0.95
                sz_off = 0.95 - t_val * 2.45
                rad = 0.78 - t_val * 0.34
                parts.append(ico(rad, 1 if k < 2 else 0, p if k % 2 == 0 else s, pos=(sx_off, sy_off, sz_off)))
            parts.append(ico(0.54, 0, a, pos=(0, 2.55, 0.88), scale=(1.15, 0.35, 0.95)))
            eye_y, eye_z, head_top, collar_pos, tail_pos = 2.34, 1.56, (0, 3.02, 0.92), (0, 1.72, 0.55), (0, 0.95, -1.65)

    elif sh in ("koi", "whale", "jelly", "nautilus"):
        if sh == "jelly":
            parts.append(ico(1.18, 1, p, pos=(0, 2.12, 0), scale=(1.16, 0.86, 1.16)))
            for i in range(5):
                ang = (i / 5.0) * 2 * math.pi
                tx, tz = math.cos(ang) * 0.62, math.sin(ang) * 0.62
                parts.append(tapered_cyl_y(0.14, 0.08, 1.18, 5, a if i % 2 == 0 else s, pos=(tx, 0.88, tz)))
                parts.append(ico(0.19, 0, WHITE, pos=(tx, 0.24, tz)))
            eye_y, eye_z, head_top, collar_pos, tail_pos = 2.16, 1.24, (0, 3.12, 0), (0, 1.52, 0), (0, 1.58, -1.12)
        elif sh == "nautilus":
            parts.append(cyl_y(1.08, 0.86, 10, s, pos=(0, 1.38, -0.25), rot_deg=(0, 0, 90)))
            parts.append(cyl_y(0.72, 0.98, 8, a, pos=(0, 1.38, -0.25), rot_deg=(0, 0, 90)))
            parts.append(ico(0.76, 1, p, pos=(0, 1.18, 0.86), scale=(0.98, 0.88, 0.98)))
            for side in (-0.36, 0.0, 0.36):
                parts.append(tapered_cyl_y(0.12, 0.07, 0.65, 5, a, pos=(side, 0.62, 1.36), rot_deg=(62, 0, 0)))
            eye_y, eye_z, head_top, collar_pos, tail_pos = 1.34, 1.52, (0, 2.48, -0.12), (0, 1.25, 0.56), (0, 1.42, -1.32)
        else:
            sc_l = 1.56 if sh == "whale" else 1.38
            parts.append(ico(1.02, 1, p, pos=(0, 1.30, 0.16), scale=(0.98 if sh == "whale" else 0.82, 0.94, sc_l)))
            parts.append(ico(0.82, 0, belly, pos=(0, 1.00, 0.36), scale=(0.88, 0.64, sc_l * 0.82)))
            for side in (-1, 1):
                parts.append(ico(0.66, 0, a, pos=(side * 1.08, 1.08, 0.38), rot_deg=(0, -side * 18, side * 24), scale=(1.2, 0.22, 0.68)))
            parts.append(ico(0.78, 0, s, pos=(0, 1.38, -1.52), scale=(1.18 if sh == "whale" else 0.28, 0.34 if sh == "whale" else 1.12, 0.92)))
            eye_y, eye_z, head_top, collar_pos, tail_pos = 1.42, 1.48, (0, 2.34, 0.24), (0, 1.25, 0.52), (0, 1.38, -1.48)

    elif sh in ("beetle", "crab", "tortoise", "mantis"):
        parts.append(ico(1.12, 1, p, pos=(0, 0.98, 0), scale=(1.18 if sh == "crab" else 1.04, 0.78, 1.18)))
        parts.append(ico(0.92, 1, s, pos=(0, 1.38, -0.06), scale=(1.04, 0.56, 1.06)))
        if sh in ("tortoise", "beetle", "mantis"):
            hy_off = 1.88 if sh == "mantis" else 1.08
            parts.append(ico(0.68, 1, p, pos=(0, hy_off, 1.04), scale=(1.08, 0.86, 0.92)))
            eye_y, eye_z, head_top = hy_off + 0.10, 1.62, (0, hy_off + 0.84, 0.96)
        else:
            for side in (-1, 1):
                parts.append(ico(0.54, 0, a, pos=(side * 1.42, 0.94, 0.82), scale=(0.94, 0.82, 1.16)))
            eye_y, eye_z, head_top = 1.06, 1.12, (0, 2.02, 0)
        if sh == "mantis":
            for side in (-1, 1):
                parts.append(box((0.22, 0.88, 0.26), a, pos=(side * 0.78, 1.28, 1.12), rot_deg=(42, 0, side * 16)))
        for side in (-1, 1):
            for z in (-0.54, 0.0, 0.52):
                parts.append(ico(0.24, 0, s, pos=(side * 1.12, 0.34, z), scale=(1.15, 0.68, 0.85)))
        collar_pos, tail_pos = (0, 1.22, 0.45), (0, 1.04, -1.28)

    else:
        # "geode", "singularity", "mech", "golem"
        if sh in ("mech", "golem"):
            parts.append(box((1.62, 1.48, 1.24), p, pos=(0, 1.46, 0)))
            parts.append(box((1.16, 0.94, 1.02), s if sh == "mech" else p, pos=(0, 2.54, 0.08)))
            parts.append(box((0.88, 0.34, 0.14), a, pos=(0, 1.56, 0.66)))  # chest core plate
            for side in (-1, 1):
                parts.append(box((0.52, 1.18, 0.52), s, pos=(side * 1.16, 1.44, 0.05)))
                parts.append(box((0.52, 0.78, 0.62), s, pos=(side * 0.48, 0.39, 0.05)))
            eye_y, eye_z, head_top, collar_pos, tail_pos = 2.58, 0.58, (0, 3.12, 0.08), (0, 2.06, 0.08), (0, 1.52, -0.82)
        else:
            seed = stable_hash(c["id"]) % 9973
            parts.append(ico(1.14, 1, p, seed=seed, jitter=0.06 if sh == "geode" else 0.0, pos=(0, 1.52, 0)))
            if sh == "singularity":
                for k in range(6):
                    ang = (k / 6.0) * 2 * math.pi
                    parts.append(ico(0.24, 0, a, pos=(math.cos(ang) * 1.58, 1.52 + math.sin(ang) * 0.42, math.sin(ang) * 1.28)))
            else:
                parts.append(cyl_y(1.02, 0.28, 8, s, pos=(0, 1.08, 0)))
            for side in (-1, 1):
                parts.append(ico(0.32, 0, s, pos=(side * 0.46, 0.26, 0.12), scale=(1.05, 0.62, 1.18)))
            eye_y, eye_z, head_top, collar_pos, tail_pos = 1.62, 1.02, (0, 2.74, 0), (0, 1.14, 0), (0, 1.52, -1.24)

    # ---- PER-SPECIES BESPOKE HEADGEAR (8 families) ----
    hx, hy, hz = head_top
    if hg_idx == 0:  # curved_horns
        for side in (-1, 1):
            parts.append(cone_y(0.18, 0.68, 5, a, pos=(hx + side * 0.44, hy + 0.16, hz - 0.05), rot_deg=(-20, 0, -side * 28)))
    elif hg_idx == 1:  # sprout_bud
        parts.append(tapered_cyl_y(0.06, 0.04, 0.48, 5, s, pos=(hx, hy + 0.18, hz)))
        for side in (-1, 1):
            parts.append(ico(0.22, 0, a, pos=(hx + side * 0.20, hy + 0.42, hz), rot_deg=(0, 0, -side * 28), scale=(1.3, 0.42, 0.72)))
    elif hg_idx == 2:  # crystal_tiara
        for ox, oy, rr in ((-0.30, 0.08, 0.14), (0, 0.24, 0.19), (0.30, 0.08, 0.14)):
            parts.append(cone_y(rr, rr * 2.5, 4, a, pos=(hx + ox, hy + oy, hz + 0.16), rot_deg=(12, 0, -ox * 25)))
    elif hg_idx == 3:  # sun_disc
        parts.append(cyl_y(0.42, 0.10, 8, GOLD, pos=(hx, hy + 0.22, hz - 0.08), rot_deg=(90, 0, 0)))
    elif hg_idx == 4:  # feather_plume
        for k, oy in enumerate((0.12, 0.28, 0.16)):
            parts.append(ico(0.24, 0, a if k == 1 else s, pos=(hx + (k - 1) * 0.22, hy + oy, hz - k * 0.08), scale=(0.45, 1.45, 0.72)))
    elif hg_idx == 5:  # antenna_orbs
        for side in (-1, 1):
            parts.append(tapered_cyl_y(0.05, 0.03, 0.52, 4, s, pos=(hx + side * 0.30, hy + 0.18, hz + 0.16), rot_deg=(24, 0, -side * 16)))
            parts.append(ico(0.13, 0, a, pos=(hx + side * 0.38, hy + 0.44, hz + 0.30)))
    elif hg_idx == 6:  # winged_ears
        for side in (-1, 1):
            parts.append(ico(0.32, 0, a, pos=(hx + side * 0.68, hy - 0.10, hz), rot_deg=(0, 0, side * 32), scale=(1.35, 0.35, 0.65)))
    else:  # knight_crest
        parts.append(box((0.18, 0.54, 0.68), GOLD, pos=(hx, hy + 0.22, hz)))

    # ---- PER-SPECIES COLLAR / MANE / SHELL ACCENT (8 families) ----
    cx, cy, cz = collar_pos
    if col_idx == 0:  # fluffy_mane
        for k in range(5):
            ang = math.radians(k * 72)
            parts.append(ico(0.28, 0, belly, pos=(cx + math.cos(ang) * 0.62, cy, cz + math.sin(ang) * 0.44)))
    elif col_idx == 1:  # bell_scarf
        parts.append(ico(0.62, 0, a, pos=(cx, cy, cz), scale=(1.12, 0.32, 1.05)))
        parts.append(ico(0.16, 0, GOLD, pos=(cx, cy - 0.12, cz + 0.66)))
    elif col_idx == 2:  # armor_plates
        for side in (-1, 1):
            parts.append(box((0.36, 0.28, 0.54), s, pos=(cx + side * 0.78, cy + 0.08, cz - 0.10), rot_deg=(0, 0, -side * 18)))
    elif col_idx == 3:  # pearl_necklace
        for k in range(5):
            ang = math.radians(-64 + k * 32)
            parts.append(ico(0.14, 0, WHITE, pos=(cx + math.sin(ang) * 0.68, cy - 0.06, cz + math.cos(ang) * 0.58)))
    elif col_idx == 4:  # leaf_cape
        parts.append(ico(0.76, 0, a, pos=(cx, cy + 0.18, cz - 0.62), rot_deg=(-22, 0, 0), scale=(1.15, 0.22, 1.12)))
    elif col_idx == 5:  # snow_cap
        parts.append(ico(0.66, 0, SNOW, pos=(cx, cy + 0.38, cz - 0.42), scale=(1.12, 0.34, 1.08)))
    elif col_idx == 6:  # astral_beads
        for side in (-1, 1):
            parts.append(ico(0.19, 0, a, pos=(cx + side * 1.18, cy + 0.28, cz)))
    else:  # cream_rosette
        parts.append(ico(0.36, 0, CREAM, pos=(cx, cy - 0.08, cz + 0.58), scale=(1.1, 0.85, 0.55)))

    # ---- PER-SPECIES BACK / TAIL / ORBIT ACCENT (8 families) ----
    tx, ty, tz = tail_pos
    if back_idx == 0:  # triple_tail
        for ang_d in (-32, 0, 32):
            rad = math.radians(ang_d)
            parts.append(ico(0.34, 0, a if ang_d == 0 else p, pos=(tx + math.sin(rad) * 0.85, ty + 0.42, tz - math.cos(rad) * 0.42), scale=(0.72, 1.1, 1.0)))
    elif back_idx == 1:  # double_wings
        for side in (-1, 1):
            parts.append(ico(0.56, 0, a, pos=(side * 1.18, ty + 0.58, tz + 0.72), rot_deg=(14, 0, side * 34), scale=(1.25, 0.18, 0.58)))
    elif back_idx == 2:  # ribbon_fin
        parts.append(ico(0.46, 0, a, pos=(tx, ty + 0.26, tz - 0.32), scale=(0.24, 1.15, 1.15)))
    elif back_idx == 3:  # float_mittens
        for side in (-1, 1):
            parts.append(ico(0.28, 0, a, pos=(side * 1.48, ty + 0.10, 0.25)))
    elif back_idx == 4:  # blossom_tail
        parts.append(ico(0.38, 0, BLUSH, pos=(tx, ty + 0.34, tz - 0.42)))
    elif back_idx == 5:  # crystal_spines
        for k in range(3):
            parts.append(cone_y(0.14, 0.48, 4, a, pos=(0, ty + 0.56 - k * 0.08, -0.05 - k * 0.42), rot_deg=(-18, 0, 0)))
    elif back_idx == 6:  # bubble_halo
        parts.append(ico(0.18, 0, SNOW, pos=(0.56, hy + 0.48, hz - 0.22)))
        parts.append(ico(0.13, 0, SNOW, pos=(-0.48, hy + 0.62, hz - 0.10)))
    else:  # scallop_frill
        for i in range(5):
            ang = math.radians(110 + i * 35)
            parts.append(ico(0.24, 0, a if i % 2 == 0 else s, pos=(math.cos(ang) * 0.92, ty - 0.08, tz + 0.55 + math.sin(ang) * 0.68)))

    # ---- RARITY PRESENTATION (Legendary+ halo/star-gems) ----
    if r_ord >= 5:
        halo_col = GOLD if r_ord <= 6 else (WHITE if r_ord >= 9 else a)
        parts.append(cyl_y(0.68 + (r_ord - 5) * 0.06, 0.07, 10, halo_col, pos=(hx, hy + 0.68, hz)))
    if r_ord >= 7:
        n_gems = 3 if r_ord < 9 else 4
        for g in range(n_gems):
            ang = (g / n_gems) * 2 * math.pi
            parts.append(cone_y(0.13, 0.34, 4, GOLD if g % 2 == 0 else a, pos=(math.cos(ang) * 1.55, 2.42, math.sin(ang) * 1.55)))

    add_eyes(parts, eye_y, eye_z, eye_sp, eye_r, a, mood_idx, p)
    return combine(parts)


def main() -> int:
    CREATURE_DIR.mkdir(parents=True, exist_ok=True)
    PREV_DIR.mkdir(parents=True, exist_ok=True)
    RELEASE_DIR.mkdir(parents=True, exist_ok=True)

    creatures = parse_all_100_creatures()
    used_recipes: set[tuple] = set()
    records = []
    preview_meshes: list[tuple[str, str, trimesh.Trimesh]] = []
    total_tris = 0
    total_verts = 0

    for idx, c in enumerate(creatures):
        cid = c["id"]
        h = stable_hash(cid)
        hg = h % 8
        col = (h // 8) % 8
        back = (h // 64) % 8
        mood = (h // 512) % 10
        # Guarantee 100/100 strictly unique morphological tuples (shape, hg, col, back, mood)!
        step = 0
        while (c["shape"], hg, col, back, mood) in used_recipes:
            step += 1
            hg = (hg + 1) % 8
            col = (col + (step % 3)) % 8
            back = (back + (step // 3)) % 8
            mood = (mood + 1) % 10
        recipe = (c["shape"], hg, col, back, mood)
        used_recipes.add(recipe)

        glb_path = CREATURE_DIR / f"{cid}.glb"
        if cid in FLAGSHIP_IDS and glb_path.is_file():
            # Preserve the hand-tuned 10 flagship GLB+OBJ+MTL models from rc3.1!
            loaded = trimesh.load(glb_path, force="mesh")
            assert isinstance(loaded, trimesh.Trimesh)
            m = loaded
            tier_label = "flagship_rc3.1_polished"
        else:
            m = build_creature_mesh(c, hg, col, back, mood)
            assert np.isfinite(m.vertices).all(), f"NaN verts in {cid}"
            m.export(glb_path)
            tier_label = "optimized_glb_rc5"

        nv, nf = int(len(m.vertices)), int(len(m.faces))
        total_verts += nv
        total_tris += nf
        raw = glb_path.read_bytes()
        dims = [round(float(m.bounds[1][k] - m.bounds[0][k]), 3) for k in range(3)]
        records.append({
            "index": idx + 1,
            "id": cid,
            "name": c["name"],
            "rarity": c["rarity"],
            "biome": c["biome"],
            "body_shape": c["shape"],
            "identity_recipe": {
                "headgear": HEADGEAR_NAMES[hg],
                "collar": COLLAR_NAMES[col],
                "back_tail": BACK_NAMES[back],
                "eye_mood": MOOD_NAMES[mood],
            },
            "tier": tier_label,
            "vertices": nv,
            "triangles": nf,
            "dimensions_studs_ref": dims,
            "glb": str(glb_path.relative_to(ROOT)),
            "glb_bytes": len(raw),
            "glb_sha256": hashlib.sha256(raw).hexdigest(),
            "has_obj_mtl": (CREATURE_DIR / f"{cid}.obj").is_file(),
            "status_glb": "EXPORTED_PENDING_STUDIO_IMPORT",
            "status_luau_rbxlx": "INTEGRATED_PENDING_STUDIO_CHECK",
            "license": "CC0-1.0 / First-Party Original",
        })
        preview_meshes.append((f"{idx+1:02d} {c['name']}", c["rarity"], m))

    assert len(used_recipes) == 100, "Expected 100/100 unique morphological recipes!"

    # Render 10x10 compact Z-sorted offline contact sheet (1600x1664 -> crisp & fast!)
    cols, rows = 10, 10
    tw, th = 160, 160
    hdr = 60
    sheet = Image.new("RGB", (cols * tw, hdr + rows * th), (20, 30, 52))
    sd = ImageDraw.Draw(sheet)
    ft = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 20)
    fs = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 12)
    fl = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 10)

    sd.text((16, 10), "STEAL & SURVIVE 2027 (v3.0.0-rc5) — ALL 100 ORIGINAL STYLIZED CREATURES (OPTIMIZED GLB PACK)", fill=(252, 252, 248), font=ft)
    sd.text((16, 36), f"OFFLINE 3D MESH SOFTWARE PREVIEW (NOT a Roblox Studio screenshot!)  |  100/100 unique silhouettes  |  {total_tris:,} total tris  |  CC0-1.0 / First-Party", fill=(176, 224, 255), font=fs)

    bg_by_rarity = {
        "Common": ((228, 242, 252), (200, 222, 238)),
        "Uncommon": ((220, 248, 232), (186, 230, 206)),
        "Rare": ((224, 238, 255), (188, 212, 248)),
        "Epic": ((238, 222, 254), (206, 184, 242)),
        "Legendary": ((254, 240, 206), (242, 212, 152)),
        "Mythic": ((254, 224, 234), (242, 186, 206)),
        "Divine": ((255, 248, 218), (246, 228, 168)),
        "Secret": ((214, 222, 244), (178, 188, 222)),
        "Celestial": ((218, 246, 255), (176, 224, 248)),
        "Transcendent": ((248, 230, 255), (222, 186, 248)),
    }
    for i, (lbl, rar, m) in enumerate(preview_meshes):
        r, c_col = divmod(i, cols)
        bt, bb = bg_by_rarity.get(rar, ((230, 240, 250), (200, 215, 230)))
        tile = g3d.render_mesh_tile(m, tw - 4, th - 22, bt, bb)
        x0, y0 = c_col * tw + 2, hdr + r * th + 2
        sheet.paste(tile, (x0, y0))
        sd.rectangle([x0, y0 + th - 22, x0 + tw - 4, y0 + th - 2], fill=(26, 38, 62))
        short = lbl if len(lbl) <= 18 else lbl[:17] + "."
        sd.text((x0 + 4, y0 + th - 17), short, fill=(248, 250, 255), font=fl)

    out_prev = PREV_DIR / "all_100_creatures_catalog.png"
    sheet.save(out_prev, format="PNG", optimize=True, compress_level=9)

    manifest = {
        "schema": "ss27-creatures-100-glb-v1",
        "version": "3.0.0-rc5",
        "license": "CC0-1.0 / First-Party Original (CHF 0)",
        "total_creatures": len(records),
        "unique_morphological_recipes": len(used_recipes),
        "total_vertices": total_verts,
        "total_triangles": total_tris,
        "avg_triangles_per_creature": round(total_tris / len(records), 1),
        "total_glb_bytes": sum(r["glb_bytes"] for r in records),
        "preview": str(out_prev.relative_to(ROOT)),
        "creatures": records,
    }
    manifest_path = KIT_DIR / "creatures-100-manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")

    # Package dedicated split archive: releases/StealAndSurvive2027-Creatures100-GLB.zip
    pack_zip = RELEASE_DIR / "StealAndSurvive2027-Creatures100-GLB.zip"
    readme_txt = (
        "STEAL & SURVIVE 2027 (v3.0.0-rc5) — ALL 100 OPTIMIZED CREATURE GLB MODELS\n"
        "=========================================================================\n"
        "Lizenz: CC0-1.0 / First-Party Original (CHF 0, 100% eigene Geometrie)\n"
        "Inhalt: 100 optimierte Low-Poly .glb (glTF 2.0) Kreaturen-Meshes + Manifest + Kontaktbogen.\n\n"
        "Import in Roblox Studio (optional — alle 100 Kreaturen sind bereits als spielbare\n"
        "Luau-Modelle direkt in StealAndSurvive2027.rbxlx integriert!):\n"
        "  1. ZIP entpacken.\n"
        "  2. In Roblox Studio: Home -> Import 3D.\n"
        "  3. Eine oder mehrere .glb-Dateien aus creatures/ auswählen & importieren.\n"
        "  4. Keine externen Plugins oder Bezahl-Credits nötig.\n"
    )
    with zipfile.ZipFile(pack_zip, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        zf.writestr("README-IMPORT-DE.txt", readme_txt)
        zf.write(manifest_path, "creatures-100-manifest.json")
        zf.write(out_prev, "all_100_creatures_catalog.png")
        for r in records:
            zf.write(ROOT / r["glb"], f"creatures/{r['id']}.glb")

    glb_mb = manifest["total_glb_bytes"] / (1024 * 1024)
    zip_mb = pack_zip.stat().st_size / (1024 * 1024)
    print(
        f"[generate-all-100-creatures-glb] 100/100 unique GLBs | "
        f"{total_tris:,} tris (avg {manifest['avg_triangles_per_creature']}/creature) | "
        f"raw GLB {glb_mb:.2f} MB | split ZIP {pack_zip.name} = {zip_mb:.2f} MB | preview={out_prev.name}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
