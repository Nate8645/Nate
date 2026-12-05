# CHANGELOG — STEAL & SURVIVE 2027

## [3.0.0-rc9] — 2026-12-04 — FINAL RELEASE COMPLETION MISSION (`RC8 → FINAL RC9`)
> **Status:** `studio_verified: false` · `public_launch_allowed: false` · **Budget:** `CHF 0` · **`1.301 / 1.301` automatisierte Luau-VM-Tests PASS (`+15` neue Regressionstests `V30-181..195`, Pipeline `7/7` in `15.261 s`).** Strikte **24-Gate-Abnahme (`G01–G24`)**: `11 PASS · 0 FAIL · 9 BLOCKED · 0 NOT IMPLEMENTED · 4 NOT TESTED` (alle Studio-/Hardware-/Live-DataStore-Gates ehrlich als `BLOCKED`/`NOT TESTED` markiert). Alle vorherigen Releases inkl. **`v3.0.0-rc8`** (`0133de89`) bleiben unverändert erhalten.

### Behobene reale Bugs & Verbesserungen (`RC9-01..RC9-07`)
- **HIGH — Responsive HUD, Safe-Area & Mobile Portrait/Landscape Layout (`RC9-01`, `src/client/Controllers/HudController.luau`):**
  - Behoben: Unter `IgnoreGuiInset = true` lag `GoalPill` auf **allen** Auflösungen (inkl. `1920×1080`) hinter der Roblox-Topbar (`y < 58px`); `TopResourceBar`-Chips (`612px`) sprengten den `320px`-Rahmen auf `390×844`; `CarryPill` (`440px` fest) schnitt `-25px/+25px` auf `390×844` ab; `6` HUD-Überlappungen auf `390×844`, `8` auf `844×390`, `3` auf `768×1024` und `1` auf `1280×720` (`ToastStack ↔ QuickActionCluster`); `OpenTutGuideBtn`/`SkipTutBtn` waren nur `28px` hoch.
  - Fix: Neue `HudController.ApplyResponsiveLayout(vw, vh)` + Live-`Camera:GetPropertyChangedSignal("ViewportSize")`-Listener, `58px` Roblox-Topbar-Schutzzone, dynamische Chip-Skalierung (Chips bleiben direkte Kinder von `TopResourceBar` für `V30-102`), `UISizeConstraint` auf `CarryPill`, `36px` Touch-Höhe für `OpenTutGuideBtn`/`SkipTutBtn` → **`0` Überlappungen, `0` Clips, `0` Topbar-Kollisionen auf allen 5 Viewports (`390×844`, `844×390`, `768×1024`, `1280×720`, `1920×1080`)!**
- **HIGH — Mobile Landscape Thumbzone-Entflechtung (`RC9-02`, `src/client/Controllers/InputController.luau`):**
  - Behoben: Auf `844×390` überlappte `QuickActionCluster` sowohl `BottomDock` (`61×8 px`), `ToastStack` (`72×196 px`) als auch die rechte `JumpButton`-Daumenzone.
  - Fix: `InputController.ApplyResponsiveLayout(vw, vh)` schaltet bei `vh <= 460` auf eine kompakte horizontale Reihe (`216×48 px` bei `y = 128`) **oberhalb** des `JumpButton`; `BottomDock` lässt links `DynamicThumbstick` und rechts `JumpButton` sauber frei.
- **HIGH — Gamepad-Fokusmanagement & Controller-Navigation (`RC9-03`, `PanelsController.luau`, `TutorialController.luau`, `InputController.luau`, `init.client.luau`):**
  - Behoben: Es gab **0** `GuiService.SelectedObject`-Aufrufe in `src/client/`; `LB`/`RB`-Tab-Wechsel wurden bei fokussiertem UI-Button (`gameProcessed == true`) blockiert; `ButtonSelect` kollidierte mit dem Roblox-UI-Cursor-Toggle; kein Gamepad-Shortcut für den Co-op-Boss-Strahl.
  - Fix: Automatisches `GuiService.SelectedObject`-Fokussetzen auf allen **12/12** Modals & im Tutorial-Overlay + sauberes Zurücksetzen (`nil`) beim Schließen; `ButtonL1`/`ButtonR1` wechseln offene Tabs auch bei `gameProcessed == true`; **`ButtonR2`** feuert Co-op-Boss-Angriff (`OnAttackBoss`); **`ButtonL3`** als konfliktfreie Tutorial-Alternative ergänzt.
- **MEDIUM — Zweiseitiger Basis-Holo-Lift (`RC9-04`, `src/server/Services/BaseService.luau`):**
  - Behoben: Etagen 2 & 3 besaßen nur Aufwärts-Pads (`JumpPad_1`, `JumpPad_2`), aber **keinen** Rückweg nach unten.
  - Fix: Symmetrische `DescendPad_2` & `DescendPad_3` (`Anchored = true`, `accentMat()`, **0** Neon/Glass/ForceField, `X = 0, Z = -10`, `>= 14` Studs Abstand zu `JumpPad` & allen Pedestals) mit `Descend to Floor {f-1}`-Prompt (`MA-03`-Aufwärts-Zutrittsisolation bleibt unverändert aktiv!).
- **HIGH — Live-DataStore Shutdown-Budget & Produktions-Health (`RC9-05`, `src/server/Services/DataService.luau`):**
  - Behoben: `FlushAllOnShutdown()` speicherte Profile seriell ohne Zeitbudget gegen Roblox' hartes `30s`-`BindToClose`-Limit; ein `ProfileStore.New`-Fehler auf einem Live-Server loggte nur ein normales `warn`.
  - Fix: Paralleler `task.spawn`-Flush mit `25s`-Deadline-Cap (sofortiger Rückgabewert `(completed, total)`) + `DataService.IsProductionDataStoreHealthy()` + `AuditLogService` `CRITICAL`-Eintrag bei Live-Init-Fehler (`not IsStudio() and PlaceId > 0`).
- **MEDIUM — Open-Cloud-Upload-CLI Retry & URL-Fix (`RC9-06`, `scripts/roblox-open-cloud.py`):**
  - Behoben: Fehlender `429`/`5xx`-Retry/Backoff in `http_json()` und Risiko doppelter `assets/v1/assets/v1/`-Operation-URLs beim Polling.
  - Fix: Exponentielles Backoff + `Retry-After`-Header (max. 4 Retries), `normalize_operation_url()`, nicht-abbrechende Fehlerbehandlung pro Asset unter Erhalt der Checkpoint-JSON.
- **MEDIUM — Erweiterte Studio-QA, 180-Asset-Manifest & Private-Beta-Dokumentation (`RC9-07`):**
  - `scripts/studio-auto-qa.luau` um `QA-18..QA-21` erweitert (Shop-Schilder `MA-02`, DataStore-Health `RC9-05`, Studio-Memory/PartCount/Streaming-Telemetrie, zweiseitiger Holo-Lift `RC9-04`).
  - `scripts/studio-multiplayer-qa.luau` um RC9-Checkliste (`MA-03`, `RC9-01..05`, `G14`) erweitert.
  - Vollständiges maschinenlesbares **180-Asset-Manifest** (`assets/ASSET_UPLOAD_MANIFEST_RC9.json`, `6.006.159 B`, SHA-256, Dreiecke/Auflösung/Länge, Code-Referenzen, `180/180` kompatibel, `0` unreferenziert, `0/180` hochgeladen).
  - Neue Berichte: `reports/PRIVATE_BETA_READINESS.md` & `reports/FINAL_RC9_COMPLETION_REPORT.md` (Deutsch, alle 20 Fragen).
  - `+15` neue Regressionstests `V30-181..195` (`1.286 → 1.301 PASSED, 0 FAILED`).

## [3.0.0-rc8] — 2026-12-04 — ULTIMATE FINAL MASTER MISSION RELEASE CANDIDATE
> **Status:** `studio_verified: false` · `public_launch_allowed: false` · **Budget:** `CHF 0` · **`1.286 / 1.286` automatisierte Luau-VM-Tests PASS (`+25` neue Regressionstests `V30-156..180`).** Strikte **24-Gate-Abnahme (`G01–G24`)**: `11 PASS · 0 FAIL · 9 BLOCKED · 0 NOT IMPLEMENTED · 4 NOT TESTED`. Tiefen-Audit deckte **2 CRITICAL Live-Bugs** (`Sanitizer.ExpectEnum` & `WorldVisualRebuild.addShopSign`), **6 HIGH Sicherheits-/Lifecycle-/Packaging-Defekte** und **8 MEDIUM/LOW Bugs** auf (`MA-01..MA-16`) — alle behoben, per Live-VM-Property-Audit & Second-Pass-QA verifiziert.

### Behobene CRITICAL / HIGH / MEDIUM / LOW Bugs (`MA-01..MA-16`)
- **CRITICAL (`MA-01`, `Sanitizer.luau` + `init.server.luau`):** `Sanitizer.ExpectEnum` erwartete ein Dictionary (`allowed[s]`), während **alle 9 Server-Remotes** (`GraphicsProfile`, `TriggerEmote`, `EquipAudioMood`, `ClanAction`, `WorldTeleport`, `ColorblindMode`, `SetInventorySort`, `PartyAction`, `SocialPing`) Arrays übergaben und immer `nil` zurückgaben! Rückwärtskompatiblen Array-Support ergänzt **und** alle 9 Aufrufer auf eingefrorene `table.freeze`-Dictionaries umgestellt.
- **CRITICAL (`MA-02`, `WorldVisualRebuild.luau`):** 3 defekte 4-Argument-Aufrufe von `addShopSign` (`WindmillDoor`, `BazaarCounter`, `LodgeDoor` — **15 ungültige Property-Zuweisungen**, u. a. `SurfaceGui.Face = string` & `Color3 = nil`, harter Boot-Crash im echten Roblox Studio!) auf vollständige 6 typisierte Argumente + Nil-Guard korrigiert → **`0` Property-Typfehler über alle `4.188` Welt-Instanzen, `300` Kreaturenmodelle & `8` Spielerbasen**.
- **HIGH (`MA-03`, `BaseService.luau`):** Holo-Lift-Zutrittsisolation ergänzt (Fremde können verschlossene Tore, aktive Dome-Shields oder `VisitorsAllowed = false` nicht mehr umgehen).
- **HIGH (`MA-04`, `RaidService.luau` + `init.server.luau`):** Distanzprüfungen (`46` Studs zum Basiszentrum) für `TryStealVaultCore` & `TryStealCreatureEcho` ergänzt, Deleted-`HumanoidRootPart`-Exploit in allen Raid-Funktionen blockiert, Live-Position in `InterceptRaider` erzwungen.
- **HIGH (`MA-05`, `init.server.luau`):** Asynchroner Disconnect-Guard (`if not player.Parent then ReleasePlayerProfile`) direkt nach `DataService.LoadPlayerProfile` — verhindert Ghost-Plots & hängende Session-Locks.
- **HIGH (`MA-06`, `DataService.luau`):** `NaN`/`Inf`-sicheres `sanitizeFiniteClamp` für `UiScale`, alle 4 Audio-Lautstärken und alle 6 `Upgrades.*Level`.
- **HIGH (`MA-07`, `init.server.luau`):** `TriggerPrestige` blockiert aktiven Loot-/Kreatur-Carry und ruft `RaidService.AbortRaidsAgainstVictim` auf; `TeleportHome` blockiert Wild-Carry; `UnequipCreature` blockiert `IsCreatureEchoLocked`.
- **HIGH (`MA-16`, `scripts/build-rbxlx.py`):** Projektfremde `OMNI WORLD`-Dateien (`reports/SUPREME_VERIFICATION_REPORT.md`, `reports/logs/`) explizit aus `StealAndSurvive2027-SourceKit.zip` ausgeschlossen (`0` geleakte Dateien).
- **MEDIUM (`MA-08`, `init.client.luau` + `SoundController.luau`):** Unregistrierten Sound `"event_fanfare"` auf `"event_victory_fanfare"` (+ Alias) korrigiert, doppeltes `boss_phase` entfernt, Floating-Damage `-{dmg} 💥` bei regulären Boss-Treffern aktiviert.
- **MEDIUM (`MA-09`, `init.server.luau`):** `base_tier_upgrade`-Sound von toten Keys (`BaseTier`/`Floors`) auf echte `Upgrades`-Keys (`FloorLevel`/`SlotsLevel`) umgestellt.
- **MEDIUM (`MA-10`, `init.server.luau`, `BaseService.luau`, `CraftingService.luau`):** Clan-Gründung (`ApplyDebit` + Rollback) & PvP-Duell-Shards (`ApplyCredit`) über `EconomyLedgerService` verbucht; `MathUtil.SafeAdd` in `CraftingService`; `BulkLockRarity` auf `ExpectInt`; `lastDuelAt` & `LastBellRingAt` auf `-1e9`; UserId-Cap auf `1e12` vereinheitlicht.
- **MEDIUM (`MA-11`, `init.server.luau`):** `FastTravelBiome` mit `2.0s`-Server-Cooldown & Spawn-Positionscheck abgesichert.
- **MEDIUM (`MA-12`, `BaseService.luau`):** `PedestalCreaturePrompt.ObjectText` zeigt lesbaren `def.Name` statt roher `SpeciesId`.
- **MEDIUM (`MA-13`, `MonetizationService.luau`):** Internen Dateinamen `MONETIZATION.md` aus Spieler-Toasts entfernt (`Id = 0`-Sperre bleibt intakt).
- **MEDIUM (`MA-14`, `HudController.luau`):** `EventBanner` & `RaidAlert` mit `UDim2.new(0.92, ...)` + `UISizeConstraint` mobil-responsiv gemacht.
- **LOW (`MA-15`):** `3×` Multi-Return `(string.gsub(...))` geklammert; `3` ungenutzte Locals bereinigt.
- **Doku & Gates:** `RELEASE-CHECKLIST.md` & `studio/blockers.json` auf **24 strikte Gates (`G01–G24`)** erweitert; `studio/checkpoints.json` auf **17 Checkpoints** fortgeschrieben; neue Berichte `reports/FINAL_MASTER_AUDIT.md`, `reports/FINAL_TEST_RESULTS.md` und `reports/FINAL_MASTER_COMPLETION_REPORT.md` (DE, alle 20 Pflichtfragen).

## [3.0.0-rc7] — 2026-12-04 — ULTIMATE FINAL AUDIT & HARDENING CANDIDATE
> **Status:** `studio_verified: false` · `public_launch_allowed: false` · **Budget:** `CHF 0` · **`1.261 / 1.261` automatisierte Luau-VM-Tests PASS (`+15` neue Regressionstests `V30-141..155`).** Unabhängiges Tiefen-Audit über alle `85` Skripte, `100×3` Kreaturenmodelle, `5` Welten, `8` Basen, `12+` UI-Panels, `36` WAVs, `20` PBR-Maps und `124` `.glb`-Dateien; alle technisch ausführbaren P1/P2/P3-Funde (`AUD-01..AUD-15`) autonom behoben.

