# STEAL & SURVIVE 2027 — `RC9` Real-World Test Report (Master)

- **Version:** `v3.0.0-rc9` *(kein `RC10`-Versionsbump — RC9 bleibt aktuelle Basis bis echte Studio-/Hardware-Tests abgeschlossen sind)*
- **Branch:** `arena/b75b80b7-nate` (RC9-Tag-Basis: `af341e5ee3f813ecc9b0593dfa2d8d0a648432a0`)
- **Testdatum (UTC):** `2026-12-04`
- **Kosten / Monetarisierung:** `CHF 0` · `21/21` Monetarisierungs-IDs bleiben `0` · **Public Release GESPERRT (`public_launch_allowed: false`)**
- **Fremdprojekte:** `0` Änderungen an `OMNI WORLD 2027` (`omni_leaks=0`)

---

## 1. Testumgebung & Roblox-Studio-Verfügbarkeit (`BLOCKED`)

| Merkmal | Ist-Zustand in dieser Sandbox | Ziel-Umgebung (Owner-PC) |
|---|---|---|
| Betriebssystem | Linux `6.1.158+ x86_64` (headless container) | Windows 11 |
| CPU / RAM | 2 vCPU · 3.8 GiB RAM | AMD Athlon 3000G (2C/4T) · 8 GB DDR4 |
| GPU / Display | Kein `/dev/dri`, `DISPLAY=UNSET` | NVIDIA GeForce GT 1030 (+ Vega iGPU) |
| Speicher | Container-FS | NVMe SSD |
| Roblox Studio | **NICHT installiert** (kein `RobloxStudioBeta(.exe)`, kein `wine`/`vinegar`/`sober`, kein WSL/Docker/QEMU) | Lokal zu starten via `windows-rc9-qa-kit/Run-RC9-Studio-QA.ps1` |
| Offizielle Integrationen | `list_connector_tools("roblox")` → **`unsupported`**; `0` verbundene Apps | — |
| Remote-Windows-Host | Kein `~/.ssh`, `/mnt` leer, keine Roblox/Windows-Env-Vars | — |
| Roblox-Endpunkte | TLS EOF (Sandbox-Allowlist erlaubt nur GitHub/npm/PyPI) | Direkter Zugriff auf `create.roblox.com` / Studio API Services |
| Lokale Offline-Tools | `luau 0.748`, `luau-compile`, `luau-analyze`, `stylua 2.6.0`, `python3`, `gltf-validator` | PowerShell 5.1+, Python 3 (optional für Auto-Parser) |

> **Ehrliches Fazit zur Umgebung:** In dieser Sandbox konnte **kein einziger echter Roblox-Studio-Test**, **kein Device-Emulator-Test**, **kein physischer Gamepad-/Smartphone-Test**, **kein Live-Local-Server (2/4/8P)**, **kein Live-DataStore-Test** und **keine echte Windows-11/GT-1030-FPS-Messung** ausgeführt werden. Alle entsprechenden Gates bleiben strikt **`BLOCKED`** bzw. **`NOT TESTED`**.

---

## 2. Methode

1. **Verifikation der realen Umgebung** (Connector-Check, OS/GPU/Display/Binary-Probe, Netzwerk-Probe auf Roblox-APIs).
2. **Tiefes Offline-Code- & Luau-VM-Audit** (`luau 0.748` + `tests/MockRoblox.luau`): alle 12 UI-Panels, Gamepad-Fokus-Verhalten bei laufenden Server-Snapshot-Ticks, `ModalBackdrop`, `PurchaseConfirmOverlay`, responsive Safe-Area (`390×844` / `844×390` / `1280×720` / `1920×1080`), `DataService` ↔ `ProfileStore` API-Vertrag, `Humanoid.Died` Respawn-Sicherheit, 1/2/4/8-Spieler-VM-Isolation.
3. **Minimale, sichere Bugfixes** für alle tatsächlich gefundenen Fehler (`RC9-F1..RC9-F4`) + **6 neue Regressionstests** (`V30-196..201`).
4. **Vollständige lokale Verifikationspipeline** (`scripts/run-tests.sh`, 7/7 Stufen) + Neuaufbau von `releases/StealAndSurvive2027.rbxlx` & XML-Sicherheitsaudit.
5. **Erstellung des schlüsselfertigen Windows-11-Testpakets** (`windows-rc9-qa-kit/` + `releases/StealAndSurvive2027-RC9-Windows-TestKit.zip`) inkl. 3 neuer Studio-QA-Luau-Skripte und automatischem Log-Parser (`scripts/import-studio-results.py`).

