# FINAL TEST RESULTS — `STEAL & SURVIVE 2027 v3.0.0-rc8`

**Datum (UTC):** `2026-12-04` · **Branch:** `arena/b75b80b7-nate` · **Baseline:** `v3.0.0-rc7` (`1c620966ba`)  
**Budget:** `CHF 0` · **`studio_verified: false`** · **`public_launch_allowed: false`**

> **Strikte Transparenz:** Alle untenstehenden Messwerte stammen aus **echten lokalen Ausführungen** in der Linux-Sandbox (`Luau 0.748` VM, `StyLua 2.6.0`, `gltf-validator`, Python 3). **Kein einziger Wert ist ein echter Roblox-Studio-GPU-FPS-Wert oder ein Live-DataStore-Test.** Offline-, Studio- und Zielhardware-Messungen sind streng getrennt ausgewiesen.

---

## 1. Ausführungsmatrix (Offline-Verifikation vs. Live-Engine)

| # | Test / Prüfung | Umgebung | Exaktes Kommando | Ergebnis | Evidenz / Kennzahl | Einschränkungen |
|---|---|---|---|---|---|---|
| **T01** | StyLua-Formatierung | Linux Sandbox (`stylua 2.6.0`) | `stylua --check --glob '!**/Vendor/**' src/ tests/` | **PASS** | `0` Diffs auf allen First-Party- & Test-Dateien; `Vendor/` unberührt | Prüft nur Formatierung, keine Semantik |
| **T02** | Luau-Bytecode-Kompilierung | Linux Sandbox (`luau-compile 0.748`) | `bash scripts/run-tests.sh` (Schritt 2/7) | **PASS** | **`101 / 101` `.luau`-Dateien**, `0` Syntaxfehler | Keine Roblox-Engine-C++-API-Bindung |
| **T03** | Strikte Typprüfung (Standalone) | Linux Sandbox (`luau-analyze 0.748`) | `bash scripts/run-tests.sh` (Schritt 3/7) | **PASS** | **`15 / 15` Pure-Strict-Module**, `0` TypeErrors | Module mit `game:GetService` nutzen Mock-Umgebung |
| **T04** | Gezielter `luau-analyze`-Diff | Linux Sandbox (`luau-analyze 0.748`) | `luau-analyze <6 geänderte Module>` (QA-5) | **PASS** | **`0`** verbliebene Warnungen zu `LiveEventCampaignService`, `COMMUNITY_GOAL_SHARDS`, `lastCreatureUpdateMs`, `string.gsub` | Vollständige Engine-Typdefinitionen nicht vorhanden |
| **T05** | Statisches Sicherheits-Audit | Linux Sandbox (Python 3) | `bash scripts/run-tests.sh` (Schritt 4/7) | **PASS** | `75` First-Party + `10` Vendor + `56` Remotes + `12` Controller → **`0 errors, 0 warnings`** | Ersetzt keinen Live-Penetrationstest in Studio |
| **T06** | Kombinierte Luau-VM-Testsuite | Linux Sandbox (`luau 0.748` + `MockRoblox`) | `bash scripts/run-tests.sh` (Schritt 5/7) | **PASS** | **`1.286 / 1.286 PASSED (0 FAILED)`** (`+25` neue Tests `V30-156..180`) | Läuft auf `MockRoblox`, keine echte Physik/Rendering |
| **T07** | Live-VM-Property-Typ-Audit: **Welt** | Linux Sandbox (`luau 0.748`) | Python-Inline-Runner (`WorldBuilder.Build()`) | **PASS** | `4.188` Instanzen, `2.808` Parts, `12` Lights, `1` Particle, `0` Neon, **`0` Typfehler** (Baseline: **15** Fehler!) | Prüft Instanz-Property-Typen & `NaN`, nicht Shader/Beleuchtung |
| **T08** | Live-VM-Property-Typ-Audit: **300 Kreaturen** | Linux Sandbox (`luau 0.748`) | Python-Inline-Runner (`100` Spezies × Stufen `1..3`) | **PASS** | **`300 / 300` Modelle**, `100` eindeutige IDs & Namen, **`0` Typfehler**, Parts `min=30 / avg=41.8 / max=58` (`starlight_pegasus_s3`), `273.7 ms` gesamt | Prozedurale Modelle; `.glb`-Import in Studio nicht getestet |
| **T09** | Live-VM-Property-Typ-Audit: **8 Spielerbasen** | Linux Sandbox (`luau 0.748`) | Python-Inline-Runner (`8` Spieler, Floors 1–3 + 9. Overflow) | **PASS** | `8/8` Basen (`1.280` Parts gesamt, `avg=160.0`, `max=200`, `24` Lights, `8` Particles, **`0` Typfehler**); 9. Spieler `nil`; `LastBellRingAt=-1e9`; `PedestalCreaturePrompt.ObjectText == def.Name` | Offline-Geometrieprüfung, keine Live-Kollision |
| **T10** | `.rbxlx`-XML-Build & Sicherheits-Audit | Linux Sandbox (`build-rbxlx.py` + `static-security-audit.py`) | `bash scripts/run-tests.sh` (Schritt 6–7/7) | **PASS** | `releases/StealAndSurvive2027.rbxlx` (`1.617,7 KB`, `111` Instanzen, `85` eingebettete Skripte, **`0` untrusted tokens, `0` XML-Fehler**) | Öffnen in echtem `RobloxStudioBeta` ausstehend |
| **T11** | `SourceKit.zip`-Integrität & Isolations-Audit | Linux Sandbox (`zipfile`) | QA-1 Python-Check | **PASS** | `0` geleakte `OMNI WORLD`-Dateien, `0` `reports/logs`, `0` `.env`/Secrets | Enthält `v3.0.0-rc8`-Berichte nach finalem Rebuild |
| **T12** | Khronos `gltf-validator` (3D-Assets) | Linux Sandbox (Node `gltf-validator`) | QA-6 Node-Skript über `creatures/` + `meshes/` | **PASS** | **`124 / 124` `.glb`s**: `errors=0, warnings=0, infos=0, hints=0` | Lokale Dateien — **0/124** zu Roblox hochgeladen |
| **T13** | Audio- & PBR-Textur-Prüfung | Linux Sandbox (Python `wave` + PNG-Header) | QA-6 Python-Check | **PASS** | **`36 / 36` valide `.wav`**, **`20 / 20` valide `.png`** | Lokale Dateien — **0/56** zu Roblox hochgeladen |
| **T14** | Sound-Key-Vollständigkeits-Audit | Linux Sandbox (Python Regex) | QA-3 über `src/` | **PASS** | `36` `AudioConfig`-Keys, `7` Aliase, **`0` fehlende Aufrufe** (`event_victory_fanfare` & Alias behoben) | Hörtest erfordert Upload + Studio |
| **T15** | Open-Cloud-Upload Dry-Run | Linux Sandbox (Python 3) | `python3 scripts/roblox-open-cloud.py upload-assets --creator-user-id 1 --dry-run` | **PASS** | Entdeckt exakt **`180` lokale Assets** (`36` Audio, `20` PBR, `100` Creatures, `24` Env) | Keine echten Uploads (kein Key, Firewall TLS-EOF) |
| **T16** | Offline-Simulatoren & Ops-Checks | Linux Sandbox (Python 3) | `studio-ops.py --validate`, `marketing-ops.py --validate`, Economy/Scale/Revenue-Sims, 13-Sprachen-CSV | **PASS** | `24` Tasks, `17` Checkpoints, `11/24` Gates PASS, `5` offene P0/P1-Blocker, `CHF 0`, `auto_publish=false` | Mathematische Modelle, keine Live-Spielertelemetrie |
| **T17** | Secret- & Vendor-Immutabilitäts-Scan | Linux Sandbox (`git diff` + Regex) | QA-2 & QA-7 | **PASS** | `0` Secret-Treffer, `0` Änderungen in `src/*/Vendor/` | — |
| **T18** | **Roblox Studio F5 Solo-Playtest** | Windows/macOS Studio | *Nicht ausführbar in Sandbox* | **BLOCKED** | Kein Studio-Binary, keine GPU, `DISPLAY=UNSET` | Muss vom Owner durchgeführt werden |
| **T19** | **Roblox Studio 2/4/8-Client Local Server** | Windows/macOS Studio | *Nicht ausführbar in Sandbox* | **BLOCKED** | Offline-VM-Tests `V30-174..176` PASS, Live-Replikation ungetestet | Muss vom Owner durchgeführt werden |
| **T20** | **Live Roblox DataStore Save/Rejoin** | Privat veröffentlichter Roblox Place | *Nicht ausführbar in Sandbox* | **BLOCKED** | `PlaceId = 0`, `apis.roblox.com` TLS-EOF | Muss nach privatem Publish getestet werden |
| **T21** | **Ziel-Hardware-Benchmark (Athlon 3000G / 8 GB / GT 1030 & Low-End Mobile)** | Physische Zielgeräte | *Nicht ausführbar in Sandbox* | **NOT TESTED** | Keine physische Zielhardware vorhanden | Nur Offline-Part-Budget (`5.760` Parts) gemessen |
| **T22** | **Mobile Touch & Gamepad Live-Test** | Studio Emulator / Handy / Controller | *Nicht ausführbar in Sandbox* | **NOT TESTED** | Code & responsive `UISizeConstraint` geprüft; reale Eingaben ungetestet | Muss vom Owner getestet werden |