### Behobene P1/P2/P3-Bugs & Sicherheits-Härtungen (`AUD-01..AUD-15`)
- **P1 Security / Anti-Exploit (`AUD-01`, `src/server/init.server.luau`):** `Humanoid.Died` in `placeCharacterSafely` an `RaidService.OnPlayerDied(userId)` + `CreatureService.CleanupPlayer(userId)` angebunden — schließt den *Reset-Character*-Exploit, bei dem Räuber gestohlenen Tresor-/Echo-Loot per Respawn behalten konnten, und räumt verwaiste Wild-Carry-`TrailModel`s auf.
- **P1 Data Integrity (`AUD-02`, `src/server/Services/CreatureService.luau`):** `FuseCreatures` vollständig atomar gemacht — `SecurityService.RegisterCreatureUid(newUid, player.UserId)` läuft jetzt **vor** Abzug von `data.Shards` und Löschen der 3 konsumierten Kreaturen.
- **P1 Registry-Bug (`AUD-03`, `src/shared/Config/Creatures.luau` + `CreatureModelBuilder.luau`):** In-Place-`table.sort` auf `Creatures.GetAll()` behoben (hatte bei aktiver Iteration `volt_pup` doppelt geliefert und eine Spezies übersprungen!). Beide Stellen nutzen jetzt `table.clone(...)` → `100/100` eindeutige IDs & Signaturen unter aktiver Iteration.
- **P1 World Collision (`AUD-04`, `src/server/Services/WorldBuilder.luau`):** Zylindergerechte AABB-Prüfung deckte auf, dass `FastTravel("solar_kingdom")` in `Monolith_1` und `FastTravel("frozen_empire")` in `IceShard_1` landeten. Landepunkte in freie Zwischenräume verlegt (`lookAt` auf Landmark) + zusätzlichen Abstand bei `verdant_dome`/`crystal_forest` → **`7/7` Fast-Travel-Landepunkte kollisionsfrei mit festem Boden**.
- **P1 Raid Integrity (`AUD-05`, `src/server/init.server.luau`):** `FuseCreatures`-Remote prüft jetzt `RaidService.IsCreatureEchoLocked(uid)` für alle 3 UIDs vor der Fusion.
- **P2 Monetization Idempotency (`AUD-06`, `src/server/Services/MonetizationService.luau`):** `rollbackMemory()` bei fehlgeschlagenem `profile:Save()` stellt jetzt auch `data.PurchaseHistory` und das Live-Shield-Visual (`UpdateShieldVisual`) sauber wieder her → keine doppelten Historieneinträge bei `ProcessReceipt`-Retry.
- **P2 Input Validation (`AUD-07`, `src/server/init.server.luau`):** `ChallengePvpDuel` & `SocialPing` nutzen `Sanitizer.ExpectInt` (blockt `NaN`/`Inf`/Floats); `PartyAction` `prep_travel`-Default von ungültigem `"nexus_prime"` auf `"nexus_city"` korrigiert.
- **P2 Memory Leaks & Bounds (`AUD-08`, `AUD-09`, `EventService`, `DataService`, `RevenueAnalyticsService`):** `EventService.CleanupPlayer(uid)` ergänzt & in `onPlayerRemoving` verdrahtet (`bossLastAttackAt`-Leak behoben); `DataService.CaptureEmergencySnapshot` auf `MAX_EMERGENCY_SNAPSHOTS = 128` (älteste Verdrängung) begrenzt & `Prestige` in `ValidateAndRepairProfile` auf Ganzzahl `[0, 1000]` normiert; `RevenueAnalyticsService` begrenzt `dauSet` (31 UTC-Tage) & `mauSet` (12 UTC-Monate).
- **P2 UI Resilience & 5-World-Navigation (`AUD-10`, `PanelsController.luau`, `ExpansionPanels.luau`):** `hasValue` & `snap.Cosmetics` / `snap.PrestigeCost` im Base-Panel nil-gesichert; neue **5-Biom-Schnellreise-Leiste** (`Nexus`, `Solar`, `Cryo`, `Verdant`, `Void`) in `ExpansionPanels.RenderWorlds` (zuvor fehlten Direktbuttons für `Verdant Dome` & `Void Caldera`).
- **P2 VFX / Remotes / Highlights (`AUD-11`, `VisualEffectsController`, `init.server.luau`, `init.client.luau`):** Fehlenden Client-Handler für `"BossPhaseShift"` (Phase 2/3 Shake & Banner) ergänzt; `BossDamageFeedback` Server→Client verdrahtet (doppeltes `FloatingGain` beim Boss-Hit entfernt); `CoopBossVictory` & `HiddenBiomeDiscovery` Highlights aktiviert (`6/6` Highlight-Typen live!); freundliche Biom-Namen im `FastTravelBiome`-Toast.
- **P2 Asset Runtime Hooks (`AUD-12`, `MeshAssetCatalog`, `WorldBuilder`, `CreatureModelBuilder`):** Pure-Luau-Helfer `IsValidAssetId` & `GetPbrSetByBiome` ergänzt; `CatalogGlbFile` / `UploadedMeshAssetId` (nil bis Upload) und `PbrTextureSetId` + nil-gesichertes `SurfaceAppearance` (nur auf `MeshPart` bei valider hochgeladener `ColorMapId`) verdrahtet — `0` Fake-IDs, `0` Extra-Instanzen vor Upload.
- **P3 Connection Guard & Config (`AUD-13`, `AUD-14`, `AtmosphereController`, `default.project.json`):** `biomeConn` in `AtmosphereController` sauber verwaltet; `StarterPlayer` `CameraMaxZoomDistance`/`Min` in `default.project.json` von `75/6` auf `38.0/7.0` (passend zu `CameraController`) angeglichen.
- **P3 Docs (`AUD-15`):** Legacy-Duplikat `RELEASE_CHECKLIST.md` (`v2.0.0-rc2`) durch klaren Weiterleitungshinweis ersetzt; `RELEASE-CHECKLIST.md`, `FINAL-ACCEPTANCE-REPORT.md` (inkl. `9`→`10 PENDING` Zählkorrektur) und alle Audit-Berichte auf `v3.0.0-rc7` aktualisiert.

## [3.0.0-rc6] — 2026-12-05 — FINAL AUTONOMOUS COMPLETION CANDIDATE
> **Status:** `studio_verified: false` (Release Candidate — alle technisch ausführbaren Aufgaben, Bugfixes, Sicherheits-Härtungen, Asset-Validierungen & Automatisierungs-Skripte abgeschlossen; echte Roblox-Studio- & Open-Cloud-Tests mit Owner-Auth ausstehend). **Budget: `CHF 0`.**

### Behobene Bugs & Sicherheits-Härtungen
- **Security (`src/server/init.server.luau`):** Nil-Character-Distanz-Bypass in `CollectVault` und `AttackBoss` geschlossen (`if not pos or ...`).
- **Security (`src/server/init.server.luau`):** `WorldTeleport` blockiert jetzt zuverlässig beim Tragen von Raid-Loot oder wilden Kreaturen.
- **Security (`src/server/init.server.luau`):** `TriggerEmote` auf strikte Enum-Allowlist (`wave`, `cheer`, `dance`, `sparkle`, `flex`, `sit`, `gg`) beschränkt.
- **Security (`src/server/Services/SecurityService.luau`):** `10` bisher fehlende explizite Rate-Limit-Regeln ergänzt (`ClaimDailyQuest`, `ClaimPlaytimeReward`, `SkipTutorial`, `EquipAudioMood`, `ToggleCreatureFavorite`, `BulkLockRarity`, `SetInventorySort`, `RestorePurchases` [streng `2 / 0.05s` zum `MarketplaceService`-Quota-Schutz], `FastTravelBiome`, `ChallengePvpDuel`).
- **Audio (`src/server/Services/HighlightService.luau`):** `5` fehlerhafte/nicht existierende `SoundKey`-Strings (`fanfare_*`) auf echte `AudioConfig`-Keys (`rare_discovery_fanfare`, `evolution_cinematic`, `event_victory_fanfare`, `milestone_claim`, `base_tier_upgrade`) korrigiert & `HighlightService.Init()` serverseitig verdrahtet.
- **Audio (`src/client/Controllers/SoundController.luau`):** Doppelte `ambient_nexus`-Wiedergabe in `StartAmbient()` behoben, Sounds sauber in `SoundService.SS27_Sounds` gruppiert, Legacy-Key-Aliases (`prestige` → `prestige_ascend`) ergänzt.
- **Audio (`AtmosphereController.luau` + `init.client.luau`):** Dynamischer 5-Welten-Biom-Ambience-Wechsel (`DetectBiomeAtPosition`, 2 Hz gedrosselt) live verdrahtet; `"prestige_ascend"` Camera-Shake-Mismatch behoben.
- **VFX (`VisualEffectsController.luau` + `CreatureService.luau` + `init.server.luau`):** `CreatureDiscovery`, `EvolutionCinematic`, `CurrencyPopup` und `NamedEffect` End-to-End im Live-Gameplay verdrahtet (`OnCreatureDiscovered`).
- **UI (`PanelsController.luau` + `ExpansionPanels.luau` + `DataService.luau`):** 4-Kanal-Audio-Mixer (`SFX`/`Music`/`UI`/`Biome`) in Settings inkl. DataStore-Persistenz & NaN-/Range-Clamping; Social-Ping-/Party-/Emote-Leiste im Clans-Panel (auch bei `0` Clans sichtbar!); `DevDiagnosticsController`-Chip von `.MouseButton1Click` auf `.Activated` umgestellt; Begrüßungstext von „neon road“ auf „sunlit path“ angepasst.

### 3D-Assets, QA-Runner & Offizielle Automatisierung
- **Khronos glTF 2.0 0-Hint-Compliance (`scripts/fix-glb-bufferview-targets.py`):** Alle **`124` `.glb`-Dateien** (`100` Kreaturen + `24` Umgebung) mit expliziten `bufferView.target`-Feldern (`34962` / `34963`) versehen → offizieller Khronos **`gltf-validator`**: **`0` Fehler, `0` Warnungen, `0` Infos, `0` Hints**.
- **Asset-Registry (`src/shared/Config/MeshAssetCatalog.luau`):** Vollständiger pure-strict Katalog für `100` Kreaturen-GLBs, `24` Env-GLBs & `5` PBR-Sets (`20` PNG-Maps), ehrlich `nil` ohne Fake-IDs und ohne dynamisches externes Modell-Laden.
- **In-Engine Studio QA:** 1-Klick **`▶ RUN AUTO-QA`**-Button im Studio-`[F8]`-Panel (`DevDiagnosticsController.RunStudioClientQa`) + standalone `scripts/studio-auto-qa.luau` (17 Gates, JSON-Ausgabe, kompatibel mit Studio Command Bar & Open Cloud Luau Execution API v2).
- **Open Cloud & Studio MCP (`scripts/roblox-open-cloud.py`, `scripts/apply-uploaded-assets.py`, `.mcp.json.example`, `MCP-STUDIO-SETUP-DE.md`):** Batch-Upload-CLI (`Assets API v1`), Test-Place-Save (`Saved`-Default), Headless-QA (`Luau Execution API v2`), Auto-Patcher & Nov-2026 integrierter Roblox-Studio-MCP-Leitfaden.
- **Offizielles StyLua `2.6.0` & Tests:** Gesamte Codebasis formatiert (**`0` SKIP** in `run-tests.sh`!), `20` neue Regressionstests (`V30-121..140`) → **`1.246 / 1.246 PASS (0 FAILED)`**.
- **Berichte:** `FINAL-ACCEPTANCE-REPORT.md` (vollständige `G01–G23`-Matrix), `FINAL-MULTIPLAYER-REPORT.md`, `MCP-STUDIO-SETUP-DE.md` erstellt; Sicherheits-, Test-, Performance- & Blocker-Berichte aktualisiert.


## `[3.0.0-rc5]` — 2026-12-04 (`PREMIUM QUALITY EDITION` — Kombinierte Final Visual Transformation: RC4 + RC5)

> **Autorisierung:** Explizite Owner-Freigabe (`approved_waive_build_rc5` + `glb_all_100_optimized`). Echte Roblox-Studio-Verifikation bleibt ehrlich **`studio_verified: false`** (`PENDING OWNER VERIFICATION`) für `v3.0.0-rc3.1` und `v3.0.0-rc5` — Owner testet direkt `v3.0.0-rc5` in Roblox Studio.  
> **Status:** Pre-Release (`RELEASE_CHANNEL = "RC5_PREMIUM_QUALITY"`, **`1,226 / 1,226` Tests PASS (`0` failed)**, **`0` Security Errors / `0` Warnings**, **`0` 3D OBB Overlaps**, **`0` Coplanar Top Faces**, **`0` `Neon`/`ForceField`/`Glass` in Welt & allen 8 Spieler-Basen**). **Budget: `CHF 0`.**

### Highlights der kombinierten RC4 + RC5 Transformation
- **1. Alle 5 Welten komplettiert (`WorldVisualRebuild.luau`, `2,795` sichtbare World-Parts total, `2,002` in `WorldVisualRebuild_v3`):**
  - **5 Hero-Architektur-Landmarks (`FiveWorldsLandmarks_rc5`):** *World 1 Nexus Sanctuary Windmill*, *World 2 Solar Sun-Pyramid Temple*, *World 3 Cryo Alpine Ice-Lodge + Snow-Guardian Snowman*, *World 4 Verdant Druid Treehouse*, *World 5 Void Astral Observatory*.
  - **5 versteckte Erkundungs-Orte (`HiddenNooks`):** *Blossom Wishing Well*, *Sunlit Oasis Bazaar Stall*, *Frost Crystal Shrine*, *Enchanted Fairy-Ring Toadstool Clearing*, *Runic Standing Stone Circle*.
  - **5 animierte nicht-Neon Umwelt-Skulpturen (`SS27_AnimatedEnvProp` in `AnimationController.luau`):** Drehende Windmühlen-Flügel, schwebende Sonnen-Scheibe, Aurora-Eis-Prisma, goldenes Astrolabium — distance-culled (`<= 110` Studs auf `LOW`, `<= 210` auf `MEDIUM`/`HIGH`) & `LOW`-throttled!
- **2. Alle 100 Kreaturen mit einzigartiger visueller Identität + 100 optimierte `.glb`-Modelle:**
  - `CreatureModelBuilder.luau`: Alle **100 / 100** Spezies (`10` `Flagship_rc5` + `90` `Individual_rc5`) besitzen **100 % eindeutige morphologische Rezepte** (`10` Gesichts-/Augen-Stimmungen, `8` Kopfbedeckungs-/Horn-Familien, `8` Kragen-/Mähnen-/Rüstungs-Familien, `8` Schweif-/Flügel-/Orbit-Familien + goldene Schulter-Sterne ab `Divine+`, null einfache Recolor-Klone!). Volle `rc2` `RenderStepped` + `BulkMoveTo`-Performance erhalten (`~2.87 ms/f` offline VM für 40 Kreaturen).
  - `scripts/generate-all-100-creatures-glb.py`: **Alle 100 Spezies als echte optimierte Low-Poly-`.glb`-Dateien** (`89,416` Tris gesamt, Ø `894.2` Tris/Kreatur, `1.90 MB` roh, CC0-1.0 / First-Party) + separates **Split-Archiv `releases/StealAndSurvive2027-Creatures100-GLB.zip` (`1.03 MB`)** + `10×10` Offline-Kontaktbogen `all_100_creatures_catalog.png` + `creatures-100-manifest.json` + Blender-Batch-Support in `scripts/blender_export_fbx.py`.
- **3. Alle 8 Premium Spieler-Basen (`BaseService.luau`, `VillaPremium_rc5`):**
  - 8 einzigartige **heraldische Plot-Hausfarben** an doppelten Torhaus-Bannern (`GateBanner_L/R`), vergoldetes **`VaultPediment` + `VaultCrownOrb`**, gemütliche **`VillaSideTable_L/R` + `VillaTableLamp_L/R`** neben den Innenhofbänken, **`TrophyGalleryShelf`**-Anrichte — **`0` 3D-OBB-Overlaps** über alle 8 Floor-3-Basen inkl. Deko!
- **4. Alle 12 Menüs poliert (`PanelsController.luau`):**
  - Weicher **`ModalBackdrop`**-Scrim (Klick ausserhalb schliesst sauber), Gradient-Header mit leuchtender **`HeaderAccentBar`**, **`ModalPopScale`**-Spring-Animation (`fraktality/spr`, `ReducedMotion`-bewusst), responsive `UISizeConstraint` (`320×280 .. 800×590`).
- **5. Loading-Screen & Cinematic Experience (`VisualEffectsController.luau`, `init.client.luau`):**
  - Schneller, markengetreuer **`SS27_LoadingSplash`** mit echtem Startup-Fortschritt (**`NoArtificialDelay = true`**, keine künstlichen Wartezeiten!) & hilfreichen Tipps.
  - **`ShowCreatureDiscoveryCard`** für *FirstDiscovery, RareDiscovery, LegendaryDiscovery, Evolution, Fusion, Milestone* (kurz, komfortorientiert, keine bezahlten Zufalls-Rewards!).
  - **`SpawnCurrencyPopup`** für steigende `+⚡`-Belohnungs-Popups.
- **6. Neue Berichte & fokussierte Regressionstests (`V30-106..120`):**
  - `ASSET-INTEGRATION-REPORT.md`, `VISUAL-COMPARISON-REPORT.md`, aktualisierte `STUDIO-VISUAL-TEST-GUIDE-DE.md`, `FINAL-TEST-REPORT.md`, `FINAL-PERFORMANCE-REPORT.md`, `ASSET-MANIFEST.md`, `README.md`, `PROJECT_MEMORY.md`.
  - `15` neue fokussierte Tests (`V30-106..120`) → **`1,226 / 1,226` PASS (`0` FAILED)**. `build-rbxlx.py` schliesst doppeltes Einbetten von `releases/*.zip` in `SourceKit.zip` aus.

---

## `[3.0.0-rc3.1]` — 2026-12-04 (`COMPLETE VISUAL PROTOTYPE` — Section 2 Approval Gate vor `v3.0.0-rc4`)

> **Scope-Entscheidung (Owner via Section-2-Freigabe-Gate):** Vollständige Fertigstellung aller fehlenden spielbaren Prototyp-Säulen + Kamera-/Avatar-Proportionen — **bewusster Stopp VOR der vollen 5-Welten-/100-Kreaturen-Expansion (`v3.0.0-rc4`)**, bis der Owner den kompletten Prototyp in echtem Roblox Studio geprüft und visuell freigegeben hat.  
> **Status:** Pre-Release (`RELEASE_CHANNEL = "RC3_1_VISUAL_PROTOTYPE"`, **`1,211 / 1,211` Tests PASS (`0` failed)**, **`0` Security Errors / `0` Warnings**, **`0` 3D OBB Overlaps**, **`0` Coplanar Top Faces**, **`0` `Neon`/`ForceField`/`Glass` in Welt & Spieler-Basen**). Echte Roblox-Studio-Verifikation (`F5`) bleibt **`PENDING OWNER VERIFICATION`**.

