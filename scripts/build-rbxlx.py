#!/usr/bin/env python3
"""
build-rbxlx.py
STEAL & SURVIVE 2027 — Standards-compliant Roblox XML Place (.rbxlx) builder &
standalone export archive packager (Python 3 stdlib only, zero external dependencies).

Reads default.project.json and mirrors Rojo 7.7.1 tree conventions:
  - init.server.luau  -> Script (directory becomes Script with child instances)
  - init.client.luau  -> LocalScript
  - init.luau         -> ModuleScript
  - *.server.luau     -> Script
  - *.client.luau     -> LocalScript
  - *.luau            -> ModuleScript
  - directories       -> Folder

v2.0.0-rc4 VISUAL STABILITY & SAFE HANDOFF:
  - Embeds a minimal, zero-overlap 2-part SS27_StarterSafeZone directly inside Workspace:
      * StarterSafeFloor (420 x 12 x 420 SmoothPlastic Block, top Y = 0.0, Anchored=true, CanCollide=true)
      * StarterSpawnLocation (12 x 1 x 12 SmoothPlastic SpawnLocation at (0, 0.5, 34), bottomY = 0.0, topY = 1.0)
    Guarantees players NEVER spawn into void on frame 0 and Edit Mode has ZERO Z-fighting!
    During server boot, WorldBuilder mounts & verifies MainIslandSlab + LobbySpawn + 8 PlotPads +
    deep invisible SafetyCatchFloor (topY = -25) FIRST, then cleanly retires SS27_StarterSafeZone
    so only ONE visible arena floor slab exists during gameplay.
  - Enforces proper `<float>` XML tags for Roblox float reflection properties.
  - Runs strict post-build XML, Edit-Mode overlap & security integrity verification on `.rbxlx`.

Outputs:
  - releases/StealAndSurvive2027.rbxlx  (double-click openable directly in Roblox Studio!)
  - releases/StealAndSurvive2027-SourceKit.zip (full portable repo archive, no .git)
"""

import json
import os
import re
import sys
import uuid
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PROJECT_JSON = ROOT / "default.project.json"
OUT_RBXLX = ROOT / "releases" / "StealAndSurvive2027.rbxlx"
OUT_ZIP = ROOT / "releases" / "StealAndSurvive2027-SourceKit.zip"

# Roblox reflection properties that MUST be serialized as <float>, never <int>
FLOAT_PROPS = {
    "Gravity",
    "FallenPartsDestroyHeight",
    "CharacterWalkSpeed",
    "CharacterJumpPower",
    "CharacterJumpHeight",
    "CameraMaxZoomDistance",
    "CameraMinZoomDistance",
    "Brightness",
    "ClockTime",
    "EnvironmentDiffuseScale",
    "EnvironmentSpecularScale",
    "ExposureCompensation",
    "ShadowSoftness",
    "Transparency",
    "Reflectance",
}

ENUM_TOKENS = {
    "Technology": {
        "Legacy": 0,
        "Voxel": 1,
        "Compatibility": 2,
        "ShadowMap": 3,
        "Future": 4,
        "Unified": 5,
    },
    "ScreenOrientation": {
        "LandscapeLeft": 0,
        "LandscapeRight": 1,
        "LandscapeSensor": 2,
        "Portrait": 3,
        "Sensor": 4,
    },
    "AmbientReverb": {
        "NoReverb": 0,
    },
    # Verified against official Roblox creator-docs Enum.ModelStreamingMode
    "ModelStreamingMode": {
        "Default": 0,
        "Atomic": 1,
        "Persistent": 2,
        "PersistentPerPlayer": 3,
        "Nonatomic": 4,
    },
    # Verified against official Roblox creator-docs Enum.Material
    "Material": {
        "Plastic": 256,
        "SmoothPlastic": 272,
        "Neon": 288,
        "Slate": 800,
    },
    # Verified Enum.PartType values for serialized `shape` token
    "shape": {
        "Ball": 0,
        "Block": 1,
        "Cylinder": 2,
    },
    "TopSurface": {
        "Smooth": 0,
    },
    "BottomSurface": {
        "Smooth": 0,
    },
}

