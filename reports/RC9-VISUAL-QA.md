# STEAL & SURVIVE 2027 — `RC9` Visual QA Report

- **Version:** `v3.0.0-rc9` · **Testdatum (UTC):** `2026-12-04`
- **Zugehörige Gates:** `G11` (**`NOT TESTED`**), `G02/G04/G05/G06/G23` (**`BLOCKED`**), `G14` (**`BLOCKED`**)
- **Umgebung:** Headless Linux `6.1.158+ x86_64` (kein `/dev/dri`, kein `DISPLAY`, kein Roblox Studio). Ziel-PC: Windows 11 · AMD Athlon 3000G · 8 GB DDR4 · NVIDIA GT 1030.
- **Methode:** Offline-Inspektion (`PanelsController`, `ExpansionPanels`, `TutorialController`, `HudController`, `BaseService`, `WorldBuilder`, `default.project.json`, `124/124` GLBs) + Erstellung des echten Client-Studio-Prüfskripts `scripts/studio-visual-mobile-gamepad-qa.luau`. **Kein echtes Studio-Rendering ausgeführt.**

---

## 1. Status-Matrix aller 18 Visual-QA-Bereiche

| # | Visueller Prüfbereich | Offline-Code/Struktur | Echter Studio-Render | Status | Windows-Prüfpunkt |
|---:|---|---|---|---|---|
| 1 | Spawn & Starter-Safe-Zone | `WorldBuilder` + embedded `SS27_StarterSafeZone` + `SpawnLocation` OK (`ClockTime=14.0`, `ShadowMap`, `GlobalShadows=true`) | Nicht gerendert | **`NOT TESTED`** | `CQA-11`, `QA-01..03`, kein Void-Fall |
| 2 | Haupt-HUD (`TopResourceBar` + 5 Chips) | 5 Chips als direkte Kinder, `HudVersion="rc3.1"`, `58 px` Topbar-Safe-Area | Nicht gerendert | **`NOT TESTED`** | `CQA-02..07` (`AbsolutePosition`, `TextFits`) |
| 3 | Ressourcen-Anzeigen (Energy/Shards/Income/Shield/Vault) | Schema & Formatierung im VM-Test grün | Nicht gerendert | **`NOT TESTED`** | Lesbarkeit & Überlauf bei grossen Zahlen (`100K`, `1.2M`) |
| 4 | Spieler-Basis (8 Plots, Floor 1–3, Dome-Shield) | `WorldBuilder` 8 Plot-Anker, `BaseService` Floor 1–3 (`+97` Parts pro leerer Basis) | Nicht gerendert | **`NOT TESTED`** | Z-Fighting, Tür-Ausrichtung, Schild-Transparenz |
| 5 | **Holo-Lift (2-Wege)** | `DescendPad_2` / `DescendPad_3` (`RC9-04`) im Code & VM verifiziert | Nicht gerendert | **`NOT TESTED`** | Etage 1→2→3 **und** 3→2→1 live testen |
| 6 | Jump-Pad / Biome-Übergänge | `WorldBuilder` 4 Biome + Secret Island + Nexus-Ringe (`NexusRing_1` geprüft) | Nicht gerendert | **`NOT TESTED`** | Physikalische Sprunghöhe & Landung |
| 7 | Pedestals / Creature-Slots | Deploy/Unequip/Overflow-Logik im VM-Test grün | Nicht gerendert | **`NOT TESTED`** | Kreaturen-Skalierung & Bodenkontakt auf Pedestals |
| 8 | Shop (`Fair Cosmetic Shop`) | `21/21` IDs = `0`, Confirm-Modal responsive (`RC9-F4`) | Nicht gerendert | **`NOT TESTED`** | Keine abgeschnittenen Preise/Buttons, `Cancel` & `Proceed` gleichwertig |
| 9 | Inventory & Vault Manager | Rendert sauber im VM-Test (`RC9-F1` Fokus-Fix) | Nicht gerendert | **`NOT TESTED`** | Scrollbar, Sortierung, Lock-Icon |
| 10 | Carry-System (`CarryPill` + getragene Kreatur) | `CarryPill` vorhanden, Drop bei `Humanoid.Died` verifiziert | Nicht gerendert | **`NOT TESTED`** | `CQA-05` Breite, Kreatur blockiert Kamera nicht |
| 11 | Wilde Kreaturen / 100 Spezies | `100` GLBs (`gltf-validator` `0/0/0/0`), `300` prozedurale Modelle in VM | Nicht gerendert | **`NOT TESTED`** | Material, Kontrast, Namensschilder (0/180 Creator-Hub-Assets hochgeladen — prozeduraler Fallback aktiv) |
| 12 | Co-op Void Boss & Gegner | Boss-Logik & `ButtonR2`-Angriff im VM-Test grün | Nicht gerendert | **`NOT TESTED`** | Boss-HP-Bar, VFX-Lesbarkeit, Hit-Feedback |
| 13 | Tutorial (`TutorialOverlay` + 3D-Pfeil) | `RC9-F1` Nil-Guard & Fokus-Fix, `RC9-F4` responsive Topbar-Clearance | Nicht gerendert | **`NOT TESTED`** | Alle 3 Tabs (`Steps`/`Controls`/`Systems`), 3D-Guide-Pfeil |
| 14 | Alle 12 Modal-Menüs | **`12/12`** Schema verifiziert (`13 LANGUAGES` gefixt in `RC9-F3`) | Nicht gerendert | **`NOT TESTED`** | Öffnen, Scrollen, Schliessen ohne Überlappung |
| 15 | Interaktionen (`ProximityPrompt` / Base / Vault) | Server-Authority & 46-Stud-Vault-Distanz geprüft | Nicht gerendert | **`NOT TESTED`** | Prompt-Auslösung, Sichtbarkeit, Abstände |
| 16 | Mobile-HUD | Siehe `reports/RC9-MOBILE-TEST-REPORT.md` | Nicht gerendert | **`NOT TESTED`** | Emulator `390×844` & `844×390` |
| 17 | Respawn-Verhalten | `SS27_HUD.ResetOnSpawn=false`, `Humanoid.Died` räumt Raid-Loot & Carry auf, `Y < -2` Rescue (`0.45 s`), `CameraController.ApplyComfortFraming` | Nicht gerendert | **`NOT TESTED`** | Reset Character (`ESC → R`), HUD bleibt, Kamera ruhig, kein Carry-Geist |
| 18 | Runden-/Event-/Boss-Ende | Event-Lifecycle (`30` Events) & Boss-Reward-Distribution im VM-Test grün | Nicht gerendert | **`NOT TESTED`** | Sieges-/Abschluss-Banner verschwindet sauber |

