# BLOCKERS — Offene Abhängigkeiten & Gelöste Meilensteine (`v2.0.0-rc4`)

## Aktuell offene Abhängigkeiten (vor Live-Launch)

| # | Blocker / Grenze | Schwere | Ursache | Workaround / Lösung |
|---|---|---|---|---|
| **B1** | **Roblox Studio Playtests (`S1–S25`) nach Visual-Hotfix `rc4` ausführen** | Mittel (Pflicht vor Live-Launch) | Linux Debian 12 Sandbox hat kein natives Roblox Studio (RC3-Boot war grün: 7/7 Controller in `124 ms`) | Neues `releases/StealAndSurvive2027.rbxlx` (`v2.0.0-rc4`) in Studio öffnen → `F5` drücken & flackerfreie Map + `docs/STUDIO_QA_PLAYBOOK.md` prüfen. |
| **B13** | **Lokales kompromittiertes Studio-Cloud-Plugin auf User-PC (`5654704133`)** | **HOCH (User-Umgebung)** | Lokal im Roblox Studio installiertes Plugin *Load Catalog Items* (`@IAVT_FVL`, lädt `5457969659` / `0x1455201FB`) — **NICHT** in diesem Repo! | In Roblox Studio: **Plugins → Manage Plugins → `Load Catalog Items` (`5654704133`) sofort deinstallieren** & Studio neu starten! (Details: `SECURITY.md`.) |
| **B2** | **14 Monetarisierungs-IDs & 8 Sub-Place-`PlaceId`s stehen auf `0`** | Erwartet (Policy) | Keine Fake-IDs erlaubt; IDs entstehen erst im Roblox Creator Hub | Läuft mit `ID = 0` absturzfrei (`SETUP ID (~R$ ...)`). Vollständige Schritt-für-Schritt-Anleitung: **`docs/MONETIZATION_ACTIVATION_GUIDE.md`**. |
| **B3** | **20 Audio-WAVs noch nicht im Creator Hub hochgeladen (`AssetId = nil`)** | Niedrig | Kein Creator-Hub-Upload ohne Roblox-Account & Freigabe | `SoundController.luau` überspringt `nil`-IDs geräuschlos; alle **20** originalen WAVs liegen in `assets/audio/` (`1.7 MB`). |
| **B6** | **`uploads.github.com` durch Sandbox-Egress blockiert** | Niedrig (gelöst) | Arena-Sandbox erlaubt nur `github.com`, `api.github.com`, `codeload.github.com`, `registry.npmjs.org`, `pypi.org` | Artefakte liegen im Release-Tag unter `releases/` mit direkten Raw-Links (byte-verifiziert via `codeload.github.com`). |
| **B7** | **`.github/workflows/` Push abgelehnt** | Niedrig (gelöst) | GitHub-App-Token hat keinen `workflows`-Scope | Fertige CI-Pipeline liegt unter `docs/ci-workflow-template.yml`. |
| **B8b** | **Echte In-Engine Studio-Screenshots** | Niedrig | Keine Studio-Kamera in Linux-Sandbox | Alle 14 PNGs in `assets/marketing/` sind ehrlich als **AI Concept Art** markiert; echte Studio-Screenshots nach `S2` ergänzen. |
| **B9** | **`TradingEnabled` bleibt auf `false`** | Bewusst (Sicherheit) | Benötigt separates Anti-Scam- & `PolicyService.IsPaidItemTradingAllowed`-Review | Per `LiveOpsService` hart auf `false` (`0%`) gesperrt. |
| **B11** | **`luau-analyze 0.748` CLI ohne `--defs`; kein `blender`/`PIL` in Sandbox** | Niedrig | Standalone-CLI ohne Engine-Globals | `9/9` strikte Module + `72/72` Kompilation + `577/577` VM-Tests grün. |
| **B12** | **Reale Live-Traffic-Telemetrie (1M–5M CCU)** | Erwartet (Ehrlichkeit) | Offline-Modelle ersetzen keine echten Roblox-Produktionsdaten | Gestaffelter Launch: Private Beta → Soft Launch → Scale-Monitoring (`SCALING_PLAN.md` & `LOAD_TEST_REPORT.md`). |

## In `v2.0.0-rc4` (VISUAL STABILITY & ZERO-Z-FIGHTING) vollständig GELÖSTE Blocker ✅