# Untrusted external asset / plugin patterns that MUST NEVER appear inside our exported .rbxlx
FORBIDDEN_RBXLX_PATTERNS = [
    ("NUMERIC_REQUIRE", re.compile(r"\brequire\s*\(\s*(0[xX][0-9a-fA-F]+|\d+)")),
    ("KNOWN_MALICIOUS_ASSET_5457969659", re.compile(r"5457969659|0x1455201fb", re.I)),
    ("KNOWN_PLUGIN_5654704133", re.compile(r"5654704133|loadcatalogitems", re.I)),
    ("KNOWN_PLUGIN_257463543", re.compile(r"257463543|257460689|SkyboxInserter", re.I)),
    ("INSERT_SERVICE", re.compile(r"\bInsertService\b|\bLoadAsset\s*\(|\bGetObjects\s*\(")),
    ("LOADSTRING", re.compile(r"\bloadstring\s*\(")),
    ("HTTP_GET", re.compile(r"\bHttpGet(Async)?\s*\(")),
    ("GETFENV_SETFENV", re.compile(r"\b(getfenv|setfenv)\s*\(")),
]


def rgb_to_color3uint8(r: int, g: int, b: int) -> int:
    return (0xFF << 24) | ((r & 0xFF) << 16) | ((g & 0xFF) << 8) | (b & 0xFF)


def xml_escape_cdata(text: str) -> str:
    return text.replace("]]>", "]]]]><![CDATA[>")


