# PROJECT_MEMORY — Persistentes KI-Langzeitgedächtnis (`v1.0.0-rc2`)

- **Projekt:** **STEAL & SURVIVE 2027** — echtes, server-autoritäres Roblox-Spiel (Luau `--!strict`)
- **Repository:** `Nate8645/Nate` · **Aktiver Branch:** `arena/b75b80b7-nate`
- **Aktuelle Version:** `v1.0.0-rc2` (Schema `v2`) · **Vorheriger Pre-Release:** `v0.9.0-rc1` (`59b5360`)
- **Letztes Update:** 2026-12-04 (UTC)
- **Unabhängigkeit:** 100 % unabhängig von Arena.ai (Windows PC + Roblox Studio + 6 `.ps1` Root-Skripte)

## Unantastbare Invarianten
1. **Unveränderte fremde Projekte im Repo:** `.claude-plugin/`, `ultra-enterprise-os/`, vorbestehende `.claude/`-Skills werden **nicht** geändert.
2. **Kein Live-Publish ohne ausdrückliche Nutzer-Freigabe.**
3. **Ehrliche Test-Trennung:** Statisch (Gates 1–4, 6) & Luau 0.748 VM (55/55 PASS) ≠ echte Roblox Studio Playtests (`S1–S12` = 0/12 OFFEN).
4. **Fair-Play & Compliance:** 0 Pay-to-Win, 0 bezahlte Zufallsbelohnungen/Lootboxen, 0 manipulatives FOMO, 0 Kauf-/Share-Zwang, **0 Fake-IDs** (`GamePassId = 0`, `ProductId = 0`, `AudioConfig.AssetId = nil`).
5. **Avatar-Typ R15** für U.S. 18+ DevEx `$0.0054/R$` (vs. `$0.0038/R$` Standard).
6. **AI Look-Dev Previews** (`assets/marketing/preview_{nexus_lobby,biomes_bases}.png`) sind **keine** echten Studio-Screenshots — nach Studio-Playtest `S2` durch echte Screenshots ersetzen.
7. **GitHub Sandbox Workarounds:**
   - `.github/workflows/` benötigt Token-Scope `workflows` → CI-Template liegt unter `docs/ci-workflow-template.yml`.
   - `uploads.github.com` ist in der Sandbox blockiert → `.rbxlx` & `SourceKit.zip` liegen direkt im Repo unter `releases/` und werden im GitHub-Release über Raw-Tag-URLs direkt verlinkt + via `codeload.github.com` byte-verifiziert!

## Architektur-Kurzfassung (`v1.0.0-rc2`)
- **Shared (`src/shared/`):** `Constants` (`1.0.0-rc2`, Schema `v2`), `Types`, `Net/Remotes` (10 S→C, 25 C→S), `Util/{EconomyCalc,MathUtil,Sanitizer}`, `Config/{Rarities (8+6 Mutationen),Creatures (20),Upgrades,Events (6),Monetization (7+7),AudioConfig (13 WAVs),Quests,Seasons (4)}`, `Procedural/CreatureModelBuilder`, `Vendor/{Signal,Trove,Spring,Shake}.luau` (`Sleitnick/RbxUtil@5437776`, MIT).
- **Server (`src/server/`):** `init.server.luau` + **12 Services** (`Security`, `Data`, `AnalyticsServiceWrapper`, `Leaderstats`, `Feedback`, `WorldBuilder`, `Base`, `Creature`, `Raid`, `Event`, `Monetization`, `QuestService`) + `Vendor/ProfileStore.luau` (Apache-2.0).
- **Client (`src/client/`):** `init.client.luau` + **6 Controller** (`Animation`, `VisualEffects`, `Hud`, `Panels`, `Sound`, `Input`).
- **UI (`src/ui/`):** `Theme.luau` (`MinTouchSize = 48`), `Components.luau`.
- **Windows Bridge (Root):** `START-ROBLOX.ps1`, `INSTALL-TOOLS.ps1`, `BUILD-GAME.ps1`, `CONNECT-STUDIO.ps1`, `RUN-TESTS.ps1`, `RELEASE-CHECK.ps1`.

## Offene Schritte für den Nutzer (Windows PC)
1. Repo pullen oder `.rbxlx` / `SourceKit.zip` aus GitHub Pre-Release `v1.0.0-rc2` laden.
2. `.\START-ROBLOX.ps1` ausführen → `S1–S12` aus `docs/STUDIO_QA_PLAYBOOK.md` testen.
3. Optional: 13 `.wav`-Dateien im Creator Hub hochladen & IDs in `AudioConfig.luau` eintragen.
4. Echte Studio-Screenshots erstellen (ersetzen `preview_*.png` & optional Münz-Motiv in `thumbnail_1_heist.png`).
5. Erst nach Freigabe: Spiel auf Roblox veröffentlichen, 7 Game Passes + 7 Dev Products im Creator Dashboard anlegen (`MONETIZATION.md`), Regional Pricing aktivieren, IDs in `Monetization.luau` eintragen, `.\RELEASE-CHECK.ps1 -AllowConfiguredIds` ausführen.
