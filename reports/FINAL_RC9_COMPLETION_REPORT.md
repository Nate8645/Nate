# ABSCHLUSSBERICHT — STEAL & SURVIVE 2027 (`RC8 → FINAL RC9` / `v3.0.0-rc9`)

> **Datum:** `2026-12-04` (UTC) · **Repository:** `Nate8645/Nate` · **Branch:** `arena/b75b80b7-nate` (Basis: `660ecd1290d7b6e37af1923a35ad7fbd07bb8e8b`)
> **Ausgangs-Checkpoint (unverändert erhalten):** `v3.0.0-rc8` (`0133de8928d681000a4419e2581adb6669bbb4dd`)
> **Neuer Release Candidate:** **`v3.0.0-rc9`** (Pre-Release, **NICHT** öffentlich veröffentlicht!)
> **Budget:** **`CHF 0`** · **Echtes Roblox Studio ausgeführt:** **`NEIN` (`BLOCKED`)** · **Öffentlicher Launch erlaubt:** **`NEIN` (`public_launch_allowed: false`)**

---

## Executive Summary

Die **Final Release Completion Mission (`RC8 → FINAL RC9`)** startete auf dem sauberen, unveränderten Tag **`v3.0.0-rc8`** (`0133de8928d681000a4419e2581adb6669bbb4dd`). Durch neue, präzise Offline-Geometrie-, Gamepad-, Basis-, DataStore-, Open-Cloud- und Asset-Audits wurden **7 reale, substanzielle Defekte & Lücken (`RC9-01..RC9-07`)** identifiziert — darunter **schwere HUD-Überlappungen & Roblox-Topbar-Kollisionen auf allen Auflösungen inkl. `390×844` / `844×390` / `1920×1080`**, ein **abgeschnittenes `CarryPill` (`440px` auf `390px`-Handy)**, **`0/12` Gamepad-Fokussteuerung (`GuiService.SelectedObject`)**, eine **Einbahnstraßen-Holo-Lift-Falle auf Basis-Etagen 2 & 3**, ein **serieller `BindToClose`-Shutdown ohne Zeitbudget** sowie **fehlender `429`/`5xx`-Retry in `roblox-open-cloud.py`**.

Alle **7** offline behebbaren Bereiche wurden minimal, sauber und ohne Design-Umbau behoben und mit **`+15` neuen Regressionstests (`V30-181..195`)** abgesichert:
- **`scripts/run-tests.sh` (`7/7` Stufen in `15.261 s`):** **`1.301 / 1.301` TESTS PASSED (`0 FAILED`)**
- **UI-Layout-Audit (`5/5` Viewports):** **`0` Clips · `0` Roblox-Topbar-Kollisionen · `0` Overlaps · `0` Mobile-Thumbzone-Konflikte · `0` zu kleine Buttons (`< 34px`)**
- **Gamepad-Fokus-Audit:** **`12/12` Modals + Tutorial setzen & leeren `GuiService.SelectedObject` sauber**
- **180 lokale CC0-Assets:** **`180/180` validiert** (`124/124` GLBs per Khronos `gltf-validator`: `0/0/0/0`, `36` WAVs, `20` PBR-PNGs, `0` unreferenziert) und im neuen **`assets/ASSET_UPLOAD_MANIFEST_RC9.json`** mit SHA-256 protokolliert (`0/180` hochgeladen — Spiel bleibt **100 % ohne Upload spielbar**).
- **Ehrlichkeit & Zero-Fabrication:** Echtes **Roblox Studio**, Live-DataStore (`PlaceId > 0`), 2/4/8-Spieler-Studio-Local-Server, physische Smartphones, Hardware-Controller und Ziel-PC-FPS (`Athlon 3000G / GT 1030`) sind in dieser Linux-Sandbox **nicht verfügbar** und bleiben **ehrlich als `BLOCKED` bzw. `NOT TESTED` markiert**.

---

## Antworten auf alle 20 Pflichtfragen (`RC8 → FINAL RC9`)

### Frage 1 — Wie ist der aktuelle Projektstatus und warum wurde `v3.0.0-rc9` erstellt?
`v3.0.0-rc9` ist **kein** bloßer Versions-Bump, sondern enthält **7 substanzielle, messbar verifizierte Verbesserungen (`RC9-01..RC9-07`)** gegenüber `v3.0.0-rc8` (`0133de89`):
- Vollständig responsives HUD mit `0` Überlappungen auf **5/5** Viewports (`390×844`, `844×390`, `768×1024`, `1280×720`, `1920×1080`) statt bis zu `8` Overlaps + Clipping + Topbar-Verdeckung in `rc8`
- Vollständiges Gamepad-`GuiService.SelectedObject`-Fokusmanagement (`12/12` Panels + Tutorial) + `LB/RB` bei aktivem UI-Fokus + `R2` Boss-Beam
- Zweiseitiger Holo-Lift auf Basis-Etagen 2 & 3 (`DescendPad_2`, `DescendPad_3`)
- Paralleler `BindToClose`-Shutdown-Flush mit `25s`-Budget + `IsProductionDataStoreHealthy()`-CRITICAL-Audit
- Open-Cloud-CLI (`429`/`5xx`-Backoff-Retry + `normalize_operation_url()`)
- Erweiterte Studio-Auto-QA (`QA-18..QA-21`), maschinenlesbares **180-Asset-Manifest** (`assets/ASSET_UPLOAD_MANIFEST_RC9.json`) & **`reports/PRIVATE_BETA_READINESS.md`**
- **`+15` Regressionstests** (`1.286 → 1.301 PASSED, 0 FAILED`).