### Die 4 neuen Prototyp-Upgrades (`v3.0.0-rc3.1`)
- **1. Modulare Spieler-Basis-Villa (`src/server/Services/BaseService.luau`, `ArchitectureStyle = "VillaPrototype_rc3.1"`):**
  - Böden auf **`Marble`** aufgewertet; solide warme **`Plaster`**-Villa-Wände (statt halbtransparenter Geister-Wände) mit **`Limestone`**-Sockelleisten, gerahmten **`WoodPlanks`**-Erkerfenstern, Messing-Gesimsen & Balkon-Geländerpfosten mit Kugeln.
  - **Satteldach-Torhaus** mit echten **`WedgePart`**-Dachflächen (`GateGableFront`/`GateGableBack`, `Slate`), `GateRidgeBeam`, `GateCrestFinial` (`Marble`-Torpfeiler), sauber unterhalb optionaler `star_arch`-Deko positioniert (**`0` 3D-OBB-Overlaps!**).
  - Geschnitzte **`Marble`**-Ecksäulen mit Messing-Kapitellen (`BasePillarCap_*`), warmen **nicht-Neon** Laternenkugeln & `PointLight`s (`Shadows=false` für Low-End-GPUs).
  - Einladender Eingangsbereich: `PorchWelcomeStep` (`Limestone`), 2 bepflanzte Blumenkübel (`GatePlanterBox_L/R` mit `LeafyGrass`-Büschen & Blüten), 2 gemütliche Holz-Innenhofbänke (`VillaBenchSeat_L/R`).
  - **Bonus-Bugfix:** Verstecktes `Enum.Material.Glass` an `OwnerSign` entfernt (`SmoothPlastic`, Höhe `19.2` sauber über dem Giebel, `MaxDistance = 140 -> 64`). Alle Ownership-, Upgrade- (Floor 1–3), Vault-, Schild- & Raid-Systeme vollständig erhalten!
- **2. Erste 10 Flaggschiff-Kreaturen neu gestaltet (`CreatureModelBuilder.luau` + `assets/3d_kit/creatures/`):**
  - Spezies: **`volt_pup` (Voltpup)**, **`moss_hopper` (Mosshopper)**, **`pebble_core` (Pebblecore)**, **`glow_fin` (Glowfin)**, **`spark_owl` (Sparkowl)**, **`frost_mite` (Frostmite)**, **`amber_lynx` (Amberlynx)**, **`vine_drake` (Vinedrake)**, **`prism_jelly` (Prismjelly)**, **`prism_fox` (Prismfox)**.
  - **Mehrschichtige Tageslicht-Cartoon-Augen (`addEyes`):** Dunkle Kontur (`EyeRim_L/R`), farbige Iris (`LeftEye`/`RightEye`, nicht-`Neon` `SmoothPlastic` gegen Überstrahlen im Sonnenlicht!), dunkle Pupille (`EyePupil_L/R`) und doppelte Glanzlichter (`EyeGlint` + `EyeSpark_L/R`).
  - **Maßgeschneiderte abgerundete Silhouetten (`applyFlagshipRedesign`):** Rosige Wangen, Schnauzen, Blitz-Schal/Glocke, Garten-Spross-Krone, Kristall-Krone & Stein-Fäustlinge, Koi-Barteln & Blasen, Eulen-Brille & Federbüschel, Schneekrabben-Schneekappe & Riesenscheren, Sonnen-Mähne, Drachen-Hörner/Blattflügel/Blütenschwanz, Quallen-Rüschenrock, 3 Kristall-Fuchsschwänze & Tiara (`100% Anchored`, `CanTouch=false`, `Massless=true` — volle `v3.0.0-rc2` `BulkMoveTo`-Animation erhalten!).
  - **Zusätzliche echte 3D-Exporte (`scripts/generate-flagship-creatures.py`):** **10 `.glb` + `.obj` + `.mtl`**-Dateien (`24,700` Tris, `12,970` Verts, `2,295.3 KB`, CC0-1.0 / First-Party) + Offline-Vorschaublatt `assets/3d_kit/previews/flagship_10_creatures_overview.png` + `creatures-manifest.json` + Batch-Support in `scripts/blender_export_fbx.py`.
- **3. Überarbeitetes HUD + aufgeräumte Floating-Texte & subtiler Tutorial-Pfeil:**
  - `Components.luau`: Satteres Frosted-Sapphire-Gradient, feiner **`TopSheen`**-Glanzstreifen, taktiler **`BtnGloss`** auf Buttons.
  - `HudController.luau`: Farbcodierte **Pill-Chips** in `TopResourceBar` (`EnergyChip`, `ShardsChip`, `IncomeChip`, `ShieldChip`, `CollectVaultBtn`, `HudVersion = "rc3.1"`), mobile-sichere `UISizeConstraint`s für Top-Bar & kompakten `OnboardingGuide`, 12-Tab-`BottomDock` erhalten.
  - Floating-Text-Entrümpelung: `LobbySign` `160→68`, `BiomeLabel` `120→58`, `PlotSign` `175→64`, `PortalLabel` `95→54`, `WayfinderTag` `90→52`, `TutorialKiosk` `95→42`, `OwnerSign` `140→64`, `VaultGlass` `85→48`, Creature `InfoTag` `72→44` (`156×46`).
  - `TutorialController.luau`: ~40 % schlankerer 3D-Kompasspfeil (`ArrowShaft`/`WingL/R`) & feinerer `TutorialWaypointBeam` (`0.28→0.12`, `0.55→0.20`).
- **4. Kamera- & Avatar-Präsenz-Tuning (`CameraController.luau` + `src/client/init.client.luau`):**
  - Standard-R6/R15-Avatare bleiben **100 % unverzerrt** (keine Skalierungs-Hacks!).
  - Neues `CameraController.ApplyComfortFraming(player)` beim Join & Respawn: **`FieldOfView = 62`**, **`CameraMinZoomDistance = 7`**, **`CameraMaxZoomDistance = 38`** (verhindert versehentliches 128–400-Stud-Herauszoomen!), **`Humanoid.CameraOffset = Vector3.new(0, 0.75, 0)`**. Volle Spielerkontrolle (`Enum.CameraType.Custom`) bleibt jederzeit erhalten!
- **10 fokussierte Regressionstests (`V30-096..105`):** Prüfen Villa-Geometrie, Material-Verbot, Upgrade-Pfad 1→3, 10 Flaggschiff-Kreaturen, HUD-Chips, Billboard-Distanzen & Kamera-Framing (`1,201 → 1,211` PASS, keine aufgeblähten Zähler).

---

## `[3.0.0-rc3]` — 2026-12-04 (`ULTIMATE VISUAL REBUILD` — Sunlit Rift-Fantasy 2027 World, Native Roblox Terrain, 3D Modular Kit & Seamless PBR Pipeline)

> **Trigger:** Owner Roblox Studio feedback that the game still felt like an early prototype (too empty, too blocky, visually inconsistent, lacking professional 3D assets). Note: prompt mentioned attached screenshots, though none were delivered in message context; prompt truncated at `"Use commercially permitted"`.  
> **Status:** Pre-Release (`RELEASE_CHANNEL = "RC3_VISUAL_REBUILD"`, **`1,201 / 1,201` Tests PASS (`0` failed)**, **`0` Security Errors / `0` Warnings**, **`0` 3D OBB Overlaps**, **`0` Coplanar Top Faces**, **`0` `Neon`/`ForceField`/`Glass`**). Live Roblox Studio GPU verification (`F5`) remains **`PENDING OWNER VERIFICATION`**.

### In-Engine Roblox Visual Transformation (`releases/StealAndSurvive2027.rbxlx` — auto-built on `F5`)
- **New Modular World Service (`src/server/Services/WorldVisualRebuild.luau`, `+1,856` parts → `2,649` total visible world parts):**
  - **92 Native `workspace.Terrain` Sculpting Ops + Volumetric `Clouds`:** Sparkling turquoise ocean moat (`WaterColor=(36,188,224)`), bright sandy ocean bed, shoreline beaches & rocky coves, 4 diagonal archipelago atolls, **4 towering themed biome horizon mountain ranges** (*Solar Spire Sandstone Mesas & Dunes*, *Cryo Vault Snow/Glacier Alpine Peaks*, *Verdant Dome Emerald Highland Cliffs*, *Void Caldera Basalt & CrackedLava Ridge*), plus volumetric `SS27_SkyClouds`.
  - **69 Non-Blocky Stylized Biome Trees & Giant Spotted Toadstools:** Multi-puff overlapping rounded `PartType.Ball` + `SpecialMesh(Sphere)` canopies across 6 species (*Meadow, Sakura, Oasis Date Palm, Frosted Alpine Pine, Giant Fantasy Willow, Twisted Obsidian Void Tree*) + 3 spotted toadstool mushrooms (zero Z-fighting!).
  - **3 Cozy Pitched-Roof Stylized Buildings (`WedgePart` sloped roofs!):** *Creature Nursery Boutique* (`ClayRoofTiles`), *Explorer Guild Hall* (`Slate`), *Rift Café & Lounge* (`ClayRoofTiles`) — with recessed sky-tinted windows, sills, flower window boxes, awnings, chimneys, porch lanterns & `SurfaceGui` signage.
  - **5 Dedicated World Creature Habitats** (*Nexus Meadow, Solar Oasis, Cryo Glacier, Verdant Grotto, Void Crater*), filling all 4 previously barren 420×420 corners + central garden pocket.
  - **6 Sparkling Decorative Ponds & 5 Arched Timber Bridges** (with lily pads & pink lotus blossoms), **32 ornate wrought-iron streetlamps**, **16 cozy wooden park benches**, **45 colorful flowerbeds**, **15 boulder clusters**, **8 crystal geode clusters**, **Grand `WelcomeEntryPergola`**, **8 fluffy 3D sky clouds**, and **4 floating corner mini-islands**.
- **Material & Daylight Transformation (`WorldBuilder.luau`, `WorldLandmarkBuilder.luau`, `Upgrades.luau`, `Theme.luau`):**
  - `MainIslandSlab`: dark navy `SmoothPlastic (28,36,56)` → lush sunlit **`Enum.Material.Grass (92,178,92)`** + `Limestone` perimeter coping.
  - `NexusRing_1..3`: dark navy plastic → sunlit ivory **`Cobblestone`/`Marble`** with gold-brass & cerulean trim.
  - `Road_1..8` & `PlotPad_1..8`: dark navy plastic → warm **`Cobblestone`** boulevards w/ ivory **`Marble`** pavers + **`Limestone`** base foundations.
  - `Biomes/*/GroundPad`: 4 distinct PBR materials (**`Sandstone`**, **`Snow`**, **`LeafyGrass`**, **`Basalt`**).
  - Starter base theme (`neon_cyber` ID preserved for save compatibility) renamed **`"Sunlit Sanctuary"`** (`RGB(232,228,218)` floor, `RGB(244,241,234)` walls, turquoise & gold trim).
  - `WorldLandmarkBuilder.luau`: replaced cube canopies/shrubs/statues (`MarketShrub`, `GardenCanopy`, `SolarPalm`, `GiantTreeCanopy`, `ExhibitionBody/Head/Crest`) with sculpted `PartType.Ball` + `SpecialMesh(Sphere)` keeping 100% of existing part names.
  - Lighting: bright warm sunlit daylight (`Brightness=2.65`, `Ambient=(144,158,176)`, `OutdoorAmbient=(160,178,204)`, `ColorShift_Top=(255,246,226)`, `EnvironmentDiffuseScale=0.85`, `EnvironmentSpecularScale=0.65`) while preserving static `ClockTime=14.0` and zero bloom flicker (`RC4-07`/`RC4-10`).
  - `Theme.luau`: warm high-contrast sapphire-glass UI palette (`PanelBg=(22,34,58)`, larger pill/card radii `10/16/22`).

### Real Procedural 3D Asset & PBR Pipeline (`assets/3d_kit/` — `CHF 0`, CC0-1.0 / First-Party Original)
- **`scripts/generate-3d-assets.py`** (powered by **`trimesh 5.2.2`**, **`numpy 2.4.6`**, **`Pillow 13.0.0`**): generated **24 modular low-poly UV-mapped 3D meshes** (`9,282` tris, `5,125` verts) in **both `.glb` (glTF 2.0, natively accepted by Roblox Studio 3D Importer) and `.obj` + `.mtl`**, **20 seamless PBR `.png` maps** (`5` sets × `_ALB/_NOR/_RGH/_MTL`), **7 skeletal keyframe animation clips** (`creature_keyframe_clips.json`), automated `kit-manifest.json`, and 2 offline Z-sorted software previews.
- **`scripts/blender_export_fbx.py`:** Ready-to-run optional Blender 3.6+/4.x batch exporter for local `.blend` & `.fbx` generation (with Principled BSDF PBR wiring & rigged action baking).
- **`scripts/render-world-preview.py`:** Live Luau VM orthographic top-down world projection (`world_map_topdown_render.png`).
- **Research & Tool Evaluation (`VISUAL-REBUILD-DESIGN-BIBLE.md`):** 8 top Roblox games visual study (principles only, zero IP copying), **38 live-verified free GitHub repos & CC0 asset libraries**, transparent 18-role Art Department single-agent pass log, and 1-click Roblox Studio 3D Importer guide.
- **Regression Tests (`tests/run_v30_launch_suite.luau`):** `+15` tests (`V30-081..095`) → **`1,201 / 1,201 PASS`**, preserving all `100` creature species & `v3.0.0-rc2` performance fixes (`BulkMoveTo` VM bench: `102.20 ms` / `1.703 ms/frame`).

---

## `[3.0.0-rc2]` — 2026-12-05 (`CREATURE PERFORMANCE HOTFIX` — Echter Studio-Bugfix: Butterweiche Kreaturen-Bewegung, `BulkMoveTo`, Artikulation, GPU-LOD & Studio-Perf-Overlay)

> **Auslöser:** Realer Roblox-Studio-Playtest von `v3.0.0-final-rc` (`4f5fd208`). Alle **8 Basis-Gameplay-Checks bestanden**, jedoch war die **Kreaturen-Bewegung sichtbar ruckelig, abgehackt und unnatürlich**.  
> **Status:** Pre-Release (`RELEASE_CHANNEL = "RC2_HOTFIX"`, **`1,186 / 1,186` Tests PASS (`0` Fehler)**, **`0` Security-Errors / `0` Warnings**). Echter Studio-Re-Test (`F5` + `PERF [F8]`) steht aus.

### Behobene Engine-Ursachen & Performance-Upgrades
- **4-Hz-Server-`PivotTo`-Teleporting entfernt** (`CreatureService.luau`, `RaidService.luau`, `EventService.luau`): Statt `TrailModel`, `HeistEcho`/`HeistCore` und `GiantTitanParade` 4×/s serverseitig mit 18–38 Parts per `PivotTo` zu versetzen, repliziert der Server nur noch minimale Attribute (`FollowUserId`, `TitanAngle`, `TargetPos`, `ServerNetSeq`). Alle Spielregeln (Ownership, Pickup-Distanz `16` st, Auto-Deposit, Intercept, Shards, Combat) bleiben **100 % server-autoritativ**.
- **Client-Interpolation & `RenderStepped`** (`AnimationController.luau`): Wechsel von `Heartbeat` auf kamera-gekoppeltes `RenderStepped` (mit `Heartbeat`-Kompatibilität für Headless-VM-Tests); frame-rate-unabhängige Exponential-Glättung (`1 - exp(-λ * dt)`), kürzester Drehwinkel (`LerpAngle` über `±π`), begrenzte Dead-Reckoning (`<= 0.35 s`) bei verzögerten Netzwerkpaketen, Snap nur bei echtem Karten-Teleport (`> 48` st, inkl. Live-Ziel-Check damit `[B]` Home-TP niemals frustum-gecullt hängen bleibt).
- **Kein globales Frame-Skipping für nahe Kreaturen:** `LOD 0` (nahe Kreaturen `<= 42 %` Cull-Distanz) und getragene Kreaturen laufen jetzt auf **`LOW`, `MEDIUM` und `HIGH` JEDEN Frame**. Nur `LOD 1` (jeder 2. Frame) & `LOD 2` (jeder 4. Frame) werden **zeitlich versetzt (`StaggerSlot`)** mit akkumuliertem `dt` gestuft.
- **Single-Batch `workspace:BulkMoveTo` + `ObjectPool` + `CanTouch = false`:** Pre-cached lokale Part-Offsets (`ToObjectSpace`), `ObjectPool`-Rig-Wiederverwendung, **1× `workspace:BulkMoveTo(..., Enum.BulkMoveMode.FireCFrameChanged)` pro Frame**, `CanTouch = false` & `Massless = true` (`CreatureModelBuilder.luau`), sowie Diff-Updates in `BaseService.RefreshDeployedCreatures` (kein `ClearAllChildren()`-Rebuild-Spike!).
- **Natürliche Animation statt „Drehteller“:** `smoothstep`-Übergänge (`0.28 s`) zwischen den 15 Zuständen, begrenztes lokales `idle ↔ walking` (`<= 2.6` st / `<= 1.5` st Welcome — garantiert `< 16` st Server-Pickup!), Schulter-Flügelschlag, alternierender Hüft-Beinschritt, Schwanzwedeln, Schlangen-Segmentwelle & gemeinsamer Kopf-Pivot (Augen bleiben fest am Kopf). Alle **100 Spezies** erhalten.
- **GT-1030-/Athlon-3000G-GPU-LOD & Frustum-Culling:** Kegel-Frustum-Culling (+ `18` st Nahblase), dynamisches `PointLight`-Budget (**`LOW = 4` / `MEDIUM = 10` / `HIGH = 20`**), Partikel-Skalierung, `LocalTransparencyModifier`-Detail-LOD + **`LOW | MED | HIGH` Profil-Auswahl** im Settings-Menü (`PanelsController.luau`, `DataService.luau`, `init.server.luau`).
- **Studio-only Performance-Diagnose (`DevDiagnosticsController.luau`):** Live-Overlay via **`F8`**, **`Shift+F4`** oder Studio-Button **`PERF [F8]`** (FPS, Frame ms / Peak, Creature ms, Active/Rendered/Stepped, Frustum/Dist-Culled, LOD, `BulkMoveTo` Parts, Lights, Anim Hz, Network Hz, RigPool Reuse %, automatische Bottleneck-Diagnose). Auch für eingeloggte Studio-Nutzer auf unveröffentlichten `.rbxlx`-Dateien freigeschaltet (ohne Server-Strike!).
- **Regressionstests (`tests/run_v30_launch_suite.luau`):** `+15` gezielte Tests (`V30-066..080`) + 40-Kreaturen-VM-Benchmark → **`1,186 / 1,186 PASS`**.

