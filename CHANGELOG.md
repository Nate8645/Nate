# CHANGELOG.md

Alle relevanten Änderungen an **STEAL & SURVIVE 2027** werden hier dokumentiert (Format nach Keep a Changelog).

## [0.9.0-rc1] — 2026-12-04

### Hinzugefügt
- **Phase Zero & Toolchain:** Offizielles `luau-lang/luau@0.748` (`luau`, `luau-analyze`, `luau-compile`) kompiliert, `stylua 2.6.0` integriert, `rokit.toml` mit allen aktuellen 2026-Versionen gepinnt (`rojo@7.7.1`, `lune@0.11.2`, `selene@0.33.0`, `luau-lsp@1.70.1`, `wally@0.3.2`, `pesde@0.7.6`), `.github/workflows/ci.yml`, `.mcp.json.example` (Roblox Studio Built-in MCP Server, Nov 2026).
- **Shared Core (`src/shared/`):** `Constants`, `Types`, `Rarities` (8 Stufen = 100 %), `Creatures` (15 originelle Kreaturen + `RegisterCreature()` für 100+), `Upgrades` (6 Tracks, 5 Themes, 4 Dekos, 7 Trophäen), `Events` (6 virale Events + 3 Easter Eggs), `Monetization` (5 Game Passes, 5 Dev Products, alle ID=0 Platzhalter, 0 Paid Random Items), `AudioConfig`, `Remotes`, `MathUtil`, `Sanitizer`, `EconomyCalc`, `CreatureModelBuilder`.
- **Server (`src/server/`):** `init.server.luau` + 11 modulare Services (`SecurityService`, `DataService`, `AnalyticsServiceWrapper`, `LeaderstatsService`, `FeedbackService`, `WorldBuilder`, `BaseService`, `CreatureService`, `RaidService`, `EventService`, `MonetizationService`) + vendored **ProfileStore** (Apache-2.0, commit `45c9847`).
- **Client & UI (`src/ui/`, `src/client/`):** Neon-Cyber Design-System (`Theme`, `Components`), `HudController` (30s-Onboarding, Event/Boss-Bar, Raid-Alert, Toasts), `PanelsController` (Base, Codex, Fusion, Shop, Settings/Feedback), `AnimationController` (6 Stile, Culling, Low-GFX), `SoundController` (Nil-Guard), `InputController` (PC + Mobile Touch + Gamepad), `VisualEffectsController` (3D-Heimkehr-Guide-Beam, Floating Gains, Meteor-Shockwaves).
- **Assets (`assets/`):** `game_icon.png`, 3 16:9-Thumbnails (`thumbnail_1_heist.png`, `thumbnail_2_creatures.png`, `thumbnail_3_boss_meteor.png`), 13 originale lizenzfreie `.wav`-Dateien + `MANIFEST.json`.
- **Build, Tests & Export:** `tests/MockRoblox.luau`, `tests/run_all.luau` (35/35 bestanden), `tests/lune_check.luau`, `scripts/build-rbxlx.py`, `scripts/generate-audio.py`, `scripts/static-security-audit.py`, `scripts/run-tests.sh`, `scripts/run-luau-tests.py`, `scripts/install-windows.ps1`, `scripts/build-windows.ps1`, `scripts/studio-setup.luau`, `releases/StealAndSurvive2027.rbxlx`, `releases/StealAndSurvive2027-SourceKit.zip`.
- **Persistentes KI-Gedächtnis & Docs:** Alle 17 Root-Dokumente + 4 `docs/`-Guides + Projekt-Skill `.claude/skills/steal-survive-roblox/SKILL.md`.

### Behoben
- `RaidService.luau`: Überlauf bei Vault-Rückerstattung (Intercept / Timeout / Disconnect) wird nun verlustfrei ins sichere `Energy`-Konto geleitet statt bei `VaultCapacity` abgeschnitten zu werden.
- `CreatureModelBuilder.luau`: Entfernten fehlerhaften `scale.Magnitude`-Ausdruck auf `number` bereinigt.
