# CAPABILITIES — Geprüfte Fähigkeiten & 30-Rollen-Studio (`v1.0.0-rc2`)

> **Regel:** Jede Fähigkeit wird nur als `AKTIV` markiert, wenn das zugrunde liegende Tool oder Modul **tatsächlich installiert/vendored und funktionsgetestet** wurde.

## 1. Aktive Fähigkeiten in dieser Linux-Sandbox

| Bereich | Fähigkeit / Modul | Status | Realer Nachweis |
|---|---|---|---|
| **Code & Build** | Luau Bytecode Compile (`luau-compile 0.748`) | **AKTIV** | 46/46 `.luau`-Dateien kompiliert (0 Fehler) |
| **Typprüfung** | `luau-analyze 0.748 --mode=strict` | **AKTIV** | 9/9 reine Standalone-Module (0 TypeErrors) |
| **Formatting** | `stylua 2.6.0` | **AKTIV** | `stylua --check` 0 Abweichungen |
| **Laufzeittests** | `luau 0.748` CLI VM + `MockRoblox.luau` | **AKTIV** | **55/55 Tests PASS** (`0.094 ms/tick`) |
| **Security Audit** | `scripts/static-security-audit.py` | **AKTIV** | 37/37 First-Party-Dateien (0 Errors, 0 Warnings) |
| **Place-Packaging** | `scripts/build-rbxlx.py` (Rojo-kompatibles XML) | **AKTIV** | `.rbxlx` XML round-trip validiert (64 Instanzen, 42 Scripts) + `SourceKit.zip` |
| **Persistenz-Lib** | `MadStudioRoblox/ProfileStore@45c9847` (Apache-2.0) | **AKTIV (vendored)** | `luau-compile` OK; SHA-256 verifiziert |
| **Event/Cleanup/Feel** | `Sleitnick/RbxUtil@5437776` (MIT): `Signal`, `Trove`, `Spring`, `Shake` | **AKTIV (vendored)** | `luau-compile` OK **+ 4/4 Luau-VM-Tests PASS!** |
| **Audio-Synthese** | `scripts/generate-audio.py` (Python PCM WAV) | **AKTIV** | 13 lizenzfreie 44,1 kHz 16-bit WAVs (`1,4 MB`) |
| **Visuals / Concept Art** | Textfreie AI-Marketing- & Look-Dev-PNGs | **AKTIV** | 6 geprüfte PNGs (Icon, 3 Thumbnails, **2 Look-Dev-Previews** — klar als AI-Konzepte gekennzeichnet!) |
| **Git & GitHub Releases** | `git 2.39.5` + `gh 2.23.0` (`Nate8645/Nate`) | **AKTIV** | Branch push, Tag-Release & `codeload.github.com` Byte-Verifikation |

## 2. Vorbereitete Fähigkeiten für deinen Windows PC (`INSTALL-TOOLS.ps1` / `CONNECT-STUDIO.ps1`)

| Bereich | Tool / Brücke | Status in Sandbox | Status auf Windows PC |
|---|---|---|---|
| **Roblox Studio GUI** | `RobloxStudioBeta.exe` (Playtest `S1–S12`, Screenshots, Publish) | ❌ nicht verfügbar (Linux) | 🟢 1-Klick via `START-ROBLOX.ps1` |
| **Offizieller Studio MCP** | `%LOCALAPPDATA%\Roblox\mcp.bat` (inkl. `open_cloud_invoke` ohne API-Key, Nov 2026+) | ❌ erfordert Studio | 🟢 Vorkonfiguriert via `CONNECT-STUDIO.ps1` & `.mcp.json.example` |
| **Rojo Live-Sync** | `rojo 7.7.1` (`localhost:34872`) | 🟡 via `rokit.toml` gepinnt | 🟢 via `INSTALL-TOOLS.ps1` & `CONNECT-STUDIO.ps1` |
| **Linter / LSP / Runtime** | `selene 0.33.0`, `luau-lsp 1.70.1`, `lune 0.11.2`, `wally 0.3.2` | 🟡 via `rokit.toml` gepinnt | 🟢 via `INSTALL-TOOLS.ps1` & `RUN-TESTS.ps1` |
| **Binary Release Upload** | `gh release upload <tag> releases/*` | ❌ `uploads.github.com` durch Sandbox-Egress blockiert | 🟢 Direkt auf Windows möglich (Sandbox nutzt stattdessen verifizierte Raw-Tag-Links!) |
| **Kostenlose Studio-Plugins** | **Arc** (OSS VFX), **F3X**, **Stravant GapFill**, **ResizeAlign**, **Archimedes**, **Brushtool 2.1**, **AutoScale Lite**, **Camera Light**, **Reclass** | ℹ️ kuratiert & lizenzgeprüft | 🟢 Optional im Studio Creator Store (0 €) |

## 3. Blockierte / Ausgeschlossene Fähigkeiten (Zero-Cost & Security Guard)

- **Bezahlte Studio-Plugins ausgeschlossen:** *Moon Animator 2* ($19.99), *VFX Forge* ($24.99).
- **Lizenzen ausgeschlossen:** `ui-labs` (**GPL-3.0** Copyleft), `TopbarPlus` (**NOASSERTION** unklare Lizenz).
- **Egress-Limits in Sandbox:** `uploads.github.com` und `release-assets.githubusercontent.com` blockiert; `.github/workflows/` benötigt Token-Scope `workflows` → CI-Template liegt unter `docs/ci-workflow-template.yml`.
- **Live-Publishing auf Roblox:** Bewusst blockiert bis zur ausdrücklichen Freigabe durch den Nutzer.