---

## `[3.0.0-final-rc]` — 2026-12-05 (`GLOBAL LAUNCH 2027` — Final Launch Candidate: Live Kill-Switches, Highlight/Analytics Live-Wiring & `1,171/1,171` Tests)

> **Status:** Finaler GitHub Pre-Release (`RELEASE_CHANNEL = "FINAL_RC"`, **`15 / 23` automatisierte Gates PASS**, **`8 / 23` reale Studio-/Beta-/Approval-Gates `PENDING`**). Keine weiteren Entwicklungsphasen vor echten Spielern!

### Echte Server-/Client-Fixes aus dem finalen Tiefen-Audit
- **`src/server/init.server.luau` (`FIX-304` — Notfall-Kill-Switch):** `LiveOpsService.IsFlagEnabled("RaidsEnabled", userId)` wird jetzt auf **allen 3** Raid-Einstiegspunkten (*Vault Heist, Gate Breach, Creature Echo*) aktiv erzwungen (vorher beim Klick nicht geprüft!).
- **`src/server/init.server.luau` (`FIX-305` — Wartungsmodus):** `LiveOpsService.IsMaintenanceMode()` prüft neue Joins in `onPlayerAdded` und weist reguläre Spieler mit gespeicherter Daten-Info ab; **Roblox Studio & `game.CreatorId` behalten immer Zugang**.
- **`src/server/init.server.luau` (`FIX-306` — Live-Telemetry & Highlights):** `HighlightService.RecordHighlight` für `SpectacularEvolution` (`FuseCreatures`) & `BaseDefenseVictory` (`TryIntercept`, geschützt durch `HighlightCapturesEnabled`) sowie `RevenueAnalyticsService.RecordFirstCreature`, `RecordFirstUpgrade` & `RecordHighlightTriggered` aktiv verdrahtet.
- **`src/client/init.client.luau` & `src/client/Controllers/ExpansionPanels.luau`:** Veraltete Kommentare `"12 Locales"` → `"13 Locales"`.
- **`tests/run_v30_launch_suite.luau`:** `+5` gezielte Regressionstests (`V30-061..065`) → **`1,171 / 1,171 PASS` (`0 FAILED`)**.
- **Final Release Docs (§16):** `FINAL-STUDIO-TEST-GUIDE-DE.md` & `MARKETING-PACKAGE.md` ergänzt; alle Prüfberichte auf `v3.0.0-final-rc` aktualisiert.

---

## `[3.0.0-rc1]` — 2026-12-05 (`GLOBAL LAUNCH 2027` — Phase 10 Release Candidate, Bugfixes, 60-Rollen Studio OS, 23 Gates, 2026 Launch-Guide & `1,166/1,166` Tests)

> **Status:** GitHub Pre-Release (`RELEASE_CHANNEL = "PRE_RELEASE_RC"`, **`15 / 23` automatisierte Gates PASS**, **`8 / 23` reale Studio-/Beta-/Approval-Gates `PENDING`**). `98/98` Compile · `14/14` Strict · **`0` Security-Errors / `0` Warnings** · **`1,166 / 1,166` VM-Tests PASS**. Budget **`CHF 0`**.

### Behobene Fehler & Code-Verbesserungen
- **`src/shared/Constants.luau`:** `GAME_VERSION = "3.0.0-rc1"`, `RELEASE_CODENAME = "GLOBAL LAUNCH 2027"`, `RELEASE_CHANNEL = "PRE_RELEASE_RC"`.
- **`src/server/Services/LiveOpsService.luau` (BUGFIX):** Veraltetes `MinClientVersion = "2.0.0-rc1"` durch `Constants.GAME_VERSION` ersetzt (`NeedsMigration("3.0.0-rc1")` liefert jetzt korrekt `false`). 4 neue Notfall-Feature-Flags ergänzt: `GlobalCampaignsEnabled` (`true`), `SocialInvitesEnabled` (`true`), `HighlightCapturesEnabled` (`true`), `GrowthExperimentsEnabled` (**`false`**).
- **`src/client/Controllers/PanelsController.luau` (UI-POLISH):** Entwickler-Text `"SETUP ID (~R$ ...)"` bei unkonfigurierten Shop-Items (`ID == 0`) durch sauberes **`"UNAVAILABLE"`** ersetzt.
- **`src/client/init.client.luau` (SECURITY / UX):** Interne Dateipfade (`Config/Monetization.luau`) & veralteten Dateinamen (`MONETIZATION_ACTIVATION_GUIDE.md`) hinter `RunService:IsStudio()`-Guard geschützt; Live-Spieler sehen jetzt eine freundliche Preview-Meldung.

### Neue End-to-End-Tests & Persistentes Studio-OS
- **`tests/run_v30_launch_suite.luau` (NEU, `60` Tests):** End-to-End-Spielerlebenszyklus, Tutorial-Anti-Replay, 8-Spieler-Plots & Overflow, Raid-Sicherheit, Studio/Prod-DataStore-Isolation, Failed-Load-Schutz, Corruption-Repair, `v4`-Migration, Backup/Restore, RTBF, vollständiger `ProcessReceipt`-Lebenszyklus & Rollback, Shop-UI-Hygiene, `36` WAVs `AssetId=nil`, `13` Sprachen, `10` Events, `7` inaktive Experimente & Security-Checks.
- **`studio/{task-queue,checkpoints,blockers}.json` + `scripts/studio-ops.py` (NEU):** Wiederaufnehmbares Projekt-Betriebssystem (`--validate` in `scripts/run-tests.sh` Gate `[7/7]` integriert; `persistent_24_7_daemon: false`, `auto_publish_enabled: false`, `authorized_budget_chf: 0`).

### Vollständige Launch- & Studio-OS-Dokumentation (`2026-12-05`)
- **Studio OS:** `PROJECT_MEMORY.md`, `AGENTS.md` (60 Rollen), `CLAUDE.md`, `STUDIO-MASTERPLAN.md` (10-Phasen-Inventar + **50** live-verifizierte Repos), `DEVELOPMENT-BACKLOG.md` (inkl. getrenntem `v3.1.0 RIFT INVASION`), `LIVE-OPERATIONS.md` (inkl. First 72 Hours), `SECURITY-POLICY.md`, `RELEASE-POLICY.md` (20-Schritte-Sequenz), `INCIDENT-RESPONSE.md`, `DAILY-OPERATIONS.md`, `WEEKLY-OPERATIONS.md`, `MONTHLY-OPERATIONS.md`, `BUSINESS-DASHBOARD.md` (inkl. First Revenue Strategy & DevEx 2026).
- **Release & Guides:** `FINAL-TEST-REPORT.md`, `FINAL-SECURITY-AUDIT.md`, `FINAL-PERFORMANCE-REPORT.md`, `CREATOR-HUB-LAUNCH-GUIDE-DE.md` (23 Schritte + live-geprüfte 2026-Roblox-Regeln inkl. `16+ FREE` vs. `1,000 R$` `Kids & Select`-Hinweis + EN/DE Store-Page), `STUDIO-FINAL-TEST-GUIDE-DE.md`, `PRIVATE-BETA-GUIDE.md`, `PRODUCT-CATALOG.md`, `GLOBAL-MARKETING-PLAN.md`, `BLOCKERS.md`, `RELEASE-CHECKLIST.md` (23 Gates), `README.md`, `CONTENT-ROADMAP-2027.md`, `ROAD-TO-ONE-MILLION.md`.

---

## `[2.5.0-rc1]` — 2026-12-05 (`GLOBAL GROWTH EDITION` — Viral Highlights, Safe Friend Invites & 2P/4P-Koop, 10 Global Live-Event-Kampagnen, 13 Sprachen + Roblox CSV, 7 Ethische A/B-Experimente, 6 Konzept-Thumbnails & Marketing-OS)

> **Status:** Pre-Release / Release Candidate (`1,106 / 1,106 PASS` in Luau `0.748` CLI VM, `97/97` Compile, `14/14` Strict, `0` Security-Errors/Warnings). **Gates 11–14 (Studio Visuell, Multiplayer `2/4/8`, Testkäufe & Private Beta)** sind **`PENDING`**. Budget **`CHF 0`**, **0 Fake-IDs**, **0 Auto-Publish**.

### Neue `--!strict` Produktiv-Module (`+5` Module + `1` Test-Suite + `2` Python-CLI-Tools → `97` `.luau`, `83` `.rbxlx`-Scripts)
- **`src/shared/Config/GrowthExperiments.luau` (NEU, strict PASS):** 7 ethische A/B-Experimente (Tutorial, Spawn, Objective, RewardFeedback, Navigation, Events, Discovery), deterministischer 32-Bit FNV-1a-Hash, **alle `EnabledInProduction = false`**, `ValidateEthicalRules()` verbietet Spending-Manipulation.
- **`src/shared/Config/RetentionGoals.luau` (NEU, strict PASS):** 16 kostenlose Ziele (Weekly, Monthly, Career, Exploration, Evolution, Base, Coop2P, Coop4P) + 5-stufiger 30-Minuten-Erst-Session-Funnel (`10s / 60s / 5m / 15m / 30m`).
- **`src/server/Services/HighlightService.luau` (NEU):** 9 organische Highlight-Kategorien, `8 s` Cooldown, `<= 40` Ring-Buffer, rein optionales `CaptureSuggested = true`.
- **`src/server/Services/LiveEventCampaignService.luau` (NEU):** Alle 10 globalen Live-Event-Templates, echte UTC-Zeitfenster (`FakeScarcity = false`), Anti-Duplikat-Claims, max. `3` gleichzeitige Kampagnen.
- **`src/client/Controllers/CaptureAndInviteController.luau` (NEU):** Spieler-initiierte Roblox `SocialService:PromptGameInvite` (`LaunchData <= 200`) & `CaptureService:CaptureScreenshot` / `PromptSaveCapturesToGallery` mit strenger Consent-Prüfung & Cooldowns.
- **`tests/run_v25_growth_suite.luau` (NEU, `125` Tests):** Verifiziert alle neuen Phase-9-Systeme, Sicherheit, Lokalisierung, Experimente, Performance & Regressionen.

### Erweiterte Kern-Systeme, Assets & Automation
- **`src/shared/Config/Localization.luau`:** **Polnisch (`pl`) hinzugefügt → `13` Sprachen** (`en, de, es, pt, fr, it, tr, pl, sq, ar RTL, ja, ko, id`), `8` neue Growth-Keys (`33` gesamt), `NeedsNativeReview`-Flags, `ExportRobloxCsv()`.
- **`src/server/Services/SocialService.luau`:** `RegisterVerifiedInviteJoin` (Anti-Abuse: kein Self-Invite, `>= 7d` Account, `>= 300s` Spielzeit, `1×`/Paar, max. `3/Tag`) + 2P/4P-Koop-Missionen (`CreateCoopObjective`, `RecordCoopProgress`, `ClaimCoopReward`).
- **`src/server/Services/RevenueAnalyticsService.luau`:** Juni-2026-Discovery-Signale (`NewPlayers`, `D1/D7/D30`, `<60s` & `61–180s` Bounce Rate, `FirstCreature`, `FirstUpgrade`, Invites, Koop, Live-Events, Highlights, `TechnicalErrors`, `AvgServerFrameMs`, `EnvironmentMode`).
- **`assets/marketing/concepts_v25/` & `roblox_ready_v25/`:** 6 neue `1920×1080` Promotional Concept Thumbnails (`< 375 KB`), neues Volt-Pup-Icon (`512×512` + `150×150`), `1080×1080` Social-Avatar, `1080×1920` 9:16-Vorlage & Update-Banner *(ehrlich als Concept Art gekennzeichnet!)*.
- **`scripts/export-localization-csv.py` + `localization/StealAndSurvive2027_RobloxLocalization.csv`** (`33 × 13`, `8,904 B`).
- **`scripts/marketing-ops.py` + `marketing/{ops-state.json, competitor-tracker.json, creator-partnerships.csv}`**.
- **13 neue Phase-9-Root-Dokumente:** `GLOBAL-GROWTH-STRATEGY.md`, `ROBLOX-DISCOVERY-PLAN.md`, `BRAND-GUIDELINES.md`, `TIKTOK-CONTENT-FACTORY.md` (50 Konzepte + Trailer-Plan), `CONTENT-CALENDAR-30-DAYS.md`, `LAUNCH-WEEK-PLAN.md`, `CONTENT-ROADMAP-2027.md`, `COMMUNITY-PLAYBOOK.md`, `CREATOR-OUTREACH-TEMPLATES.md`, `LOCALIZATION-GUIDE.md`, `ANALYTICS-ARCHITECTURE.md`, `GROWTH-EXPERIMENTS.md`, `ROAD-TO-ONE-MILLION.md`.

---

## `[2.4.0-rc1]` — 2026-12-05 (`ROBUX MONETIZATION & BUSINESS EMPIRE` — 21 faire Produkte, Atomarer Receipt-Rollback, Regional Pricing, VIP Social Lounge, 24 Kreaturen-Kosmetiken, 15 Basis-Themes, Zero-PII-Analytics, Ethische Retention & DevEx-Simulator)

> **Status:** Pre-Release / Release Candidate (`979 / 979 PASS` in Luau `0.748` CLI VM, `91/91` Compile, `12/12` Strict, `0` Security-Errors/Warnings). **Gates 10, 11 & 12 (echte Roblox Studio Visuell-/Multiplayer-/Testkauf-Verifikation)** sind **`PENDING STUDIO VERIFICATION`**. **Alle 21 Produkt-IDs stehen auf `0` (`TODO_CREATOR_HUB`).**

### Kritischer Sicherheits-Fix
- **`src/server/Services/MonetizationService.luau` + `DataService.luau`:** Behobener atomarer Rollback-Bug in `HandleReceipt`! Bei fehlgeschlagenem `profile:Save()` oder Grant-Fehler werden `CosmeticPrisms`, Kosmetik-Listen, `ProcessedReceipts` und `PurchaseHistory` (`DataService.UnrecordProcessedReceipt`) vollständig im RAM zurückgerollt, bevor `NotProcessedYet` zurückgegeben wird — verhindert falsches `PurchaseGranted` bei Same-Session-Retries.

### Neue `--!strict` Module (`+3` Produktivmodule + `1` Test-Suite + `1` Python-Simulator → `91` `.luau`-Dateien, `78` eingebettete `.rbxlx`-Scripts)
- **`src/shared/Config/CosmeticsCatalog.luau` (NEU, `luau-analyze --mode=strict` PASS):** Alle 8 Kreaturen-Kosmetik-Slots (`Color`, `Accessory`, `Armor`, `Wings`, `Crown`, `Trail`, `IdleAnim`, `Celebration`), `24` Items (mind. 1 gratis F2P pro Slot, inkl. Day-7-Schal `acc_explorer_scarf`), `ValidateNoGameplayStats()` erzwingt `StatModifier == 0`.
- **`src/server/Services/RevenueAnalyticsService.luau` (NEU):** Zero-PII-Analytics (`DAU`, `MAU`, Returning Rate, Session-Dauer, Tutorial-Rate, Shop-Besuche, Conversion, `ARPPU`, `ARPDAU`, `70 %` Netto-Robux, Top-Produkte, Fehlergründe), getaggt als `DataOrigin = "REAL_RUNTIME"`, Studio/`CreatorId`-gated.
- **`src/server/Services/RetentionService.luau` (NEU):** Ethische **7-Tage-Login-Serie** mit **1 Tag Schonfrist (`48 h`)** & gratis Day-7-Kosmetik (`acc_explorer_scarf`), `HasPaidStreakRepair() == false`, **10-Minuten-Entdecker-Meilenstein** (`600 s`, Creator-Rewards-kompatibel), Welcome-Back-Bonus (`>= 24 h`).
- **`scripts/simulate-revenue.py` (NEU, `--json`):** Transparenter Szenario-Simulator (`100..1.000.000` DAU × Conservative/Base/Optimistic) mit offiziellen 2026-Roblox-Raten (`−30 %` Fee, `$0.0038` Std / `$0.0054` US-18+ `R15` DevEx, `30.000 R$` Min., Creator Rewards, `1 USD = 0.8533 CHF` Spot `2026-12-04`) und klarem Haftungsausschluss.
- **`tests/run_v24_monetization_suite.luau` (NEU, `120` Tests):** Prüft Katalog, Rollback, neue Bundles, Regional Pricing, VIP-Invarianten, 3D-VIP-Lounge (RC4-08), 24 Kosmetiken, 15 Basis-Themes, Analytics, Retention, Shop-UI-Komponenten & Regressionen.

