# STEAL & SURVIVE 2027 (`v2.1.0-rc1` — PREMIUM GAME DESIGN EDITION)

Ein **echtes, server-autoritäres, faires, global skalierbares Roblox-Spiel** (Luau `--!strict`, Rojo, `ProfileStore`, `Sleitnick/RbxUtil`, `fraktality/spr`) — vollständig unabhängig von Arena.ai für Windows PC, Smartphone, Tablet, Controller & Roblox Studio entwickelt.

> **Transparenter Verifikationsstatus (`v2.1.0-rc1` Pre-Release — `2026-12-04`):**
> - **Statische & lokale Prüfungen:** **6/6 Gates** (5 aktiv + StyLua im Container übersprungen; manuell nach `stylua.toml` formatiert) — **`622 / 622` echte Luau-0.748-VM-Tests bestanden** (`55` Baseline + `313` v2.0 + `209` v2.0-rc2 + `17` v2.0-rc3 + `10` v2.0-rc4 3D-Z-Fighting- & Handoff-Tests + **`18` v2.1.0-rc1 Tutorial- & Premium-Tests**, `0` FAIL), **`77 / 77` Luau-Dateien kompiliert**, **`10 / 10` strikte Module ohne TypeError**, **`58` First-Party + `10` Vendor-Dateien + `52` Remote-Keys + `9` Client-Controller ohne Security-Fehler/Warnung**.
> - **Echte Roblox Studio Playtests (`S1–S25`):** **RC4-`F5`-Test bestätigte:** Client & Server OK, flackerfrei, externes Plugin `5654704133` deaktiviert. **Erneuter Windows/macOS Studio-`F5`-Test mit `v2.1.0-rc1` (Tutorial `[H]`, HUD-Button, 3D-Pfeil, Wayfinders & Meilensteine) steht noch aus** (Linux-Sandbox hat kein Roblox Studio).
> - **Kostenlose, lizenzkonforme Ressourcen:** 100 % eigene prozedurale 3D-Geometrie, **24** eigene lizenzfreie WAV-Dateien (`AssetId = nil` bis zum Creator-Hub-Upload), vendored MIT/Apache-2.0 (`ProfileStore`, `RbxUtil`, `spr`), **0** unsichere externe Plugins/Skripte.
> - **Roblox Live-Publishing & Umsätze:** Noch **nicht** veröffentlicht (`14` Monetarisierungs-IDs bewusst auf `0`, Sub-Place-`PlaceId`s auf `0`, Ist-Umsatz `0 R$`, **keine kostenpflichtigen Dienste aktiviert**). Aktivierung siehe [`docs/MONETIZATION_ACTIVATION_GUIDE.md`](docs/MONETIZATION_ACTIVATION_GUIDE.md). `1M+ CCU` ist ein **rechnerisches Architekturmodell**, kein nachgewiesener Live-Traffic.

---

## Direkte Downloads & Windows 1-Klick-Start

> **Windows Schnellstart:** Repo herunterladen/entpacken → Rechtsklick auf **`LAUNCH-GAME.ps1`** → *Mit PowerShell ausführen* (prüft RAM/Disk, erkennt Roblox Studio, validiert `.rbxlx`, bereitet offizielles `mcp.bat` vor, startet Studio & zeigt den Test-Guide — **0 Zwangsinstallationen, 0 automatisches Live-Publishing!**).

