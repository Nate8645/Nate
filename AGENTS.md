# AGENTS.md — Autonomous AI Game Studio (**60 Rollen** — `v3.0.0-rc1`)

> **Phase-10-Erweiterung (`v3.0.0-rc1` — GLOBAL LAUNCH 2027):** Vollständig ausgebaut auf **60 strukturierte Studio-Rollen** in 5 Departments (*Executive 1–8, Engineering 9–22, Creative 23–35, Business 36–48, Operations 49–60*) — siehe vollständige 60-Rollen-Tabelle & Datei-Ownership in **`STUDIO-MASTERPLAN.md`**.  
> **Ehrlichkeits-Doktrin:** Alle 60 Rollen sind **koordinierte Fachverantwortungen** (keine erfundenen parallelen Subagenten, kein laufender 24/7-Background-Daemon; `"persistent_24_7_daemon": false` in `studio/task-queue.json`). Bestehende Dateien unter `.claude/`, `.claude-plugin/` und `ultra-enterprise-os/` bleiben unberührt.  
> **Aktueller Teststand:** **`1,166 / 1,166` Luau-`0.748`-VM-Tests PASS**, `0` Security-Errors / `0` Warnings, `98/98` Compile, `14/14` Strict.

*(Historische v2.0-Basis-Tabelle unten unverändert erhalten.)*

## Phase-10 60-Rollen-Department-Übersicht (`v3.0.0-rc1`)

- **Executive (1–8):** CEO, CTO, CFO, CMO, COO, Executive Producer, Game Director, Product Director
- **Engineering (9–22):** Senior Roblox Engineer, Senior Luau Engineer, Backend Engineer, Multiplayer Architect, Network Engineer, Distributed Systems Engineer, DataStore Engineer, Security Engineer, Anti-Cheat Engineer, Performance Engineer, Mobile Engineer, DevOps Engineer, Automation Engineer, AI Integration Engineer
- **Creative (23–35):** Creative Director, Art Director, World Designer, Level Designer, Creature Designer, 3D Artist, Animation Engineer, Visual Effects Artist, Lighting Artist, UI Designer, UX Designer, Audio Director, Sound Designer
- **Business (36–48):** Monetization Director, Game Economy Designer, Revenue Analyst, Pricing Strategist, Roblox Marketplace Specialist, Player Retention Specialist, Growth Director, Marketing Strategist, TikTok Specialist, YouTube Specialist, Community Manager, Creator Partnership Manager, Market Researcher
- **Operations (49–60):** Live Operations Director, Seasonal Content Designer, Event Manager, Analytics Engineer, Customer Support Specialist, Localization Specialist, Compliance Specialist, Quality Assurance Director, Automated Testing Engineer, Release Manager, Incident Response Engineer, Final Quality Control Director

*Details, Veto-Rechte & primäre Artefakte jeder einzelnen Rolle: **`STUDIO-MASTERPLAN.md` §2**.*

---

> **Archivnotiz (v2.0.0-rc1 — Phase 3):** Ausgebaut von 30 auf 50 spezialisierte Rollen. Verifizierte Toolchain: `ProfileStore@45c9847` (Apache-2.0), `7× RbxUtil@5437776` (MIT), **13 Windows-Studio-Bridge-Skripte**.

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
| 30 | **Release Manager** | Release | `.rbxlx`-Build, SourceKit-Archiv, Publish-Guide, Checkliste | `releases/`, `docs/PUBLISHING_GUIDE.md`, `RELEASE_CHECKLIST.md` | `v2.0.0-rc1` bereit |

## 20 neue Phase-3-Rollen (#31–#50 — Global Scale, LiveOps, Compliance & SRE)