### Erweiterte Systeme & Welt
- **`src/shared/Config/Monetization.luau`:** Erweitert auf **`8` Game Passes + `13` Developer Products = `21` Items** (alle 14 bestehenden erhalten + `BASE_DECOR_PACK`, `PRISM_PACK_LARGE`, `BASE_THEME_UNLOCK`, `CREATURE_APPEARANCE_BUNDLE`, `CELEBRATION_EFFECTS_PACK`, `SEASONAL_COSMETIC_BUNDLE`, `ULTIMATE_SUPPORTER_TIP`), **`ProposedPricingAudit`** (14 Konzepte), `ShopTabs` (11 Tabs), `ALLOW_FAKE_DISCOUNTS = false`, `ALLOW_FAKE_COUNTDOWNS = false`.
- **`src/server/Services/MonetizationService.luau`:** `GetRegionalPriceInfo` (`300 s` TTL-Cache), `GetVipCosmeticBenefits` (strikte `1.0×`-/`0`-Fair-Play-Garantie), `GetEntitlementSummary`, 4 neue deterministische Cosmetic-Bundles (`260 Prisms` Duplikat-Schutz bei `BASE_THEME_UNLOCK`), `EconomyLedgerService`- & `RevenueAnalyticsService`-Integration, erweiterte `RestorePlayerPurchases()`.
- **`src/shared/Config/Upgrades.luau`:** **`+8` neue ikonische Basis-Themes** (`cyberpunk_hq`, `golden_palace`, `crystal_fortress`, `ancient_temple`, `space_station`, `tropical_paradise`, `frozen_citadel`, `void_sanctuary` → **`15` Themes gesamt**, `0` Gameplay-Boni).
- **`src/server/Services/WorldLandmarkBuilder.luau`:** Neuer **3D VIP Social Lounge Pavilion** (`67.5°, r = 138`, Marmor/Gold/Fabric, `0` Neon/Glass/ForceField, `0` OBB-Kollisionen).
- **`src/ui/Components.luau` & `PanelsController.luau`:** `CreateShopProductCard`, `CreatePurchaseConfirmModal` (`>= 48 px` Touch-Ziele, `OWNED`/`FREE TRIAL`/`SETUP PENDING`/`Regional`), aktualisierte Zähler-Pills (`12` Panels unverändert).
- **`src/shared/Constants.luau`, `TutorialData.luau`, `init.server.luau`, `scripts/run-tests.sh`, `scripts/run-luau-tests.py`, `scripts/studio-multiplayer-qa.luau`:** Version `2.4.0-rc1`, 2026-DevEx-Konstanten, bilingualer Shop-/Retention-Guide, Join/Leave-Lifecycle-Anbindung, Gate-`[7/7]`-Revenue-Simulator.

### Neue Dokumentation (5 Dokumente + 4 aktualisierte Kern-Docs)
- `MONETIZATION-STRATEGY.md`, `REVENUE-FORECAST.md`, `COMPLIANCE-AND-SECURITY.md`, `ANALYTICS-AND-RETENTION.md`, `MONETIZATION-SETUP-GUIDE-DE.md`, aktualisierte `README.md`, `CHANGELOG.md`, `SECURITY-AUDIT.md`, `RELEASE-CHECKLIST.md`.

---

## `[2.3.0-rc1]` — 2026-12-04 (`NEXT GENERATION VISUAL EXPERIENCE` — AAA-Welt, 4 Biome, 100 Kreaturen-Individualität, Evolutionen, 15-State-Animation, Kamera, Grafik-Profile & Branding)

> **Status:** Pre-Release / Release Candidate (`852 / 852 PASS` in Luau `0.748` CLI VM, `0` Security-Errors/Warnings, `0` 3D-OBB-Überschneidungen). **Gate 10 (echte Roblox Studio visuelle Verifikation)** und **Gate 11 (echte Roblox Studio Multiplayer-Verifikation)** sind **`PENDING STUDIO VERIFICATION`**.

### Neue `--!strict` Module (`+3` Produktivmodule + `1` Test-Suite → `87` `.luau`-Dateien, `75` eingebettete `.rbxlx`-Scripts)
- **`src/shared/Config/ArtPalette.luau` (NEU, 375 Z., `luau-analyze --mode=strict` PASS):** Zentrale Art-Direction-Quelle (*Luminous Rift-Futurism 2027*) mit 6 Zonen-Paletten, 10 Kreaturen-Archetypen, 3 Grafik-Profilen (`LOW`/`MEDIUM`/`HIGH`) und offiziellen 2026-Roblox-Branding-Spezifikationen (`512×512`, `1920×1080 <= 3 MB`).
- **`src/server/Services/WorldLandmarkBuilder.luau` (NEU, 598 Z.):** Prozedurale 3D-Welt-Erweiterung strikt nach RC4 Zero-Z-Fighting-Regeln (`0` Neon/ForceField/Glass, `0` OBB-Kollisionen, alle Teile `Anchored=true`):
  - **Grand Market District & Creature Exhibition (`67.5°, r=88`)** mit 2 Marktständen, `SurfaceGui`-Schildern & 3 Ausstellungs-Podesten.
  - **Upgrade Lab, Evolution Lab, Global Leaderboard Tower & Event Stage (`112.5°, r=88`)**.
  - **3-stufiger Fountain Garden & Social Amphitheater (`247.5°, r=88`)** mit 4 Parkbäumen.
  - **4 einzigartige Biom-Komplexe (`r=138`):** Solar Spire (5-stufige `Sandstone`-Pyramide + Solar-Array + Palmen), Cryo Vault (`Snow`-Deck + Research Lab + 4 Gletscher-Spires + Eis-Torbogen), Verdant Dome (`Grass`-Deck + Wasserfall-Klippe + Becken + 2 gigantische 3-stufige Bäume + Ruinenbogen), Void Caldera (`Basalt`-Deck + 3-stufiger Obsidian-Vulkan + `CrackedLava` + 2 Obelisken + 3 schwebende Basalt-Inseln).
  - **PvP-Arena-Stadion (`292.5°, r=134`):** 2 dreistufige Zuschauertribünen, `SAFE PREP A/B`, symmetrische Deckung & Scoreboard (`OPT-IN • FAIR • NO P2W`).
  - **Erhöhtes Gelände (`r=178`):** 8 Klippen-Plateaus, 8 begehbare 5-stufige Rampen (`step <= 1.2` Studs), 8 `WoodPlanks`-Himmelsbrücken mit Geländern & **4 geheime Erkundungs-Relikte** inkl. DE/EN-Hinweisen.
- **`src/client/Controllers/CameraController.luau` (NEU, 162 Z.):** Optionale, komfortorientierte Kamera-Ansichten (`InspectCreature`, `PlayEvolutionShowcase`, `ShowcaseBase`, `PlayOptionalIntro`, `PlayVictoryPresentation`) mit garantierter Rückgabe an `Enum.CameraType.Custom` & `ReducedMotion`-Schutz.
- **`tests/run_v23_visual_suite.luau` (NEU, 837 Z., `115` Tests):** Prüft ArtPalette, alle neuen Nexus-/Biom-/PvP-/Terrain-Strukturen, Base-Tier-Upgrades, 100 Kreaturen-Signaturen, Evolutionen, 15 Animations-States, 3-Band-Drosselung, Kamera, Grafik-Profile, Partikelbudgets, 4-Kanal-Audio, UI-Komponenten & Tutorial-Erhalt.

### Erweiterte Kern-Systeme
- **`BaseService.luau`:** Sichtbare architektonische Progression pro Etage (`Floor 1`: `BaseTierFin_1_L/R`, `Floor 2`: `BaseAdvancedCrest_2`, `Floor 3`: `BaseCitadelCrown_3` + `BaseCitadelSpire_3`).
- **`CreatureModelBuilder.luau`:** Deterministische Individualitäts-Merkmale für alle **100** Arten (`SpeciesCheekMark`, `SpeciesTraitEar`, `SpeciesDorsalCrest`, `SpeciesTailOrnament`), dramatische `Mk.II`- & `Mk.III`-Evolutionen (Schulterpanzerung, Hörner, Flügelkämme, Orbital-Kristalle, Brustmedaillon) + `GetArchetype()` / `GetVisualSignature()`.
- **`AnimationController.luau`:** Alle **15** Kreaturen-Animations-States + **3-Band-Distanz-Drosselung** (`ShouldStepAtDistance`: `1× / 0.5× / 0.25× / 0×`) + Profil-Cull-Radien (`105 / 165 / 235` Studs).
- **`SoundController.luau` & `AudioConfig.luau` & `generate-audio.py`:** **4-Kanal-Audio-Mixer** (`Music`, `SFX`, `UI`, `Environment`), `SetBiomeAmbience(biomeId)` & **`+12` neue originale WAV-Dateien** (**`36` gesamt**, alle `AssetId = nil`).
- **`AtmosphereController.luau` & `VisualEffectsController.luau`:** Explizite `LOW`/`MEDIUM`/`HIGH`-Grafik-Profile (adaptiv + manueller Override, RC4-Lighting bleibt geschützt) + **11 benannte One-Shot-VFX-Effekte** (`Rate = 0`, Budgets `12 / 28 / 48`, Lebensdauer `<= 1.1 s`).
- **`Theme.luau`, `Components.luau`, `TutorialData.luau`, `init.client.luau`:** Spacing-/Typography-/Biome-Tokens, `CreateEvolutionCompareCard()`, `CreateGraphicsProfileStrip()`, `FirstFiveMinutes`-Blueprint & `visual_graphics_camera`-Guide.

### Echte Vor-Release-Bugs gefunden & behoben durch die neuen Tests
1. **`SoundController.Init()`:** Vom statischen Audit (`MISSING_CLIENT_METHOD`) nach 4-Kanal-Rewrite erkannt und sauber wiederhergestellt.
2. **`VolcanoTier1 × MagmaFissureL/R` (0,3 Studs Überlappung):** Von `RC4-02` (3D SAT OBB) erkannt; Fissuren auf `len=6.4` bei `Z=-6.8` verschoben (`0` Überlappungen).
3. **`AtmosphereController.SetGraphicsProfile`:** Rief nicht existierendes `SetLowGraphics` auf (gefunden durch `V23-105`) → korrigiert auf `SyncPreferences(...)`.
4. **`BaseService.luau` Floor-Progression:** Verglich `f == floorLevel` (`nil`) statt `f == numFloors` (gefunden durch `V23-067`) → korrigiert; alle 8 Floor-3-Basen bestehen `RC4-02`.
5. **`ASSET-MANIFEST.md`:** Byte-Größe für `thumbnail_6_crafting.png` aus Phase 6 korrigiert (`2,834,609` → exakt `2,834,236` B).

### Branding & Dokumentation
- **4 neue originale Konzept-Artworks** (`loading_screen_v23.png`, `creature_lineup_v23.png`, `event_banner_template_v23.png`, `social_banner_v23.png`) + **9 upload-fertige 2026-Roblox-Exporte** in `assets/marketing/roblox_ready/` (`512×512` PNGs, `1920×1080` JPGs `< 550 KB`).
- **6 neue Dokumente:** `ART-DIRECTION.md`, `WORLD-DESIGN.md`, `CREATURE-DESIGN.md`, `GRAPHICS-OPTIMIZATION.md`, `UI-UX-GUIDELINES.md`, `STUDIO-VISUAL-TEST-GUIDE-DE.md` + 6 aktualisierte Dokumente.

---

## `[2.2.0-rc1]` — 2026-12-05 (GLOBAL INFRASTRUCTURE EDITION — Multiplayer-Härtung, DataStore-Recovery, 1M-CCU-Modell & Dev-Diagnose)

> **Status:** Pre-Release / Release Candidate (`737 / 737 PASS` in Luau `0.748` CLI VM, `0` Security-Errors/Warnings). **Gate 10 (echter Roblox Studio Solo + 2/4/8-Spieler-Test) ist `PENDING STUDIO VERIFICATION`. Keine Veröffentlichung auf Roblox ohne Nutzer-Zustimmung.**

### Neue `--!strict` Services & Controller (`+4` Module → `21` Server-Services, `10` Client-Controller)
- **`EconomyLedgerService.luau` (NEU):** Server-autoritäres Transaktions-Ledger für `Energy`, `Shards`, `CosmeticPrisms`, `VaultEnergy`, `Resource`, `Creature`, `Cosmetic`. Eindeutige `txId` + Dedup-Cache (`1.024` IDs), Pending-Tracking, strikte Ablehnung von `NaN`, `±Inf`, `<= 0`, Überziehungen und Überschreitungen von `MAX_CURRENCY_BALANCE = 1T`, Ring-Buffer (`500` Einträge) & Source/Sink-Rollups.
- **`SocialService.luau` (NEU):** Private Partys (max. `4` Spieler, automatische Leader-Übergabe, `PreparePartyWorldTravel`), **5 sichere Preset-Interaktions-Pings** (`wave`, `gg`, `help_boss`, `visit_base`, `nice_creature`, `6 s` Anti-Spam-Cooldown — **kein unmoderierter Custom-Chat**, **keine unnötige PII!**), Freund-Beitritts-Benachrichtigung mit **`30 s` Leave/Rejoin-Cooldown** gegen Farming-Missbrauch, Co-op-Entdeckungs- & Shared-Event-Zähler.
- **`ServerHealthService.luau` (NEU):** Privacy-sichere Gesundheitsbewertung (`HEALTHY` / `DEGRADED` / `CRITICAL`) mit Uptime, Boot-Zeit, aktiven Spielern/Basen/Kreaturen/Partys, Pending-Tx, Failed-Saves, Emergency-Snapshots, Remote-Volumen, Cross-Server-Fehlern, Memory-Stats & Budget-Status. Strikt auf autorisierte **Studio-/Creator-Konten** beschränkt (`IsAuthorizedDeveloper`); normale Spieler erhalten keinerlei interne Daten.
- **`DevDiagnosticsController.luau` (NEU):** Eigenständiges Client-Overlay (`SS27_DevDiagnosticsGui`, **nicht** in `PanelsController` → `12` Panels unverändert!), per **`F8`** umschaltbar (nur Studio/Creator, Refresh alle `3 s` wenn geöffnet).

### Gehärtete Kern-Services (`src/server/Services/`)
- **`DataService.luau`:** Studio- vs. Produktions-Namespace-Isolation (`ResolveDataStoreName`: `StealAndSurvive2027_StudioDev_v1` vs. `StealAndSurvive2027_PlayerData_v1`), FNV-1a-Integritäts-Checksumme (`ComputeProfileChecksum`), Korruptions-Erkennung & sichere Reparatur (`ValidateAndRepairProfile`), Stale-Session-Fencing (`BumpSessionEpoch`, `IsSessionFencedValid`, `FencedSave`), Failed-Save-Diagnose-Ring-Buffer (`200` Einträge), checksum-geprüftes Backup/Restore (`CreateBackupSnapshot`, `RestoreBackupSnapshot`) und erweiterte Failure-Simulationen (`THROTTLE` / `TIMEOUT` / `UNAVAILABLE` — überschreiben bestehende Saves **niemals** mit Defaults!).
- **`BaseService.luau`:** Atomarer Re-Entrancy-Claim-Lock (`claimingUsers`), strenge 1:1-Bijektionsprüfung (`VerifyPlotIntegrity`), 8-Spieler-Kapazitätsschutz mit sicherem **Lobby-Visitor-Overflow-Modus** (`IsOverflowVisitor`, `GetOverflowCount`).
- **`RaidService.luau`:** Atomare Concurrent-Raid-Locks pro Tresor (`vaultLocks`) & pro Kreatur-Sockel (`echoLocks`), `EconomyLedgerService`-`txId`-Verfolgung, `OnPlayerDied(uid)`, `AbortRaidsAgainstVictim(victimUid)` (automatisch bei Dome-Schild & Opfer-Disconnect!), `100 %` Beute-Erhaltung (Vault + Overflow sicher in Bank-Energie!) sowie `CoreOrb`-Visual-Stability-Fix (`DEFAULT_PULSING_NEON_ENABLED`).
- **`CrossServerService.luau`:** Multi-Server-Discovery & TTL-Heartbeat-Registry (`PublishServerHeartbeat`, `PruneExpiredServers`, `GetActiveServers`, `GetGlobalPopulationEstimate`, `65 s` TTL, reservierte Server standardmäßig privat), `FindFriendServer`, region-/freund-/auslastungsbewusstes `RecommendBestServerForJoin`, Fehlerzähler (`GetCrossServerFailureCount`).
- **`EventService.luau`:** **8 erweiterbare F2P-Live-Event-Templates** (`INVASION`, `METEOR_SHOWER`, `RARE_SPAWN_SURGE`, `COOP_BOSS`, `TREASURE_HUNT`, `WEEKEND_CHALLENGE`, `SEASONAL_FESTIVAL`, `COMMUNITY_MILESTONE`), deterministische Instanz-IDs (`ComputeDeterministicEventInstanceId`) & Duplikat-Reward-Sperre (`TryClaimEventRewardSlot`).
- **`SecurityService.luau`:** Remote-Volumen-Metriken (`GetRemoteVolume`), **proportionale Durchsetzungsstufen** (`NONE` → `LOG_ONLY` → `SOFT_THROTTLE` → `TEMP_COOLDOWN` → `SESSION_KICK` ab `12` Strikes — **kein 1-Signal-Auto-Ban!**) & Rate-Limit-Regeln für alle neuen Remotes.