| Datei | Beschreibung | Pfad im Repo |
|---|---|---|
| **Roblox Studio Place (`.rbxlx`)** | Direkt per Doppelklick in Roblox Studio öffnen (**94 Instanzen, 68 Scripts** — inkl. interaktivem Tutorial `[H]`, permanentem HUD-Button, 3D-Richtungspfeil, Wayfinders & `0` Z-Fighting!) | [`releases/StealAndSurvive2027.rbxlx`](releases/StealAndSurvive2027.rbxlx) |
| **Komplettes Source-Kit (`.zip`)** | Gesamter Quellcode, **24 WAV-Audios**, **14 PNG-Konzept-Assets (10 Thumbnails!)**, **14 Windows-Bridge-Skripte (inkl. `LAUNCH-GAME.ps1`)**, Tests (`622`), Simulatoren & alle Docs | [`releases/StealAndSurvive2027-SourceKit.zip`](releases/StealAndSurvive2027-SourceKit.zip) |
| **30-Tage-Launch-Plan** | Tag-1–30-Plan, Trailer-Storyboard, **30 TikToks**, **30 YouTube Shorts** & Creator-Outreach (0 € Ad-Spend!) | [`LAUNCH_PLAN_30_DAYS.md`](LAUNCH_PLAN_30_DAYS.md) |
| **Monetization Activation Guide** | Schritt-für-Schritt Roblox Creator Dashboard Anleitung für alle **14 Produkte** | [`docs/MONETIZATION_ACTIVATION_GUIDE.md`](docs/MONETIZATION_ACTIVATION_GUIDE.md) |

---

## Was ist neu in `v2.1.0-rc1` (PREMIUM GAME DESIGN EDITION)?

- **Interaktives Tutorial-System (`[H]` + permanenter HUD-Button):** Immer sichtbarer **`📖 TUTORIAL [H]`**-Button oben rechts (min. `48 px` Touch-Ziel), `H`-Taste / Controller `Select` / `Esc` & `B`, **6 geführte Kapitel** (DE/EN) inkl. Basis-Claim, Kreatur sammeln, heimbringen, Vault-Geld verdienen, Upgrade kaufen & Fair-Play Diebstahl/Verteidigung, komplette **Steuerungs-Übersicht für PC, Smartphone, Tablet & Controller**, jederzeit **wiederholbar** (`RestartTutorial`, ohne Doppel-Belohnungs-Exploit!) oder **überspringbar**.
- **Animierter 3D-Richtungspfeil & 3D-Wegweiser:** Client-seitiger `SmoothPlastic`-Chevron-Pfeil + Distanz-Plakette + `TutorialWelcomeKiosk` & **5 Biom-/PvP-Wegweiser**, **3 Low-Poly-Plaza-Bäume** & **4 Sitzbänke** — **0 koplanare Flächen, 0 3D-Überschneidungen, 0 Neon!**
- **Premium 2027 Polish & Progression:** `Mk.II/Mk.III` Evolutions-Kronen + Raritäts-Sterne (`★`), architektonische Basis-Gesimse (`BackWallCap`/`SideWallCap`), Inventar-KPI-Leiste, **6 kostenlose Karriere-Meilensteine** (`ClaimMilestone`), **24 eigene WAV-SFX** (+4 neue Tutorial-/Milestone-Sounds) & **adaptives Mobile-/Low-End-PC-FPS-Tiering** (`HIGH`/`BALANCED`/`LOW`).

---

## Was ist neu in `v2.0.0-rc4` (VISUAL STABILITY & ZERO-Z-FIGHTING HOTFIX)?