---

## 2. Aufschlüsselung der `1.286` Luau-VM-Tests

| Suite | Datei | Bestanden | Fehlgeschlagen |
|---|---|---:|---:|
| Baseline Core + Phase 2 | `tests/run_all.luau` | 55 | 0 |
| v2.0.0-rc1 Expansion | `tests/run_v2_suite.luau` | 321 | 0 |
| v2.0.0-rc2 Global Production | `tests/run_v2_rc2_suite.luau` | 210 | 0 |
| v2.0.0-rc3 Studio Hotfix | `tests/run_v2_rc3_hotfix_suite.luau` | 17 | 0 |
| v2.0.0-rc4 Visual | `tests/run_v2_rc4_visual_suite.luau` | 10 | 0 |
| v2.1.0-rc1 Premium | `tests/run_v21_premium_suite.luau` | 18 | 0 |
| v2.2.0-rc1 Global Infra (inkl. Raid-Locks) | `tests/run_v22_infra_suite.luau` | 115 | 0 |
| v2.3.0-rc1 Next-Gen Visual | `tests/run_v23_visual_suite.luau` | 115 | 0 |
| v2.4.0-rc1 Monetization | `tests/run_v24_monetization_suite.luau` | 120 | 0 |
| v2.5.0-rc1 Growth | `tests/run_v25_growth_suite.luau` | 125 | 0 |
| v3.0.0-rc8 Launch + Master Mission (`V30-001..180`) | `tests/run_v30_launch_suite.luau` | 180 | 0 |
| **GESAMT** | **11 Suiten** | **1.286** | **0** |

