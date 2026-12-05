#!/usr/bin/env python3
"""
blender_export_fbx.py
STEAL & SURVIVE 2027 (v3.0.0-rc3) — Optional Free Blender 4.x Batch Pipeline.

NOTE: Roblox Studio natively imports the pre-generated .glb files inside
`assets/3d_kit/meshes/` via Home -> Import 3D with NO Blender required!
Run this script ONLY if you also want native `.blend` source files and `.fbx`
exports on a PC with free Blender 3.6+ / 4.x installed:

    blender --background --python scripts/blender_export_fbx.py

Outputs:
  • assets/3d_kit/blender/<id>.blend
  • assets/3d_kit/fbx/<id>.fbx
  • assets/3d_kit/fbx/ss27_creature_rig_animations.fbx (with all 7 keyframe actions!)
"""

from __future__ import annotations

import json
import math
from pathlib import Path

try:
    import bpy  # type: ignore
except ImportError as exc:
    raise SystemExit(
        "This script must be run inside Blender:\n"
        "  blender --background --python scripts/blender_export_fbx.py\n"
        "(Pre-built .glb / .obj / .mtl / PBR .png files are already ready in assets/3d_kit/!)"
    ) from exc

ROOT = Path(__file__).resolve().parent.parent
KIT = ROOT / "assets" / "3d_kit"
MANIFEST = json.loads((KIT / "kit-manifest.json").read_text(encoding="utf-8"))
BLEND_OUT = KIT / "blender"
FBX_OUT = KIT / "fbx"
BLEND_OUT.mkdir(parents=True, exist_ok=True)
FBX_OUT.mkdir(parents=True, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def attach_pbr_material(obj, alb_rel: str):
    alb_path = ROOT / alb_rel
    stem = alb_path.name.replace("_ALB.png", "")
    mat = bpy.data.materials.new(name=f"PBR_{stem}")
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    if not bsdf:
        return

    def load_tex(suffix: str, non_color: bool = False):
        p = alb_path.parent / f"{stem}_{suffix}.png"
        if not p.exists():
            return None
        node = nt.nodes.new("ShaderNodeTexImage")
        img = bpy.data.images.load(str(p))
        if non_color:
            img.colorspace_settings.name = "Non-Color"
        node.image = img
        return node

    n_alb = load_tex("ALB", False)
    if n_alb:
        nt.links.new(n_alb.outputs["Color"], bsdf.inputs["Base Color"])
    n_rgh = load_tex("RGH", True)
    if n_rgh:
        nt.links.new(n_rgh.outputs["Color"], bsdf.inputs["Roughness"])
    n_mtl = load_tex("MTL", True)
    if n_mtl:
        nt.links.new(n_mtl.outputs["Color"], bsdf.inputs["Metallic"])
    n_nor = load_tex("NOR", True)
    if n_nor:
        nmap = nt.nodes.new("ShaderNodeNormalMap")
        nt.links.new(n_nor.outputs["Color"], nmap.inputs["Color"])
        nt.links.new(nmap.outputs["Normal"], bsdf.inputs["Normal"])

    obj.data.materials.clear()
    obj.data.materials.append(mat)


for rec in MANIFEST["meshes"]:
    clear_scene()
    glb = ROOT / rec["glb"]
    bpy.ops.import_scene.gltf(filepath=str(glb))
    for obj in bpy.context.scene.objects:
        if obj.type == "MESH":
            attach_pbr_material(obj, rec["pbr_albedo"])
            bpy.context.view_layer.objects.active = obj
            bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(BLEND_OUT / f"{rec['id']}.blend"))
    bpy.ops.export_scene.fbx(
        filepath=str(FBX_OUT / f"{rec['id']}.fbx"),
        use_selection=False,
        apply_scale_options="FBX_SCALE_UNITS",
        path_mode="COPY",
        embed_textures=True,
    )