- **Sichere, atomare Übergabe `SS27_StarterSafeZone → SS27_World`:** Im `.rbxlx` liegen nur 2 strikt überlappungsfreie Teile (`StarterSafeFloor` + `StarterSpawnLocation`). Nach dem Bau von `SS27_World` prüft `WorldBuilder.VerifyFinalGroundReady()` Bodenplatte, `LobbySpawn`, alle 8 `PlotPad`s & das tiefe unsichtbare Kollisions-Fangnetz (`topY = -25`, `Transparency = 1`), hebt frühe Spieler sicher an und entfernt `SS27_StarterSafeZone` im selben Frame (**nur 1 sichtbare Bodenplatte!**). Bei Fehlern bleibt `SS27_StarterSafeZone` automatisch aktiv.
- **0 koplanare Flächen & 0 3D-Durchdringungen (`500+` geprüfte Teile):** Koplanaren `OuterHorizonRim` (`Y = 0.00 == 0.00`), `OptInPvpRingTrim` (`Y = 1.80 == 1.80`), überlappende Biome-`RimGlow`- & `AstralRim`-Zylinder sowie `Glass`-über-`Neon`-Scheiben vollständig entfernt; alle 4 Biome & PvP-Ring in komplett freie Zwischensektoren (`r = 90`) verschoben; alle 8 Straßen, Portalbögen & `BaseService`-Etagen/Trims/Dekos sauber getrennt.
- **5 Effekte standardmäßig `false` (`Constants.luau`):** `DEFAULT_BLOOM_ENABLED`, `DEFAULT_DYNAMIC_WEATHER_ENABLED`, `DEFAULT_CAMERA_SHAKE_ENABLED`, `DEFAULT_PULSING_NEON_ENABLED`, `DEFAULT_LIGHTING_ANIMATIONS_ENABLED` + `Lighting.Technology = "ShadowMap"` & statisches Tageslicht `ClockTime = 14.0` (später einzeln wieder aktivierbar).
- **Automatisierter 3D-Z-Fighting-Test (`tests/run_v2_rc4_visual_suite.luau`):** Echte 3×3-`CFrame`-Rotation in `MockRoblox.luau` — **`604 / 604` Tests PASS** (`0` FAIL)!

---

## Was ist neu in `v2.0.0-rc3` (CRITICAL STUDIO HOTFIX)?

- **Eingebetteter Starter-Boden & Spawn direkt in `.rbxlx`:** `Workspace.SS27_StarterSafeZone` (`ModelStreamingMode = Persistent`) mit `StarterSafeFloor` (`420×12×420`, `Anchored`, `CanCollide`, Top `Y = -0.25`) + `StarterSpawnLocation` (`(0, 0.25, 34)`, `Enabled`, `Neutral`, `Duration = 0`). Spieler spawnen ab Frame 0 auf festem Boden!
- **Server-Boot-Hänger behoben (`CrossServerService.luau`):** `pcall`-Rückgabewert-Bug (`local canCloud = pcall(...)`) korrigiert, Studio (`IsStudio()` / `PlaceId == 0`) nutzt sofort `MemoryFallback`, und Live-Cloud-`SubscribeAsync` läuft non-blocking via `task.spawn`.
- **Sofortiger Offline-Studio-Modus (`DataService.luau`):** Bei `IsStudio() and PlaceId == 0` 0-ms `LocalStudioMock` ohne DataStore-API-Aktivierung; auf veröffentlichten Places (`PlaceId > 0`) bleibt `ProfileStore` voll aktiv.
- **`StreamingEnabled = false` im Start-Place + XML-`<float>`-Fix:** Alle 8 Basen (neu inkl. sichtbarer **`PlotPad_1..8`**-Fundamente!) & alle 4 Biome sofort sichtbar & kollisionsfest; doppelte Absicherung via `Persistent` + `RequestStreamAroundAsync`.
- **Boot-Gate + 4-Hz Under-Map-Respawn-Watchdog + Safe-Teleport:** Hält frühe Spieler auf dem Starter-Pad bis `isWorldReady`, setzt Velocity zurück, behandelt `PrimaryPart == nil` und rettet Spieler unter `Y = -20` oder außerhalb `r = 250` automatisch zurück auf festen Boden.
- **Detaillierte Service- & Client-Boot-Logs:** Jedes Modul loggt `[START]/[OK]/[ERROR]` inkl. Millisekunden in Studio Output.
- **Client-Regression (`v2.0.0-rc2`) behoben (`init.client.luau` & `Theme.luau`):** Alle **5** fehlerhaften `Remotes.Names.*`-Keys & alle **6** nicht existierenden Controller-Methoden korrigiert + `SfxVolume`, `RequestState`, `EquipAudioMood`, `VisualEffect`, `Celebration`, `ServerMissionUpdate` verdrahtet.
- **Verschärfter Security- & Integrity-Audit (`594 / 594` VM-Tests):** Scannt jetzt zusätzlich Vendor-Module, blockiert numerisches `require()`, `InsertService`/`GetObjects`/`HttpGet`, `pcall`-Return-Drops, ungültige Remote-Namen & fehlende Controller-Methoden + führt `init.server.luau` & `init.client.luau` End-to-End im Luau-0.748-VM-Test aus!