*(Hinweis zu `V30-139`: Die Ausgabe `[SS27-AUTO-QA] CLIENT SUMMARY: 7/11 PASS (4 FAIL)` im Log ist im Headless-Mock erwartet, da 4 Client-Auto-QA-Checks echte Studio-UI-/Charakter-Services prüfen; der Test `V30-139` verifiziert korrekt genau dieses ehrliche Verhalten.)*

### Neue Regressionstests in `v3.0.0-rc8` (`V30-156..180`, +25 Tests)
- `V30-156`–`V30-157`: `Sanitizer.ExpectEnum` Dictionary + Array-Support & alle 9 gefrorenen Allowlists in `init.server.luau` (`MA-01`)
- `V30-158`–`V30-159`: Alle 3 gefixten `addShopSign`-Schilder (`WindmillDoor`, `BazaarCounter`, `LodgeDoor`) + gesamter `Workspace`-Property-Typ-Scan (`MA-02`)
- `V30-160`: Alle `300` prozeduralen Kreaturenmodelle (`100 × 3` Stufen) mit `PrimaryPart` & finiten Parts
- `V30-161`: `DataService.MigrateData` bereinigt `NaN`/`Inf` in `UiScale`, allen 4 Lautstärken & allen 6 Upgrade-Leveln (`MA-06`)
- `V30-162`: `Holo-Lift`-Zutrittsisolation (5 Szenarien: gesperrt, Besucher, Schild aktiv, Tor gebrochen, Besitzer) (`MA-03`)
- `V30-163`: `PedestalCreaturePrompt.ObjectText == def.Name` & `LastBellRingAt == -1e9` (`MA-12`, `MA-10`)
- `V30-164`–`V30-165`: `RaidService`-Distanzchecks auf Vault & Echo + Blockade gelöschter `HumanoidRootPart`-Exploits (`MA-04`)
- `V30-166`: `MonetizationService` leakt niemals `MONETIZATION.md`, behält `Id = 0`-Sperre (`MA-13`)
- `V30-167`–`V30-168`: `event_victory_fanfare`-Key/Alias, kein doppeltes `boss_phase`, Floating-Damage für Boss-Treffer (`MA-08`)
- `V30-169`: `base_tier_upgrade`-Sound nutzt echte `Upgrades`-Keys `FloorLevel`/`SlotsLevel` (`MA-09`)
- `V30-170`: `CraftingService` nutzt `MathUtil.SafeAdd` (`MA-10`)
- `V30-171`: `HudController` `EventBanner` & `RaidAlert` mit responsivem `UISizeConstraint` (`MA-14`)
- `V30-172`: Server-Init-Hooks (`not player.Parent`, `AbortRaidsAgainstVictim`, `lastFastTravelAt`, `PvpDuelWin`, `ClanCreate`, `1e12` UserId, `-1e9` Duel-CD)
- `V30-173`: Geklammerte `(string.gsub(...))`-Aufrufe in 3 Modulen (`MA-15`)
- `V30-174`–`V30-176`: **Multiplayer-Isolationstests für 2, 4 und 8 Spieler** (inkl. Disconnect/Rejoin-Slot-Recycling & sicherem 9.-Spieler-Overflow)
- `V30-177`: `EconomyLedgerService`-Anti-Double-Spend bei identischem `txId`-Replay
- `V30-178`: Alle 10 Raritätsgewichte positiv, Summe exakt `100.0`
- `V30-179`: Asynchroner Disconnect nach `LoadPlayerProfile` gibt Session-Lock sauber frei (`MA-05`)
- `V30-180`: `Constants.GAME_VERSION == "3.0.0-rc8"` & `0/21` konfigurierte Robux-IDs

