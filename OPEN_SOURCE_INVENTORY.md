## Phase 4 Vendored Updates (`v2.0.0-rc2` — 2026-12-04)

| Modul | Quelle / Commit | Lizenz | SHA-256 (Auszug) | Einsatz |
|---|---|---|---|---|
| `src/shared/Vendor/PID.luau` | `Sleitnick/RbxUtil@5437776752da` | MIT | `7a645d52b5447642...` | Sanfte Dämpfung / PID-Regler (`PID` Runtime-Test PASS) |
| `src/shared/Vendor/spr.luau` | `fraktality/spr@665be1721c2a` | MIT | `e9d7de59a2dec025...` | Kritisch gedämpfte UI-Spring-Übergänge in `PanelsController` & `ExpansionPanels` (respektiert `ReducedMotion`!) |
| `src/shared/Vendor/spr.LICENSE` | `fraktality/spr` | MIT | — | Vollständige Lizenzdatei im Repo |

*Geprüft & bewusst **ausgeschlossen** in Phase 4:*
- `badalgamerz309-cyber/Luau-Library-UI` — enthielt `loadstring(game:HttpGet(...))` Exploit-Muster!
- `Roblox/studio-rust-mcp-server` — archiviert seit `2026-04-03` (stattdessen offizielles `%LOCALAPPDATA%\Roblox\mcp.bat` in `LAUNCH-GAME.ps1`!).
- `LPGhatguy/lemur` (archiviert), `tacheometry/tarmac` (404), `RbxUtil/{BufferUtil,Quaternion}` (ungenutzt / externe Dep).

---

# OPEN_SOURCE_INVENTORY.md — Geprüfte Open-Source-Komponenten & Lizenz-Audit (`v2.0.0-rc1`)