# Export portable skeletal animation rig with all 7 creature actions
clear_scene()
anim_data = json.loads((KIT / "animations" / "creature_keyframe_clips.json").read_text(encoding="utf-8"))
fps = int(anim_data.get("fps", 30))
bpy.context.scene.render.fps = fps

arm_data = bpy.data.armatures.new("SS27_CreatureArmature")
arm_obj = bpy.data.objects.new("SS27_CreatureRig", arm_data)
bpy.context.collection.objects.link(arm_obj)
bpy.context.view_layer.objects.active = arm_obj
bpy.ops.object.mode_set(mode="EDIT")

bone_heads = {
    "Root": (0, 0, 0),
    "Head": (0, -1.0, 0.6),
    "WingL": (-0.6, 0, 0.3),
    "WingR": (0.6, 0, 0.3),
    "LegFL": (-0.5, -0.6, -0.4),
    "LegFR": (0.5, -0.6, -0.4),
    "LegBL": (-0.5, 0.6, -0.4),
    "LegBR": (0.5, 0.6, -0.4),
    "Tail": (0, 1.0, 0.3),
}
created = {}
for bname, head in bone_heads.items():
    eb = arm_data.edit_bones.new(bname)
    eb.head = head
    eb.tail = (head[0], head[1], head[2] + 0.5)
    if bname != "Root":
        eb.parent = created["Root"]
    created[bname] = eb

bpy.ops.object.mode_set(mode="POSE")
arm_obj.animation_data_create()
for clip_name, clip in anim_data["clips"].items():
    action = bpy.data.actions.new(name=f"SS27_{clip_name}")
    arm_obj.animation_data.action = action
    for kf in clip["keyframes"]:
        frame = int(round(kf["t"] * fps)) + 1
        for bname, vals in kf.items():
            if bname == "t" or bname not in arm_obj.pose.bones:
                continue
            pb = arm_obj.pose.bones[bname]
            pb.rotation_mode = "XYZ"
            if len(vals) == 6:
                pb.location = (vals[0], vals[2], vals[1])
                pb.keyframe_insert(data_path="location", frame=frame)
                pb.rotation_euler = tuple(math.radians(a) for a in vals[3:6])
            else:
                pb.rotation_euler = tuple(math.radians(a) for a in vals[:3])
            pb.keyframe_insert(data_path="rotation_euler", frame=frame)

bpy.ops.wm.save_as_mainfile(filepath=str(BLEND_OUT / "ss27_creature_rig_animations.blend"))
bpy.ops.export_scene.fbx(
    filepath=str(FBX_OUT / "ss27_creature_rig_animations.fbx"),
    bake_anim=True,
    bake_anim_use_all_actions=True,
)
print(f"[blender_export_fbx] Exported {len(MANIFEST['meshes'])} environment .blend/.fbx meshes + skeletal rig animations!")

# v3.0.0-rc5: Also export all 100 stylized creature GLBs if present (falls back to 10-flagship manifest)
creatures_manifest_path = KIT / "creatures-100-manifest.json"
if not creatures_manifest_path.is_file():
    creatures_manifest_path = KIT / "creatures-manifest.json"
if creatures_manifest_path.is_file():
    c_manifest = json.loads(creatures_manifest_path.read_text(encoding="utf-8"))
    c_blend_out = BLEND_OUT / "creatures"
    c_fbx_out = FBX_OUT / "creatures"
    c_blend_out.mkdir(parents=True, exist_ok=True)
    c_fbx_out.mkdir(parents=True, exist_ok=True)
    for rec in c_manifest.get("creatures", []):
        clear_scene()
        glb_path = ROOT / rec["glb"]
        bpy.ops.import_scene.gltf(filepath=str(glb_path))
        bpy.ops.wm.save_as_mainfile(filepath=str(c_blend_out / f"{rec['id']}.blend"))
        bpy.ops.export_scene.fbx(filepath=str(c_fbx_out / f"{rec['id']}.fbx"), use_mesh_modifiers=True)
    print(f"[blender_export_fbx] Exported {len(c_manifest.get('creatures', []))} creature .blend/.fbx files!")
