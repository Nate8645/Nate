#!/usr/bin/env python3
"""
render-world-preview.py
STEAL & SURVIVE 2027 (v3.0.0-rc3)

Executes the live unmodified `WorldBuilder.Build(nil)` inside the Luau 0.748 VM
and renders an offline coordinate-accurate orthographic top-down projection of
every visible BasePart and workspace.Terrain sculpting operation.

NOTE: Clearly labeled as an OFFLINE LUAU VM GEOMETRY PROJECTION (NOT a Roblox
Studio GPU render).
"""

from __future__ import annotations

import importlib.util
import os
import subprocess
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent


def main() -> int:
    spec = importlib.util.spec_from_file_location("rlt", ROOT / "scripts" / "run-luau-tests.py")
    rlt = importlib.util.module_from_spec(spec)
    assert spec and spec.loader
    spec.loader.exec_module(rlt)

    entries = rlt.collect_sources()
    blines = ["return {"]
    for vm_path, cls, src in entries:
        blines.append(f'\t{{ path = "{vm_path}", className = "{cls}", source = {rlt.lua_long_string(src)} }},')
    blines.append("}")

    bp = ROOT / "tests" / "_tmp_wmap_bundle.luau"
    rp = ROOT / "tests" / "_tmp_wmap_run.luau"
    bp.write_text("\n".join(blines), encoding="utf-8")
    rp.write_text(r'''
local MockRoblox = require("./MockRoblox")
local SourceBundle = require("./_tmp_wmap_bundle")
local rbx = MockRoblox.CreateEnvironment()
rbx.mountSourceTree(SourceBundle)
local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
local WorldBuilder = rbx.require(Server:WaitForChild("Services"):WaitForChild("WorldBuilder"))
local WorldVisualRebuild = rbx.require(Server:WaitForChild("Services"):WaitForChild("WorldVisualRebuild"))
local root = WorldBuilder.Build(nil)
local st = WorldVisualRebuild.GetStats()
print(string.format("STATS|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%s",
	st.TotalParts, st.TreesBuilt, st.BuildingsBuilt, st.HabitatsBuilt,
	st.PondsBuilt, st.BridgesBuilt, st.StreetlampsBuilt, st.FlowerbedsBuilt,
	st.BouldersBuilt, st.CrystalsBuilt, st.TerrainOps, tostring(st.HasClouds)))

local function enumName(v)
	if type(v) == "table" and v.Name then
		return tostring(v.Name)
	end
	return tostring(v)
end

local ws = rbx.game:GetService("Workspace")
for _, op in ipairs(ws.Terrain._ops) do
	local mat = enumName(op.mat)
	if op.kind == "ball" then
		print(string.format("TBALL|%.1f|%.1f|%.1f|%.1f|%s", op.pos.X, op.pos.Y, op.pos.Z, op.radius, mat))
	elseif op.kind == "block" then
		local p = op.cf.Position
		print(string.format("TBOX|%.1f|%.1f|%.1f|%.1f|%.1f|%s", p.X, p.Y, p.Z, op.size.X, op.size.Z, mat))
	end
end

local allParts = 0
for _, d in ipairs(root:GetDescendants()) do
	if d:IsA("BasePart") and d.Transparency < 0.90 then
		allParts += 1
		local cf = d.CFrame
		local p = cf.Position
		local s = d.Size
		local c = d.Color
		local shape = if d.Shape ~= nil then enumName(d.Shape) else tostring(d.ClassName)
		local r = math.floor((c.R or 0.5) * 255 + 0.5)
		local g = math.floor((c.G or 0.5) * 255 + 0.5)
		local b = math.floor((c.B or 0.5) * 255 + 0.5)
		local rx, rz = cf.RightVector.X, cf.RightVector.Z
		local lx, lz = cf.LookVector.X, cf.LookVector.Z
		local rad = math.max(s.X, s.Z) * 0.5
		if shape == "Cylinder" then
			rad = math.max(s.Y, s.Z) * 0.5
		elseif shape == "Ball" then
			rad = s.X * 0.5
		end
		print(string.format("PART|%.2f|%.2f|%.2f|%.2f|%.2f|%.2f|%.3f|%.3f|%.3f|%.3f|%d|%d|%d|%s|%s",
			p.X, p.Y, p.Z, s.X, s.Z, rad, rx, rz, lx, lz, r, g, b, shape, d.Name))
	end
end
print("ALLPARTS|" .. tostring(allParts))
''', encoding="utf-8")

    env = os.environ.copy()
    env["PATH"] = f"{Path.home()}/.local/bin:" + env["PATH"]
    try:
        res = subprocess.run(["luau", str(rp)], cwd=str(ROOT), env=env, capture_output=True, text=True, check=True)
    finally:
        for p in (bp, rp):
            if p.exists():
                p.unlink()

    W, H, HDR, SPAN = 1100, 1160, 62, 430.0
    img = Image.new("RGB", (W, H), (28, 166, 206))
    draw = ImageDraw.Draw(img)

    def to_px(x: float, z: float) -> tuple[float, float]:
        return (W * 0.5 + (x / SPAN) * (W * 0.485), HDR + (H - HDR) * 0.5 + (z / SPAN) * ((H - HDR) * 0.485))

    def sc(r: float) -> float:
        return (r / SPAN) * (W * 0.485)

    tmat_col = {
        "Water": (38, 188, 224),
        "Sand": (236, 208, 146),
        "Sandstone": (218, 164, 92),
        "Snow": (236, 246, 255),
        "Glacier": (132, 206, 240),
        "Grass": (78, 172, 88),
        "LeafyGrass": (58, 152, 78),
        "Rock": (128, 134, 138),
        "Basalt": (58, 46, 84),
        "CrackedLava": (236, 98, 52),
    }

    tboxes, tballs, parts = [], [], []
    stats_line = ""
    all_parts = 0
    for line in res.stdout.splitlines():
        if line.startswith("STATS|"):
            stats_line = line
        elif line.startswith("ALLPARTS|"):
            all_parts = int(line.split("|")[1])
        elif line.startswith("TBOX|"):
            _, x, y, z, sx, sz, mat = line.split("|")
            tboxes.append((float(y), float(x), float(z), float(sx), float(sz), mat))
        elif line.startswith("TBALL|"):
            _, x, y, z, rad, mat = line.split("|")
            tballs.append((float(y), float(x), float(z), float(rad), mat))
        elif line.startswith("PART|"):
            toks = line.split("|")
            parts.append((
                float(toks[2]), float(toks[1]), float(toks[3]), float(toks[4]), float(toks[5]),
                float(toks[6]), float(toks[7]), float(toks[8]), float(toks[9]), float(toks[10]),
                int(toks[11]), int(toks[12]), int(toks[13]), toks[14], toks[15],
            ))

    # Draw bright shallow-water halo around the island
    x0, y0 = to_px(-238, -238)
    x1, y1 = to_px(238, 238)
    draw.rounded_rectangle([x0, y0, x1, y1], radius=24, fill=(72, 212, 236))

    for y, x, z, rad, m in sorted(tballs):
        col = tmat_col.get(m, (130, 140, 140))
        cx, cy = to_px(x, z)
        pr = sc(rad)
        outline = (max(0, col[0] - 28), max(0, col[1] - 28), max(0, col[2] - 28))
        draw.ellipse([cx - pr, cy - pr, cx + pr, cy + pr], fill=col, outline=outline)

    for y, x, z, sx, sz, rad, rx, rz, lx, lz, r, g, b, shape, name in sorted(parts):
        if y > 55:
            continue
        if shape in ("Cylinder", "Ball"):
            cx, cy = to_px(x, z)
            pr = max(1.6, sc(rad))
            outline = (max(0, r - 34), max(0, g - 34), max(0, b - 34)) if pr >= 4.0 else None
            draw.ellipse([cx - pr, cy - pr, cx + pr, cy + pr], fill=(r, g, b), outline=outline)
        else:
            hx, hz = sx * 0.5, sz * 0.5
            corners = []
            for s1, s2 in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                wx = x + rx * (s1 * hx) + lx * (s2 * hz)
                wz = z + rz * (s1 * hx) + lz * (s2 * hz)
                corners.append(to_px(wx, wz))
            draw.polygon(corners, fill=(r, g, b))

    draw.rectangle([0, 0, W, HDR], fill=(22, 34, 58))
    ft = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 18)
    fs = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 12)
    fl = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 11)
    st = stats_line.split("|")
    draw.text((16, 10), "STEAL & SURVIVE 2027 (v3.0.0-rc6) — Rebuilt 5-World True-Color Top-Down Map + Terrain", fill=(252, 252, 248), font=ft)
    draw.text((16, 36), f"OFFLINE LUAU VM GEOMETRY PROJECTION (NOT a Roblox Studio render) | {all_parts:,} visible parts | {st[2]} trees | {st[3]} buildings | {st[4]} habitats | {st[11]} Terrain ops", fill=(176, 222, 252), font=fs)

    labels = [
        ("GRAND NEXUS PLAZA", 0, 0),
        ("SOLAR SPIRE MESAS", 336, -138),
        ("VERDANT HIGHLANDS", 336, 138),
        ("VOID VOLCANO RIDGE", -336, 138),
        ("CRYO GLACIER PEAKS", -336, -138),
        ("SOLAR OASIS", 162, -162),
        ("VERDANT GROTTO", 162, 162),
        ("VOID CRATER", -162, 162),
        ("CRYO COVE", -162, -162),
        ("NURSERY", 102, 178),
        ("GUILD HALL", -56, 142),
        ("RIFT CAFE", -56, -142),
    ]
    for txt, wx, wz in labels:
        px, py = to_px(wx, wz)
        bb = draw.textbbox((px, py), txt, font=fl, anchor="mm")
        draw.rounded_rectangle([bb[0] - 5, bb[1] - 3, bb[2] + 5, bb[3] + 3], radius=5, fill=(20, 32, 54))
        draw.text((px, py), txt, fill=(255, 234, 132), font=fl, anchor="mm")

    out = ROOT / "assets" / "3d_kit" / "previews" / "world_map_topdown_render.png"
    img.save(out, format="PNG", optimize=True, compress_level=9)
    print(f"[render-world-preview] {stats_line} | ALLPARTS={all_parts} | {out.stat().st_size/1024:.1f} KB")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