---

## 3. Durchgeführte Tests & reale Ergebnisse (NUR Offline / Pre-Flight!)

| Stufe / Suite | Methode | Ergebnis | Hinweis |
|---|---|---|---|
| `[1/7]` StyLua `2.6.0` | Offline Formatcheck | **PASS** (`0` Abweichungen) | Alle `.luau`-Dateien sauber |
| `[2/7]` `luau-compile` | Offline Bytecode-Compile | **PASS** (`104/104`, `0` Syntaxfehler) | Inkl. 3 neuer Studio-QA-Skripte |
| `[3/7]` `luau-analyze --mode=strict` | Offline Typprüfung | **PASS** (`15/15`, `0` TypeErrors) | Pure standalone Strict-Module |
| `[4/7]` `static-security-audit.py` | Offline Sicherheits-Audit | **PASS** (`0` Errors, `0` Warnings) | `75` First-Party (`50,649` LOC) + `10` Vendor |
| `[5/7]` Luau `0.748` VM Suites | Offline VM + `MockRoblox` | **PASS** (**`1,307 / 1,307`**, `0` FAILED) | `+6` neue Tests (`V30-196..201`); Dauer `15.320 s` |
| `[6/7]` `build-rbxlx.py` & XML-Audit | Offline Packaging | **PASS** (`85` embedded scripts, `0` Errors) | `1,686,275 B`, `111` Instanzen, `0` untrusted tokens |
| `[7/7]` Sims / CSV / Ops-State | Offline Validierung | **PASS** | Economy/Scale/Revenue, 13-Lang CSV, `studio-ops`, `marketing-ops` |
| `import-studio-results.py` | Offline Self-Test (Temp-Fixture) | **PASS** | Parst alle 4 Studio-JSON-Streams korrekt |
| **Echte Roblox-Studio-Tests** | **Real-World Studio / Hardware** | **`BLOCKED` / `NOT TESTED`** | **0 von 9** `BLOCKED`- & **0 von 4** `NOT TESTED`-Gates in Studio ausgeführt |

### Verifizierte Release-Artefakte (nach `RC9-F1..RC9-F4`-Fix, `v3.0.0-rc9`)

| Datei | Grösse (Bytes) | SHA-256 | Status |
|---|---:|---|---|
| `releases/StealAndSurvive2027.rbxlx` | `1,686,275` | `2eec23de51d7496dcab23ecaff445235515365f8d9f3f2ab1e7d4fb0c40bc0ee` | Neu gebaut inkl. `RC9-F1..F4`, `0` Audit-Fehler |
| `releases/StealAndSurvive2027-RC9-Windows-TestKit.zip` | `26,483` | `52bb91ebd9136342367a6a6ea88e51d919ded3e464bcc817175c575cde4828f8` | 11 Dateien, Windows-11-Komplettpaket |
| `releases/StealAndSurvive2027-Creatures100-GLB.zip` | `1,081,724` | `57ab6dc5bac893b474bcdf897d16c8c29ff86b566e525b45daab6d4fcd04c89` | 100 GLBs (`gltf-validator` `0/0/0/0`) |
| `releases/StealAndSurvive2027-SourceKit.zip` | Aktualisiert nach Report-Export | *(siehe finalen Commit / Summary)* | `omni_leaks=0` |

---

## 4. Screenshots & Logs

- **Echte Studio-Screenshots:** **Keine vorhanden** (headless Linux-Sandbox ohne Roblox Studio / GPU).
- **Echte Studio-Output-Logs:** **Keine vorhanden** — Zielordner auf Windows 11 ist `windows-rc9-qa-kit/results/`.
- **Offline-Testlog-Beweis:** `scripts/run-tests.sh` lief sauber durch (`15.320 s`, `1,307 PASSED, 0 FAILED`, Exit-Code `0`).

---

## 5. Gefundene Bugs & angewendete Fixes (`RC9-F1` .. `RC9-F4`)