---

## 3. Während der Implementierung gefundene & korrigierte Test-Fehlschläge (ehrlich protokolliert)

1. **Erster Lauf nach `MA-04` / `MA-13`:** `run_all.luau` meldete **3 FAIL**:
   - Vault-Distanzradius `28` Studs war kleiner als der Abstand Tor→Tresor (`37.8` Studs) innerhalb desselben Plots → auf `46` Studs zum Plot-Zentrum kalibriert (deckt den kompletten gebrochenen Plot ab, blockiert aber jeden Angriff von außerhalb).
   - `run_all.luau:701` prüft `string.find(msgPass, "ID = 0") ~= nil` → Meldung auf `"{def.Name} is coming soon (preview mode, ID = 0)."` angepasst (entfernt den `MONETIZATION.md`-Leak und erfüllt den Test).
2. **Zweiter Lauf:** `run_v22_infra_suite.luau` meldete **13 FAIL** (`V22-052..065`), weil die alte Test-Hilfsfunktion `setupRaidActors` Test-Räuber am Weltursprung `(0, 5, 0)` statt im gebrochenen Opfer-Plot spawn-te → Test-Hilfsfunktionen `setupRaidActors` & `breachAndExpireShield` realistisch in den Opfer-Plot positioniert (echter `MA-04`-Exploit-Schutz blieb vollständig intakt!).
3. **Dritter Lauf:** `7` Methodennamen-Tippos in unseren neuen Tests `V30-161..180` (`MigrateData`, `GateUnlockedUntil`, `PromptGamePass`, `AudioConfig.event_victory_fanfare`, `Rarities.Get`, `Monetization.GetConfiguredCount`) behoben.
4. **Vierter Lauf (final vor Doku-Rebuild):** **`1.286 / 1.286 PASSED (0 FAILED)`** — alle 7 Pipeline-Schritte grün!