### Remotes, Tutorial, QA-Werkzeuge, Simulatoren & Docs
- **`Remotes.luau`:** `+4` neue RemoteEvents (`RequestServerHealth`, `ServerHealthSnapshot`, `PartyAction`, `SocialPing` → **`55`** Keys in `Remotes.Names`).
- **`TutorialData.luau`:** Alle **6** interaktiven Kapitel erhalten + neuer zweisprachiger System-Guide **`multiplayer_safety`** (DE/EN).
- **Vor-Release-Bugfix (gefunden durch `V22-009`):** `Remotes.GetEvent` → `Remotes.GetServerEvent` (Server) bzw. `Remotes.WaitForClientEvent` (Client) in `init.server.luau` & `DevDiagnosticsController.luau`.
- **Neue/Erweiterte Skripte:** `scripts/studio-multiplayer-qa.luau` (Studio Server Command Bar QA-Harness), `scripts/simulate-economy.py` (5 Archetypen × `1/7/30/90` Tage, `100 %` F2P, `0` P2W), `scripts/simulate-scale.py` (`100..1.000.000` CCU gegen offizielle Mai/Juli-2026-Roblox-Quotas), `scripts/static-security-audit.py --audit-rbxlx` (XML-Audit), `scripts/run-tests.sh` (**7 Gates**).
- **Neue Testsuite:** `tests/run_v22_infra_suite.luau` (**`+115` Tests → `737 / 737 PASS`, `0` FAIL**).
- **Neue/Aktualisierte Dokumentation:** `MULTIPLAYER-ARCHITECTURE.md`, `SCALABILITY-ROADMAP.md`, `SECURITY-AUDIT.md`, `STUDIO-TEST-GUIDE-DE.md` (10 Schritte, anfängerfreundlich), `DATASTORE-RECOVERY.md`, `PERFORMANCE-REPORT.md`, `ASSET-MANIFEST.md` (exakte SHA-256 aller 24 WAVs + 14 PNGs), `RELEASE-CHECKLIST.md` (Gates 1–10), `docs/RESEARCH-EVALUATION-v22.md` (**26** live geprüfte GitHub-Repos + 2026 Roblox-Quotas), `README.md`, `TEST_REPORT.md`, `BLOCKERS.md`, `SECURITY.md`, `PROJECT_MEMORY.md`.

---

## `[2.1.0-rc1]` — 2026-12-04 (PREMIUM GAME DESIGN EDITION — Interaktives Tutorial [H], 3D-Wegweiser & 2027 Polish)

### Nach erfolgreichem Roblox-Studio-`F5`-Test von `v2.0.0-rc4` (Client & Server OK, Plugin `5654704133` deaktiviert)

#### 1. Komplettes interaktives Tutorial-System (`TutorialData.luau` + `TutorialController.luau`)
- **`H`-Taste zum Öffnen & Schließen** (`Enum.KeyCode.H` auf PC, `ButtonSelect` auf Controller, `Esc` / `ButtonB` zum Schließen — gegenseitig exklusiv zu den 12 Modal-Panels!).
- **Permanenter, immer sichtbarer Tutorial-Button im HUD (`TutorialHudBtn`):** Prominent oben rechts (`📖 TUTORIAL [H]` / Touch `📖 HILFE` / Controller `📖 GUIDE`), mind. `48 px` Touch-Zielhöhe, **bleibt auch nach Abschluss oder Überspringen dauerhaft sichtbar!** Mit Live-Fortschritts-Badge (`2/6`..`✓`).
- **Automatisches interaktives Tutorial für neue Spieler (nicht-blockierend):** Startet automatisch mit Live-Schritt-Banner (inkl. **`GUIDE [H]`**-Button, Fortschrittsbalken, Belohnungsanzeige & **`SKIP`**) plus aktivem **3D-Richtungspfeil**.
- **6 interaktive Kapitel (zweisprachig DE / EN umschaltbar):**
  1. *Erste Basis beanspruchen* (Auto-Claim + `[B]` Heim-Teleport)
  2. *Erste Kreatur sammeln* (`+75 ⚡ +3 💎`)
  3. *Kreatur heimbringen & platzieren* (`+100 ⚡ +4 💎`)
  4. *Erstes Geld verdienen / Vault leeren* (`+120 ⚡ +3 💎`)
  5. *Erstes Upgrade kaufen* (`+180 ⚡ +5 💎`)
  6. *Diebstahl- & Verteidigungssystem (Fair-Play / Anti-Griefing)* (`+250 ⚡ +8 💎` + gratis `rift_graduate`-Nametag)
- **3 Tabs im Tutorial-Modal:** `🎯 SCHRITTE` (mit 1-Klick-Aktionsbuttons), `🎮 STEUERUNG` (**21 Aktionen** für **PC, Smartphone, Tablet & Controller/Gamepad**), `⚔ SYSTEME` (Kern-Loop, Diebstahl & Verteidigung, Fusion/Crafting/Prestige, Co-op Events & Freundesbonus).
- **Wichtiger Server-Bugfix (`QuestService`, `CreatureService`, `BaseService`, `init.server.luau`):** Der Starter-Volt-Pup beim ersten Join übersprang bisher fälschlich Schritt 1→3, und vorzeitige `OnboardingStep`-Zuweisungen verhinderten die Schritt-Belohnungen. Jetzt läuft **Schritt 1 → 2 → 3 → 4 → 5 → Abschluss** sauber server-autoritär durch (`725 ⚡ + 23 💎` gesamt!).
- **Jederzeit wiederholen oder überspringen:** Neues RemoteEvent **`RestartTutorial`** (`QuestService.RestartTutorial`) setzt den geführten Ablauf auf Schritt 1 zurück, **behält aber `TutorialRewardsClaimed` gesperrt** (kein Währungs-Exploit!). Auch im Settings-Menü erreichbar.
- **Animierter 3D-Richtungspfeil & Wegweiser-Strahl:** Client-seitiger `SmoothPlastic`-Chevron-Pfeil + `Beam` + Distanz-Plakette (`➜ Xm • ZIEL`) in `workspace.CurrentCamera` (`CanCollide = false`, `CastShadow = false`, **0 Z-Fighting**). Schaltet beim Tragen einer Kreatur automatisch auf das eigene `DepositPad` um; per **`🧭 PFEIL: AN/AUS`** steuerbar.

#### 2. Premium Game Design 2027 (strikt Zero-Z-Fighting & Mobile-performant!)
- **3D-Spielwelt (`WorldBuilder.luau` — neuer `Wayfinders`-Ordner):**
  - **`TutorialWelcomeKiosk`** direkt neben `LobbySpawn` (`📖 TUTORIAL & GUIDE • Drücke [H]`).
  - **5 gerichtete 3D-Wegweiser-Schilder** (`Solar`, `Cryo`, `Verdant`, `Void`, `Pvp`), **3 stilisierte Low-Poly-Plaza-Bäume** (`East`, `West`, `North`) & **4 Plaza-Sitzbänke** — alle strikt vertikal auf `NexusRing_1` gestapelt (`0` koplanare Flächen, `0` 3D-Überschneidungen, `0` `Neon`/`ForceField`/`Glass`!).
- **Attraktivere Spielerbasen (`BaseService.luau`):** Architektonische Gesims-Kappen (`BackWallCap_1..3`, `SideWallCapL/R`) exakt auf den Wänden ohne Volumen-Überlappung.
- **Kreaturenmodelle & Animationen (`CreatureModelBuilder.luau`, `AnimationController.luau`):**
  - **`Mk.II` & `Mk.III` Evolutions-Kronen** (`EvolutionCrownBand` + `EvolutionSpire_*`) & **Raritäts-Sterne (`★`)** in der Overhead-Anzeige.
  - **Adaptives Mobile-/Low-End-PC-FPS-Tiering** (`HIGH` / `BALANCED` / `LOW`, Culling `225 → 165 → 105` Studs, `ReducedMotion`-Skalierung) + 2 neue Animationsstile (`sprint`, `majestic`).
- **Modernes HUD, Inventar & Shop (`Components.luau`, `HudController.luau`, `PanelsController.luau`, `ExpansionPanels.luau`):**
  - Neuer `Components.MakeBadge`-Builder & Gradient-Fortschrittsbalken; verständliche Symbole + Hotkey-Kürzel (`[1..9, 0, P]`) im Bottom-Dock.
  - Inventar-KPI-Kopfzeile (`🔒 Locked`, `⭐ Favorites`, `✨ Mutated`, `📈 +Income/s`); erweiterte Live-Guthaben-Anzeige im Fair-Play-Shop.
- **4 neue kostenlose, lizenzfreie WAV-Soundeffekte (`24` gesamt in `assets/audio/`):** `tutorial_open.wav`, `tutorial_step.wav`, `tutorial_complete.wav`, `milestone_claim.wav` (`AssetId = nil`, 0 Fake-IDs!).
- **Neue kostenlose Karriere-Meilensteine & Quests (`Quests.luau`, `QuestService.luau`):** **6 permanente Gratis-Meilensteine** (`ClaimMilestone`-Remote, Anti-Replay, gratis Nametags) + **2 neue tägliche Herausforderungen** (`dq_craft_1`, `dq_collect_5`).

#### 3. Verifikation (`bash scripts/run-tests.sh` — exit `0`)
- **`77 / 77`** Luau-Dateien kompiliert (`0` Syntaxfehler), **`10 / 10`** strikte Module via `luau-analyze --mode=strict` (`0` TypeErrors), **`58 + 10`** Security-Audit (`+52` Remotes, `9` Client-Controller, `0` Errors / `0` Warnings).
- **`622 / 622` Luau-`0.748`-VM-Tests PASS (`0` FAIL)** — alle **`604`** bestehenden Tests (inkl. `RC4-01..RC4-10` 3D-Z-Fighting- & Volumen-Prüfung) + **`18` neue `v2.1.0-rc1` Tests (`tests/run_v21_premium_suite.luau`)**.

---

## `[2.0.0-rc4]` — 2026-12-04 (VISUAL STABILITY & ZERO-Z-FIGHTING HOTFIX — Safe Handoff, Disjoint Layout & Static Lighting)

### Aus dem echten Roblox-Studio-`F5`-Test (`v2.0.0-rc3`) — 100 % behoben
- *Fortschritt aus RC3:* Server bootet sauber, Avatar fällt nicht mehr ins Void, alle 7 Client-Controller starten in **124 ms**.
- *Gemeldetes RC3-Problem:* Massive horizontale Grafikstreifen & flackernde Bodenflächen (Z-Fighting).
- **Alle 9 exakten Z-Fighting- & Überschneidungs-Ursachen identifiziert und mathematisch eliminiert:**
  1. **`OuterHorizonRim` vs. `MainIslandSlab` (HAUPTURSACHE!):** Beide waren solide Zylinder (`Ø 396` Neon Cyan vs. `Ø 390` Slate) mit **identischer Oberkante `Y = 0.000000`** über die gesamte 390-Stud-Map! → Ersetzt durch **eine einzige** `420 × 12 × 420` `SmoothPlastic`-Bodenplatte (`MainIslandSlab`, nur 2 Top-Dreiecke, kein Slate-Moiré!) + 4 strikt außenliegende Seitenleisten (`OuterRimNorth/South/East/West`, `topY = -0.30`).
  2. **Doppelter Boden (`StarterSafeFloor` + `StarterCenterPad` + `StarterSpawnGlowFrame`):** Blieben in RC3 dauerhaft nur `0,15–0,25` Studs unter `MainIslandSlab` sichtbar! → **Sichere, atomare Übergabe (`WorldBuilder.VerifyFinalGroundReady()` + `WorldBuilder.RetireStarterSafeZone()`):**
     - Im `.rbxlx` (Edit-Mode & Frame 0) liegen nur noch **2 strikt überlappungsfreie Teile** (`StarterSafeFloor` `[-12..0]` + `StarterSpawnLocation` `[0..1]`, beide `SmoothPlastic`).
     - Während `WorldBuilder.Build()` läuft, bleibt `SS27_StarterSafeZone` fest verankert & kollidierbar.
     - Erst **nach** vollständiger Prüfung von `MainIslandSlab` (`420×12×420`), `LobbySpawn`, allen 8 `PlotPad_1..8` und dem **tiefen, 100 % unsichtbaren Kollisions-Fangnetz** (`SafetySubFloor/BackupArenaFloor`, `Transparency = 1`, `topY = -25`, `13` Studs unter `MainIslandSlab`-Unterkante `-12`) werden frühe Spieler sicher angehoben (`Y >= 6.0`) und `SS27_StarterSafeZone` im selben Frame sauber zerstört (**Fail-Safe:** schlägt irgendeine Prüfung fehl, bleibt `SS27_StarterSafeZone` erhalten!).
  3. **`Plot_2/4/6/8` & Diagonalstraßen überlappten alle 4 Biome (`GroundPad` `topY=1.00` vs. `RoadStrip` `topY=1.005` — `0,005` Studs Abstand!):** Alle 4 Biome (`SolarSpire`, `CryoVault`, `VerdantDome`, `VoidCaldera`) wurden in eigene, komplett freie Zwischensektoren (`337.5°`, `202.5°`, `22.5°`, `157.5°`, `r = 90`, `Ø 36`) verschoben.
  4. **`OptInPvpDuelRing` vs. `OptInPvpRingTrim` (`topY = 1.800 == 1.800`!) & Kollision mit `Road_7`:** In freien Sektor `292.5°` (`r = 90`, `Ø 30`) verlegt; solider Neon-Ring durch 12 außenliegende Randsegmente ersetzt.
  5. **Biome `RimGlow` (`0,05` Studs unter `GroundPad`) & `AstralRim` (solid Neon über `AstralFloor`):** Alle soliden überlappenden Neon-Zylinder durch strikt außenliegende Randsegmente (`buildExteriorCurbSegments`) ersetzt.
  6. **`NexusRing_1..7` (7 dünne Scheiben mit Glass-über-Neon-Refraktion):** Reduziert auf **3 klar gestufte `SmoothPlastic`-Podeste** (`+0,50`, `+0,45`, `+0,45` Studs Abstand, außenliegende Randsegmente mit Straßen-Aussparung).
  7. **`Road_1..8` & `ArchTrimL/R`:** Straßen enden jetzt sauber zwischen `r = 57.0` (außerhalb Nexus `r = 56`) und `r = 109.6` (außerhalb `PlotPad` `r = 111`), Randsteine seitlich außerhalb (`±5.35`), gestrichelte Mittelmarkierungen `+0,24` Studs erhöht, Portalbögen nach `±7.1` verbreitert.
  8. **`BaseService.luau` (`FloorSlab_1..3`, Trims, Pedestals, Vault, Dekos, `DomeShield`):** `FloorSlab_1` (`[0.50..1.50]`) ruht sauber **auf** `PlotPad` (`[0.00..0.50]`); alle 4 Randleisten strikt außen ohne Ecken-Überlappung; `DepositPad`, `FusionAltar`, `Pedestal`/`PedestalGlow`, `VaultBase/Glass/Cap` & Dekos ruhen sauber ohne Volumen-Durchdringung auf `slabTop`. `DomeShield` & `SecurityGate` ohne `ForceField`-Scanlines im Stabilitätsmodus.
  9. **Flache Bodenplatten `CastShadow = false` & `Lighting.Technology = "ShadowMap"` + `ClockTime = 14.0`:** Verhindert `Future`-Schatten-Akne / horizontale Schattenstreifen bei tiefem Sonnenstand (`17.6`).