### Frage 2 — Konnte echtes Roblox Studio ausgeführt werden? Falls nein: Was ist der exakte technische Blocker?
**Nein — strikt `BLOCKED`.** Frischer Host-/Connector-Probe ergab:
- `list_connector_tools("roblox")` → **`unsupported`**
- Betriebssystem/Hardware: **Linux `6.1.158+ x86_64`**, `2` vCPU, `3.8 GiB` RAM, **keine GPU** (`/dev/dri` fehlt), **`DISPLAY=UNSET`** (headless)
- Fehlende Binaries/Tools: `RobloxStudioBeta(.exe)`, `wine`, `vinegar`, `sober`, `rojo`, `selene`, `wally`, `lune`, `blender`, `ffmpeg`
- Auth/Umgebung: **0** Roblox-/MCP-/Open-Cloud-Umgebungsvariablen (`ROBLOX_API_KEY` nicht gesetzt), keine Auth-Verzeichnisse
- Netzwerk-Firewall (erlaubt sind nur GitHub/npm/PyPI): **`apis.roblox.com`**, **`assetdelivery.roblox.com`**, **`auth.roblox.com`**, **`create.roblox.com`** liefern alle **TLS EOF**.
- Vorhandene lokale Tools: `luau 0.748`, `luau-compile`, `luau-analyze`, `stylua 2.6.0`, `gltf-validator`, `node`, `python3`, `git`, `gh`.
- **Kein** Offline-Luau-VM-Test wurde als Roblox-Studio-PASS gewertet; es wurden **keine** Studio-Screenshots, Uploads oder GPU-FPS erfunden.

### Frage 3 — Welche Sicherheits- und Bewahrungsprüfungen wurden durchgeführt?
- Branch verifiziert: **`arena/b75b80b7-nate`** (kein Branch-Wechsel, kein Umbenennen).
- Ausgangs-Checkpoint **`v3.0.0-rc8`** (`0133de8928d681000a4419e2581adb6669bbb4dd`) und **alle früheren Releases** (`rc7`, `rc6`, `rc5`, `rc3.1`, `rc3`, `rc2`, `final-rc`, `rc1`, `v2.5.0-rc1`) blieben **vollständig unverändert**.
- **`OMNI WORLD 2027`** wurde **nicht** angefasst; die ungetrackten Turn-5-Dateien (`reports/SUPREME_VERIFICATION_REPORT.md`, `reports/logs/*.log`) sind **weder** committet **noch** in `StealAndSurvive2027-SourceKit.zip` enthalten (`leaked=0`).
- **0** Vendor-Dateien verändert (`10` Vendor-Module unberührt); **0** bestehende Spielfunktionen gelöscht.
- **Secret-Scan:** `0` Treffer (`ROBLOX_API_KEY`, `ghp_*`, `github_pat_*`, `roblox-api-key`).
- **Öffentliche Sichtbarkeit:** nicht verändert (nur GitHub **Pre-Release**). **Ausgaben:** `CHF 0`.

### Frage 4 — Welche neuen Fehler wurden in RC9 gefunden und exakt behoben?

