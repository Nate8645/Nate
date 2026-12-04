# AGENTS.md — Autonomous AI Game Studio (30 Rollen)

> **Phase-2-Erweiterung (`v1.0.0-rc2`):** Alle 30 Rollen arbeiten jetzt zusätzlich mit den tatsächlich verifizierten Werkzeugen `Sleitnick/RbxUtil` (`Signal`, `Trove`, `Spring`, `Shake` — Tech Art / VFX / UI / Gameplay), 6 Windows-Studio-Bridge-Skripten + offiziellem Roblox Studio MCP (`%LOCALAPPDATA%\Roblox\mcp.bat` — Build / DevOps / QA) und der erweiterten 55-Test-Luau-VM-Suite + `docs/STUDIO_QA_PLAYBOOK.md` (`S1–S12` — QA / Security / Release).

> **Umgebungshinweis (Ehrlichkeits-Doktrin):** Die Arena.ai-Sandbox unterstützt in dieser Session **keine nativen parallelen Subagenten-Spawns**. Alle 30 spezialisierten Rollen werden deshalb gemäß Mission §3 als klar getrennte, strukturierte **Arbeitspakete** mit eindeutiger Datei-Ownership und Cross-Review-Gates bearbeitet. Bestehende Agentendefinitionen unter `.claude/agents/` und `ultra-enterprise-os/` bleiben davon unberührt.