class RbxlxBuilder:
    def __init__(self) -> None:
        self.ref_counter = 0
        self.script_count = 0
        self.instance_count = 0
        self.lines: list[str] = [
            '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" '
            'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
            'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">',
            "\t<External>null</External>",
            "\t<External>nil</External>",
        ]

    def next_ref(self) -> str:
        self.ref_counter += 1
        return f"RBX{self.ref_counter:08X}{uuid.uuid4().hex[:8].upper()}"

    def emit_prop(self, indent: str, prop_name: str, value) -> None:
        if isinstance(value, bool):
            self.lines.append(f'{indent}<bool name="{prop_name}">{"true" if value else "false"}</bool>')
        elif isinstance(value, (int, float)) and prop_name in FLOAT_PROPS:
            self.lines.append(f'{indent}<float name="{prop_name}">{float(value):g}</float>')
        elif isinstance(value, int):
            if prop_name == "Color3uint8":
                self.lines.append(f'{indent}<Color3uint8 name="Color3uint8">{value}</Color3uint8>')
            else:
                self.lines.append(f'{indent}<int name="{prop_name}">{value}</int>')
        elif isinstance(value, float):
            self.lines.append(f'{indent}<float name="{prop_name}">{value:g}</float>')
        elif isinstance(value, dict) and value.get("__type") == "Vector3":
            x, y, z = value["value"]
            self.lines.append(f'{indent}<Vector3 name="{prop_name}">')
            self.lines.append(f"{indent}\t<X>{float(x):g}</X>")
            self.lines.append(f"{indent}\t<Y>{float(y):g}</Y>")
            self.lines.append(f"{indent}\t<Z>{float(z):g}</Z>")
            self.lines.append(f"{indent}</Vector3>")
        elif isinstance(value, dict) and value.get("__type") == "CFrame":
            x, y, z = value["pos"]
            self.lines.append(f'{indent}<CoordinateFrame name="{prop_name}">')
            self.lines.append(f"{indent}\t<X>{float(x):g}</X>")
            self.lines.append(f"{indent}\t<Y>{float(y):g}</Y>")
            self.lines.append(f"{indent}\t<Z>{float(z):g}</Z>")
            self.lines.append(f"{indent}\t<R00>1</R00>")
            self.lines.append(f"{indent}\t<R01>0</R01>")
            self.lines.append(f"{indent}\t<R02>0</R02>")
            self.lines.append(f"{indent}\t<R10>0</R10>")
            self.lines.append(f"{indent}\t<R11>1</R11>")
            self.lines.append(f"{indent}\t<R12>0</R12>")
            self.lines.append(f"{indent}\t<R20>0</R20>")
            self.lines.append(f"{indent}\t<R21>0</R21>")
            self.lines.append(f"{indent}\t<R22>1</R22>")
            self.lines.append(f"{indent}</CoordinateFrame>")
        elif isinstance(value, list) and len(value) == 3 and all(isinstance(x, (int, float)) for x in value):
            r, g, b = value
            self.lines.append(f'{indent}<Color3 name="{prop_name}">')
            self.lines.append(f"{indent}\t<R>{float(r):.6f}</R>")
            self.lines.append(f"{indent}\t<G>{float(g):.6f}</G>")
            self.lines.append(f"{indent}\t<B>{float(b):.6f}</B>")
            self.lines.append(f"{indent}</Color3>")
        elif isinstance(value, str):
            if prop_name in ENUM_TOKENS and value in ENUM_TOKENS[prop_name]:
                self.lines.append(f'{indent}<token name="{prop_name}">{ENUM_TOKENS[prop_name][value]}</token>')
            else:
                safe = (
                    value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace('"', "&quot;")
                )
                self.lines.append(f'{indent}<string name="{prop_name}">{safe}</string>')

    def open_item(
        self,
        depth: int,
        class_name: str,
        name: str,
        extra_props: dict | None = None,
        source: str | None = None,
    ) -> None:
        self.instance_count += 1
        ind = "\t" * depth
        self.lines.append(f'{ind}<Item class="{class_name}" referent="{self.next_ref()}">')
        self.lines.append(f"{ind}\t<Properties>")
        self.emit_prop(f"{ind}\t\t", "Name", name)
        if source is not None:
            self.script_count += 1
            # Normalize CRLF -> LF for consistent Roblox Studio line numbers
            norm = source.replace("\r\n", "\n")
            self.lines.append(
                f'{ind}\t\t<ProtectedString name="Source"><![CDATA[{xml_escape_cdata(norm)}]]></ProtectedString>'
            )
            if class_name in ("Script", "LocalScript"):
                self.emit_prop(f"{ind}\t\t", "Disabled", False)
        if extra_props:
            for k, v in extra_props.items():
                self.emit_prop(f"{ind}\t\t", k, v)
        self.lines.append(f"{ind}\t</Properties>")

    def close_item(self, depth: int) -> None:
        ind = "\t" * depth
        self.lines.append(f"{ind}</Item>")

    def emit_starter_safe_zone(self, depth: int) -> None:
        """Embed a clean, zero-overlap anchored persistent floor & SpawnLocation in Workspace.

        NOTE (v2.0.0-rc4 safe handoff):
        Only 2 strictly non-overlapping parts are embedded here so Edit Mode and Frame 0 have
        ZERO Z-fighting. During server boot, WorldBuilder builds and verifies MainIslandSlab +
        LobbySpawn + all 8 PlotPads + deep invisible SafetyCatchFloor first, lifts any early
        character safely above ground, and then retires SS27_StarterSafeZone so ONLY ONE
        visible arena floor exists during gameplay!
        """
        self.open_item(
            depth,
            "Model",
            "SS27_StarterSafeZone",
            extra_props={"ModelStreamingMode": "Persistent"},
        )

        # Frame-0 solid floor (420x12x420 SmoothPlastic Block, bottomY=-12.0, topY=0.0)
        self.open_item(
            depth + 1,
            "Part",
            "StarterSafeFloor",
            extra_props={
                "Anchored": True,
                "CanCollide": True,
                "CanQuery": True,
                "CanTouch": True,
                "CastShadow": False,
                "Locked": True,
                "Transparency": 0.0,
                "Reflectance": 0.0,
                "Material": "SmoothPlastic",
                "shape": "Block",
                "TopSurface": "Smooth",
                "BottomSurface": "Smooth",
                "Color3uint8": rgb_to_color3uint8(28, 36, 56),
                "size": {"__type": "Vector3", "value": [420.0, 12.0, 420.0]},
                "CFrame": {"__type": "CFrame", "pos": [0.0, -6.0, 0.0]},
            },
        )
        self.close_item(depth + 1)

        # Frame-0 SpawnLocation resting cleanly ON TOP of StarterSafeFloor (bottomY=0.0, topY=1.0)
        self.open_item(
            depth + 1,
            "SpawnLocation",
            "StarterSpawnLocation",
            extra_props={
                "Anchored": True,
                "CanCollide": True,
                "CanQuery": True,
                "CanTouch": True,
                "CastShadow": False,
                "Enabled": True,
                "Neutral": True,
                "AllowTeamChangeOnTouch": False,
                "Duration": 0,
                "Transparency": 0.0,
                "Material": "SmoothPlastic",
                "shape": "Block",
                "TopSurface": "Smooth",
                "BottomSurface": "Smooth",
                "Color3uint8": rgb_to_color3uint8(52, 186, 224),
                "size": {"__type": "Vector3", "value": [12.0, 1.0, 12.0]},
                "CFrame": {"__type": "CFrame", "pos": [0.0, 0.5, 34.0]},
            },
        )
        self.close_item(depth + 1)

        self.close_item(depth)

    def emit_filesystem_node(self, depth: int, fs_path: Path, node_name: str) -> None:
        if fs_path.is_file():
            fname = fs_path.name
            if not (fname.endswith(".luau") or fname.endswith(".lua")):
                return
            if fname.endswith(".spec.luau"):
                return
            source = fs_path.read_text(encoding="utf-8")
            if fname.endswith(".server.luau") or fname.endswith(".server.lua"):
                cls = "Script"
                inst_name = fname.rsplit(".server.", 1)[0]
            elif fname.endswith(".client.luau") or fname.endswith(".client.lua"):
                cls = "LocalScript"
                inst_name = fname.rsplit(".client.", 1)[0]
            else:
                cls = "ModuleScript"
                inst_name = fname.rsplit(".", 1)[0]
            self.open_item(depth, cls, inst_name, source=source)
            self.close_item(depth)
            return

        if not fs_path.is_dir():
            return

        # Determine if folder represents an init script (Rojo standard)
        init_candidates = [
            ("init.server.luau", "Script"),
            ("init.server.lua", "Script"),
            ("init.client.luau", "LocalScript"),
            ("init.client.lua", "LocalScript"),
            ("init.luau", "ModuleScript"),
            ("init.lua", "ModuleScript"),
        ]
        cls = "Folder"
        source = None
        init_used = None
        for cand, cand_cls in init_candidates:
            p = fs_path / cand
            if p.is_file():
                cls = cand_cls
                source = p.read_text(encoding="utf-8")
                init_used = cand
                break

        self.open_item(depth, cls, node_name, source=source)
        for child in sorted(fs_path.iterdir(), key=lambda x: (not x.is_dir(), x.name.lower())):
            if child.name == init_used:
                continue
            if child.name.startswith(".") or child.name.endswith(".LICENSE") or child.name == "README.md":
                continue
            self.emit_filesystem_node(depth + 1, child, child.name)
        self.close_item(depth)

    def emit_tree_node(self, depth: int, name: str, node: dict) -> None:
        if "$path" in node:
            target = ROOT / node["$path"]
            if not target.exists():
                raise FileNotFoundError(f"Rojo $path not found: {target}")
            self.emit_filesystem_node(depth, target, name)
            return

        cls = node.get("$className", "Folder")
        props = node.get("$properties", {})
        self.open_item(depth, cls, name, extra_props=props)

        if cls == "Workspace":
            self.emit_starter_safe_zone(depth + 1)

        for k, v in node.items():
            if k.startswith("$"):
                continue
            if isinstance(v, dict):
                self.emit_tree_node(depth + 1, k, v)

        self.close_item(depth)

    def build_xml(self, project: dict) -> str:
        tree = project["tree"]
        for service_name, node in tree.items():
            if service_name.startswith("$"):
                continue
            self.emit_tree_node(1, service_name, node)
        self.lines.append("</roblox>")
        return "\n".join(self.lines) + "\n"