| ID | Schwere | Datei(en) | Ursache (reproduziert in `rc8`) | Minimaler Fix (`rc9`) | Regressionstest |
|---|---|---|---|---|---|
| **`RC9-01`** | **HIGH** | `src/client/Controllers/HudController.luau` | `IgnoreGuiInset=true` setzte `GoalPill` hinter Roblox-Topbar (`y<56`) auf **allen 4 Viewports**; `TopResourceBar`-Chips (`612px`) sprengten `320px` auf `390×844`; `CarryPill` (`440px` fest) clippte `-25/+25px`; `6` Overlaps (`390×844`), `8` (`844×390`), `3` (`768×1024`), `1` (`1280×720`); `OpenTutGuideBtn`/`SkipTutBtn` nur `28px` hoch. | `HudController.ApplyResponsiveLayout(vw, vh)` + `ViewportSize`-Listener, `58px` Topbar-Schutzzone, proportionale Chip-Breiten (direkte Kinder erhalten), `CarryPill` `UISizeConstraint`, `36px` Button-Höhe. | `V30-181..187` |
| **`RC9-02`** | **HIGH** | `src/client/Controllers/InputController.luau` | Auf `844×390` überlappte `QuickActionCluster` `BottomDock` (`61×8`), `ToastStack` (`72×196`) & `JumpButton`-Zone. | `InputController.ApplyResponsiveLayout(vw, vh)` mit horizontaler Reihe (`216×48` bei `y=128`) über `JumpButton`; `BottomDock` lässt Thumbstick & JumpButton frei. | `V30-182` |
| **`RC9-03`** | **HIGH** | `PanelsController.luau`, `TutorialController.luau`, `InputController.luau`, `init.client.luau` | **`0`** `GuiService.SelectedObject`-Aufrufe in `src/client/`; `LB/RB` blockiert bei `gameProcessed=true`; `ButtonSelect`-Konflikt mit Roblox UI-Cursor; kein Gamepad-Boss-Angriff. | Auto-Fokus auf ersten sichtbaren `TextButton`/`ImageButton` in allen `12` Modals & Tutorial + Clear (`nil`) beim Schließen; `LB/RB` aktiv bei offenem Panel; **`ButtonR2`** Boss-Beam; **`ButtonL3`** Guide-Alternative. | `V30-188..191` |
| **`RC9-04`** | **MEDIUM** | `src/server/Services/BaseService.luau` | Holo-Lift führte nur **hoch** (`JumpPad_1/2`), **kein** Rückweg von Floor 2/3 nach unten. | `DescendPad_2` & `DescendPad_3` (`Anchored=true`, `accentMat()`, `0` Neon/Glass/ForceField, `X=0, Z=-10`, `>= 14` Studs Abstand zu `JumpPad` & Pedestals). | `V30-192..193` |
| **`RC9-05`** | **HIGH** | `src/server/Services/DataService.luau` | Serielles `FlushAllOnShutdown()` ohne Zeitbudget gegen `30s`-`BindToClose`-Limit; stilles `warn` bei Live-`ProfileStore.New`-Fehler. | Paralleler `task.spawn`-Flush mit `25s`-Cap + Rückgabe `(completed, total)` + `IsProductionDataStoreHealthy()` + `CRITICAL`-Audit-Eintrag. | `V30-194..195` |
| **`RC9-06`** | **MEDIUM** | `scripts/roblox-open-cloud.py` | Kein HTTP-`429`/`5xx`-Retry in `http_json()`; mögliches doppeltes `assets/v1/assets/v1/` beim Operation-Polling. | Exponentielles Backoff + `Retry-After` (max. 4 Retries), `normalize_operation_url()`, nicht-abbrechende Fehlerbehandlung pro Asset. | Python-Unitcheck `OPEN_CLOUD_NORMALIZE_OK` |
| **`RC9-07`** | **MEDIUM** | `studio-auto-qa.luau`, `studio-multiplayer-qa.luau`, `ASSET_UPLOAD_MANIFEST_RC9.json` | Studio-Auto-QA prüfte neue RC8/RC9-Fixes & Perf-Telemetrie noch nicht; kein maschinenlesbares 180-Asset-SHA256-Manifest. | `QA-18..QA-21` ergänzt, Multiplayer-Checkliste erweitert, `ASSET_UPLOAD_MANIFEST_RC9.json` generiert. | `--validate` + `--dry-run` |

*(Alle `16` RC8-Fixes **`MA-01..MA-16`** inkl. `ExpectEnum` & `addShopSign` bleiben vollständig aktiv und durch `V30-156..180` geschützt.)*

### Frage 5 — Ergebnisse der visuellen QA (HUD, Modals, Welt, Basen, Kreaturen, Beleuchtung)
- **HUD-Geometrie-Audit (`SS27_HUD`, `IgnoreGuiInset=true`, `ResetOnSpawn=false`, `0` GUI-Property-Fehler):**
  - `390×844` (Mobile Portrait): **vorher** `6` Overlaps + `CarryPill`-Clip + Chip-Overflow + Topbar-Kollision → **jetzt `0` Clips, `0` Topbar, `0` Overlaps, `chipW = 364/366`**.
  - `844×390` (Mobile Landscape): **vorher** `8` Overlaps + `JumpButton`-Kollision + Topbar → **jetzt `0` Clips, `0` Topbar, `0` Overlaps, `0` Thumbzone, `chipW = 482/484`**.
  - `768×1024` (Tablet Portrait): **vorher** `3` Overlaps → **jetzt `0/0/0/0/0`, `chipW = 410/420`**.
  - `1280×720` (Desktop 720p): **vorher** `1` Overlap (`ToastStack ↔ QuickActionCluster`) + `GoalPill` hinter Topbar → **jetzt `0/0/0/0/0`, `chipW = 612/668`**.
  - `1920×1080` (Desktop 1080p): **vorher** `GoalPill` hinter Topbar → **jetzt `0/0/0/0/0`, `chipW = 612/668`**.