---

## Was ist neu in `v2.0.0-rc2` (Phase 4 — Global Production & Launch Edition)?

- **100 einzigartige 3D-Kreaturen (`+50` in `Pack04–Pack06`, `300` Evolutionsnamen, `24` 3D-Silhouetten, `10` Animationsstile inkl. `coil`/`stalk`, `0` fehlende `NativeCreatures`!).**
- **Alle 12 interaktiven Client-UI-Panels fertig & verdrahtet (NULL tote Buttons!):** `BASE`, **`BAG` (Inventory: Suche, 6 Filter, 5 Sorts, Bulk-Lock, ★ Favoriten, Skins, Cap 200)**, `CODEX`, `FUSE`, **`CRAFT` (7 Ressourcen / 12 Zero-RNG-Rezepte)**, **`CLAN` (TextBox + Leaderboard + 1-Klick-Join)**, **`WORLDS` (12-Welten-Atlas + Fast Travel + `TeleportAsync`)**, **`PVP` (Opt-In Duel Ring, Standard: Peace Mode, 0 Verlust)**, `QUESTS`, **`SHOP` (Purchase Confirm Modal + `RestorePurchases` + Pass Trial vs Owned + `600s`/`2/h` Cooldown)**, **`A11Y` (Colorblind, Reduced Motion, High Contrast, Untertitel, UI-Scale, 12 Sprachen + Arabisch RTL)**, `MENU`.
- **Volle Gamepad-Controller-Steuerung (`InputController.luau`):** `LB/RB` Tab-Cycle, `B` schließen/Dash, `X` Vault, `Y` Shield, `L2` Dash, `DPad` Schnellzugriffe, automatische Glyph-Umschaltung.
- **Adaptive Million-Player-Infrastruktur (`CrossServerService.ADAPTIVE_TIERS`):** `T1_Standard` (`1×64@25s`) → `T2_FrontPage` (`2×128@90s`) → `T3_MillionScale` (`2×256@240s`) → `T4_HyperScale` (`4×512@300s`), Multi-HashMap-Aggregation, Dead-Letter-Queue, geshardete `SortedMap`s (`1..16`), regionale Topics, `GlobalEventSync`, idempotente `CommitGlobalTransaction` w/ Rollback, 2026-Throttle-Codes (`GameServerThrottled`/`ExperienceThrottled`/`429`/`503`), **Schema v4** + DataStore-Ausfall-Notfallpuffer + Server-Recovery-Tokens!
- **Welt, Bosse & Audio:** **Alle 5 Co-op Bosse** mit **3-Phasen-Übergängen** (`P1→P2≤50%→P3≤25%` + freie Crafting-Drops!), 4 animierte `TAG_WORLD_PORTAL`-Portale, `OptInPvpDuelRing`, **`12/12` Wetter-Presets** (`+BubbleCurrent`, `+HighClouds`, `+DigitalMist`, `+GoldenDust`), **`20` originale `.wav`-SFX (`+7`)**.
- **2 neue MIT-Vendor-Bibliotheken:** `RbxUtil/PID.luau` & `fraktality/spr.luau` (sanfte UI-Spring-Übergänge, respektiert `ReducedMotion`!).
- **Komplettes 10-Thumbnail-Set (`assets/marketing/`):** `thumbnail_1_heist.png` ersetzt (**0 Goldmünzen!**) + **Thumbnails 4–10** neu (alle ehrlich als **AI Concept Art** beschriftet!).

---

## Basis aus `v2.0.0-rc1` (Phase 3 — vollständig erhalten)