---

## 2. Durchgeführte Tests & reale Ergebnisse

- **Offline ausgeführt:** `scripts/run-tests.sh` (`1,307/1,307 PASS`), `build-rbxlx.py` (`1,686,275 B`, `85` Skripte, `0` Fehler), GLB-Validierung (`124/124` `0/0/0/0` aus RC9-Manifest `assets/ASSET_UPLOAD_MANIFEST_RC9.json`).
- **Im echten Roblox Studio ausgeführt:** **Keine (`0`).**

## 3. Screenshots & Logs

- **Screenshots:** **Keine vorhanden** (headless Sandbox). Auf Windows 11 bitte Screenshots unter `windows-rc9-qa-kit/results/screenshots/` ablegen (`spawn-1080p.png`, `hud-base.png`, `holo-lift.png`, `shop-confirm.png`, `mobile-390x844.png`, `mobile-844x390.png`, `boss.png`).
- **Automatisches Client-Skript bereit:** `scripts/studio-visual-mobile-gamepad-qa.luau` prüft `CQA-01..CQA-12` gegen echte `AbsolutePosition`/`AbsoluteSize`/`TextFits`/`GetGuiInset()`.

## 4. Gefundene Bugs & angewendete Fixes

- **`RC9-F3` (LOW — gefixt):** `PanelsController.luau:1472` zeigte `"12 LANGUAGES"` statt `"13 LANGUAGES"`. Verifiziert durch `V30-199`.
- **`RC9-F4` (HIGH — gefixt):** `ConfirmBox` (`420 px` fix) schnitt auf `390×844` ab; `ModalPanel` & `TutorialOverlay` überlappten auf `844×390` die Roblox-Topbar (`y < 58 px`). Umstellung auf `ApplyResponsiveLayout(vw, vh)` + `UISizeConstraint` (`V30-198`, `V30-200`).
- **Hinweis Audio/Texturen (`G14 BLOCKED`):** `0/180` Assets auf Roblox Creator Hub hochgeladen (`assets/ASSET_UPLOAD_MANIFEST_RC9.json`); Spiel nutzt offline/lokal den prozeduralen 3D-Fallback und sichere Nil-Audio-Guards (`CHF 0`).

## 5. Offene Punkte

1. `releases/StealAndSurvive2027.rbxlx` in Roblox Studio öffnen (`Run-RC9-Studio-QA.ps1` → `[O]`).
2. `Play (F5)` → Client Command Bar → Taste `[2]` (`studio-visual-mobile-gamepad-qa.luau`) → speichern als `results/client-qa-desktop.txt`.
3. Alle 18 visuellen Punkte manuell sichten und Screenshots ablegen.
