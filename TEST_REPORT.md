# TEST_REPORT — Verifizierungsbericht (`v2.1.0-rc1` — PREMIUM GAME DESIGN EDITION)

> **Datum:** `2026-12-04` · **Umgebung:** Linux Debian 12 (`x86_64`, Luau `0.748` aus offiziellem Source gebaut, Python `3.11.2`)
> **Wichtige Ehrlichkeitserklärung:** Alle unten aufgeführten grünen Ergebnisse stammen aus **real ausgeführten Offline-Kommandos** in der Linux-Sandbox (Luau-0.748-CLI-VM + `MockRoblox.luau` mit exakter 3×3-`CFrame`-Rotationsmathematik). **Echte Roblox-Studio-Playtests (`S1–S25`) können hier NICHT ausgeführt werden** — der RC4-Studio-Test auf deinem PC bestätigte Client & Server OK + deaktiviertes Fremd-Plugin; der erneute `v2.1.0-rc1`-`F5`-Test auf deinem PC steht noch aus!

## 1. Übersicht der 6 automatisierten lokalen Qualitäts-Gates (`bash scripts/run-tests.sh`)

| Gate | Werkzeug / Skript | Ergebnis | Detail |
|---:|---|---|---|
| **1/6** | `stylua --check` (excl. `Vendor/`) | **SKIP** | `stylua`-Binary im Container nicht downloadbar (`release-assets.githubusercontent.com` durch Sandbox-Egress gesperrt); alle Edits manuell nach `stylua.toml` formatiert. |
| **2/6** | `luau-compile --binary` (`0.748`) | **PASS** | **`77`** `.luau`-Dateien kompiliert, `0` Syntaxfehler |
| **3/6** | `luau-analyze --mode=strict` (`0.748`) | **PASS** | **`10 / 10`** reine Module (inkl. `TutorialData.luau`), `0` TypeErrors |
| **4/6** | `scripts/static-security-audit.py` | **PASS** | **`58` First-Party + `10` Vendor-Dateien + `52` Remote-Keys + `9` Client-Controller**, **`0` Errors, `0` Warnings** |
| **5/6** | `scripts/run-luau-tests.py` (Luau `0.748` VM) | **PASS** | **`622 / 622` PASSED (`0` FAILED)** |
| **6/6** | `scripts/build-rbxlx.py` (XML + SafeZone + Z-Fight + Security + ZIP) | **PASS** | `.rbxlx` (`94` Inst., `68` Scripts, 2 überlappungsfreie Edit-Mode-Teile in `SS27_StarterSafeZone`, `ShadowMap`, `<float>`-Tags, `0` untrusted Tokens) + `SourceKit.zip` (`227` Dateien, `24` WAVs) validiert |

## 2. Aufschlüsselung der `622` Luau-VM-Tests

| Test-Suite | Tests | Bestanden | Fehlgeschlagen |
|---|---:|---:|---:|
| `tests/run_all.luau` (Baseline + Phase 1–2) | 55 | **55** | 0 |
| `tests/run_v2_suite.luau` (Phase 3 — 15 Kategorien, 100 Spezies) | 313 | **313** | 0 |
| `tests/run_v2_rc2_suite.luau` (Phase 4 — 14 Kategorien) | 209 | **209** | 0 |
| `tests/run_v2_rc3_hotfix_suite.luau` (End-to-End Studio Hotfix) | 17 | **17** | 0 |
| `tests/run_v2_rc4_visual_suite.luau` (3D Z-Fighting, Volumen, Safe Handoff & Static FX) | 10 | **10** | 0 |
| `tests/run_v21_premium_suite.luau` (**Phase 5 — Tutorial `[H]`, 3D-Pfeil, Wayfinders, Milestones & FPS-Tiering**) | **18** | **18** | **0** |
| **GESAMT** | **622** | **622** | **0** |