| # | Rolle | Cluster | Verantwortungsbereich / Arbeitspaket | Primäre Artefakte | Status |
|---:|---|---|---|---|---|
| 31 | **Distributed Systems Architect** | Global Infra | Multi-Place-Topologie, Cross-Server-Architektur (`1M CCU` Ziel) | `GLOBAL_ARCHITECTURE.md`, `SCALING_PLAN.md` | Abgeschlossen |
| 32 | **Site Reliability Engineer (SRE)** | Global Infra | CircuitBreaker, Backoff+Jitter, TTL-Cache, Graceful Degradation | `src/shared/Util/Resilience.luau` | Abgeschlossen |
| 33 | **Cloud Quota & Budget Engineer** | Global Infra | Offizielle 2026 Roblox Limits & 75 % Soft-Cap Backpressure | `src/shared/Util/BudgetTracker.luau` | Abgeschlossen |
| 34 | **MemoryStore Sharding Engineer** | Global Infra | 64-Shard FNV-1a Community-Goals, Hot-Key-Vermeidung | `src/server/Services/CrossServerService.luau` | Abgeschlossen |
| 35 | **Matchmaking & Teleport Engineer** | Global Infra | `TeleportAsync()` + GUID `ReservedServerId` / `VipServerId` | `src/server/Services/MatchmakingService.luau` | Abgeschlossen |
| 36 | **Capacity & Load Modeler** | Performance | Mathematisches `100 → 5M CCU` Quoten- & Bottleneck-Modell | `scripts/simulate-scale.py`, `MILLION_PLAYER_MODEL.md` | Abgeschlossen (sim.) |
| 37 | **Chaos & Fault-Injection Engineer** | Quality | Simulierter DataStore-/MemoryStore-/Messaging-Ausfall | `tests/run_v2_suite.luau` (`15_InfraChaos`) | 38/38 PASS |
| 38 | **Memory & Object-Pool Engineer** | Performance | Generisches Object-Pooling, Double-Release-Schutz, Budgets | `ObjectPool.luau`, `PERFORMANCE_BUDGET.md` | Abgeschlossen |
| 39 | **LiveOps Director** | LiveOps | Versionierte Remote-Config, Rollback, Feature Flags, Kalender | `LiveOpsService.luau`, `LIVE_OPS.md` | Abgeschlossen |
| 40 | **Content Pipeline Architect** | Content | Datengetriebener Pack-Loader (`50` aktiv → `250+` skalierbar) | `CreaturePacks/`, `CONTENT_PIPELINE.md` | Abgeschlossen |
| 41 | **Biome & Multi-World Designer** | Content | 12-Welten-Design, Streaming-Radien, 36 Events, 6 Easter Eggs | `Worlds.luau`, `Events.luau` | Abgeschlossen |
| 42 | **Crafting Systems Designer** | Content | 7 Welt-Ressourcen, 12 deterministische Zero-RNG-Rezepte | `Crafting.luau`, `CraftingService.luau` | Abgeschlossen |
| 43 | **Social & Clan Systems Engineer** | Social | `TextService`-gefilterte Clans (fail-closed!), Turnier-Sync | `ClanService.luau` | Abgeschlossen |
| 44 | **Technical Lighting / Weather Artist** | Art & Tech | Dynamische Wetterzyklen, Adaptive Mobile LOD (`<32 FPS`) | `AtmosphereController.luau` | Abgeschlossen |
| 45 | **Accessibility & Inclusive UX Lead** | UI/UX | Colorblind-Modi, Reduced Motion, UI-Scale, High-Contrast, Subtitles | `DataService.luau`, `AtmosphereController.luau` | Server/Ctrl bereit |
| 46 | **Localization & i18n Lead** | Global | 12 Sprachen × 24 Keys inkl. Arabisch **RTL**, Fallback-Kette | `Localization.luau`, `LOCALIZATION.md` | 14/14 PASS |
| 47 | **Macro-Economy Simulation Analyst** | Economy | 30/90/365-Tage-Simulation, `0,0 %` P2W-Beweis, Creator Rewards | `simulate-economy.py`, `GLOBAL_ECONOMY.md` | Abgeschlossen (sim.) |
| 48 | **Compliance, Privacy & Child-Safety Officer** | Governance | DSGVO/RTBF, COPPA, Zero-Lootbox, `PRISM_PACK_*`, Pass Free Trial | `COMPLIANCE_PRIVACY.md`, `AuditLogService.luau` | Abgeschlossen |
| 49 | **Incident & Disaster Recovery Lead** | Operations | Backup, Rollback ohne `reset --hard`, SEV-1..3 Runbooks | `DISASTER_RECOVERY.md`, `INCIDENT_PLAYBOOK.md`, `BACKUP/ROLLBACK*.ps1` | Abgeschlossen |
| 50 | **OSS License & Supply-Chain Auditor** | Governance | 70-Repo-Audit, MIT/Apache-2.0-Whitelist, GPL-3.0-Ausschluss | `OPEN_SOURCE_INVENTORY.md`, `TOOL_REGISTRY.md` | Abgeschlossen |

## Übergabeprotokoll für neue KI-Sessions
1. Lies zuerst `PROJECT_MEMORY.md`, `BLOCKERS.md` und `TEST_REPORT.md`.
2. Führe nach jeder Codeänderung `bash scripts/run-tests.sh` (Linux/CI) oder `.\scripts\build-windows.ps1` (Windows) aus.
3. Aktualisiere `CHANGELOG.md` und `TEST_REPORT.md` ehrlich mit echten Ausgaben.
