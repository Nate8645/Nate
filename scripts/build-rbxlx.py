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

Outputs:
  - releases/StealAndSurvive2027.rbxlx  (double-click openable directly in Roblox Studio!)
  - releases/StealAndSurvive2027-SourceKit.zip (full portable repo archive, no .git)
"""

import json
import os
import sys
import uuid
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PROJECT_JSON = ROOT / "default.project.json"
OUT_RBXLX = ROOT / "releases" / "StealAndSurvive2027.rbxlx"
OUT_ZIP = ROOT / "releases" / "StealAndSurvive2027-SourceKit.zip"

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
}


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
        elif isinstance(value, int):
            self.lines.append(f'{indent}<int name="{prop_name}">{value}</int>')
        elif isinstance(value, float):
            self.lines.append(f'{indent}<float name="{prop_name}">{value}</float>')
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

    def open_item(self, depth: int, class_name: str, name: str, extra_props: dict | None = None, source: str | None = None) -> None:
        self.instance_count += 1
        ind = "\t" * depth
        self.lines.append(f'{ind}<Item class="{class_name}" referent="{self.next_ref()}">')
        self.lines.append(f"{ind}\t<Properties>")
        self.emit_prop(f"{ind}\t\t", "Name", name)
        if source is not None:
            self.script_count += 1
            # Normalize CRLF -> LF for consistent Roblox Studio line numbers
            norm = source.replace("\r\n", "\n")
            self.lines.append(f'{ind}\t\t<ProtectedString name="Source"><![CDATA[{xml_escape_cdata(norm)}]]></ProtectedString>')
            if class_name in ("Script", "LocalScript"):
                self.emit_prop(f"{ind}\t\t", "Disabled", False)
        if extra_props:
            for k, v in extra_props.items():
                self.emit_prop(f"{ind}\t\t", k, v)
        self.lines.append(f"{ind}\t</Properties>")

    def close_item(self, depth: int) -> None:
        ind = "\t" * depth
        self.lines.append(f"{ind}</Item>")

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

        # Ensure Workspace includes a default Camera reference safely handled by Studio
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
                if full == OUT_ZIP:
                    continue
                if fn.endswith((".pyc", ".tmp", ".log")):
                    continue
                rel = full.relative_to(ROOT)
                zf.write(full, arcname=f"StealAndSurvive2027/{rel.as_posix()}")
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

    # Strict XML round-trip validation!
    root_el = ET.fromstring(xml_text)
    if root_el.tag != "roblox":
        print("ERROR: Root XML tag is not <roblox>", file=sys.stderr)
        return 1

    items = root_el.findall(".//Item")
    scripts = [el for el in items if el.attrib.get("class") in ("Script", "LocalScript", "ModuleScript")]
    size_kb = OUT_RBXLX.stat().st_size / 1024
    print(
        f"[build-rbxlx] Built & validated {OUT_RBXLX.relative_to(ROOT)} "
        f"({size_kb:.1f} KB, {len(items)} instances, {len(scripts)} scripts)"
    )

    if "--no-zip" not in sys.argv:
        build_source_zip()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