def validate_rbxlx(root_el: ET.Element, xml_text: str) -> None:
    """Enforce critical Studio playability & security invariants on the exported .rbxlx."""
    if root_el.tag != "roblox":
        raise RuntimeError("Root XML tag is not <roblox>")

    ws = root_el.find("./Item[@class='Workspace']")
    if ws is None:
        raise RuntimeError("Missing Workspace item in .rbxlx")

    # Verify float reflection tags on Workspace & StarterPlayer
    for prop_el in root_el.findall(".//Properties/*"):
        pname = prop_el.attrib.get("name", "")
        if pname in FLOAT_PROPS and prop_el.tag != "float":
            raise RuntimeError(f"Property '{pname}' emitted as <{prop_el.tag}> instead of <float>!")

    # Verify embedded SS27_StarterSafeZone with solid floor + active SpawnLocation
    def find_named_child(parent: ET.Element, target_name: str) -> ET.Element | None:
        for child in parent.findall("./Item"):
            nm = child.find("./Properties/string[@name='Name']")
            if nm is not None and nm.text == target_name:
                return child
        return None

    safe_zone = find_named_child(ws, "SS27_StarterSafeZone")
    if safe_zone is None or safe_zone.attrib.get("class") != "Model":
        raise RuntimeError("Missing embedded Model 'SS27_StarterSafeZone' inside Workspace!")

    floor = find_named_child(safe_zone, "StarterSafeFloor")
    if floor is None:
        raise RuntimeError("Missing 'StarterSafeFloor' inside SS27_StarterSafeZone!")
    for req_bool in ("Anchored", "CanCollide"):
        bel = floor.find(f"./Properties/bool[@name='{req_bool}']")
        if bel is None or bel.text != "true":
            raise RuntimeError(f"StarterSafeFloor.{req_bool} must be true!")
    sz = floor.find("./Properties/Vector3[@name='size']")
    if sz is None or float(sz.findtext("X", "0")) < 400 or float(sz.findtext("Z", "0")) < 400:
        raise RuntimeError("StarterSafeFloor size must be at least 400x400 studs!")

    spawn_loc = find_named_child(safe_zone, "StarterSpawnLocation")
    if spawn_loc is None or spawn_loc.attrib.get("class") != "SpawnLocation":
        raise RuntimeError("Missing 'StarterSpawnLocation' inside SS27_StarterSafeZone!")
    for req_bool in ("Anchored", "CanCollide", "Enabled", "Neutral"):
        bel = spawn_loc.find(f"./Properties/bool[@name='{req_bool}']")
        if bel is None or bel.text != "true":
            raise RuntimeError(f"StarterSpawnLocation.{req_bool} must be true!")

    # RC4 anti-Z-fighting check: SS27_StarterSafeZone must have ONLY 2 non-overlapping parts in Edit Mode
    sz_children = safe_zone.findall("./Item")
    if len(sz_children) != 2:
        raise RuntimeError(
            f"SS27_StarterSafeZone must contain exactly 2 clean parts (got {len(sz_children)}) to prevent Edit-Mode Z-fighting!"
        )
    fl_cf_y = float(floor.find("./Properties/CoordinateFrame[@name='CFrame']").findtext("Y", "0"))
    fl_h = float(sz.findtext("Y", "0"))
    sp_cf_y = float(spawn_loc.find("./Properties/CoordinateFrame[@name='CFrame']").findtext("Y", "0"))
    sp_h = float(spawn_loc.find("./Properties/Vector3[@name='size']").findtext("Y", "0"))
    if (sp_cf_y - sp_h * 0.5) < (fl_cf_y + fl_h * 0.5) - 1e-4:
        raise RuntimeError("StarterSpawnLocation intersects StarterSafeFloor vertically (Z-fighting risk)!")

    # Verify zero untrusted external asset requires / backdoor patterns anywhere in exported XML
    for rule_id, pat in FORBIDDEN_RBXLX_PATTERNS:
        m = pat.search(xml_text)
        if m:
            raise RuntimeError(f"Security check FAILED ({rule_id}): matched '{m.group(0)}' inside .rbxlx!")


