# SKILLS_REGISTRY — Projekt-Skills & Roblox-Studio-MCP-Skills (`v2.0.0-rc1`)

> Bestehende Repository-Skills außerhalb dieses Projekts bleiben vollständig unverändert.

## 1. Projekt-Skill (im Repo aktiv)
- **`.claude/skills/steal-survive-roblox/SKILL.md`** — Maßgeschneiderter Engineering-Skill für *STEAL & SURVIVE 2027* (`v2.0.0-rc1`, 60 `src/`-Module, 314 VM-Tests, 13 Windows-Bridge-Skripte, 32 Root-Memory-Docs):
  - Server-authoritative Luau `--!strict` Architektur (`src/shared`, `src/server`, `src/client`, `src/ui`)
  - Nutzung der vendored Module (`ProfileStore`, `RbxUtil/{Signal,Trove,Spring,Shake}`)
  - Schema-v2-Konventionen (`CodexMutations`, `Quests`, `Seasons`, `TutorialCompleted`)
  - Fair-Play- & Compliance-Regeln (0 P2W, 0 paid random items, 0 Fake-IDs, R15 DevEx)
  - 6-Gate-Verifikationsbefehl (`bash scripts/run-tests.sh` / `.\RUN-TESTS.ps1`)
  - Kreaturen-Erweiterung auf 100+ via `Creatures.RegisterCreature()`

## 2. Offizielle Roblox Studio MCP Built-in Skills (Windows PC, ab Nov. 2026)
Sobald Roblox Studio 2026+ mit aktiviertem MCP Server (`%LOCALAPPDATA%\Roblox\mcp.bat` via `.\CONNECT-STUDIO.ps1`) läuft, stellt Roblox direkt bereit:
- **`rbx-open-cloud-usage`** — Sichere Open-Cloud-Aufrufe via `open_cloud_invoke` (ohne manuell kopierte API-Keys)
- **`rbx-permissions`** — Prüfung von Place-/Creator-Rechten vor Änderungen
- **`rbx-import-asset`** — Geführter Import von Audio-/Mesh-/Bild-Assets (ideal für unsere 13 WAVs in `assets/audio/`)