### 1. Distributed Infrastructure & Resilience (`100` → `1M+` CCU Architekturziel)
- **`Resilience.luau`:** `CircuitBreaker` (`CLOSED`/`OPEN`/`HALF_OPEN`), Exponential Backoff + Jitter, TTL-Cache, FNV-1a 32-Bit Sharding (`MakeShardedKey`) & deterministisches A/B-Rollout-Hashing.
- **`BudgetTracker.luau`:** Kodiert die **offiziellen Roblox-Quoten 2026** (Juli 2026 DataStore, MemoryStore `100K RU/min` & `~5K W/min/Key`, Mai 2026 MessagingService `1 KiB`) mit **75 % Soft-Cap Backpressure**.
- **`CrossServerService.luau`:** 64-Shard `MemoryStoreService` Community-Goals (`10.000` lokale Ops in `2,83 ms`), globale `MessagingService`-Rare-Drop-Highlights (`<= 1 KiB`), `SortedMap` Clan-Turnier-Rankings.
- **`MatchmakingService.luau`:** 100 % moderne 2026-APIs — `TeleportService:TeleportAsync()` + GUID `TeleportOptions.ReservedServerId` / `VipServerId` (keine veralteten `ReserveServer*`-APIs!).
- **`LiveOpsService.luau`:** Versionierte Remote-Config mit 10-stufigem Rollback, `0–100%` Feature Flags (`TradingEnabled = false`!), harten Multiplikator-Clamps, Maintenance Mode & Purchase Kill-Switch (gesperrte Admin-Allowlist, kein RCE).
- **`AuditLogService.luau` & Schema v3 (`DataService`):** 500-Entry Security-Ringbuffer + **DSGVO Right-to-be-Forgotten** (`ErasePlayerDataRTBF`, `PurgeUserEntries`), `v0→v1→v2→v3`-Migration, `180s±45s` Auto-Save-Jitter, delta-dirty `LeaderstatsService`.
- **`ObjectPool.luau` & `AtmosphereController.luau`:** Generischer Pool mit Double-Release-Schutz, dynamisches Wetter, **Adaptive Mobile LOD** (`High/Medium/Low` nach realem Frame-`dt`), Barrierefreiheit (`Colorblind`, `ReducedMotion`, `UiScale`, `HighContrastHud`, `TextSubtitles`).
- **3 weitere MIT-Module aus `Sleitnick/RbxUtil@5437776`:** `TableUtil 1.2.1`, `TaskQueue 1.0.0`, `Option 1.0.5` (zusätzlich zu `Signal`, `Trove`, `Spring`, `Shake` + `ProfileStore` Apache-2.0).

### 2. Content Empire 2.0 (Datengetrieben auf 250+ skalierbar!)
- **50 einzigartige Original-Kreaturen** (`20` Core + `15` `Pack02_Realms` + `15` `Pack03_Cosmos` = **150 Evolutionsnamen**, **19 `BodyShape`-Silhouetten** inkl. `mammoth`, `mech`, `griffin`, `whale`, `3` Secret, `2` Transcendent).
- **10 Raritäten (`100,0%`):** Common → Uncommon → Rare → Epic → Legendary → Mythic → Divine → Secret → Cosmic → **Transcendent** (`0,10%`).
- **12 kostenlose Mutationen (`1×` bis `10×`):** Normal → Giant → Golden → Crystal → Neon → Radiant → Shadow → Rainbow → Prismatic → Voidtouched → Glitch → **Celestial (`10×`)**.
- **12 Welten (`Worlds.luau`):** Start Place (3 Flagship-Biome + Astral Secret, **8 sichere Plots**) + 8 vorbereitete Sub-Places (`PlaceId = 0`, Wave 2–4: *Neon Tokyo*, *Crystal Forest*, *Lava Underworld*, *Ocean Atlantis*, *Sky Islands*, *Cyber Metropolis*, *Ancient Temple*, *Lunar Colony*, *Secret Void Dimension*).
- **36 einzigartige Server-Events** (inkl. `5` Koop-Boss-Raids + `SaturdayLiveFinale`) + **6 Biome Easter Eggs** (`160` Shards).
- **Deterministisches Crafting (`CraftingService`):** 7 Welt-Ressourcen, **12 Zero-RNG-Rezepte** (Deko, Themen, Utility, Fusion-Refinement).
- **Clans (`ClanService`):** `TextService`-gefilterte Namen/Tags/Beschreibungen (fail-closed!), Einladungen, Rollen, 500-Energy-Sink, wöchentliche Turnier-Integration.
- **12 Sprachen (`Localization.luau`):** `en`, `de`, `fr`, `es`, `pt`, `it`, `tr`, `sq`, **`ar` (RTL!)**, `ja`, `ko`, `id` — je 24 verifizierte UI-Keys.
- *Hinweis für Transparenz:* `WeatherChanged`-Client-Listener sowie eigene HUD-Dialoge für Crafting/Clans/Welten/Accessibility/PvP-Opt-In sind serverseitig fertig & getestet, clientseitige Extra-Panels stehen auf der nächsten Polish-Stufe (`ROADMAP.md`). `11` Wave-2–4 `NativeCreatures`-IDs in `Worlds.luau` warten auf `Pack04–Pack06`.

