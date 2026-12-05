# STEAL & SURVIVE 2027 — `RC9` Gamepad Test Report

- **Version:** `v3.0.0-rc9` · **Testdatum (UTC):** `2026-12-04`
- **Zugehöriges Gate:** `G13` (**`NOT TESTED`**)
- **Umgebung:** Headless Linux `6.1.158+ x86_64` — **kein physischer Controller und kein Studio-Gamepad-Emulator angeschlossen.**
- **Methode:** Offline-Controller-Fokus-Simulation in `luau 0.748` (`UserInputService.GamepadEnabled = true`, `GuiService.SelectedObject` über Live-Server-Snapshot-Ticks) + Code-Audit von `InputController`, `PanelsController`, `ExpansionPanels`, `TutorialController`, `init.client.luau`.

---

## 1. Unterscheidung Offline-VM vs. Emulator vs. Hardware-Controller

| Testklasse | Ausgeführt? | Status | Hinweis |
|---|---|---|---|
| Offline Luau VM (`MockRoblox` `GamepadEnabled=true`) | **Ja** | **PASS (nur vorbereitend — hat 2 echte HIGH-Bugs gefunden & verifiziert!)** | Kein echter Engine-Navigationsgraph (`NextSelection*`) |
| Roblox Studio Controller-Emulator | Nein | **`NOT TESTED`** | Erfordert Roblox Studio auf Windows 11 |
| Physischer Gamepad-Controller (Xbox / DualSense / USB) | Nein | **`NOT TESTED`** | Muss explizit auf Windows 11 geprüft & als Hardware-Test vermerkt werden |

---

## 2. Geprüfte Gamepad-Funktionen

| Funktion / Binding | Code-Verifikation | Offline VM | Studio / Hardware |
|---|---|---|---|
| Fokus beim Öffnen aller 12 Panels | `setGamepadFocus(container)` (`RC9-03`) | **PASS** (`12/12`) | `NOT TESTED` |
| **Fokus-Erhalt über Live-Server-Ticks** | **`RC9-F1` Fix** (`PanelsController.Refresh()`) | **PASS (`9/9` Body-Panels; vorher `0/7`!)** | `NOT TESTED` |
| **Tutorial-Fokus-Erhalt bei `Refresh()`** | **`RC9-F1` Fix** (`TutorialController.Refresh()`) | **PASS (vorher `false`!)** | `NOT TESTED` |
| **`ModalBackdrop` nicht selektierbar** | **`RC9-F2` Fix** (`backdrop.Selectable = false`) | **PASS** (`CQA-10` prüft auch live) | `NOT TESTED` |
| **`PurchaseConfirmOverlay` Fokus & Restore** | **`RC9-F2` Fix** (fokussiert `BtnConfirmCancel`, restauriert Eltern-Fokus) | **PASS** (`V30-198`) | `NOT TESTED` |
| `LB` / `RB` (`ButtonL1` / `ButtonR1`) Tab-Wechsel | Verdrahtet in `InputController.luau` (`RC9-03`) | Code-geprüft | `NOT TESTED` |
| `ButtonR2` Co-op Boss-Angriff | Verdrahtet in `InputController.luau` + `init.client.luau` (`OnAttackBoss`) | Code-geprüft | `NOT TESTED` |
| `ButtonL3` Tutorial öffnen/schliessen | Verdrahtet in `InputController.luau` (`RC9-03`) | Code-geprüft | `NOT TESTED` |
| `ButtonB` Cancel / Back / Modal schliessen | Schliesst Confirm-Modal vor Panel (`CloseConfirmModal` stellt Fokus her) | Code-geprüft | `NOT TESTED` |
| D-Pad / Stick-Navigation innerhalb ScrollingFrames | Roblox Auto-Selection (keine harte Fokus-Falle mehr auf Backdrop) | Nicht simulierbar | `NOT TESTED` |
| Respawn mit aktivem Controller | `ResetOnSpawn=false`, kein Focus-Crash im Code | Code-geprüft | `NOT TESTED` |

---

## 3. Durchgeführte Tests & reale Ergebnisse (HIGH-IMPACT BUGS GEFUNDEN!)

- **Vor dem Fix (Turn-8-Offline-Audit):**
  - `FOCUS_DROPPED_ON_TICK_REFRESH = 7/7` (`Inventory`, `Crafting`, `Clans`, `Pvp`, `Shop`, `Accessibility`, `Settings` zerstörten `GuiService.SelectedObject` beim nächsten Einkommens-Snapshot!).
  - `TUT_FOCUS_ALIVE_AFTER_REFRESH = false`.
  - `MODAL_BACKDROP_SELECTABLE = nil` (Roblox-Default `true` → Fokus-Falle!).
  - `ShowPurchaseConfirm()` liess Fokus hinter dem dunklen Confirm-Overlay stehen!
- **Nach dem Fix (`RC9-F1`, `RC9-F2`):**
  - **`FOCUS_SURVIVED = 9/9` (`100%`)** über alle Panels mit Body-Buttons beim Live-Snapshot-Refresh!
  - **`V30-196` (`PanelsController`), `V30-197` (`TutorialController` + nil `LocalPlayer`), `V30-198` (`ModalBackdrop` + `ConfirmModal` Cancel-Fokus):** alle **PASS** im Gesamtlauf (`1,307/1,307`).
- **Im echten Roblox Studio / mit echtem Controller ausgeführt:** **Keine (`0`).**

## 4. Screenshots & Logs

- **Keine vorhanden** (headless Sandbox). Bitte reale Beobachtungen in `windows-rc9-qa-kit/results/manual-checks.json` unter `"gamepad"` eintragen (inkl. `controllerModel`).

## 5. Gefundene Bugs & angewendete Fixes

- **`RC9-F1` (HIGH):** Fokus-Save/Restore per Parent-Walk in `PanelsController.Refresh()` und `TutorialController.Refresh()` + `if not localPlayer` Nil-Guard in `TutorialController.Update3DGuide()`.
- **`RC9-F2` (HIGH):** `backdrop.Selectable = false` + Fokus-Restore in `PanelsController.CloseConfirmModal()` + automatischer Fokus auf `BtnConfirmCancel` und Restore von `prevSelected` in `ExpansionPanels.ShowPurchaseConfirm()`.

## 6. Offene Punkte (Windows 11)

1. Echten Controller (Xbox/PlayStation/USB) anschliessen oder Studio-Controller-Emulation aktivieren und klar trennen, was getestet wurde!
2. In `Play (F5)` ein Panel (z. B. `Inventory` oder `Shop`) öffnen, einen Button im Body anwählen und **5–10 Sekunden auf Live-Einkommens-Ticks warten** → bestätigen, dass der blaue Fokus-Rahmen stehen bleibt!
3. `LB`/`RB`, `ButtonR2` (Boss), `ButtonL3` (Tutorial), `ButtonB` (Zurück), `ConfirmModal` (`Cancel` standardmässig gewählt) und Respawn testen.