### Phase-5-Premium-Suite (`tests/run_v21_premium_suite.luau` — `18` Tests)
- `V21-01..02`: Version `2.1.0-rc1`, konservierte RC4-Stabilitäts-Defaults (`false`), vollständiger `TutorialData`-Katalog (6 Kapitel, DE/EN, `725 ⚡ + 23 💎`, `21` Controls für PC/Phone/Tablet/Gamepad, `4` System-Guides inkl. Fair-Play Diebstahl & Verteidigung).
- `V21-03..06`: Permanenter HUD-Tutorial-Button (`>= 48 px`, **bleibt nach Skip & Completion sichtbar!**), `[H]`/`[Esc]`/Gamepad `[ButtonSelect]`/`[ButtonB]` Toggle, gegenseitige Exklusivität mit den 12 Modal-Panels, Tab- (`Steps`/`Controls`/`Systems`), Geräte- & `DE/EN`-Umschaltung.
- `V21-07..08`: Client-seitiger 3D-Richtungspfeil in `workspace.CurrentCamera` (`SmoothPlastic`, `CanCollide=false`, `CastShadow=false`), dynamischer Wechsel auf `DepositPad` beim Tragen einer Kreatur.
- `V21-09..11`: Kompletter End-to-End 5-Schritt-Server-Tutorial-Durchlauf (Starter-Volt-Pup überspringt Schritt 1 nicht mehr!), sicherer `RestartTutorial`-Replay mit **`0` doppelter Währung** & RemoteEvent-Bindings.
- `V21-12..14`: **6 kostenlose Karriere-Meilensteine** (`ClaimMilestone`, Anti-Replay), neue tägliche Quest `dq_craft_1`, **24** `AudioConfig`-Einträge (alle ehrlich `AssetId = nil`).
- `V21-15..18`: `SS27_World.Wayfinders` (Kiosk, 5 Wegweiser, 3 Bäume, 4 Bänke, `0` Neon), `BaseService`-Gesimse (`BackWallCap_1..3`, `SideWallCapL/R`), `Mk.II/Mk.III` Evolutions-Kronen + Raritäts-Sterne (`★`), adaptives Mobile-/Low-End-PC-FPS-Tiering (`HIGH`/`BALANCED`/`LOW`) + `sprint`/`majestic`-Animationen.

### Phase-6-Visual-Suite (`tests/run_v2_rc4_visual_suite.luau` — `10` Tests)
- `RC4-01`: `0` koplanare oder nahe Top-Flächen (`< 0,14` Studs) über alle `>=220` sichtbaren `SS27_World`-Teile (echte 3×3-`CFrame`-OBB/Zylinder-Geometrie).
- `RC4-02`: `0` koplanare Top-Flächen **UND `0` 3D-Volumen-Durchdringungen** über alle `>=500` sichtbaren Teile aus `SS27_World` + allen 8 belegten Spielerbasen (inkl. Floor 3 + aller 4 Dekorationen!).
- `RC4-03`: Strikte `(X, Z)`-Trennung zwischen `NexusRing_1`, allen 4 Biomen, `OptInPvpDuelRing`, allen 4 `WorldPortalFrame`s, allen 8 `Road`s & allen 8 `PlotPad`s.
- `RC4-04`: Atomare `SS27_StarterSafeZone`-Übergabe hebt frühe Spieler an (`Y >= 5`), zerstört den temporären Starter-Boden nach Prüfung und hält `SafetySubFloor/BackupArenaFloor` (`Transparency = 1`, `topY = -25`) als unsichtbares Fangnetz bereit.
- `RC4-05`: Fail-Safe-Verweigerung — bei fehlendem oder nicht verankertem `MainIslandSlab` bleibt `SS27_StarterSafeZone` zwingend erhalten.
- `RC4-06`: Exakt **1** sichtbare Bodenplatte `>= 300` Studs im gesamten `Workspace` (auch wenn `Baseplate` & `SS27_StarterSafeZone` zuvor existierten).
- `RC4-07`: Alle 5 `Constants.DEFAULT_*`-Stabilitäts-Flags `false`, `SS27_Bloom`/`SunRays`/`ColorCorrection`/`NexusRiftPlume` aus, `ClockTime == 14.0`.
- `RC4-08`: Strikt `0` `Neon`-, `ForceField`- oder `Glass`-Materialien in `SS27_World` & Spielerbasen im Standardmodus.
- `RC4-09`: `CameraShakeEnabled == false` als Profil-Standard; `SetLowGraphics(false)` schaltet `SS27_Bloom`/`SunRays` **nie** wieder ein.
- `RC4-10`: `AtmosphereController` hat `0` `ClockTime`-Drift über 120 `Heartbeat`-Frames & ignoriert `WeatherChanged`; `AnimationController` pulsiert weder `WorldPortal` noch dreht er `Astrolabe`.