## Führungs- & Steuerungsprinzip
- **CEO (#1) & CTO (#2)** koordinieren Arbeitspakete, wachen über den **Zero-Cost Guard** (keine kostenpflichtigen APIs/Plugins/Ads ohne Freigabe) und geben Gates erst nach echten Verifikationsergebnissen frei.
- **Security (#24), Anti-Cheat (#25) & QA (#27)** haben ein verbindliches Veto-Recht vor Release-Markierungen.

## Vollständige 30-Rollen-Matrix

| # | Rolle | Cluster | Verantwortungsbereich / Arbeitspaket | Primäre Artefakte | Status |
|---:|---|---|---|---|---|
| 1 | **CEO** | Executive | Geschäftsziele, Free-first Guard, Go/No-Go, Priorisierung | `MASTER_PLAN.md`, `BLOCKERS.md`, `RELEASE_CHECKLIST.md` | Aktiv |
| 2 | **CTO** | Executive | Tech-Stack, Toolchain-Entscheidungen, CI/CD, Qualitäts-Gates | `ARCHITECTURE.md`, `TOOL_REGISTRY.md`, `.github/workflows/ci.yml` | Aktiv |
| 3 | **Game Director** | Creative | Vision, 30-Sekunden-Einstieg, Kernloop, Fair-Heist-Balance | `GAME_DESIGN.md`, `ROADMAP.md` | Abgeschlossen (v0.9) |
| 4 | **Roblox Market Researcher** | Research | 2026/2027 Top-Charts, Marktlücken, DevEx & Policies | `docs/MARKET_RESEARCH.md` | Abgeschlossen |
| 5 | **GitHub Researcher** | Research | OSS-Evaluation (Rojo, Rokit, Lune, ProfileStore, StyLua, Luau) | `TOOL_REGISTRY.md`, `src/server/Vendor/ProfileStore.luau` | Abgeschlossen |
| 6 | **Tool Integration Engineer** | Platform | Kompilierung Luau 0.748, StyLua 2.6.0, Windows PowerShell Installer | `rokit.toml`, `scripts/install-windows.ps1`, `scripts/build-rbxlx.py` | Abgeschlossen |
| 7 | **MCP Integration Engineer** | Platform | Built-in Roblox Studio MCP (Nov 2026 `open_cloud_invoke`) | `.mcp.json.example`, `docs/STUDIO_IMPORT_GUIDE.md` | Konfiguriert (lokal) |
| 8 | **Skills Engineer** | Platform | Projekt-Skill & Registry für nahtlose KI-Fortsetzung | `SKILLS_REGISTRY.md`, `.claude/skills/steal-survive-roblox/SKILL.md` | Abgeschlossen |
| 9 | **Roblox Architecture Engineer** | Engineering | Rojo-Tree, Services-Trennung, Lifecycle, Remote-Verträge | `default.project.json`, `src/shared/Net/Remotes.luau`, `ARCHITECTURE.md` | Abgeschlossen |
| 10 | **Senior Luau Developer** | Engineering | `--!strict` Typen, `MathUtil`, `Sanitizer`, `Constants`, Codequalität | `src/shared/Types.luau`, `src/shared/Constants.luau`, `src/shared/Util/` | Abgeschlossen |
| 11 | **Gameplay Developer** | Engineering | Spawning, Carry-Home, 3-zu-1-Fusion, Events, Co-op Boss | `CreatureService.luau`, `EventService.luau`, `BaseService.luau` | Abgeschlossen |
| 12 | **Multiplayer Engineer** | Engineering | 8-Plot-Zuweisung, Fair Raids, Intercepts, Sync & Disconnect-Cleanup | `RaidService.luau`, `init.server.luau`, `LeaderstatsService.luau` | Abgeschlossen |
| 13 | **World Designer** | Art & World | Nexus Rift, 4 Biome, Neon-Speedways, Secret Sky Island, Easter Eggs | `src/server/Services/WorldBuilder.luau` | Abgeschlossen |
| 14 | **3D Environment Artist** | Art & World | Futuristische 2027 Beleuchtung, Bloom/Atmosphere, Basis-Etagen & Dekor | `WorldBuilder.luau`, `BaseService.luau` | Abgeschlossen |
| 15 | **Character Designer** | Art & World | R15-Kompatibilität (18+ DevEx), Dash/Carry-Pacing, Emote-VFX | `default.project.json`, `VisualEffectsController.luau` | Abgeschlossen |
| 16 | **Creature Designer** | Art & World | 15 originelle Kreaturen, 8 Seltenheiten, Silhouetten, 100+ Registry | `Creatures.luau`, `Rarities.luau`, `CreatureModelBuilder.luau` | Abgeschlossen |
| 17 | **Animation Engineer** | Art & World | 60-FPS Client-Animationen (6 Stile), Distanz-Culling, Low-GFX | `src/client/Controllers/AnimationController.luau` | Abgeschlossen |
| 18 | **UI Designer** | UI/UX | Neon-Cyber Design-System, Glas-Panels, Gradienten, Rarity-Chips | `src/ui/Theme.luau`, `src/ui/Components.luau` | Abgeschlossen |
| 19 | **UX Designer** | UI/UX | 30s-Onboarding, Guide-Beam, Mobile Touch (48px+), Gamepad | `HudController.luau`, `PanelsController.luau`, `InputController.luau` | Abgeschlossen |
| 20 | **Sound Designer** | Audio | 13 originelle `.wav` SFX/Ambient + fehlerfreier Nil-Guard | `scripts/generate-audio.py`, `assets/audio/`, `AudioConfig.luau`, `SoundController.luau` | Abgeschlossen (Upload offen) |
| 21 | **Economy Designer** | Economy | Income-Kurven, Fusion-Effizienz, Vault-Caps, Offline-Earnings, Prestige | `EconomyCalc.luau`, `Upgrades.luau`, `ECONOMY.md` | Abgeschlossen |
| 22 | **Monetization Engineer** | Economy | Fair-Play Shop, idempotentes `ProcessReceipt`, `PolicyService`, DevEx | `Monetization.luau`, `MonetizationService.luau`, `MONETIZATION.md` | Abgeschlossen (IDs offen) |
| 23 | **DataStore Engineer** | Backend | `ProfileStore` Session Locking, Migration, Auto-Save, `BindToClose` | `DataService.luau`, `Vendor/ProfileStore.luau` | Abgeschlossen |
| 24 | **Security Engineer** | Security | Zero-Trust Remotes, Sanitizer, Static Security Audit, Secrets-Schutz | `SECURITY.md`, `scripts/static-security-audit.py`, `Sanitizer.luau` | Abgeschlossen |
| 25 | **Anti-Cheat Engineer** | Security | Token-Bucket Rate Limiter, Speed-Monitor, Anti-Dupe UID-Ledger | `src/server/Services/SecurityService.luau` | Abgeschlossen |
| 26 | **Performance Engineer** | Quality | StreamingEnabled, Culling, Schatten-Budget, 1000-Tick-Benchmark | `AnimationController.luau`, `TEST_REPORT.md` | Abgeschlossen (lokal) |
| 27 | **QA Engineer** | Quality | MockRoblox Harness, 35 automatisierte VM-Tests, Studio-Testplan | `tests/MockRoblox.luau`, `tests/run_all.luau`, `TEST_REPORT.md` | Lokal bestanden / Studio offen |
| 28 | **Viral Marketing Specialist** | Growth | Icon, 3 Thumbnails, SEO-Texte, 10 TikToks, 10 Shorts, Trailer | `assets/marketing/`, `docs/MARKETING_KIT.md` | Abgeschlossen |
| 29 | **Analytics Specialist** | Growth | `AnalyticsService` Funnel-, Economy- & Feedback-Telemetrie | `AnalyticsServiceWrapper.luau`, `FeedbackService.luau` | Abgeschlossen |
| 30 | **Release Manager** | Release | `.rbxlx`-Build, SourceKit-Archiv, Publish-Guide, Checkliste | `releases/`, `docs/PUBLISHING_GUIDE.md`, `RELEASE_CHECKLIST.md` | RC1 bereit |

## Übergabeprotokoll für neue KI-Sessions
1. Lies zuerst `PROJECT_MEMORY.md`, `BLOCKERS.md` und `TEST_REPORT.md`.
2. Führe nach jeder Codeänderung `bash scripts/run-tests.sh` (Linux/CI) oder `.\scripts\build-windows.ps1` (Windows) aus.
3. Aktualisiere `CHANGELOG.md` und `TEST_REPORT.md` ehrlich mit echten Ausgaben.
