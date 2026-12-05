# STEAL & SURVIVE 2027 — `RC9` Mobile Test Report

- **Version:** `v3.0.0-rc9` · **Testdatum (UTC):** `2026-12-04`
- **Zugehöriges Gate:** `G12` (**`NOT TESTED`**)
- **Umgebung:** Headless Linux `6.1.158+ x86_64` — **weder Roblox Studio Device Emulator noch physisches Smartphone verfügbar.**
- **Methode:** Offline-Geometrie- & Responsive-Layout-Audit (`HudController`, `PanelsController`, `ExpansionPanels`, `TutorialController`, `default.project.json` mit `ScreenOrientation="LandscapeSensor"`) + Regressionstests in `luau 0.748`.

---

## 1. Unterscheidung Emulator vs. echtes Smartphone

| Testklasse | Verfügbar in Sandbox? | Status | Hinweis |
|---|---|---|---|
| Offline-Layout-Arithmetik (`MockRoblox`) | Ja | **PASS (nur vorbereitend)** | Ersetzt **kein** echtes Rendering! |
| Roblox Studio Device Emulator (`390×844`, `844×390`) | Nein | **`NOT TESTED`** | Vom Owner auf Windows 11 via `TEST → Device Emulator` auszuführen |
| **Physisches Smartphone (iOS / Android)** | Nein | **`NOT TESTED`** | Muss explizit über Roblox-App im **privaten** Test-Place geprüft werden |

---

## 2. Geprüfte Mobile-Prüfpunkte (`Portrait 390×844` & `Landscape 844×390`)

| Bereich | Offline-Befund & Fix | Studio Emulator | Echtes Smartphone |
|---|---|---|---|
| Portrait `390×844` HUD & Topbar | `58 px` Topbar-Safe-Area (`RC9-01`); `ModalPanel` & `TutorialOverlay` jetzt **`366 px`** breit (`y=64`, statt engem `320 px`!) | `NOT TESTED` | `NOT TESTED` |
| Landscape `844×390` HUD & Topbar | Horizontales `QuickActionCluster` (`vh<=460`, `RC9-02`); `ModalPanel` & `TutorialOverlay` jetzt **`y=58 px`** (vorher `y=39/47 px` Topbar-Overlap!) | `NOT TESTED` | `NOT TESTED` |
| `PurchaseConfirmOverlay` (`ConfirmBox`) | **Bug `RC9-F4` gefixt:** vorher `420×238 px` fix (`-15/+15 px` Clipping auf `390×844`!), jetzt `0.92` Breite mit `Min=280 / Max=420` (`358.8 px` auf `390 px` Screen) | `NOT TESTED` | `NOT TESTED` |
| Touch-Zielgrössen | Tutorial-Buttons `>= 36 px` (`RC9-01`); `ConfirmBox`-Buttons `48 px` hoch; `CQA-08` prüft `>= 34 px` auf allen sichtbaren Buttons | `NOT TESTED` | `NOT TESTED` |
| Virtueller Thumbstick (unten links) | `CQA-09` prüft reale `150×150 px`-Freizone auf `844×390` | `NOT TESTED` | `NOT TESTED` |
| Jump-Button (unten rechts) | `CQA-09` prüft reale `140×140 px`-Freizone auf `844×390` | `NOT TESTED` | `NOT TESTED` |
| Touch-Kamera & Zoom | `CameraMinZoomDistance=7`, `CameraMaxZoomDistance=38` in `default.project.json` | `NOT TESTED` | `NOT TESTED` |
| Interaktionen (`ProximityPrompt` Tap) | Standard-Roblox-Touch-Prompts aktiv | `NOT TESTED` | `NOT TESTED` |
| Quick Actions / Inventory / Shop | Alle 12 Modals im VM-Test fehlerfrei, ScrollFrames vorhanden | `NOT TESTED` | `NOT TESTED` |
| Respawn auf Mobile | `ResetOnSpawn=false`, `ApplyComfortFraming` on `CharacterAdded` | `NOT TESTED` | `NOT TESTED` |

> **Hinweis zu `ScreenOrientation`:** `default.project.json` setzt `StarterGui.ScreenOrientation = "LandscapeSensor"`. Auf echten Smartphones startet das Spiel primär im Querformat; Portrait `390×844` ist dennoch durch `ApplyResponsiveLayout()` abgesichert (z. B. Emulator, Split-Screen, Orientierungswechsel).

---

## 3. Durchgeführte Tests & reale Ergebnisse

- **Offline ausgeführt:** `V30-198` (`ConfirmBox` passt in `390 px`), `V30-200` (`ModalPanel` & `TutorialOverlay` `y >= 58 px` auf `844×390` und `366 px` Breite auf `390×844`), eingebettet in `scripts/run-tests.sh` (`1,307/1,307 PASS`).
- **Im Device Emulator / auf echtem Handy ausgeführt:** **Keine (`0`).**

## 4. Screenshots & Logs

- **Keine vorhanden** (headless Sandbox).
- **Ziel-Logs auf Windows 11:** `windows-rc9-qa-kit/results/client-qa-390x844.txt` und `windows-rc9-qa-kit/results/client-qa-844x390.txt`.

## 5. Gefundene Bugs & angewendete Fixes

- **`RC9-F4` (HIGH — gefixt):**
  - `src/client/Controllers/ExpansionPanels.luau`: `ConfirmBox` responsive `UDim2.new(0.92, 0, 0, 238)` + `UISizeConstraint(280..420)` + `UIScale`-Pop-Animation (verhindert Überschreiben von `Size` durch Spring-Tween!).
  - `src/client/Controllers/PanelsController.luau`: `PanelsController.ApplyResponsiveLayout(vw, vh)` + `CurrentCamera:GetPropertyChangedSignal("ViewportSize")`-Listener.
  - `src/client/Controllers/TutorialController.luau`: `TutorialController.ApplyResponsiveLayout(vw, vh)` + `ViewportSize`-Listener.

## 6. Offene Punkte (Windows 11)

1. In Roblox Studio `TEST → Device Emulator` aktivieren.
2. iPhone-Portrait (`390×844`) & Landscape (`844×390`) wählen → `Play (F5)` → Client Command Bar → `studio-visual-mobile-gamepad-qa.luau` ausführen und Outputs speichern.
3. Optional für echten Gerätetest: Privaten Test-Place über Roblox-App auf physischem Smartphone öffnen, Touch-Steuerung/Thumbstick/Kamera/Shop/Respawn testen und in `results/manual-checks.json` dokumentieren.