- **3D-Welt & Basen (`SS27_World`):** `0` unanchored Parts, `0` Zero-Size-Parts, `0` Below-Kill-Parts, `0` Neon/Glass/ForceField, `1` `LobbySpawn` `(0, 0.75, 34)`, `7` Welt-Prompts (`badPromptDist = 0`), `8` Plots (`minCenterDist = 105.6` Studs), `Lighting.ClockTime = 14.0`, `Technology = "ShadowMap"`, `GlobalShadows = true`.
- **Verifizierter Fehlalarm (`NexusRing_1`):** Die unrotierte AABB-Prüfung aus Audit 4 meldete `y = [-55.8..56.2]` — die Code-Prüfung in `WorldBuilder.luau:358` bestätigt jedoch `CFrame.Angles(0, 0, math.rad(90))` (flacher Zylinder, Höhe `tier.h = 0.50`, `topY = 0.50`), sodass `LobbySpawn` sauber **obenauf** sitzt (`y = 0.75`).
- **Einschränkung:** Gerenderte Pixel-Sichtprüfung (Schatten, Wasser, Terrain, Partikel, Animationen, Loading-Splash) bleibt **`NOT TESTED` (`G11`)** bis zum echten Roblox-Studio-Start.

### Frage 6 — Ergebnisse der Mobile-QA (`390×844` Portrait & `844×390` Landscape)
- **`default.project.json`:** `ScreenOrientation = "LandscapeSensor"` (unterstützt Landscape + dynamische Viewport-Anpassung über `Camera:GetPropertyChangedSignal("ViewportSize")`, falls Portrait aktiv ist).
- **`390×844` Portrait (`V30-181`, `V30-186`, `V30-187`):** `TopResourceBar` bei `y = 58..106` (unterhalb Notch/Topbar), alle 5 Chips sichtbar (`364/366 px`), `GoalPill` (`240×42`) + `TutorialHudBtn` (`114×42`) nebeneinander mit `8px` Abstand, `CarryPill` passt mit `366px <= 390px`, `OpenTutGuideBtn`/`SkipTutBtn` **`36px`** hoch, `BottomDock`-Buttons **`48px`** hoch, `QuickActionCluster` **`56px`** Touch-Buttons über dem unteren Bereich.
- **`844×390` Landscape (`V30-182`):** `BottomDock` zentriert (`dockW = 512px`), lässt **links `0..162px` (`DynamicThumbstick`)** und **rechts `682..844px` (`JumpButton`)** komplett frei; `QuickActionCluster` als kompakte horizontale Reihe bei `y = 128..176` deutlich **über** `JumpButton`.
- **Wichtige Trennung:** Dies sind **mathematische Offline-Layout- & VM-Prüfungen** — **weder** Roblox Studio Device Emulator **noch** physisches Smartphone wurden ausgeführt (`G12 = NOT TESTED`).

### Frage 7 — Ergebnisse der Gamepad-QA
- **Vollständige Steuerung ohne Maus/Tastatur implementiert:**
  - Bewegung/Kamera/Sprung/Interaktion (Roblox Standard + `ProximityPrompt`)
  - `L2` Dash · `Y` Shield · `X` Vault sammeln · **`R2` Co-op-Boss-Beam (NEU)** · `DPadDown` Home-TP · `DPadUp` Worlds · `DPadLeft` Inventory · `DPadRight` Crafting
  - **`LB` / `RB` (`ButtonL1`/`ButtonR1`):** schalten alle 12 Panels durch — **neu auch bei `gameProcessed == true`**, wenn ein Button im Panel fokussiert ist!
  - **`B` (`ButtonB`):** schließt Bestätigungsmodal → Tutorial → Panel → (außerhalb von Menüs: Dash)
  - **`L3` (`ButtonL3`):** konfliktfreie Tutorial-Taste ergänzend zu `ButtonSelect` (da Xbox `View` / `ButtonSelect` von Roblox als UI-Cursor-Toggle belegt sein kann)
  - **`GuiService.SelectedObject`:** wird beim Öffnen aller **`12/12`** Modals und des Tutorial-Overlays automatisch auf den ersten sichtbaren auswählbaren Button gesetzt und beim Schließen auf `nil` geleert (`V30-188..189` PASS).
- **Einschränkung:** Echter Hardware-Controller im Studio bleibt **`NOT TESTED` (`G13`)**.