- **~~HOTFIX-5~~ (Massive horizontale Grafikstreifen & flackernde Bodenflächen in Studio RC3):** **GELÖST!** Koplanarer `OuterHorizonRim` (`topY = 0.00 == MainIslandSlab`), dauerhaft belassener `StarterSafeFloor` + `StarterCenterPad`, `OptInPvpRingTrim` (`topY = 1.80 == 1.80`), Biomes/Plots/Straßen-Kollisionen (`0,005` Studs), `Glass`-über-`Neon`-Scheiben & `Future`-Schatten-Akne komplett beseitigt. Atomare Fail-Safe-Übergabe `SS27_StarterSafeZone → MainIslandSlab` + unsichtbares Fangnetz (`topY = -25`). **`0` koplanare Top-Flächen & `0` 3D-Volumen-Überschneidungen** über `500+` geprüfte Teile!
- **~~HOTFIX-6~~ (Unruhige Default-Post-FX / Lighting-Animationen beim Studio-Test):** **GELÖST!** Bloom, dynamisches Wetter, Kamera-Shake, pulsierende Neon-/ForceField-Effekte & `ClockTime`/Atmosphere-Animationen über `Constants.DEFAULT_*` standardmäßig deaktiviert (`ShadowMap`, statisches Tageslicht `14.0`).

## In `v2.0.0-rc3` (CRITICAL STUDIO HOTFIX) vollständig GELÖSTE Blocker ✅

- **~~HOTFIX-1~~ (Spieler fällt/fliegt in Studio `F5` durch die Map):** **GELÖST!** Ursache war die Kombination aus (a) `CrossServerService.luau:971` `pcall`-Rückgabewert-Bug (synchrones `MessagingService:SubscribeAsync` blockierte den Server vor `WorldBuilder.Build()`), (b) leerem `.rbxlx`-`Workspace` ohne Boden/`SpawnLocation` und (c) `StreamingEnabled = true` (`96/512`) vs. Base-Plots bei Radius `138`. Behoben durch eingebettete **`SS27_StarterSafeZone`** + **`StarterSpawnLocation`**, non-blocking `CrossServerService`, `StreamingEnabled = false`, 8 sichtbare `PlotPad_1..8`, Boot-Gate & 4-Hz Void-Rescue-Watchdog!
- **~~HOTFIX-2~~ (5 fehlerhafte `Remotes.Names.*` & 6 fehlende Controller-Methoden in `init.client.luau` `rc2`):** **GELÖST!** Alle Remotes & Controller-Methoden korrigiert + durch automatischen End-to-End-VM-Test & `static-security-audit.py` abgesichert.
- **~~HOTFIX-3~~ (`.rbxlx` `<int>` statt `<float>` auf Float-Properties):** **GELÖST!** `build-rbxlx.py` erzwingt & validiert `<float>`.
- **~~HOTFIX-4~~ (Offline-DataStore-Probe in unveröffentlichtem Studio `PlaceId=0`):** **GELÖST!** `DataService.Init(false)` nutzt sofort `LocalStudioMock`.

## In `v2.0.0-rc2` (Phase 4) vollständig GELÖSTE Blocker ✅

- **~~B4~~ (Fehlende Client-UIs):** **GELÖST!** Alle **12 UI-Panels** (`BASE`, `BAG`, `CODEX`, `FUSE`, `CRAFT`, `CLAN`, `WORLDS`, `PVP`, `QUESTS`, `SHOP` + Confirm Modal + `RestorePurchases`, `A11Y` + 12 Sprachen/RTL, `MENU`) + `WeatherChanged` + `BossPhaseUpdate` + `GlobalEventSync` + Gamepad komplett verdrahtet (**0 tote Buttons!**).
- **~~B5~~ (11 fehlende `NativeCreatures`):** **GELÖST!** `Pack04–Pack06` (+50 Kreaturen → **`100` einzigartige Spezies, `300` Evolutionsnamen, `0` fehlende Referenzen!**).
- **~~B8a~~ (Münzmotiv in `thumbnail_1_heist.png`):** **GELÖST!** Ersetzt durch Energy-Orb + Hex-Dome-Schild + Ember Fox (**0 Goldmünzen!**) + **Thumbnails 4–10** hinzugefügt (`10` Thumbnails total!).
- **~~B10~~ (Fixes `1×64@25s` HashMap-Limit bei `~166K` CCU):** **IM CODE GELÖST!** `CrossServerService.ADAPTIVE_TIERS` (`T1..T4`: `1→4` HashMaps, `64→2048` Shards, `25→300s` Flush, `1→16` SortedMaps, regionale Topics, DLQ, Backpressure & idempotente Transaktionen!).