- **RC4-Stabilitäts-Defaults (alle 5 Effekte standardmäßig `false` in `src/shared/Constants.luau`, später einzeln wieder aktivierbar):**
  - `DEFAULT_BLOOM_ENABLED = false` (`SS27_Bloom.Enabled = false`, `Intensity = 0` — auch `SetLowGraphics(false)` schaltet Bloom/SunRays **nie** wieder ein!)
  - `DEFAULT_DYNAMIC_WEATHER_ENABLED = false` (Server-`WEATHER_CYCLE` & Client-`WeatherChanged` pausiert)
  - `DEFAULT_CAMERA_SHAKE_ENABLED = false` (`DataService`-Default, `VisualEffectsController` & `init.client.luau` strikt `== true`)
  - `DEFAULT_PULSING_NEON_ENABLED = false` (keine `Neon`/`ForceField`/`Glass`-Standardflächen; `AnimationController` pausiert Portal-Pulsieren, Prismatic-Rainbow, Spin-Ringe & schwebende Kristalle)
  - `DEFAULT_LIGHTING_ANIMATIONS_ENABLED = false` (kein `ClockTime`-Drift pro Frame, keine 1-Hz-Atmosphere-Tweens, `SunRays`/`ColorCorrection`/`NexusRiftPlume`/`PointLight` aus)
- **Neuer echter 3D-Z-Fighting- & Volumen-Test (`tests/run_v2_rc4_visual_suite.luau`, `+10` Tests → `604 / 604 PASS`):**
  - `MockRoblox.luau` um echte **3×3-`CFrame`-Rotationsmatrizen** erweitert (`lookAt`, `Angles`, `CFrame * CFrame`).
  - Prüft alle **`500+` sichtbaren 3D-Teile** (`SS27_World` + alle 8 belegten Basen inkl. Floor 3 & aller Dekos): **`0` koplanare/nahe Top-Flächen (`< 0,14` Studs)**, **`0` 3D-Volumen-Durchdringungen**, **`0` überlappende Landmark-Footprints**, **`0` `Neon`/`ForceField`/`Glass`-Teile**, exakt **1** sichtbare Bodenplatte `>= 300` Studs, inkl. Fail-Safe-Test für `RetireStarterSafeZone()`.
- **Externer Asset-Fehler `5457969659` (`cloud_5654704133.core.loadcatalogitems_gui.Weld:79`) erneut forensisch geprüft:** `0` Treffer in `src/`, `default.project.json`, `tests/` und `releases/StealAndSurvive2027.rbxlx` (`0` numerische `require()`, `0` `Weld`-Skripte). Stammt eindeutig aus dem lokal installierten Roblox-Studio-Cloud-Plugin **`5654704133` (*Load Catalog Items* von `@IAVT_FVL`)**.

---

## `[2.0.0-rc3]` — 2026-12-04 (CRITICAL STUDIO HOTFIX — World Floor, Boot Hang, Client Remotes & Security Audit)

### Ursache des echten Roblox-Studio-`F5`-Problems (`v2.0.0-rc1` Log) — 100 % aufgeklärt & behoben
1. **Server-Boot-Hänger direkt nach `DataService.Init` (`CrossServerService.luau:971`):**
   - `local canCloud = pcall(function() return ... and PlaceId > 0 end)` verwarf den **2. Rückgabewert** von `pcall`! Dadurch war `canCloud` in unveröffentlichtem Studio (`PlaceId == 0`) **immer `true`**, `useMemoryBackend` wurde `false`, und `CrossServerService.Init()` rief **`MessagingService:SubscribeAsync` 3× synchron auf dem Haupt-Boot-Thread** *vor* `WorldBuilder.Build()` auf.
   - **Fix:** Beide Rückgabewerte (`okCheck, canCloud`) auswerten, `not RunService:IsStudio()` + `placeId > 0` erzwingen, und Live-Cloud-Subscriptions in `task.spawn(...)` asynchron ausführen — Cloud-Latenz kann `WorldBuilder.Build()` **nie wieder blockieren**.
2. **Leerer `Workspace` im exportierten `.rbxlx` (`scripts/build-rbxlx.py` & `default.project.json`):**
   - Zuvor enthielt `<Item class="Workspace">` weder Boden noch `SpawnLocation`, sodass Spieler auf Frame 0 ins Leere spawnten und endlos fielen.
   - **Fix:** Festes, verankertes, persistentes Model **`SS27_StarterSafeZone`** (`ModelStreamingMode = Persistent [2]`) direkt in `releases/StealAndSurvive2027.rbxlx` eingebettet:
     - `StarterSafeFloor` (`420 × 12 × 420` Slate Block, Top `Y = -0.25`, `Anchored = true`, `CanCollide = true`, permanent als Sub-Floor unter `MainIslandSlab` `Y = 0.0` erhalten — kein Z-Fighting!)
     - `StarterCenterPad` (`88 × 0.4 × 88` SmoothPlastic Orientierungsfläche im Studio-Edit-Mode)
     - `StarterSpawnLocation` (`12 × 1 × 12` `SpawnLocation` bei `(0, 0.25, 34)`, `Anchored = true`, `CanCollide = true`, `Enabled = true`, `Neutral = true`, `Duration = 0`)
     - `StarterSpawnGlowFrame` (Neon-Rahmen im Edit-Mode)
   - **`Workspace.StreamingEnabled = false`** im kompakten 400×400-Start-Place (verhindert Durchfallen durch noch nicht gestreamte Plot-Böden bei Radius `138` Studs!), plus **`ModelStreamingMode.Persistent`** & **`RequestStreamAroundAsync`** als doppelte Absicherung.
   - **XML `<float>`-Fix (`build-rbxlx.py`):** `FallenPartsDestroyHeight`, `CharacterWalkSpeed`, `CharacterJumpPower`, `CameraMaxZoomDistance`, `CameraMinZoomDistance` werden jetzt strikt als `<float>` (nicht `<int>`) exportiert.
3. **Alle 8 Basen sofort sichtbar (`WorldBuilder.luau`):**
   - `PlotPad_1..8` (`50 × 0.8 × 54`, `Anchored = true`, `CanCollide = true`, Neon-Rand, 4 Eck-Pylone, `BASE PLOT #N` Billboard) werden bereits beim Weltbau erzeugt — auch unbesetzte Plots 2–8 sind im Solo-Test (`F5`) sofort sichtbar & begehbar!
   - `WorldBuilder.Build()` erhält `SS27_StarterSafeZone` dauerhaft (und erzeugt bei Rojo-Sync ohne `.rbxlx`-Safe-Zone automatisch `SafetySubFloor/BackupArenaFloor`).
   - `SAFE_SPAWN_Y_OFFSET = 5.5` (sauberer Abstand über `FloorSlab_1` für R15/Rthro-Avatare), `LobbySpawn.Enabled = true`.
4. **Boot-Gate, Safe-Teleport & Under-Map-Respawn-Watchdog (`init.server.luau`, `BaseService.luau`, `EventService.luau`):**
   - Frühe Spieler werden auf dem sicheren Starter-Pad gehalten (`holdEarlyCharacterOnSafePad`), bis `isWorldReady == true`.
   - Automatischer Notfall-Boden (`ensureEmergencyFloorIfMissing`), falls ein leerer Place ohne Safe-Zone geladen wird.
   - **`BaseService.SafeTeleportCharacter()`:** funktioniert auch bei `Character.PrimaryPart == nil` (`HumanoidRootPart`-Fallback), ruft `RequestStreamAroundAsync`, setzt `AssemblyLinearVelocity` & `AssemblyAngularVelocity` auf `Vector3.zero`, erholt `Humanoid:ChangeState(GettingUp)`, gewährt `TeleportGrace` und richtet den Spieler Richtung Central Nexus aus.
   - **Kontinuierlicher 4-Hz Void-Rescue-Watchdog (`stepVoidRescueWatchdog`):** fängt Spieler bei `Y < -20` (`VOID_RESCUE_Y`) oder radialem Abdriften `> 250` Studs sofort auf und setzt sie sicher auf ihrer Home-Base / `LobbySpawn` ab (inkl. Toast & Audit-Log `VOID_RESCUE`).
   - **Detaillierte Service-Boot-Logs (`bootStep`):** jeder einzelne Service loggt `[START]` / `[OK]` / `[ERROR]` inkl. Millisekunden in Studio Output.
5. **5 kaputte Remote-Namen + 6 fehlende Controller-Methoden im Client (`src/client/init.client.luau`, `v2.0.0-rc2`-Regression!):**
   - Behobene Remote-Namen: `DashRequest → RequestDash`, `ApplyBaseTheme → ApplyTheme`, `ToggleDecor → ToggleDecoration`, `UpdateSetting → UpdateSettings`, `PlaySound → SoundEvent`.
   - Neu verdrahtet: `RequestState` (sofortiger Initial-Sync!), `EquipAudioMood`, `VisualEffect`, `Celebration`, `ServerMissionUpdate`, `UpdateHomeGuideBeam`, `SetActiveEventId`.
   - Behobene Controller-Aufrufe: `VisualEffectsController.Start → Init(screenGui)`, `PlayDashBurst → HandleServerEffect("DashBurst", nil)`, `SetSettings → SetLowGraphics + SetCameraShake`, `PlayRaidAlarmEffect → TriggerCameraShake`, `OnSoundCue` entfernt, `SoundController.SetSettings(music, SfxEnabled) → ApplySettings(SfxVolume, MusicEnabled)`.
   - `src/ui/Theme.luau`: `Theme.FromRGBArray(nil)` sicher auf Weiß abgefangen.
   - Zeitgestempelte Client-Boot-Logs (`clientStep`) für alle 7 Controller.
6. **Sofortiger Offline-Studio-DataStore-Modus (`DataService.luau`):**
   - Bei unveröffentlichten `.rbxlx`-Dateien in Studio (`IsStudio() and PlaceId == 0`) schaltet `DataService.Init(false)` ohne blockierenden DataStore-Netzwerkprobe sofort in den lokalen, Session-gelockten Studio-Mock-Speicher (`LocalStudioMock`). Bei veröffentlichten Places (`PlaceId > 0`) bleibt `ProfileStore` voll aktiv.
7. **Sicherheits-Forensik & Audit (`scripts/static-security-audit.py`, `SECURITY.md`):**
   - Bestätigt: **0 Vorkommen** von `5457969659` (`0x1455201FB`), `257460689`, `5654704133`, `257463543`, `loadcatalogitems`, `SkyboxInserter`, numerischem `require(<id>)`, `InsertService`, `GetObjects`, `loadstring`, `HttpGet` oder `getfenv`/`setfenv` im gesamten Repo (`v2.0.0-rc1`, `rc2`, `rc3`) inkl. `.rbxlx`!
   - Die Meldungen stammen aus **lokalen Roblox Studio Cloud Plugins** des Test-PCs (`cloud_<PluginId>`):
     - **`5654704133` (*Load Catalog Items* von `@IAVT_FVL`)** → lädt `5457969659` (`0x1455201FB`), im Roblox DevForum als kompromittiertes Fake-Replica-Plugin mit Backdoor-`Weld`-Skript gemeldet — **unbedingt sofort deinstallieren!**
     - **`257463543` (*Skybox Inserter* von `@EchoReaper`)** → lädt `257460689` (Skyboxes-Plugin, nicht Teil dieses Spiels).
   - `static-security-audit.py` erweitert um: `NO_NUMERIC_REQUIRE`, `NO_INSERT_SERVICE`, `NO_HTTP_GET`, `PCALL_DROPPED_RETURN`, Vendor-Backdoor-Scan, Cross-File-Prüfung aller `Remotes.Names.*` & aller Client-Controller-Methoden; `build-rbxlx.py` prüft `.rbxlx` zusätzlich auf Safe-Zone, `<float>`-Tags & verbotene Muster.
8. **Neue Hotfix-Test-Suite (`tests/run_v2_rc3_hotfix_suite.luau` — `+17` Tests → `594 / 594 PASS`):**
   - Führt erstmals **echtes `init.server.luau` + echtes `init.client.luau` End-to-End** zusammen mit striktem `WaitForChild(string)` in Luau `0.748` aus (inkl. aller 12 S2C-Events, aller 12 UI-Panels, Tastatur-Shortcuts `Q/B/F/C/1/Esc`, `CrossServerService`-Studio-Guard, `DataService`-Offline-Guard, 8 `PlotPad`s, `PrimaryPart == nil`-Teleport & Void-Rescue).

---

## `[2.0.0-rc2]` — 2026-12-04 (Phase 4: GLOBAL PRODUCTION & LAUNCH EDITION)

### Hinzugefügt & Behoben (ALLE offenen Feature-Blocker `B4`, `B5`, `B8`, `B10` geschlossen!)
- **100 einzigartige Kreaturen (`+50` neue Spezies, `300` Evolutionsnamen, `0` fehlende `NativeCreatures`!):**
  - `Pack04_WavesAndSkies.luau` (`16` Spezies — *Ocean Atlantis* & *Sky Islands*)
  - `Pack05_CyberAndRuins.luau` (`17` Spezies — *Cyber Metropolis* & *Ancient Temple*)
  - `Pack06_LunarAndVoid.luau` (`17` Spezies — *Lunar Sanctuary* & *Void Infinity*)
  - **+5 neue 3D-Silhouetten** in `CreatureModelBuilder.luau` (`wyrm`, `sphinx`, `mantis`, `nautilus`, `golem` → **24 Shapes total**), **+5 Mutations-VFX** (`12/12` Mutationen), **+2 Animationsstile** (`coil`, `stalk` → **10 Styles**).
- **Alle 12 Client-UI-Panels live & verdrahtet — NULL tote Buttons (`src/client/Controllers/ExpansionPanels.luau`):**
  - **Inventory Manager (`[BAG]`):** Live-Suche, 6 Filter-Chips (`ALL/ACTIVE/BAG/★FAV/🔒LOCK/✨MUT`), 5 Sortiermodi (`income/rarity/stage/name/newest`), Bulk-Lock (`RARE+` / `LEG+`), `★ Favorite` (auto Vault-Lock!), `DEPLOY/STORE`, Cosmetic-Skin-Cycler, Kapazität `200`.
  - **Crafting Workshop (`[CRAFT]`):** 7 Welt-Ressourcen live, 4 Kategorie-Filter, alle 12 Zero-RNG-Rezepte mit `have/need`-Anzeige & `CRAFTED ✓`.
  - **Social Clans (`[CLAN]`):** TextBox-Gründung (`500 ⚡`, fail-closed `TextService`-Filter), Server-Leaderboard mit 1-Klick-`JOIN`, `LEAVE`, Global Community Goal Fortschritt.
  - **12-World Atlas (`[WORLDS]`):** Alle 12 Welten (Wave 1–4), Entdeckungszähler (`found/total`), `FAST TRAVEL` (Start-Place-Portale) & `PUBLIC`/`PRIVATE GUID` (`TeleportAsync`).
  - **Optionaler PvP Duel Ring (`[PVP]`):** Standardmäßig **Peace Mode**, 1-Klick-Toggle, W/L-Statistik, Online-Rivalen-Zähler, Teleport zur Arena & fairer Friendly Duel (`+3 💎` / `+1 💎`, null Item-Verlust!).
  - **Accessibility & 12 Sprachen (`[A11Y]`):** Colorblind-Modi (`None/Deuteranopia/Protanopia/Tritanopia`), Reduced Motion, High-Contrast HUD, Audio-Untertitel, UI-Scale (`0.85×–1.30×`), 12-Sprachen-Picker inkl. **Arabisch RTL**!
  - **Upgraded Fair Shop (`[SHOP]`):** Kategorie-Tabs (`ALL/PASSES/PRISMS/EVENTS`), faires **Purchase Confirmation Modal** (mit vendored `fraktality/spr` Spring-Motion, `ReducedMotion`-Respekt!), **`🔄 RESTORE PURCHASES`**, **`⏱ TRIAL` vs `✓ OWNED`**, Live `600s` & `2/h` Event-Cooldown-Anzeige.
- **Volle Gamepad-Controller-Unterstützung (`InputController.luau`):** `LB/RB` wechselt alle 12 Tabs, `B` schließt Modals oder Dasht, `X` Vault, `Y` Shield, `L2` Dash, `DPad` Schnellzugriffe, automatische Glyph-Umschaltung (`GamepadConnected`/`Disconnected`).
- **Welt- & Gameplay-Upgrade:**
  - `WorldBuilder.luau`: 4 animierte `TAG_WORLD_PORTAL`-Portale, `OptInPvpDuelRing`, `GetBiomeFastTravelCFrame()`.
  - `EventService.luau`: **Bugfix** — alle **5** `CoopBoss`-Events spawnen jetzt echte Bosse (nicht nur `VoidBossRaid`!), **3-Phasen-Übergänge** (`P1 → P2 ≤50% → P3 ≤25%` + `BossPhaseUpdate`), deterministische Welt-Crafting-Ressourcen als Belohnung!
  - `AtmosphereController.luau`: **4 fehlende Wetter-Presets ergänzt** (`BubbleCurrent`, `HighClouds`, `DigitalMist`, `GoldenDust` → alle 12 Welten abgedeckt!) + `WeatherChanged`-Callback + Live-Untertitel + RTL/UI-Scale-Helfer.
  - **20 originale `.wav`-SFX (`+7` neu in `assets/audio/`):** `ui_tab`, `craft_success`, `clan_fanfare`, `portal_whoosh`, `weather_shift`, `boss_phase`, `pvp_duel` (`1.7 MB` gesamt).