### 3. Fair Monetization 3.0 (Alle 8 Audit-Punkte behoben!)
- **`SHARD_PACK_*` entfernt** → ersetzt durch **rein kosmetische `PRISM_PACK_SMALL` (49 R$) & `PRISM_PACK_MEDIUM` (129 R$)** (`CosmeticPrisms` sind strikt getrennt von `Shards` & Fusion!).
- **Anti-Spam für bezahlte Server-Events:** **`600s` Server-Cooldown** + **`2 / Stunde` pro Spieler**.
- **Dez-2026 Pass Free Trial:** `GetPassOwnershipAsync`-Trennung zwischen permanentem Besitz (`IsOwned`) und temporärem Trial (`IsTrial`).
- **0 Lootboxen, 0 Glücksspiel, 0 Dark Patterns, `0,0 %` P2W-Abstand** (automatisch geprüft via `.\VALIDATE-MONETIZATION.ps1` & `simulate-economy.py`).

### 4. Neues AI-Emblem-Logo *(Konzeptkunst — KEIN Studio-Screenshot!)*
- `assets/marketing/game_logo.png` — 1:1 textfreies Astral-Schild-Emblem (Cyber-Fox, Portalring, Hex-Dome-Schild, Starlight-Prism). Nach Studio-Test `S2` echte In-Engine-Screenshots für Store-Thumbnails aufnehmen (und Münzmotiv in `thumbnail_1_heist.png` ersetzen!).

---

## Schnellstart auf Windows PC (**13 Root-PowerShell-Skripte!**)

```powershell
# 1-Klick Hauptmenü (alle 13 Werkzeuge!)
.\START-ROBLOX.ps1

# Kern-Bridge:
.\INSTALL-TOOLS.ps1           # Installiert NUR fehlende Dev-Tools (überspringt installierte!)
.\BUILD-GAME.ps1              # Baut .rbxlx, .rbxl (Rojo) & SourceKit.zip + SHA-256
.\CONNECT-STUDIO.ps1          # Official Roblox Studio MCP (%LOCALAPPDATA%\Roblox\mcp.bat) + Rojo
.\RUN-TESTS.ps1               # Lokale Checks, 314 Luau VM Tests & Security-Audit
.\RELEASE-CHECK.ps1           # Pre-Release-Gate v2.0.0-rc1 (veröffentlicht NICHT automatisch!)

# NEU in v2.0.0-rc1 (Enterprise QA, Ops & Backup):
.\RUN-STUDIO-QA.ps1           # Interaktiver Studio-QA-Runner (S1–S20) -> Markdown-Report
.\VERIFY-ASSETS.ps1           # Prüft PNGs, 13 WAVs, .rbxlx, .zip & SHA-256 Checksummen
.\BENCHMARK-GAME.ps1          # Führt 30/90/365d Economy & 100->5M CCU Scale-Modelle aus
.\VALIDATE-MONETIZATION.ps1   # Fair-Play / Zero-P2W / Zero-Lootbox / Cooldown Audit
.\CHECK-SERVER-HEALTH.ps1     # Prüft Architektur, Quotas, Streaming & Remotes
.\BACKUP-PROJECT.ps1          # Sicheres lokales Backup (.zip + git bundle in backups/)
.\ROLLBACK-RELEASE.ps1 -ListTags  # Sicherer Tag-Export (kein destruktives git reset!)
```