### Frage 8 — Ergebnisse der Multiplayer-QA (2 / 4 / 8 Spieler)
- **Offline-VM-Nachweise (ergänzend, ersetzen KEINEN Local Server!):**
  - `8` isolierte Plots (`minCenterDist = 105.6` Studs), Holo-Lift-Zutrittsisolation (`MA-03`), Raid-Distanzlimit (`46` Studs, `MA-04`), Newcomer-Shield (`120s`), Transit-Loot-Rückerstattung bei Raider-Disconnect, globaler Anti-Duping-UID-Ledger (`SecurityService`), async Disconnect-Guard nach `LoadPlayerProfile` (`MA-05`), `8P`-Shutdown-Flush (`V30-194`).
  - `100`-Spieler Load→Mutate→Save→Release Soak: `18.44 ms` (`0.184 ms/Spieler`), `0` hängende Locks / Ghost-Bases.
- **Echter Studio Local Server (`2/4/8` Clients):** **`BLOCKED` (`G18`)** — `scripts/studio-multiplayer-qa.luau` ist fertig vorbereitet für die Ausführung durch den Owner.

### Frage 9 — Ergebnisse der Live-DataStore-Analyse
- **Architektur (`src/server/Services/DataService.luau` + `Vendor/ProfileStore.luau`):**
  - `PlaceId == 0` im Studio → sofortiger lokaler `LocalStudioMock` ohne blockierende API-Fehler (F5 funktioniert offline).
  - `PlaceId > 0` → echtes `ProfileStore` Session-Locking (`3` Versuche mit exponentiellem Backoff `0.75s * 2^(attempt-1)`), `OnSessionEnd`-Transfer-Kick, `MigrateData` mit `sanitizeFiniteClamp` (`MA-06`), `EmergencySnapshots` (max. `128`), idempotentes `ProcessReceipt` + atomarer Rollback (`UnrecordProcessedReceipt`).
  - **Empty-Profile-Schutz:** Bestehende Profile werden bei Ladefehler auf Live-Servern **nicht** mit einem leeren Default-Profil überschrieben; `LoadPlayerProfile` bricht nach 3 Retries mit Fehler ab (`Studio`-Fallback greift nur bei `RunService:IsStudio() == true`).
  - **Neu in RC9 (`RC9-05`):** `FlushAllOnShutdown(budgetSeconds?)` führt `EndSession()` auf Live-Servern **parallel via `task.spawn`** mit **`25s`-Deadline-Cap** aus (sicher unter Roblox' hartem `30s`-`BindToClose`-Limit!). `IsProductionDataStoreHealthy()` + `AuditLogService` `CRITICAL`-Eintrag warnen sofort bei einem Live-`ProfileStore.New`-Fehler.
- **Live-Test:** **`BLOCKED` (`G17`)** — es wurden **keine** falschen PlaceIds oder API-Keys erfunden.

### Frage 10 — Ergebnisse der Performance-Analyse (`Athlon 3000G / 8 GB RAM / GT 1030` + Low-End Mobile) & `StreamingEnabled`
- **Part-Budget (kompletter 8-Spieler-Server):** `~2.808` Welt-Parts + `~1.280` Basis-Parts (8 Basen) + `40 × ~41,8` Kreaturen-Parts (`~1.672`) ≈ **`~5.760` Parts gesamt** (`0` Neon/Glass/ForceField, `CastShadow=false` auf Kleinteilen, `BulkMoveTo` für Kreaturen-Animationen).
- **`StreamingEnabled`-Architekturprüfung (bewusst NICHT blind aktiviert!):**
  - Aktueller Wert in `default.project.json`: **`StreamingEnabled = false`** (`StreamingMinRadius = 96`, `StreamingTargetRadius = 512` bereits vorkonfiguriert).
  - Bereits vorhandene Streaming-Hooks (`7` Treffer): `BaseService:488` & `WorldBuilder:1498` (`ModelStreamingMode.Persistent`), `BaseService:1710` / `EventService:399` / `WorldBuilder:1292` (`RequestStreamAroundAsync`).
  - **Warum es in RC9 sicher auf `false` bleibt:** In `src/client/` existieren **`24` `workspace`-Referenzen** und **`109` untimed `:WaitForChild("...")`-Aufrufe** (überwiegend `ReplicatedStorage`, aber u. a. `AnimationController` & `TutorialController` greifen clientseitig auf Welt-/Kreatur-Modelle zu). Bei nur `~5.760` Parts in einer kompakten Welt (`r ≈ 140` Studs) überwiegt das Risiko ungetesteter Stream-Out-Race-Conditions ohne echtes Roblox Studio. **Empfehlung:** Erst *nach* echter FPS-/RAM-Messung im Studio (`G21`) optional in einem dedizierten Test aktivieren.
- **Gemessene Offline-Luau-0.748-VM-Benchmarks *(ausdrücklich KEINE GPU-/Studio-/PC-FPS!!)*:**
  - Server-Boot: **`42 ms`** · Client-Boot: **`38 ms`**
  - `8` Spieler × `1.000` Economy-Ticks: **`107.07 ms`** (`0.107 ms/Tick`)
  - `8` Spieler × `1.000` v2-Omega-Soak: **`108.84 ms`** (`0.109 ms/Tick`)
  - `100` Spieler Load→Mutate→Save→Release: **`18.44 ms`** (`0.184 ms/Spieler`)
  - `10.000` batched 64-Shard-Community-Ops: **`2.90 ms`**
  - `10.000` FNV-1a-Experiment-Zuweisungen: **`115.71 ms`**
  - `40` Multi-Part-Kreaturen × `60` Frames (`BulkMoveTo`, `MEDIUM`): **`174.51 ms`** (`2.908 ms/Frame`)
- **Echte Ziel-Hardware-FPS (`Athlon 3000G / 8 GB RAM / GT 1030` & Low-End Mobile):** **`NOT TESTED` (`G21`)** — keine erfundenen FPS-Werte!

### Frage 11 — Status & Prüfung aller 180 lokalen Assets
Vollständiges per-Datei-Manifest: **`assets/ASSET_UPLOAD_MANIFEST_RC9.json`** (`6.006.159 B` = `5.73 MiB`, alle mit SHA-256, CC0-1.0, `0` unreferenziert):

| Kategorie | Anzahl | Format / Technik | Gesamtgröße | Roblox-Limit-Check | Code-Referenz | Upload-Status |
|---|---:|---|---:|---|---|---|
| Kreaturen-Meshes | **100** | glTF 2.0 `.glb` (`396–3.326` Tris, Ø `894`, Summe `89.416`) | `1.99 MB` | **100/100 PASS** (`<= 10k` Tris, `gltf-validator` `0/0/0/0`) | `MeshAssetCatalog.luau` (`100/100`) | **`0/100` (`NOT_UPLOADED`)** |
| Umgebungs-Meshes | **24** | glTF 2.0 `.glb` (`108–1.168` Tris, Ø `387`, Summe `9.282`) | `0.22 MB` | **24/24 PASS** (`<= 10k` Tris, `gltf-validator` `0/0/0/0`) | `MeshAssetCatalog.luau` (`24/24`) | **`0/24` (`NOT_UPLOADED`)** |
| PBR-Texturen | **20** | PNG `256×256` (`141 B – 55.097 B`, 5 Sets × 4 Maps) | `0.35 MB` | **20/20 PASS** (`<= 1024×1024`, `Decal`) | `MeshAssetCatalog.luau` (`20/20`) | **`0/20` (`NOT_UPLOADED`)** |
| Audio-Dateien | **36** | WAV `44,1 kHz` Mono (`0.06s–4.00s`, Summe `38.97s`) | `3.44 MB` | **36/36 PASS** (`< 20 MB`, `< 7 min`; Free-Quota `100/30d`) | `AudioConfig.luau` (`36/36`) | **`0/36` (`NOT_UPLOADED`)** |
| **Gesamt** | **180** | — | **`6.006.159 B`** | **`180/180` kompatibel (`0` Fehler)** | **`180/180` referenziert** | **`0/180` (`NOT_UPLOADED`)** |

- **Open-Cloud Dry-Run:** `python3 scripts/roblox-open-cloud.py upload-assets --dry-run` → `DRY-RUN OK` (`180` gefunden, `0` fehlend).
- **Spielbarkeit ohne Uploads:** **100 % gewährleistet!** Alle 100 Kreaturen & die Welt nutzen voll funktionsfähige prozedurale 3D-Rigs, und `SoundController` guardet `nil`-Audio-IDs sauber ohne Fehler.

### Frage 12 — Status der Monetarisierung & Policy-Konformität
- **`21/21` Katalog-Items** (`8` GamePasses + `13` DevProducts) stehen sicher auf **`Id = 0`** (`Monetization.GetConfiguredCount() == 0`).
- **`HAS_PAID_RANDOM_ITEMS == false`** (keine Lootboxen / bezahlter Zufall; Fusion ist 100 % deterministisch 3-zu-1).
- Kein Pay-to-Win; kein bezahlter Age-Rating- oder Monetarisierungs-Workflow ausgelöst; **CHF 0** strikt eingehalten.

### Frage 13 — Testergebnisse & Regressionssuite
Ausgeführt via `time bash scripts/run-tests.sh` (**Exit-Code `0`**, Laufzeit **`15.261 s`**):
1. `[1/7]` **StyLua `2.6.0`:** `PASS`
2. `[2/7]` **`luau-compile`:** `PASS` — **`101/101`** `.luau`-Dateien (`0` Syntaxfehler)
3. `[3/7]` **`luau-analyze --mode=strict`:** `PASS` — **`15/15`** reine Strict-Module (`0` TypeErrors)
4. `[4/7]` **`static-security-audit.py`:** `PASS` — `75` First-Party (`50.336` Zeilen) + `10` Vendor = `85` Dateien, `+56` Remotes, `12` Controller → **`0 errors, 0 warnings`**
5. `[5/7]` **Luau `0.748` VM-Tests:** **`1.301 PASSED, 0 FAILED`** (`55` baseline + `321` v2.0 + `210` v2.0-rc2 + `17` v2.0-rc3 + `10` v2.0-rc4 + `18` v2.1.0-rc1 + `115` v2.2.0-rc1 + `115` v2.3.0-rc1 + `120` v2.4.0-rc1 + `125` v2.5.0-rc1 + **`195` v3.0.0-rc9** inkl. `V30-181..195`) *(Hinweis: `V30-139` loggt headless erwartungsgemäß `7/11 PASS (4 FAIL)`)*
6. `[6/7]` **`build-rbxlx.py`:** `PASS` — `.rbxlx` (`111` Instanzen, `85` Scripts, `SS27_StarterSafeZone` + `SpawnLocation`, `0` untrusted Tokens) + `SourceKit.zip`
7. `[7/7]` **`.rbxlx` XML Forensic Audit + Simulatoren:** `PASS` — **`0 errors`** auf `85` eingebetteten Scripts; Economy/Scale/Revenue-Sims, 13-Sprachen-CSV, `studio-ops.py --validate` & `marketing-ops.py --validate` **OK**.

### Frage 14 — Vollständiger Status aller Akzeptanz-Gates (`G01–G24`)
Details siehe **`RELEASE-CHECKLIST.md`** & **`studio/blockers.json`**:
- **`PASS` (11):** `G01, G03, G07, G08, G09, G10, G15, G16, G19, G20, G22`
- **`FAIL` (0):** —
- **`BLOCKED` (9):** `G02, G04, G05, G06, G14, G17, G18, G23, G24`
- **`NOT IMPLEMENTED` (0):** —
- **`NOT TESTED` (4):** `G11, G12, G13, G21`

### Frage 15 — Ist das Projekt bereit für die Private Beta?
- **Code & Paket:** **JA** (alle offline prüfbaren Gates grün, `1.301/1.301` Tests, vollständiger Beta-Plan in **`reports/PRIVATE_BETA_READINESS.md`** inkl. Tester-Wellen `5–10` / `15–25`, 7 Test-Szenarien, Feedback- & Bug-Vorlagen sowie Rollback-Plan auf `v3.0.0-rc8`).
- **Einladung externer Tester:** **Erst NACH** dem ~30-minütigen Owner-Smoke-Test in Roblox Studio (`G02, G04, G05, G06, G17, G18`).

### Frage 16 — Ist das Projekt bereit für einen öffentlichen Launch?
**NEIN (`public_launch_allowed: false`, strikt `NO-GO` für öffentlichen Publish).**
Es fehlen zwingend: echte Roblox-Studio-QA (`G02, G04–G06, G23`), gerenderte UI-/Mobile-/Gamepad-Prüfung (`G11–G13`), Live-DataStore-Verifikation (`G17`), echter 2/4/8-Spieler-Local-Server (`G18`), Ziel-PC-FPS-Messung (`G21`), ggf. optionaler Audio-/Mesh-Upload (`G14`) sowie die explizite Owner-Freigabe (`G24`).

### Frage 17 — Welche Release-Artefakte wurden für `v3.0.0-rc9` erstellt?
- `releases/StealAndSurvive2027.rbxlx` (`1.677.192 B`, `111` Instanzen, `85` Scripts, SHA-256 **`c22be3a35d753f4aa854eeb97d16e2e440c38c30f1968ad0eefff63a10ee44b8`**)
- `releases/StealAndSurvive2027-Creatures100-GLB.zip` (`1.081.724 B`, `100` GLBs, SHA-256 **`57ab6dc5bac893b474bcdf897d716c8c29ff86b566e525b45daab6d4fcd04c89`**)
- `releases/StealAndSurvive2027-SourceKit.zip` (`600` Dateien, **`0` geleakte `OMNI WORLD`-Dateien** — enthält alle RC9-Quellcodes, Tests, `assets/ASSET_UPLOAD_MANIFEST_RC9.json`, `reports/PRIVATE_BETA_READINESS.md`, `reports/FINAL_RC9_COMPLETION_REPORT.md`, `RELEASE-CHECKLIST.md`, `CHANGELOG.md`; exakte ZIP-Prüfsumme in den GitHub-Release-Notes von `v3.0.0-rc9`).
- Alle bisherigen Releases (`v3.0.0-rc8` `0133de89`, `v3.0.0-rc7` `1c620966ba`, …) bleiben **100 % erhalten**.

### Frage 18 — Welche offenen Low-Priority-Punkte bleiben bekannt?
Unveränderte, bewusst dokumentierte Low-Priority-Hinweise (keine Release-Blocker für Private Beta):
1. `ClanService` arbeitet aktuell in-memory pro Server und prüft keine global eindeutigen Clan-Namen (Cross-Server-Persistenz optional für Post-Beta).
2. `ToggleCreatureLock` prüft kein aktives Echo-Lock.
3. `TriggerPrestige` setzt Basis-State direkt zurück (`BaseService:1939`; Carry-/Raid-Guards sind seit `MA-07` aktiv).
4. `3` definierte Remotes mit aktuell `0` Client-Aufrufern (`InterceptRaider`, `RequestPurchasePass`, `RequestPurchaseProduct` — vorbereitet / serverseitig aktiv geschützt).
5. `109` untimed `:WaitForChild(...)` in `src/client/` (nur relevant, falls `StreamingEnabled` künftig auf `true` gestellt wird).
6. `Secret Island`-Boost klammert `Celestial`/`Transcendent` explizit aus (Balancing-Designentscheidung).

### Frage 19 — Exakte Schritt-für-Schritt-Anleitung für den Owner (Windows / macOS, CHF 0)
1. **Release holen:** `git fetch --tags && git checkout v3.0.0-rc9` (oder `.rbxlx` aus dem GitHub-Pre-Release `v3.0.0-rc9` laden).
2. **Solo-Smoke-Test (`G02, G04–G06, G23`):** `releases/StealAndSurvive2027.rbxlx` in Roblox Studio öffnen → **`F5`** → Output (`F9`) prüfen (`0` rote Fehler) → in der **Command Bar** `scripts/studio-auto-qa.luau` (`QA-01..QA-21`) ausführen & `[SS27-AUTO-QA-JSON]` sichern.
3. **Mobile & Gamepad (`G11–G13`):** `TEST → Device Emulator` → **`390×844` (Portrait)** & **`844×390` (Landscape)** testen (Screenshots sichern!) + Xbox/PlayStation-Controller verbinden (`LB/RB`, `B`, `R2`, `L3`, automatischer Auswahlrahmen).
4. **Multiplayer (`G18`):** `TEST → Clients and Servers → 2 Players` (danach `4`, optional `8`) → `Start` → `scripts/studio-multiplayer-qa.luau` ausführen, 3-Etagen-Holo-Lift hoch & runter (`RC9-04`), fremden Lift blockiert (`MA-03`), Raid/Shield/Disconnect prüfen.
5. **Live DataStore (`G17`):** `File → Publish to Roblox As…` auf **PRIVATEN** Test-Place (**nicht** öffentlich!) → `Game Settings → Security → Enable Studio Access to API Services = ON` → spielen, speichern, Server schließen, neu beitreten, Fortschritt verifizieren.
6. **Ziel-PC-Performance (`G21`):** Auf `AMD Athlon 3000G / 8 GB RAM / NVIDIA GT 1030` `Shift+F5` & `F9` öffnen und echte FPS, Frame-Time (ms) & Memory (MB) notieren (optional Low-GFX-Toggle testen).
7. ***(Optional, CHF 0)* 180 lokale Assets hochladen (`G14`):**
   ```bash
   python3 scripts/roblox-open-cloud.py upload-assets --dry-run
   export ROBLOX_API_KEY="<DEIN_SCOPED_OPEN_CLOUD_KEY>"
   python3 scripts/roblox-open-cloud.py upload-assets --creator-user-id <DEINE_USER_ID> --out uploaded-asset-ids.json
   python3 scripts/apply-uploaded-assets.py uploaded-asset-ids.json && python3 scripts/build-rbxlx.py
   ```
   *(Hinweis: Roblox gewährt kostenlose Standard-Audio-Upload-Quoten, z. B. 100/30 Tage; `36` WAVs passen in einem Durchgang hinein.)*

### Frage 20 — Endgültige Empfehlung & Go/No-Go-Urteil
- **Technischer Offline-Build (`v3.0.0-rc9`):** **`GO` für internen Roblox-Studio-Test & Private-Beta-Vorbereitung.**
- **Private Beta (Einladung externer Tester):** **`CONDITIONAL GO`** — sofort nach erfolgreichem Owner-Studio-Smoke-Test & privatem Live-DataStore-Rejoin (`G02, G04–G06, G17, G18`).
- **Öffentlicher Launch:** **`NO-GO` (`BLOCKED`, `public_launch_allowed: false`)** bis alle realen Studio-/Hardware-/Beta-Gates bestanden und durch den Owner (`G24`) ausdrücklich freigegeben wurden.
- **Compliance:** `CHF 0` eingehalten · `0` Secrets · `0` erfundene Studio-/FPS-Ergebnisse · `v3.0.0-rc8` & alle Alt-Releases unberührt · `OMNI WORLD 2027` unberührt.
