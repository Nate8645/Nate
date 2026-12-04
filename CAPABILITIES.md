# CAPABILITIES — Geprüfte Fähigkeiten & 50-Rollen-Studio (`v2.0.0-rc1`)

> **Regel:** Jede Fähigkeit wird nur als `AKTIV` markiert, wenn das zugrunde liegende Tool oder Modul **tatsächlich installiert/vendored und funktionsgetestet** wurde.

## 1. Aktive Fähigkeiten in dieser Linux-Sandbox

| Bereich | Fähigkeit / Modul | Status | Realer Nachweis (`2026-12-04`) |
|---|---|---|---|
| **Code & Build** | Luau Bytecode Compile (`luau-compile 0.748`) | **AKTIV** | **`65 / 65`** `.luau`-Dateien kompiliert (`0` Fehler) |
| **Typprüfung** | `luau-analyze 0.748 --mode=strict` | **AKTIV** | **`9 / 9`** engine-unabhängige Module (`0` TypeErrors) |
| **Formatting** | `stylua 2.6.0` | **AKTIV** | `stylua --check` (ohne `Vendor/`): `0` Abweichungen |
| **Laufzeittests** | `luau 0.748` CLI VM + `MockRoblox.luau` | **AKTIV** | **`314 / 314` Tests PASS** (`55` Baseline + `259` v2, `0` FAIL) |
| **Offline-Simulatoren** | `simulate-economy.py` & `simulate-scale.py` | **AKTIV (simuliert)** | **`0,0 %` P2W-Abstand** (30/90/365d) & `100 → 5M CCU` Quotenmodell (`177 ms`) |
| **Security Audit** | `scripts/static-security-audit.py` | **AKTIV** | **`52`** First-Party-Dateien (`0` Errors, `0` Warnings) |
| **Place-Packaging** | `scripts/build-rbxlx.py` | **AKTIV** | `.rbxlx` (`83` Instanzen, `60` Scripts) + `SourceKit.zip` + SHA-256 |
| **Persistenz-Lib** | `MadStudioRoblox/ProfileStore@45c9847` (Apache-2.0) | **AKTIV (vendored)** | Session-Lock, Schema v3, RTBF (`luau-compile` OK) |
| **RbxUtil Suite (7×)** | `Sleitnick/RbxUtil@5437776` (MIT): `Signal`, `Trove`, `Spring`, `Shake`, `TableUtil`, `TaskQueue`, `Option` | **AKTIV (vendored)** | Compile + VM-Tests PASS, SHA-256 in `TOOL_REGISTRY.md` |
| **Audio-Synthese** | `scripts/generate-audio.py` (Python PCM WAV) | **AKTIV** | 13 lizenzfreie 44,1 kHz 16-bit WAVs (`1,4 MB`) |
| **Visuals / Concept Art** | Textfreie AI-Marketing- & Look-Dev-PNGs | **AKTIV** | **7** geprüfte PNGs inkl. `game_logo.png` — alle ehrlich als **AI Concept Art** beschriftet! |
| **Git & GitHub Releases** | `git 2.39.5` + `gh 2.23.0` (`Nate8645/Nate`) | **AKTIV** | Push auf `arena/b75b80b7-nate`, Pre-Releases & `codeload`-Byte-Check |

## 2. Vorbereitete Fähigkeiten für deinen Windows PC (**13 Root-`.ps1`-Skripte!**)

| Bereich | Tool / Brücke | Sandbox | Windows PC |
|---|---|---|---|
| **Roblox Studio GUI** | `RobloxStudioBeta.exe` (`S1–S20`, Screenshots, Publish) | ❌ kein Studio (Linux) | 🟢 `.\START-ROBLOX.ps1` & `.\RUN-STUDIO-QA.ps1` |
| **Offizieller Studio MCP** | `%LOCALAPPDATA%\Roblox\mcp.bat` (`open_cloud_invoke`, Nov 2026+) | ❌ erfordert Studio | 🟢 `.\CONNECT-STUDIO.ps1` & `.mcp.json.example` |
| **Rojo Live-Sync & CLI** | `rojo 7.7.1`, `selene 0.33.0`, `luau-lsp 1.70.1`, `lune 0.11.2`, `wally 0.3.2` | 🟡 via `rokit.toml` | 🟢 `.\INSTALL-TOOLS.ps1` (überspringt installierte!) |
| **Enterprise Ops Scripts** | `VERIFY-ASSETS`, `BENCHMARK-GAME`, `VALIDATE-MONETIZATION`, `CHECK-SERVER-HEALTH`, `BACKUP-PROJECT`, `ROLLBACK-RELEASE` | 🟢 erstellt | 🟢 1-Klick über `.\START-ROBLOX.ps1` (`[7–13]`) |
| **External 3D / Audio** | Blender (`GPL`), Audacity (`GPL`) | ❌ nicht installiert | 🟢 Optional lokal (`CONTENT_PIPELINE.md`) |

## 3. Blockierte / Ausgeschlossene Fähigkeiten (Zero-Cost & Security Guard)

- **Bezahlte Studio-Plugins / Ads:** ausgeschlossen ohne ausdrückliche Freigabe.
- **GPL-3.0 Runtime-Code:** `TopbarPlus`, `F3X`, `ui-labs` **nicht** in `src/` eingebunden (`OPEN_SOURCE_INVENTORY.md`).
- **Veraltete Frameworks / APIs:** `Knit`, `roact`, `testez`, `Red`, `AeroGameFramework`, `ReserveServer*` ausgeschlossen.
- **Sandbox-Egress:** `uploads.github.com` blockiert → Artefakte via Release-Tag + Raw-Links (byte-verifiziert via `codeload.github.com`). `.github/workflows/` benötigt Token-Scope `workflows` → `docs/ci-workflow-template.yml`.
- **Live-Publishing auf Roblox:** bewusst blockiert bis zur ausdrücklichen Nutzer-Freigabe.