### Phase-5-Hotfix-Suite (`tests/run_v2_rc3_hotfix_suite.luau` — `17` Tests)
- `RC3-01`: Version `2.0.0-rc3` & Void/Spawn-Sicherheitskonstanten (`VOID_RESCUE_Y = -20`, `VOID_MAX_RADIAL_DISTANCE = 250`, `SAFE_SPAWN_Y_OFFSET = 5.5`).
- `RC3-02..05`: `CrossServerService.Init(cbs)` **ohne** `forceMemoryMode` in unveröffentlichtem Studio (`PlaceId=0`), veröffentlichtem Studio (`PlaceId=99999`), Live-Server (`PlaceId=123456789` → async `task.spawn`!) & `non-Studio PlaceId=0`.
- `RC3-06`: `DataService.Init(false)` in Studio `PlaceId=0` → sofortiger `LocalStudioMock` ohne DataStore-API-Abhängigkeit (inkl. Save/Release/Reload).
- `RC3-07..08`: `WorldBuilder.Build()` erhält `SS27_StarterSafeZone`, erzeugt `LobbySpawn` (`Anchored/CanCollide/Enabled/Neutral`) & **alle 8 sichtbaren `PlotPad_1..8`**, alle `>=180` World-Parts `Anchored = true`, plus automatischer `BackupArenaFloor` ohne `.rbxlx`-Safe-Zone.
- `RC3-09`: `BaseService.SafeTeleportCharacter` bei `Character.PrimaryPart == nil` (`HumanoidRootPart`-Fallback, Velocity-Reset, `RequestStreamAroundAsync`, `Humanoid:ChangeState`).
- `RC3-10`: Striktes `WaitForChild(nil)` wirft Fehler wie die echte Roblox Engine.
- `RC3-11..12`: **Voller End-to-End-Boot** des echten `init.server.luau` + echten `init.client.luau` zusammen (18 wilde Kreaturen, Starter-Volt-Pup, `RequestState`-Sync, **alle 12 S2C-RemoteEvents**, **alle 12 UI-Panels**, Tastatursteuerung `Q/B/F/C/1/Esc`, `0` Boot-Fehler!).
- `RC3-13`: Alle reparierten Client→Server-Intent-Kanäle (`RequestDash`, `ApplyTheme`, `ToggleDecoration`, `UpdateSettings`, `EquipAudioMood`, `FastTravelBiome`, `TeleportHome`, `ActivateShield`, `RestorePurchases`).
- `RC3-14`: Automatische Notfall-Boden-Synthese (`SS27_EmergencySafeZone`) bei komplett leerem `Workspace`.
- `RC3-15..16`: Void-Fall- & Out-of-Arena-Rescue + `CharacterAdded`-Platzierung + aktives Onboarding-Tutorial.
- `RC3-17`: `0` externe Asset-Abhängigkeiten für lokalen Studio-`F5`-Test (`AudioConfig` `nil`, `Monetization` `0`, `Worlds` `PlaceId=0`).

