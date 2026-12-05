# STUDIO-TEST-GUIDE-DE.md — Anfängerfreundliche Roblox Studio Anleitung (`v2.2.0-rc1`)

> **Ziel:** In ca. **10–15 Minuten** prüfst du **STEAL & SURVIVE 2027 (`v2.2.0-rc1`)** sicher auf deinem Windows-PC (auch auf sparsamer Hardware wie **NVIDIA GT 1030**, **AMD Athlon 3000G**, **8 GB RAM**) — **ohne** irgendetwas öffentlich auf Roblox zu veröffentlichen!  
> **Kosten:** **CHF 0** · **Veröffentlichung:** Erfolgt **NIEMALS** automatisch ohne deine Zustimmung.

---

## Schritt 1: Datei herunterladen & Projekt sicher öffnen
1. Lade **`StealAndSurvive2027.rbxlx`** aus dem GitHub Pre-Release **`v2.2.0-rc1`** herunter (Link in der Release-Beschreibung).
2. Mache einen **Doppelklick** auf `StealAndSurvive2027.rbxlx` → Roblox Studio öffnet sich automatisch.
3. Prüfe oben im Menü **`Plugins → Manage Plugins`**: Deaktiviere alle unbekannten Drittanbieter-Plugins (insbesondere das früher aufgefallene Plugin `5654704133`, falls noch installiert).

---

## Schritt 2: Output-Fenster öffnen & Solo-Test starten (`F5`)
1. Klicke oben auf **`View`** → aktiviere **`Output`**.
2. Drücke **`F5`** (oder klicke auf **`Play`**).
3. **Prüfe im Output-Fenster:**
   - Steht dort `[SS27 Server] STEAL & SURVIVE 2027 v2.2.0-rc1 is LIVE and ready ... FailedSteps=0`?
   - Steht dort `[SS27 Client] Ready ... v2.2.0-rc1 (Tutorial [H] + 12 UI Panels + Gamepad + 12 Locales)`?
   - Gibt es **keine** roten Fehlermeldungen?
4. **Optik-Prüfung (RC4-Stabilität):**
   - Kein Flackern, keine flimmernden Streifen auf Boden, Straßen oder Nexus-Ringen (null Z-Fighting).
   - Du stehst stabil auf festem Boden (fällst nicht ins Leere).
   - Drücke **`H`** (oder klicke auf **`📖 TUTORIAL`**) → das 6-Kapitel-Tutorial öffnet sich auf Deutsch, der 3D-Pfeil zeigt zum Ziel.
5. Drücke **`Shift + F5`**, um den Solo-Test zu stoppen.

---

## Schritt 3: 2-Spieler-Multiplayer-Test in Studio starten
1. Gehe oben auf den Reiter **`Test`**.
2. Stelle unter *Clients and Servers* ein: **`Local Server`** und **`2 Players`**.
3. Klicke auf **`Start`**. *(Auf einem 8-GB-RAM-PC dauert das Öffnen der 3 Fenster ca. 15–30 Sekunden — kurz warten!)*
4. Du siehst jetzt **1 Server-Fenster** und **2 Spieler-Fenster** (`Player1` und `Player2`).
5. **Prüfe:**
   - Haben beide Spieler **unterschiedliche Basen** (z. B. Plot 1 und Plot 2)?
   - Kann `Player1` `Player2` herumlaufen sehen?
   - Leuchtet über beiden Basen das **Newcomer-Schild (120 s)**?

---

## Schritt 4: 4-Spieler- & 8-Spieler-Test (Hardware-schonend!)
- **4 Spieler:** Wiederhole Schritt 3 mit **`4 Players`**. Prüfe, dass genau **4 eindeutige Basen** vergeben sind und keine Basis doppelt belegt wird.
- **8 Spieler (nur wenn genügend RAM frei ist!):**
  - *Hinweis für 8 GB RAM / Athlon 3000G / GT 1030:* 9 gleichzeitige Studio-Fenster (1 Server + 8 Clients) können auf 8 GB RAM sehr langsam werden oder ausgelagert werden!
  - Schließe vorher Browser-Tabs (Chrome/Edge) und stelle in Studio unter `File → Studio Settings → Rendering → Edit Quality Level / Quality Level` auf **`Level 02`** (niedrig).
  - Starte dann **`8 Players`**. Falls der PC ruckelt, teste stattdessen **`4 Players`** lokal und nutze später einen **privaten, unveröffentlichten Team-Test** mit Freunden für 8 echte Geräte!

---

## Schritt 5: Automatisches Studio-QA-Skript ausführen (Command Bar)
1. Wechsle während eines laufenden **2-, 4- oder 8-Spieler-Tests** in das **SERVER-Fenster**.
2. Klicke auf **`View → Command Bar`** (die Eingabezeile erscheint unten).
3. Öffne im Repository die Datei **`scripts/studio-multiplayer-qa.luau`**, kopiere den **gesamten Inhalt**, füge ihn in die **Command Bar** ein und drücke **`Enter`**.
4. Im Output erscheint automatisch der Bericht **`[SS27-QA] SUMMARY: X PASS | 0 FAIL | 0 WARN`**.
   - Prüfe besonders: `BasePlotBijection`, `StarterSafeZoneRetired`, `StudioDataStoreIsolation`, `ServerInitialized`, `HealthGrade=HEALTHY`, `MonetizationSafe`.

---

## Schritt 6: Dev-Diagnose-Overlay testen (`F8`)
1. Wechsle im **Solo-Test (`F5`)** oder als **Creator** ins Spieler-Fenster.
2. Drücke **`F8`**.
3. Unten links erscheint das kompakte **`⚙ SS27 DEV DIAGNOSTICS`**-Fenster (nur für dich als Entwickler/Studio-Host sichtbar — normale Spieler sehen **nichts** und bekommen **keine** Serverdaten!).
4. Prüfe:
   - Status-Badge **`HEALTHY`** (grün)
   - `Players`, `Bases`, `Data Backend`, `Budgets (DS/MS/MSG)`, `Saves Failed: 0`, `Lua Heap` & `Total MB`.