Oder einfach **`releases/StealAndSurvive2027.rbxlx`** direkt in **Roblox Studio** doppelklicken und **F5 (Play)** drücken!

---

## Projekt-Gedächtnis (**32 Root-Dokumente** + `docs/`)

- **Core:** [`PROJECT_MEMORY.md`](PROJECT_MEMORY.md) · [`MASTER_PLAN.md`](MASTER_PLAN.md) · [`AGENTS.md`](AGENTS.md) · [`CAPABILITIES.md`](CAPABILITIES.md) · [`TOOL_REGISTRY.md`](TOOL_REGISTRY.md) · [`SKILLS_REGISTRY.md`](SKILLS_REGISTRY.md)
- **Global Scale (NEU v2.0):** [`GLOBAL_ARCHITECTURE.md`](GLOBAL_ARCHITECTURE.md) · [`SCALING_PLAN.md`](SCALING_PLAN.md) · [`MILLION_PLAYER_MODEL.md`](MILLION_PLAYER_MODEL.md) · [`LOAD_TEST_REPORT.md`](LOAD_TEST_REPORT.md) · [`PERFORMANCE_BUDGET.md`](PERFORMANCE_BUDGET.md)
- **LiveOps, Growth & Compliance (NEU v2.0):** [`LIVE_OPS.md`](LIVE_OPS.md) · [`CONTENT_PIPELINE.md`](CONTENT_PIPELINE.md) · [`GLOBAL_ECONOMY.md`](GLOBAL_ECONOMY.md) · [`GROWTH_STRATEGY.md`](GROWTH_STRATEGY.md) · [`ANALYTICS_PLAN.md`](ANALYTICS_PLAN.md) · [`DISASTER_RECOVERY.md`](DISASTER_RECOVERY.md) · [`INCIDENT_PLAYBOOK.md`](INCIDENT_PLAYBOOK.md) · [`COMPLIANCE_PRIVACY.md`](COMPLIANCE_PRIVACY.md) · [`LOCALIZATION.md`](LOCALIZATION.md) · [`OPEN_SOURCE_INVENTORY.md`](OPEN_SOURCE_INVENTORY.md)
- **Design & Release:** [`ARCHITECTURE.md`](ARCHITECTURE.md) · [`GAME_DESIGN.md`](GAME_DESIGN.md) · [`ECONOMY.md`](ECONOMY.md) · [`MONETIZATION.md`](MONETIZATION.md) · [`SECURITY.md`](SECURITY.md) · [`TEST_REPORT.md`](TEST_REPORT.md) · [`ROADMAP.md`](ROADMAP.md) · [`CHANGELOG.md`](CHANGELOG.md) · [`BLOCKERS.md`](BLOCKERS.md) · [`RELEASE_CHECKLIST.md`](RELEASE_CHECKLIST.md)
- **Guides (`docs/`):** [`STUDIO_QA_PLAYBOOK.md`](docs/STUDIO_QA_PLAYBOOK.md) (`S1–S20`) · [`MARKETING_KIT.md`](docs/MARKETING_KIT.md) · [`MARKET_RESEARCH.md`](docs/MARKET_RESEARCH.md) · [`STUDIO_IMPORT_GUIDE.md`](docs/STUDIO_IMPORT_GUIDE.md) · [`PUBLISHING_GUIDE.md`](docs/PUBLISHING_GUIDE.md)