---

## 4. Performance-Metriken (strikt getrennt!)

### A. Offline Luau 0.748 VM (Linux `2 vCPU`, **keine GPU** — *KEINE Roblox-FPS!*)
- Welt-Aufbau (`WorldBuilder.Build`): `29–77 ms` (`4.188` Instanzen, `2.808` Parts, `12` Lights, `1` Particle, `0` Neon)
- 300 Kreaturenmodelle (`100 × 3`): `273.7 ms` gesamt (`~0.91 ms/Modell`; `30–58` Parts, Ø `41.8` Parts)
- 8 Spielerbasen (Floors 1–3): `26.0 ms` gesamt (`1.280` Parts gesamt, Ø `160.0` Parts, max `200`, `24` Lights, `8` Particles)
- **Geschätztes 8-Spieler-Szenenbudget:** **`~5.760` Parts** (`2.808` Welt + `1.280` Basen + `~1.672` für 40 wilde Kreaturen)
- Animations-VM-Benchmark (`40` Kreaturen × `60` Frames, `BulkMoveTo`, `MEDIUM`): `178.35 ms` (`2.973 ms/Frame` CPU im unoptimierten VM-Mock)
- Ökonomie-Soak (`8` Spieler × `1.000` Ticks): `108.51 ms` (`0.109 ms/Tick`)
- `100`-Spieler-Profil-Soak (`load→mutate→save→release`): `19.99 ms` (`0.200 ms/Spieler`)
- `10.000` Community-Goal-Shards: `2.89 ms` · `10.000` FNV-1a Experiment-Assignments: `129.56 ms`

### B. Roblox Studio (Live-Engine)
- **Status:** `BLOCKED` (nicht ausgeführt — keine gemessenen Studio-MicroProfiler-Werte für `v3.0.0-rc8`).

### C. Zielhardware (`AMD Athlon 3000G / 8 GB RAM / NVIDIA GT 1030` & Low-End Mobile)
- **Status:** `NOT TESTED` (keine realen FPS-, Draw-Call-, VRAM- oder RAM-Messungen vorhanden; **keine** FPS-Zahlen werden geschätzt oder behauptet).

---

## 5. Unabhängige, skeptische Second-Pass-QA

Nach dem vollständigen Grünlauf von `run-tests.sh` wurden gezielt Gegenproben durchgeführt:
- **QA-1 (`SourceKit.zip`-Leak-Prüfung):** `0` `SUPREME_VERIFICATION_REPORT`, `0` `omni`, `0` `reports/logs`, `0` `.env`/Key-Dateien → **PASS**.
- **QA-2 (`Vendor/`-Integrität):** `git diff --stat -- src/shared/Vendor src/server/Vendor` leer → **PASS**.
- **QA-3 (Sound-Referenzen):** Alle `SoundController.Play(...)` & `sendSound(...)`-Literale in `src/` gegen `AudioConfig.luau` (`36`) + `SOUND_KEY_ALIASES` (`7`) geprüft → **`0` fehlende Keys** → **PASS**.
- **QA-4 (`ExpectEnum` & `addShopSign`):** `0` Inline-Array-Aufrufe in `ExpectEnum`; alle `addShopSign`-Aufrufe typisiert mit `Enum.NormalId` → **PASS**.
- **QA-5 (`luau-analyze`):** `0` verbliebene gezielte Warnungen → **PASS**.
- **QA-6 (Assets):** `124/124` GLBs `0/0/0/0` (Khronos `gltf-validator`), `36/36` WAVs, `20/20` PBR PNGs → **PASS**.
- **QA-7 (Secrets):** Regex-Scan über gesamten Git-Diff (`ghp_`, `github_pat_`, `sk-`, `AIza`, `AKIA`, `ROBLOX_API_KEY`) → **`0` Treffer** → **PASS**.
- **QA-8 (Temp-Dateien):** Veraltete `/tmp/audit_creatures.luau` entfernt → **PASS**.
- **QA-9 (Ops & Open-Cloud Dry-Run):** `studio-ops.py --validate` & `marketing-ops.py --validate` PASS; `roblox-open-cloud.py --dry-run` listet exakt `180` Assets → **PASS**.