- **Million-Player-Infrastruktur (reale Code-Implementierung, mathematisch modelliert `100 → 5M CCU`):**
  - `CrossServerService.luau`: `ADAPTIVE_TIERS` (`T1_Standard` `1×64@25s`, `T2_FrontPage` `2×128@90s`, `T3_MillionScale` `2×256@240s`, `T4_HyperScale` `4×512@300s`), Multi-HashMap-Aggregation, Dead-Letter-Queue (`cap 128`), geshardete `SortedMap`s (`1..16`), regionale `MessagingService`-Topics, `PublishGlobalEventSync`, idempotente `CommitGlobalTransaction` inkl. Rollback.
  - `BudgetTracker.luau`: 2026-Throttle-Fehlercodes (`GameServerThrottled`, `ExperienceThrottled`, `429`, `503`), `GetBackpressureMultiplier` (`1×→2×→4×`), `GetSystemHealth` (`HEALTHY/DEGRADED/CRITICAL`), `EvaluateStorageQuota` (`500 MB + 1 MB × Lifetime-Spieler`).
  - `DataService.luau`: **Schema v4** (`v3→v4` Migration, `Favorite`, `TotalPvpLosses`, `InventorySortMode`, `LastVisitedWorld`, Inv-Cap `200`) + DataStore-Ausfall-Notfallpuffer (`Capture`/`RetryEmergencySnapshots`).
  - `MatchmakingService.luau`: Einmal-Server-Recovery-Tokens (`IssueRecoveryToken` / `ConsumeRecoveryToken`).
- **2 neue vendored MIT-Bibliotheken (`src/shared/Vendor/`):** `PID.luau` (`RbxUtil@5437776`) & `spr.luau` + `spr.LICENSE` (`fraktality/spr@665be17`).
- **Windows One-Click Launcher (`LAUNCH-GAME.ps1`):** 8-Schritte-Starter (Hardware/Disk-Check für schwächere PCs, Studio-Erkennung, Versionscheck, optionale Tools ohne Zwangsinstallation, `.rbxlx`-Check/Build, Studio-MCP `mcp.bat`, Studio-Start, Test-Guide) — verknüpft in `START-ROBLOX.ps1` (`[L]`).
- **Virales Launch-System & Guides:** `thumbnail_1_heist.png` ersetzt (**0 Münzmotive!**), **Thumbnails 4–10 neu generiert** (`14` PNGs AI Concept Art in `assets/marketing/`), **`LAUNCH_PLAN_30_DAYS.md`** (30-Tage-Plan + Trailer + 30 TikToks + 30 YouTube Shorts), **`docs/MONETIZATION_ACTIVATION_GUIDE.md`** (alle 14 Produkte Schritt-für-Schritt), `docs/STUDIO_QA_PLAYBOOK.md` (`S1–S25`).
- **Verifizierung:** `6/6` Gates PASS — **`577 / 577` Luau-0.748-VM-Tests** (`55` + `313` + `209`, `0` Fehler!), `72` Luau-Dateien kompiliert, `9/9` `luau-analyze --mode=strict`, `56` First-Party-Security-Scans (`0` err/warn).

---

## `[2.0.0-rc1]` — 2026-12-04 (Phase 3: Million Player Edition & Fair Monetization 3.0)

### Hinzugefügt
- **Distributed Infrastructure & Resilience (Architekturziel `1M+ CCU`):**
  - `src/shared/Util/Resilience.luau` (`CircuitBreaker`, Exponential Backoff + Jitter, TTL-Cache, FNV-1a 32-Bit Sharding, deterministisches Rollout-Hashing).
  - `src/shared/Util/BudgetTracker.luau` (offizielle 2026 DataStore/MemoryStore/MessagingService/Teleport Quoten + 75 % Soft-Cap Backpressure).
  - `src/shared/Util/ObjectPool.luau` (generischer Pool mit `InitialSize`, `MaxSize`, Double-Release-Schutz, `ReuseRatio`).
  - `src/server/Services/CrossServerService.luau` (64-Shard `MemoryStoreService` Community-Goals, `<= 1 KiB` `MessagingService` Broadcasts, `SortedMap` Clan-Rankings).
  - `src/server/Services/MatchmakingService.luau` (ausschließlich moderne 2026-APIs: `TeleportAsync()` + GUID `ReservedServerId` / `VipServerId`, 0 veraltete `ReserveServer*`-APIs!).
  - `src/server/Services/LiveOpsService.luau` (versionierte Remote-Config, 10-stufiger Rollback, `0–100%` Feature Flags inkl. `TradingEnabled = false`, gesperrte Admin-Allowlist, Multiplikator-Clamps, Maintenance & Purchase Kill-Switch).
  - `src/server/Services/AuditLogService.luau` (500-Entry Security-Ringbuffer, `PurgeUserEntries` für DSGVO RTBF).
- **Content Empire 2.0 (60 `src/**/*.luau` Module):**
  - **50 originale Kreaturen** (`20` Core + `15` `Pack02_Realms` + `15` `Pack03_Cosmos`, automatischer Pack-Loader in `Creatures.luau`, **150 Evolutionsnamen**).
  - **4 neue 3D-Silhouetten** in `CreatureModelBuilder.luau`: `mammoth`, `mech`, `griffin`, `whale` (gesamt 19 Silhouetten-Typen).
  - **10 Raritäten** (`+Cosmic`, `+Transcendent`, exakte Summe `100,0%`) & **12 kostenlose Mutationen** (`1×` → `10× Celestial`).
  - **12 Welten (`Worlds.luau`):** Start Place (8 sichere Plots) + 8 vorbereitete Multi-Place Sub-Places (`PlaceId = 0`).
  - **36 einzigartige Server-Events** (inkl. 5 Koop-Boss-Raids + `SaturdayLiveFinale`) + **6 Biome Easter Eggs** (`160` Shards).
  - **`CraftingService.luau` + `Config/Crafting.luau`:** 7 Welt-Ressourcen, 12 deterministische Zero-RNG-Rezepte.
  - **`ClanService.luau`:** `TextService`-gefilterte Clans (fail-closed!), Rollen, Einladungen, 500-Energy-Sink.
  - **`Config/Localization.luau`:** 12 Sprachen (`en`, `de`, `fr`, `es`, `pt`, `it`, `tr`, `sq`, **`ar` RTL**, `ja`, `ko`, `id` — je 24 verifizierte UI-Keys).
  - **`src/client/Controllers/AtmosphereController.luau`:** Dynamisches Wetter, Adaptive Mobile LOD (`High/Medium/Low`), Barrierefreiheit & RTL-Layout-Helfer.
  - **Schema v3 (`DataService.luau`):** Vorwärtskompatible Migration `v0→v1→v2→v3`, `CosmeticPrisms`, `Resources`, `CraftedRecipes`, `ClanId`, `Accessibility`, `PvpOptIn`, `PreferredLocale`, `ActivePassTrials`, **DSGVO `ErasePlayerDataRTBF`**, `180s±45s` Auto-Save-Jitter.
  - **3 weitere vendored MIT-Module (`Sleitnick/RbxUtil@5437776`):** `TableUtil 1.2.1`, `TaskQueue 1.0.0`, `Option 1.0.5`.
- **Fair Monetization 3.0 (alle 8 Audit-Punkte behoben):**
  - `SHARD_PACK_SMALL` / `MEDIUM` **entfernt** → ersetzt durch rein kosmetische **`PRISM_PACK_SMALL` (49 R$)** & **`PRISM_PACK_MEDIUM` (129 R$)**.
  - Bezahlte Server-Events gedeckelt auf **`600s` Server-Cooldown** + **`2 / Stunde` pro Spieler**.
  - Dez-2026 **Pass Free Trial Trennung** (`GetPassOwnershipAsync`: `IsOwned` vs `IsTrial`).
- **Offline-Simulatoren & 314 Luau-VM-Tests:**
  - `scripts/simulate-economy.py` (30/90/365-Tage, **`0,0%` P2W-Abstand** bestätigt).
  - `scripts/simulate-scale.py` (`100` → `5.000.000` CCU Quotenmodell inkl. Hot-Key-Warnung).
  - `tests/run_v2_suite.luau` (**259 neue Tests** across 15 Kategorien → **`314 / 314` PASS**!).
- **Windows Studio Bridge (`6` → `13` Root-PowerShell-Skripte):**
  - Neu: `RUN-STUDIO-QA.ps1` (`S1–S20`), `VERIFY-ASSETS.ps1`, `BACKUP-PROJECT.ps1`, `BENCHMARK-GAME.ps1`, `VALIDATE-MONETIZATION.ps1`, `CHECK-SERVER-HEALTH.ps1`, `ROLLBACK-RELEASE.ps1`; `START-ROBLOX.ps1` & `RELEASE-CHECK.ps1` aktualisiert.
- **Logo & Dokumentation:**
  - `assets/marketing/game_logo.png` (1:1 textfreies Emblem — **AI Concept Art, KEIN Studio-Screenshot!**).
  - **15 neue Root-Memory-Dokumente** (`GLOBAL_ARCHITECTURE`, `SCALING_PLAN`, `MILLION_PLAYER_MODEL`, `LOAD_TEST_REPORT`, `PERFORMANCE_BUDGET`, `LIVE_OPS`, `CONTENT_PIPELINE`, `GLOBAL_ECONOMY`, `GROWTH_STRATEGY`, `ANALYTICS_PLAN`, `DISASTER_RECOVERY`, `INCIDENT_PLAYBOOK`, `COMPLIANCE_PRIVACY`, `LOCALIZATION`, `OPEN_SOURCE_INVENTORY`), `STUDIO_QA_PLAYBOOK.md` (`S1–S20`), `MARKETING_KIT.md` erweitert.

### Behoben
- `src/server/init.server.luau`: `BudgetTracker.SetPlayerCount` → `BudgetTracker.Configure({ PlayerCountFn = fn })`.
- `src/shared/Util/BudgetTracker.luau`: `TryConsume` lehnt ungültige `cost` (`<= 0` oder `NaN`) explizit mit `false` ab statt still auf `1` zu klemmen.
- `src/server/Services/LeaderstatsService.luau`: Delta-dirty Sync + Bucket-Name `"DataStoreOrderedWrite"` → `"OrderedWrite"` korrigiert.
- `src/server/Services/SecurityService.luau`: 6s Purchase-Throttle + Nonce-Schutz & Audit-Log-Integration.

---

## `[1.0.0-rc2]` — 2026-12-04 (Phase 2: Premium Production & Release Candidate 2)

### Hinzugefügt
- **Vendored OSS (`Sleitnick/RbxUtil@5437776`, MIT):** `Signal` (2.0.3), `Trove` (1.8.0), `Spring` (1.0.0), `Shake` (1.1.0) + `RbxUtil.LICENSE` in `src/shared/Vendor/` (SHA-256-verifiziert, kompiliert & in Luau 0.748 VM getestet).
- **14-Repo OSS-Audit & kostenlose 2026 Studio-Plugins** dokumentiert in `TOOL_REGISTRY.md` & `CAPABILITIES.md`.
- **Premium Graphics Overhaul:**
  - Nexus-Hub mit 3 gegenläufigen Astrolab-Ringen (`SS27_SpinRing`), Beacon-Partikelplume, 8 Speedway-Portalbögen, schwebenden Kristall-Laternen (`SS27_FloatingCrystal`) und saisonalem Himmel/Atmosphäre.
  - 4 Biom-Hero-Landmarks (*Solar Spire*, *Cryo Vault* Aurora-Kathedrale, *Verdant Bio-Dome*, *Void Caldera*).
  - 2 textfreie AI Look-Dev Konzeptbilder (`assets/marketing/preview_nexus_lobby.png`, `preview_biomes_bases.png` — ausdrücklich als AI-Vorschauen gekennzeichnet, **keine** Studio-Screenshots!).
  - `CreatureModelBuilder.luau`: `glimmer_stag`-Geweih, Augen-Catchlights, `Prismatic`-HSV-Shifting (`SS27_PrismaticPart`), `Voidtouched`-Aura, `astral_ink`-Skin.
  - `AnimationController.luau`: 8 Animationsstile (+`glide`, +`phase`), Spin-Ringe, Prismatic-HSV-Shift, Low-GFX-Throttle.
  - `VisualEffectsController.luau`: `RbxUtil/Shake` Kamera-Shake (mit Fallback), 1-Hz Biom-/Event-/Saison-Beleuchtungs-Tweens, holografisches `ShowCelebration`-Overlay + Konfetti.
- **Viral Gameplay 2.0:**
  - **20 originale Kreaturen** (+5 neue inkl. `prism_fox`, `glimmer_stag`, `astral_leviathan`, `chrono_seraph` — 3 Secrets across 8 Raritäten).
  - **6 Mutationen (`1x–6x`):** +`Prismatic` (5×, +30 💎 Erstfund), +`Voidtouched` (6×, +45 💎 Erstfund) mit `CodexMutations`-Tracking.
  - **10-Sekunden-Start-Hook:** `CreatureService.SpawnWelcomeCreatureNearPlot` spawnt einen glitzernden **Golden Glowfin** direkt neben dem Base-Tor jedes Neulings.
  - **`QuestService.luau` + `Config/Quests.luau`:** 3 deterministische UTC-Daily-Challenges (ohne Streak-Strafen), 5 Gratis-Playtime-Gifts (`pt_2m`..`pt_35m` + `aurora_spark`), 4 Co-op Shared Server Missions (`2.0×` Server Hype Surge für 30 s), interaktives 5-Schritt-Tutorial mit freiwilligem `SkipTutorial`, **kostenloser Freundesbonus** (`+10 %/Freund`, max. `+40 %` & `+5 %` Boss-Schaden/Freund via `IsFriendsWith`).
  - **`Config/Seasons.luau`:** 4 automatische Jahreszeiten (`winter_frost` Dez–Feb mit `1.2×` Shards, `spring_bloom`, `solar_solstice`, `astral_eclipse`).
  - **UI-Upgrade (`HudController.luau`, `PanelsController.luau`):** `[QUESTS]`-Tab im 6-Button-Dock, `NextGoal`- & Hype-Leiste, Tutorial-Leiste + `SKIP`, Saison-/Freundes-Badge, Mutations-Codex-Banner, Base-Audio-Mood-Auswahl.
  - **Schema v2 + Migration (`v1 → v2`)** in `DataService.luau` ohne Datenverlust.
  - **Neue Remotes:** S→C `Celebration`, `ServerMissionUpdate`; C→S `ClaimDailyQuest`, `ClaimPlaytimeReward`, `SkipTutorial`, `EquipAudioMood`.
- **Monetization 2.0:** 7 Game Passes (`79–499 R$`, +`SUPPORTER_BUNDLE`, +`BASE_AUDIO_RADIO`) & 7 Dev Products (`25–199 R$`, +`SHARD_PACK_MEDIUM` 180 💎, +`SERVER_PORTAL_KEY` `SecretPortal`) — alle `ID = 0`, 0 P2W, 0 paid random items; **Live Dynamic Pricing** via `MarketplaceService:GetProductInfo()`.
- **Windows Studio Bridge (6 Root-PowerShell-Skripte):** `START-ROBLOX.ps1`, `INSTALL-TOOLS.ps1` (überspringt installierte Tools!), `BUILD-GAME.ps1`, `CONNECT-STUDIO.ps1` (Official Studio MCP `%LOCALAPPDATA%\Roblox\mcp.bat` + Rojo), `RUN-TESTS.ps1`, `RELEASE-CHECK.ps1`.
- **QA & Tests:** 20 neue Luau-VM-Tests (**35 → 55/55 PASS**, `0.094 ms/tick`), `docs/STUDIO_QA_PLAYBOOK.md` mit allen 12 offenen Studio-Playtests (`S1–S12`).

### Behoben
- `CreatureModelBuilder.luau`: Beim Hinzufügen von Augen-Catchlights kurzzeitig ersetztes `RightEye` wiederhergestellt & per Unit-Test abgesichert.
- `VisualEffectsController.luau` & `HudController.luau`: Ungenutzten `RunService`-Import und totes `ONBOARDING_TIPS`-Table entfernt.
- `scripts/run-tests.sh`, `run-luau-tests.py`, `static-security-audit.py`, `build-rbxlx.py`: Saubere Einbindung von `src/shared/Vendor/` (kompiliert, gepackt & VM-getestet; ausgenommen von StyLua & First-Party-Audit).

---

## `[0.9.0-rc1]` — 2026-12-04 (Phase 1: Initial Release Candidate)

- Vollständiges MVP von **STEAL & SURVIVE 2027** (Commit `59b5360a5f56b78fa3c4bb0be4b266f84eb917b1`): 15 Kreaturen, 8 Raritäten, 8 Plots, faires Raiding, 6 virale Server-Events + Co-op Void Boss, `ProfileStore@45c9847`, 13 WAV-Audios, Icon + 3 Thumbnails, 17 Memory-Docs, 35/35 VM-Tests, Pre-Release `v0.9.0-rc1`.