def build_source_zip() -> None:
    exclude_dirs = {
        ".git",
        ".arena",
        ".cache",
        ".local",
        ".tools",
        ".rokit",
        "node_modules",
        "__pycache__",
        "build",
        "dist",
        "out",
        "Packages",
        "ServerPackages",
        "Unselected files",
    }
    count = 0
    with zipfile.ZipFile(OUT_ZIP, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
        for dirpath, dirnames, filenames in os.walk(ROOT):
            dirnames[:] = sorted(d for d in dirnames if d not in exclude_dirs)
            for fn in sorted(filenames):
                full = Path(dirpath) / fn
                if full == OUT_ZIP or (full.parent == ROOT / "releases" and fn.endswith(".zip")):
                    continue
                if fn.endswith((".pyc", ".tmp", ".log")):
                    continue
                rel = full.relative_to(ROOT)
                rel_posix = rel.as_posix()
                # Never bundle unrelated cross-project scratch reports/logs into Roblox SourceKit
                if rel_posix == "reports/SUPREME_VERIFICATION_REPORT.md" or rel_posix.startswith("reports/logs/"):
                    continue
                zf.write(full, arcname=f"StealAndSurvive2027/{rel_posix}")
                count += 1
    size_mb = OUT_ZIP.stat().st_size / (1024 * 1024)
    print(f"[build-rbxlx] Packaged portable archive: {OUT_ZIP.relative_to(ROOT)} ({count} files, {size_mb:.2f} MB)")


def main() -> int:
    if not PROJECT_JSON.is_file():
        print(f"ERROR: Missing {PROJECT_JSON}", file=sys.stderr)
        return 1

    project = json.loads(PROJECT_JSON.read_text(encoding="utf-8"))
    builder = RbxlxBuilder()
    xml_text = builder.build_xml(project)

    OUT_RBXLX.parent.mkdir(parents=True, exist_ok=True)
    OUT_RBXLX.write_text(xml_text, encoding="utf-8")

    # Strict XML round-trip, starter floor/spawn & security validation!
    root_el = ET.fromstring(xml_text)
    validate_rbxlx(root_el, xml_text)

    items = root_el.findall(".//Item")
    scripts = [el for el in items if el.attrib.get("class") in ("Script", "LocalScript", "ModuleScript")]
    size_kb = OUT_RBXLX.stat().st_size / 1024
    print(
        f"[build-rbxlx] Built & validated {OUT_RBXLX.relative_to(ROOT)} "
        f"({size_kb:.1f} KB, {len(items)} instances, {len(scripts)} scripts, "
        f"embedded SS27_StarterSafeZone + SpawnLocation OK, 0 untrusted tokens)"
    )

    if "--no-zip" not in sys.argv:
        build_source_zip()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