| ID | Schwere | Root Cause | Minimaler Fix | Regressionstest | Ergebnis (Offline VM) |
|---|---|---|---|---|---|
| **`RC9-F1`** | **HIGH** | `PanelsController.Refresh()` (`clearContent()`) und `TutorialController.Refresh()` (`clearScroll()`) zerstörten bei jedem Live-Server-Snapshot-Tick das aktive `GuiService.SelectedObject` (**`7/7`** getestete Panels + Tutorial verloren Controller-Fokus!). | Fokus-Name/-Text vor Rebuild sichern (Parent-Walk, kompatibel mit echtem Roblox & `MockRoblox`) und nach Rebuild auf passenden Button bzw. ersten sichtbaren Button wiederherstellen. Plus Nil-Guard `if not localPlayer` in `TutorialController.Update3DGuide()` (`L420`). | `V30-196`, `V30-197` | **FIXED** (`9/9` Body-Panels behalten Fokus über Live-Ticks) |
| **`RC9-F2`** | **HIGH** | `ModalBackdrop` (`TextButton`, `PanelsController.luau`) liess `Selectable` auf Roblox-Default `true` (Gamepad konnte versehentlich Backdrop auswählen & Menü schliessen). `ExpansionPanels.ShowPurchaseConfirm()` setzte/restaurierte keinen Gamepad-Fokus. | `backdrop.Selectable = false`; `CloseConfirmModal()` stellt Eltern-Panel-Fokus wieder her; `ShowPurchaseConfirm()` fokussiert standardmässig **`BtnConfirmCancel`** (kein Dark Pattern) und restauriert beim Schliessen `prevSelected`. | `V30-198` | **FIXED** (Offline VM; **echter Controller-Test noch offen!**) |
| **`RC9-F3`** | **LOW** | `PanelsController.luau:1472` zeigte `"♿ ACCESSIBILITY & 12 LANGUAGES"`, obwohl `Localization.SupportedOrder` **13** Sprachen enthält (`en,de,fr,es,pt,it,tr,pl,sq,ar,ja,ko,id`). | Titel auf `"♿ ACCESSIBILITY & 13 LANGUAGES"` korrigiert. | `V30-199` | **FIXED** |
| **`RC9-F4`** | **HIGH** | `ConfirmBox` hatte feste `420×238` px (schnitt `-15/+15 px` auf `390×844` Portrait ab). `ModalPanel` (`0.70×0.74`) und `TutorialOverlay` (`0.76×0.78`) nutzten auf `390×844` nur `320 px` Breite und überlappten auf `844×390` Landscape die `56–58 px` Roblox-Topbar (`y=39..343` / `y=47..336`). | `ConfirmBox` auf `UDim2.new(0.92, 0, 0, 238)` + `UISizeConstraint(280..420)` mit `UIScale`-Animation umgestellt. `ApplyResponsiveLayout(vw, vh)` + `ViewportSize`-Listener in `PanelsController` & `TutorialController` (`366 px` Breite auf `390×844`, `y >= 58 px` auf `844×390`, Desktop unverändert). | `V30-198`, `V30-200` | **FIXED** (Offline-Geometrie; **echter Studio-Render noch offen!**) |

---

## 6. Offene Punkte & verknüpfte Einzelberichte

Alle 9 Pflichtberichte dieser Runde:
1. `reports/RC9-REAL-WORLD-TEST-REPORT.md` *(dieser Masterbericht)*
2. `reports/RC9-VISUAL-QA.md` — Gate `G11` (`NOT TESTED`)
3. `reports/RC9-MOBILE-TEST-REPORT.md` — Gate `G12` (`NOT TESTED`)
4. `reports/RC9-GAMEPAD-TEST-REPORT.md` — Gate `G13` (`NOT TESTED`)
5. `reports/RC9-MULTIPLAYER-TEST-REPORT.md` — Gate `G18` (`BLOCKED`)
6. `reports/RC9-DATASTORE-TEST-REPORT.md` — Gate `G17` (`BLOCKED`)
7. `reports/RC9-HARDWARE-PERFORMANCE-REPORT.md` — Gate `G21` (`NOT TESTED`)
8. `reports/RC9-PRIVATE-BETA-READINESS.md` — Status: **`NOT READY FOR PRIVATE BETA`** (bis Studio-/Hardware-Gates grün)
9. `reports/RC9-FINAL-GATE-STATUS.md` — Vollständige Matrix `G01–G24` (**`11 PASS · 0 FAIL · 9 BLOCKED · 4 NOT TESTED`**)

**Nächster Schritt:** Owner führt auf Windows 11 `windows-rc9-qa-kit/Run-RC9-Studio-QA.ps1` aus (Anleitung: `windows-rc9-qa-kit/START-HERE-DE.md`, ca. 25–35 Min.) und liefert `windows-rc9-qa-kit/results/PARSED-SUMMARY.md` + Screenshots zurück.
