# RELEASE CHECKLIST — STEAL & SURVIVE 2027 (`v3.0.0-rc9`)

> **Letzte Aktualisierung:** `2026-12-04` (UTC) · **Branch:** `arena/b75b80b7-nate` · **Version:** `3.0.0-rc9` (Basis: `v3.0.0-rc8` / `0133de8928d681000a4419e2581adb6669bbb4dd`)
> **Budget:** `CHF 0` · **Studio verifiziert (dieser RC):** **`false` (`BLOCKED` — kein Roblox Studio in Linux-Sandbox)** · **Öffentlicher Launch erlaubt:** **`false`**

---

## Zusammenfassung der 24 Abnahme-Gates (`G01–G24`)

| Status | Anzahl | Gates |
|---|---:|---|
| **`PASS`** | **11** | `G01, G03, G07, G08, G09, G10, G15, G16, G19, G20, G22` |
| **`FAIL`** | **0** | — |
| **`BLOCKED`** | **9** | `G02, G04, G05, G06, G14, G17, G18, G23, G24` |
| **`NOT IMPLEMENTED`** | **0** | — |
| **`NOT TESTED`** | **4** | `G11, G12, G13, G21` |
| **Gesamt** | **24** | **Strikte Regel:** Kein Offline-VM-Test zählt als echter Roblox-Studio- oder Hardware-Nachweis! |

---

## Vollständige Gate-Matrix (`G01–G24`)