### Phase-4-Kategorien (`tests/run_v2_rc2_suite.luau` — `209` Tests)
- `P4_01_Worlds100` (`24`): Alle 12 Welten — `0` fehlende `NativeCreatures`, `12/12` Wetter-Presets, Entdeckungszähler.
- `P4_02_Pack3D` (`50`): Jede einzelne neue Spezies aus `Pack04–Pack06` als 3D-Model gebaut & geprüft.
- `P4_02_ShapesVFX` (`37`): Alle **24** `BodyShape`s, alle **12** Mutations-VFX, alle **10** `AnimStyle`s (inkl. `coil`, `stalk`).
- `P4_03_Budget` (`17`): 2026 Throttle-Codes (`GameServerThrottled`, `ExperienceThrottled`, `429`, `503`), Backpressure (`1×→4×`), `HEALTHY/CRITICAL`, Juli-2026 Storage-Quota (`500 MB + 1 MB × Lifetime`).
- `P4_04_CrossServer` (`17`): Adaptive Tiers `T1–T4` (`100` bis `5M` CCU), Multi-HashMap-Aggregation (4 Maps), Budget-Defer/Recovery, geshardete `SortedMap`s (`Top-K`), regionale Topics, `GlobalEventSync`, idempotente `CommitGlobalTransaction` + Rollback + Fuzz-Eingaben.
- `P4_05_DataV4` (`2`): `v3 → v4` Migration (`Favorite`, `TotalPvpLosses`, `InventorySortMode`, `LastVisitedWorld`) + Outage-Snapshot-Recovery.
- `P4_06_Matchmaking` (`1`): Einmal-Recovery-Tokens (Replay- & Fremduser-Abwehr).
- `P4_07_Monetization` (`2`): `RestorePlayerPurchases`, `GetPaidEventStatus`, `GetActiveTrials`, `ID == 0`, `HAS_PAID_RANDOM_ITEMS == false`.
- `P4_08_Bosses` (`6`): **Alle 5 Co-op Bosse** (`CosmicBossAttack`, `ElderCanopyRaid`, `GlacierWyrmRaid`, `SolarTitanRaid`, `VoidBossRaid`) — HP-Bar, Phase `1 → 2 → 3` Telegraphen & freie Crafting-Ressourcen-Drops!
- `P4_09_World` (`2`): `GetBiomeFastTravelCFrame` für alle Zonen + PvP-Arena, `TAG_WORLD_PORTAL` (≥4), `OptInPvpDuelRing`.
- `P4_10_Inventory` (`1`): `ToggleFavorite` (auto Vault-Lock!) & idempotentes `BulkLockByMinRarity`.
- `P4_11_Vendor` (`2`): Vendored `RbxUtil/PID` Konvergenz & Clamping + alle 8 neuen Remotes.
- `P4_12_ClientUI` (`37`): 6 Inventar-Filter, 5 Sortiermodi + Favorite-Pinning, Case-Insensitive Suche, 12 Crafting-Rezepte (inkl. `OneTime`), 12 Panels, 11 Hotkeys, 12 Sprachen + `ar` RTL.
- `P4_13_Audio` (`7`): Alle 7 neuen Phase-4-WAV-Konfigurationen (`20` gesamt).
- `P4_14_Integration` (`4`): Clan-Lebenszyklus, CraftingService End-to-End, 200-Kreatur-Inventar `5×` Sort-Benchmark, `3.600`-Kombo-Economy-Benchmark (`100` Spezies × `3` Stufen × `12` Mutationen).

## 3. Offline-Simulationen (NICHT live!)
- **`python3 scripts/simulate-economy.py`:** `PASS` — **`0.0%` P2W-Gap** zwischen F2P & `1,299 R$` Cosmetic-Spender (`30/90/365` Tage, `100` Codex-Spezies: Casual `20/49/94`, Regular `28/64/98`, Hardcore `33/71/99`).
- **`python3 scripts/simulate-scale.py`:** `PASS` — Adaptive Multi-HashMap Tiers `T1–T4` über `100 → 5,000,000 CCU` (Details in `LOAD_TEST_REPORT.md`).

## 4. Noch offene echte Roblox-Studio-Tests (NICHT in Sandbox ausführbar!)
- **`S1–S25`** in `docs/STUDIO_QA_PLAYBOOK.md` (`0 / 25` — Status: `⬜ OPEN`).
- Realer DataStore- / MemoryStore- / MessagingService- / `TeleportAsync`-Test nach privatem Studio-Publish.
- Realer Device-Emulator-Check (Low-End Smartphone + Gamepad-Controller + Arabisch RTL-Rendering).