> **Zero-Cost & Lizenz-Sicherheit:** Alle tatsächlich ins Spiel eingebundenen („vendored") Bibliotheken nutzen permissive Lizenzen (**MIT** oder **Apache-2.0**). Vollständige Upstream-Lizenztexte liegen direkt im Repository. **GPL-3.0-Bibliotheken werden NICHT ins `.rbxlx` eingebunden!**

## 1. Ins Spiel eingebundene („VENDORED / INTEGRATED") Bibliotheken

| Bibliothek | Upstream-Repo | Commit / Version | Lizenz | Pfad im Repo | Lizenzdatei |
|---|---|---|---|---|---|
| **ProfileStore** | `MadStudioRoblox/ProfileStore` | `45c9847` | **Apache-2.0** | `src/server/Vendor/ProfileStore.luau` | `src/server/Vendor/ProfileStore.LICENSE` |
| **RbxUtil — Signal** | `Sleitnick/RbxUtil` | `2.0.3` (`5437776`) | **MIT** | `src/shared/Vendor/Signal.luau` | `src/shared/Vendor/RbxUtil.LICENSE` |
| **RbxUtil — Trove** | `Sleitnick/RbxUtil` | `1.8.0` (`5437776`) | **MIT** | `src/shared/Vendor/Trove.luau` | `src/shared/Vendor/RbxUtil.LICENSE` |
| **RbxUtil — Spring** | `Sleitnick/RbxUtil` | `1.0.0` (`5437776`) | **MIT** | `src/shared/Vendor/Spring.luau` | `src/shared/Vendor/RbxUtil.LICENSE` |
| **RbxUtil — Shake** | `Sleitnick/RbxUtil` | `1.1.0` (`5437776`) | **MIT** | `src/shared/Vendor/Shake.luau` | `src/shared/Vendor/RbxUtil.LICENSE` |
| **RbxUtil — TableUtil** | `Sleitnick/RbxUtil` | `1.2.1` (`5437776`) | **MIT** | `src/shared/Vendor/TableUtil.luau` | `src/shared/Vendor/RbxUtil.LICENSE` |
| **RbxUtil — TaskQueue** | `Sleitnick/RbxUtil` | `1.0.0` (`5437776`) | **MIT** | `src/shared/Vendor/TaskQueue.luau` | `src/shared/Vendor/RbxUtil.LICENSE` |
| **RbxUtil — Option** | `Sleitnick/RbxUtil` | `1.0.5` (`5437776`) | **MIT** | `src/shared/Vendor/Option.luau` | `src/shared/Vendor/RbxUtil.LICENSE` |

## 2. Lokal installierte & genutzte Dev-Tools (ephemer in Sandbox / via `rokit.toml` auf Windows)

| Tool | Repo | Version | Lizenz | Status |
|---|---|---|---|---|
| **Luau CLI / Compiler / Analyze** | `luau-lang/luau` (`6.193★`) | `0.748` | MIT | **INSTALLED (Sandbox)** & genutzt |
| **StyLua** | `JohnnyMorganz/StyLua` (`2.364★`) | `2.6.0` | MPL-2.0 | **INSTALLED (Sandbox)** & in `rokit.toml` |
| **Python 3** | python.org | `3.11.2` | PSF | **INSTALLED** (Builder, Auditor, Simulatoren, Audio) |
| **Node.js** | nodejs.org | `22.22.3` | MIT | **INSTALLED** |
| **GitHub CLI (`gh`)** | `cli/cli` | `2.23.0` | MIT | **INSTALLED** & authentifiziert |

## 3. In `rokit.toml` für Windows-Studio deklarierte Tools (`CONFIGURED / WINDOWS`)

| Tool | Repo | Lizenz | Zweck auf Windows |
|---|---|---|---|
| **Rojo** | `rojo-rbx/rojo` (`1.936★`) | MPL-2.0 | Live-Sync Studio ↔ Repo & `.rbxl` Build |
| **Selene** | `Kampfkarren/selene` (`856★`) | MPL-2.0 | Luau-Linter (`selene.toml`) |
| **Wally** | `UpliftGames/wally` | MPL-2.0 | Optionaler Paketmanager (`wally.toml`) |
| **Lune** | `lune-org/lune` (`1.006★`) | MPL-2.0 | Standalone-Luau-Runtime (`tests/lune_check.luau`) |
| **Asphalt / Mantle / Blink / Zap** | *(siehe `TOOL_REGISTRY.md`)* | MIT / MPL-2.0 | **RESEARCHED** (optional für spätere Automatisierung) |

## 4. Bewusst AUSGESCHLOSSENE Repositories (mit Grund!)

| Repo | Lizenz / Status | Ausschlussgrund |
|---|---|---|
| `1ForeverHD/TopbarPlus` | **GPL-3.0 / Copyleft** | Nicht mit Closed-/Hybrid-Experience-Lizenzierung ohne Copyleft-Prüfung gemischt |
| `F3XTeam/Building-Tools` | **GPL-3.0** | Copyleft; nicht für Laufzeit-Spielcode benötigt |
| `PepeElToro41/ui-labs` | **GPL-3.0** | Copyleft; nur ggf. als separates Studio-Plugin außerhalb `src/` |
| `Sleitnick/Knit` | **Archiviert / Legacy** | Vom Autor selbst offiziell nicht mehr empfohlen (übermäßige Indirektion) |
| `Roblox/roact` | **Archiviert** | Abgelöst durch React-Lua / Vide / Fusion |
| `Roblox/testez` | **Archiviert** | Eigenes deterministisches Luau-0.748-Harness (`314` Tests) ist schneller & wartungsfrei |
| `red-blox/red` | **Legacy** | Ersetzt durch strikt typisiertes `Remotes.luau` + `SecurityService` |
| `Sleitnick/AeroGameFramework` | **Archiviert** | Legacy-Vorgänger von Knit |

> **Vollständige 70-Repository- & 105+-Tool-Übersicht:** siehe `TOOL_REGISTRY.md` (mit GitHub-Sternen vom 2026-12-04 und Status-Badge pro Tool).