5. Drücke erneut **`F8`**, um das Fenster wieder auszublenden.

---

## Schritt 7: Spielablauf, Kreaturen, Basis, Tutorial & Faire Raids prüfen
1. **Sammeln:** Lauf mit `Player1` entlang der Straße zum zentralen Rift, hebe eine wilde Kreatur auf (`E` / antippen) und bringe sie zurück auf deine eigene Basis.
2. **Vault & Upgrades:** Warte kurz, bis Energie im Tresor liegt, sammle sie ein und kaufe ein Upgrade (z. B. `SpeedLevel` oder `VaultLevel`).
3. **Raid-Schutz testen:** Lauf mit `Player2` zur Basis von `Player1`:
   - *Während der ersten 120 s:* Ein Raid wird durch das **Newcomer-Schild** fair blockiert!
   - *Nach Ablauf des Schildes (oder nach 2 Minuten):* Laser-Tor durchbrechen → max. **22 %** der **ungesammelten** Tresor-Energie stehlbar; **gespeicherte Bank-Energie** von `Player1` bleibt 100 % sicher; **Original-Kreaturen** werden nie gelöscht (nur Holo-Echo-Kopie!).
   - Sperre eine Kreatur mit dem **Schloss (Vault Lock)** → `Player2` kann sie nicht einmal als Holo-Echo kopieren.
4. **Mobile/Tablet-Emulation:** Klicke im Solo-Test oben auf **`Test → Device`** und wähle z. B. *iPhone 14* oder *iPad*. Prüfe, dass alle Buttons groß genug sind (`>= 48 px`), nichts überlappt und der **`📖 TUTORIAL`**-Button immer gut erreichbar bleibt.

---

## Schritt 8: DataStore-Speichern & Rejoin testen *(optional, erst bei gespeichertem Place)*
> ⚠️ Bei einer rein lokalen `.rbxlx`-Datei (`PlaceId = 0`) nutzt das Spiel automatisch den **sofortigen lokalen Studio-Mock-Speicher** (`LocalStudioMock`), damit `F5` ohne Fehler und ohne Roblox-Upload funktioniert.

Wenn du später **echtes DataStore-Speichern** in Studio testen möchtest (noch **nicht** öffentlich!):
1. Speichere den Place als **privates** Roblox-Projekt (*Private / Unlisted*).
2. Gehe zu **`Game Settings → Security`** → aktiviere **`Enable Studio Access to API Services`** → **Save**.
3. **Wichtig:** `DataService` nutzt in Studio automatisch den isolierten Namespace **`StealAndSurvive2027_StudioDev_v1`** — deine Tests können niemals echte Live-Spielerdaten (`StealAndSurvive2027_PlayerData_v1`) überschreiben!
4. Spiele kurz, sammle Energie, schließe **`Play`**, starte erneut **`Play`** → deine Energie & Kreaturen müssen exakt wieder da sein.

---

## Schritt 9: Eigene Audio-Dateien importieren *(optional, CHF 0)*
Die **24 lizenzfreien `.wav`-Dateien** liegen im Ordner `assets/audio/` (und im `SourceKit.zip`).
Solange `AssetId = nil` ist, bleibt das Spiel fehlerfrei stumm (keine roten Sound-Fehler!).
Wenn du Sounds aktivieren willst:
1. Öffne **`View → Asset Manager → Audio → Bulk Import`** (oder Roblox Creator Hub → *Creations → Development Items → Audio*).
2. Wähle die 24 `.wav`-Dateien aus `assets/audio/` (siehe vollständige Liste + SHA-256 in **`ASSET-MANIFEST.md`**).
3. Trage jede erhaltene ID (`"rbxassetid://DEINE_ECHTE_ID"`) in `src/shared/Config/AudioConfig.luau` ein.

---

## Schritt 10: Sauberes Beenden & Ergebnis dokumentieren
1. Klicke im Multiplayer-Test auf **`Test → Cleanup`** (schließt Server + alle Client-Fenster sauber, damit kein RAM belegt bleibt).
2. Prüfe im Output noch einmal die **Shutdown-Zeile**:
   `[SS27 Server] All profiles & deltas flushed cleanly.`
3. Notiere dein Ergebnis (Solo OK, 2p OK, 4p OK, 8p OK, FPS auf deinem PC, eventuelle Warnungen) — erst danach darf **Gate 10** in **`RELEASE-CHECKLIST.md`** auf `PASS` gesetzt werden!

---

## Schnelle Fehlerbehebung (Troubleshooting)
| Problem | Ursache / Lösung |
|---|---|
| Studio ruckelt bei 4–8 Spielern | Andere Programme schließen, Studio Quality Level auf `01–02` stellen, zuerst nur `2 Players` testen |
| Kein Sound hörbar | Normal! Die 24 `.wav`-Dateien haben absichtlich `AssetId = nil`, bis du sie selbst hochlädst (Schritt 9) |
| `F8` öffnet Diagnose nicht | `F8` ist absichtlich nur für Studio-Host (`PlaceId = 0`) oder Experience-`CreatorId` freigeschaltet |
| Warnung von Plugin `5654704133` | Externes Plugin in `Manage Plugins` deaktivieren — gehört nicht zum Spiel! |
| Spielerdaten nach Neustart weg | Bei lokaler `.rbxlx` (`PlaceId = 0`) normal (RAM-Mock). Für persistentes Speichern siehe Schritt 8 |