| Gate | Bereich | Status | Exakter Nachweis / Blocker (`v3.0.0-rc9`) |
|---|---|---|---|
| **G01** | Repo integrity | **`PASS`** | Sauberer Branch `arena/b75b80b7-nate`, `75` First-Party-`.luau` (`50.336` Zeilen) + `10` Vendor = `85` Dateien, `0` Secrets, `v3.0.0-rc8` & alle Alt-Releases unberührt, `OMNI WORLD` unberührt & ausgeschlossen. |
| **G02** | Project opens in Roblox Studio | **`BLOCKED`** | Linux `6.1.158+ x86_64` ohne GPU/DISPLAY/Wine/RobloxStudioBeta; `list_connector_tools("roblox") == unsupported`; `*.roblox.com` TLS EOF. Muss vom Owner auf Windows/macOS geöffnet werden (`releases/StealAndSurvive2027.rbxlx`). |
| **G03** | Luau compile & formatting | **`PASS`** | `scripts/run-tests.sh` [1/7–3/7]: `stylua 2.6.0` clean · `101/101` `luau-compile` (`0` Syntaxfehler) · `15/15` `luau-analyze --mode=strict` (`0` TypeErrors). |
| **G04** | Runtime errors (live Studio playtest) | **`BLOCKED`** | Offline-VM-Boot fehlerfrei (`42 ms` Server, `38 ms` Client, `0` GUI-/World-Property-Fehler), **aber** echter Roblox-Studio-F5-Playtest ist in dieser Sandbox technisch nicht ausführbar. |
| **G05** | Spawning (live physics & Studio) | **`BLOCKED`** | Offline 3D-Spatial-Audit bestätigt `LobbySpawn` `(0, 0.75, 34)` flächenbündig auf `NexusRing_1` (`topY = 0.50`, rotiert 90° um Z), `0` unanchored/zero-size/below-kill Parts. Echte Studio-Physikprüfung durch Owner erforderlich. |
| **G06** | Gameplay loop (live interactive) | **`BLOCKED`** | Kernloop in `1.301` VM-Tests abgedeckt; echtes interaktives Spielen in Roblox Studio durch Owner erforderlich. |
| **G07** | 100 creatures (catalog, 300 procedural models, 100 GLBs valid) | **`PASS`** | `100` Kreaturen (Packs 01–06), `300` prozedurale Modelle (`30–58`, Ø `41,8` Parts, `0` Fehler), **`124/124` GLBs** (100 Creature + 24 Env) per Khronos `gltf-validator` **`0 errors / 0 warnings / 0 infos / 0 hints`**, alle `<= 3.326` Tris (`< 10.000` Roblox-Limit). |
| **G08** | Collection (Codex, sort, lock, deploy, unequip) | **`PASS`** | Verifiziert durch `run_all.luau`, `run_v2*.luau` & `V30-156..180` (`MA-01` `SetInventorySort` repariert, `MA-07` Echo-Lock-Schutz beim Unequip). |
| **G09** | Ownership security (server authority, anti-dupe, echo lock) | **`PASS`** | Globaler UID-Ledger (`SecurityService`), server-autoritative Transfers, Raid-Distanz-Checks (`46` Studs, `MA-04`), Carry-/Prestige-Guards (`MA-07`), `0` Fehler im Security-Audit. |
| **G10** | 8 player bases (isolation, Holo-Lift, floors 1–3, overflow) | **`PASS`** | `8` Plots (`minCenterDist = 105.6` Studs), Holo-Lift-Zutrittsisolation (`MA-03`), **NEU in RC9 (`RC9-04`):** zweiseitiger Holo-Lift mit `DescendPad_2` & `DescendPad_3` (anchored, `0` Neon/Glass, `>= 14` Studs Abstand zu `JumpPad`, Tests `V30-192..193` PASS). |
| **G11** | UI visual layout (rendered Studio viewport) | **`NOT TESTED`** | **Offline-Geometrie-Audit in RC9 behoben (`RC9-01`):** `0` Overlaps, `0` Clips & `0` Roblox-Topbar-Kollisionen auf `5/5` Viewports (`390×844`, `844×390`, `768×1024`, `1280×720`, `1920×1080`; Tests `V30-181..187` PASS). Bleibt **`NOT TESTED`**, bis echte gerenderte Studio-Screenshots vorliegen! |
| **G12** | Mobile touch & narrow-screen verification | **`NOT TESTED`** | **Code & Offline-Layout in RC9 behoben (`RC9-01/02`):** `CarryPill` passt in `390px`, 5 Topbar-Chips passen in `366px`, `844×390` lässt `DynamicThumbstick` & `JumpButton` frei, `OpenTutGuideBtn`/`SkipTutBtn` `>= 36px` hoch (`V30-181..182, 186..187` PASS). Echter Mobile-Emulator & physisches Smartphone stehen noch aus! |
| **G13** | Gamepad controller verification | **`NOT TESTED`** | **Code & Offline-VM in RC9 behoben (`RC9-03`):** `GuiService.SelectedObject` Fokus auf **12/12** Panels & Tutorial, `LB/RB`-Tab-Wechsel auch bei fokussiertem UI-Button, `R2` Boss-Beam, `L3` Guide-Alternative (`V30-188..191` PASS). Echter Hardware-Controller im Studio steht noch aus! |
| **G14** | Audio/VFX (36 WAVs uploaded to Creator Hub & playback) | **`BLOCKED`** | `0/180` Assets hochgeladen (`apis.roblox.com` TLS EOF, kein `ROBLOX_API_KEY`). Alle `36` WAVs (`44,1 kHz`, Mono, `0.06s–4.00s`, `3.44 MB`) + `20` PNGs (`256×256`, `0.35 MB`) + `124` GLBs (`2.21 MB`) sind lokal valide & in `assets/ASSET_UPLOAD_MANIFEST_RC9.json` erfasst. **Spiel bleibt ohne Upload 100 % spielbar!** |
| **G15** | Economy integrity & CHF 0 / Id=0 monetization safety | **`PASS`** | `21/21` Katalog-Items (`8` GamePasses, `13` DevProducts) mit `Id = 0`, `HAS_PAID_RANDOM_ITEMS == false`, idempotentes `ProcessReceipt`, atomarer Rollback (`UnrecordProcessedReceipt`), `EconomyLedgerService` & `MathUtil.SafeAdd`. |
| **G16** | Raids, combat, boss co-op & fair opt-in PvP logic | **`PASS`** | Newcomer-Shield (`120s`), Gate-Breach, Vault-Heist (`<= 46` Studs), Intercept, Disconnect-Rückerstattung, Co-op Void Boss (`R2` Gamepad + Button + Floating Damage), opt-in PvP-Arena-Duelle verifiziert. |
| **G17** | Live production DataStore persistence | **`BLOCKED`** | **Code in RC9 gehärtet (`RC9-05`):** paralleler `BindToClose`-Flush mit `25s`-Budget (`FlushAllOnShutdown`) + `IsProductionDataStoreHealthy()` mit `CRITICAL`-Audit (`V30-194..195` PASS). Echter `ProfileStore`-Test gegen `PlaceId > 0` mit aktivierten API Services durch Owner erforderlich. |
| **G18** | Live 2/4/8-player Roblox Studio Local Server sync | **`BLOCKED`** | Offline-VM-Soaks (`8P × 1.000` Ticks, `100P` Load/Save/Release, `8P` Shutdown-Flush) PASS. Echter Roblox Studio Local Server (`2/4/8` Clients) muss auf Windows/macOS laufen (`scripts/studio-multiplayer-qa.luau`). |
| **G19** | Security audit (static + 41 rate-limited remotes + anti-exploit) | **`PASS`** | `static-security-audit.py`: `0 errors, 0 warnings` auf Source (`75+10` Dateien, `56` Remotes, `12` Controller) **und** `0 errors` auf gepackter `.rbxlx` XML (`85` Scripts). |
| **G20** | Automated regression test suite (`1,301` tests) | **`PASS`** | `scripts/run-tests.sh` (`15.261s`, `7/7` PASS): **`1.301 PASSED, 0 FAILED`** (`+15` neue RC9-Tests `V30-181..195`). |
| **G21** | Target hardware FPS (`Athlon 3000G / 8 GB RAM / GT 1030` & mobile) | **`NOT TESTED`** | Nur Offline-Luau-VM-Benchmarks vorhanden (ausdrücklich **keine** GPU-FPS!). Echte FPS-/Memory-Messung auf Ziel-PC & Low-End-Mobile erforderlich. `StreamingEnabled` bleibt bewusst `false` (sicher analysiert). |
| **G22** | Release package integrity (`.rbxlx` + `SourceKit` + `GLB zip`) | **`PASS`** | `.rbxlx` (`111` Instanzen, `85` Scripts, `0` untrusted Tokens) + `SourceKit.zip` (`0` geleakte `OMNI WORLD`-Dateien) + `Creatures100-GLB.zip`, SHA-256-verifiziert + über `codeload.github.com` nach Push geprüft. |
| **G23** | Actual Roblox Studio QA (F5 solo + Local Server + Auto-QA) | **`BLOCKED`** | `scripts/studio-auto-qa.luau` auf `QA-01..QA-21` erweitert (inkl. `MA-02`, `RC9-04`, `RC9-05`, Studio-Telemetrie). Ausführung im echten Roblox Studio durch Owner erforderlich. |
| **G24** | Owner explicit launch approval | **`BLOCKED`** | Öffentliche Freigabe bleibt ohne explizite Owner-Zustimmung und nach Bestehen von Private Beta gesperrt (`public_launch_allowed: false`). |
