# PRIVATE BETA READINESS — STEAL & SURVIVE 2027 (`v3.0.0-rc9`)

> **Datum:** `2026-12-04` (UTC) · **Branch:** `arena/b75b80b7-nate` · **Version:** `3.0.0-rc9` (Basis: `v3.0.0-rc8` / `0133de8928d681000a4419e2581adb6669bbb4dd`)
> **Budget:** `CHF 0` · **Öffentlicher Launch erlaubt:** **`NEIN` (`public_launch_allowed: false`)** · **Bezahlte Age-Rating-/Monetarisierungs-Workflows ausgelöst:** **`NEIN` (`21/21` Produkt-/Pass-IDs = `0`)**

---

## 1. Kurz-Urteil: Private Beta Status

- **Technischer Offline-Stand (`v3.0.0-rc9`):** **BEREIT für internen Roblox-Studio-Smoke-Test & anschließende geschlossene Private Beta**, sobald der Owner die untenstehenden **Studio-/Creator-Hub-Gate-Schritte** auf Windows/macOS abgeschlossen hat.
- **Aktueller Live-Status:** **`BLOCKED` für sofortige Tester-Einladungen** (es fehlt noch die echte Roblox-Studio-Ausführung, der Upload auf einen *privaten* Test-Place sowie der Live-DataStore-Rejoin-Test).
- **Sicherheit & Kosten:** Strikter **CHF 0**-Betrieb. Alle `21` Monetarisierungs-Einträge (`8` GamePasses, `13` DevProducts) sind mit `Id = 0` sicher deaktiviert (`HAS_PAID_RANDOM_ITEMS == false`). Kein Robux-Fluss, kein bezahlter Age-Rating-Workflow, keine Änderung der öffentlichen Sichtbarkeit.

---

## 2. Voraussetzungen vor Einladung der ersten Tester

| # | Voraussetzung | Gate | Erledigt? | Aktion durch Owner (CHF 0) |
|---|---|---|---|---|
| 1 | `releases/StealAndSurvive2027.rbxlx` in Roblox Studio (Windows/macOS) öffnen | `G02` | `BLOCKED` | Doppelklick auf `.rbxlx` → Explorer prüfen (`85` Scripts, `SS27_StarterSafeZone` vorhanden) |
| 2 | Solo-F5-Playtest ohne rote Output-Fehler + `scripts/studio-auto-qa.luau` (`QA-01..QA-21`) | `G04, G05, G06, G23` | `BLOCKED` | Command Bar: `studio-auto-qa.luau` ausführen, `[SS27-AUTO-QA-JSON]` sichern |
| 3 | Privaten Test-Place im Creator Hub anlegen (`Access: Private / Friends / Tester Group`) | `G17` | `BLOCKED` | `File → Publish to Roblox As…` (NICHT öffentlich schalten!) |
| 4 | **Enable Studio Access to API Services** aktivieren (`Game Settings → Security`) | `G17` | `BLOCKED` | Danach F5 + Join/Save/Leave/Rejoin mit echtem `PlaceId > 0` testen |
| 5 | Local Server Multiplayer-Test (`2`, `4`, optional `8` Clients) + `studio-multiplayer-qa.luau` | `G18` | `BLOCKED` | `TEST → Clients and Servers → 2/4 Players → Start` |
| 6 | Mobile-Emulator (`390×844` Portrait & `844×390` Landscape) + Gamepad-Sichtprüfung | `G11, G12, G13` | `NOT TESTED` | `TEST → Device Emulator` + angeschlossener Xbox/PS-Controller |
| 7 | Ziel-PC-FPS-Messung (`Athlon 3000G / 8 GB RAM / GT 1030`, `Shift+F5` / `F9`) | `G21` | `NOT TESTED` | FPS, Frame-Time (ms), Memory (MB), PartCount notieren |
| 8 | *(Optional für Beta)* 180 lokale CC0-Assets hochladen | `G14` | `BLOCKED` | **Nicht erforderlich für Spielbarkeit!** Prozedurale 3D-Rigs & Silent-Audio-Guards aktiv |

> **Wichtiger Hinweis zu Age-Rating / Maturity Questionnaire:**
> Für einen *privaten* Beta-Test mit eingeladenen Testern im eigenen Creator-Hub-Experience-Menü (`Private` / `Team Test` / `Friends`) **keinen** bezahlten Workflow auslösen. Der kostenlose Roblox Experience Guidelines Fragebogen wird erst unmittelbar vor einer späteren öffentlichen Freigabe durch den Owner ausgefüllt.

---

## 3. Empfohlene Tester-Wellen & Server-Konfiguration

- **Max. Spieler pro Server:** **`8`** (exakt passend zu `8` Plot-Ankern, minimaler Zentrumsabstand **`105.6` Studs**).
- **Welle 1 — Smoke-Beta (`5–10` vertraute Tester, `2–3` Tage):**
  - Ziel: Crash-Freiheit, Onboarding (erste 30 Sekunden), DataStore-Persistenz nach Server-Neustart, Raid-/Shield-Fairness, Mobile `390×844` + `844×390`, Gamepad.
  - Empfohlener Geräte-Mix: mind. `2×` Windows/macOS PC (davon `1×` `Athlon 3000G / GT 1030`), `2×` Smartphone (`1×` Android Low/Mid-Range, `1×` iOS), `1×` Tablet, `1×` Gamepad (Xbox/DualSense).
- **Welle 2 — Belastungs-Beta (`15–25` Tester, `2–3` volle 8-Spieler-Server, `4–7` Tage):**
  - Ziel: Voller `8P`-Server mit bis zu `40` aktiven Kreaturen, Co-op Void Boss, 3-Etagen-Basen, Economy-Balance, Cross-Server-Community-Goals, Disconnect-/Rejoin-Belastung.

---

## 4. Konkrete Test-Szenarien (Checkliste für Beta-Tester)

### A. Erste 30 Sekunden & Kernloop (Solo)
1. Beitreten → Ladebildschirm verschwindet sauber → Spawn auf `LobbySpawn` `(0, 0.75, 34)` ohne Durchfallen oder Hängenbleiben.
2. Orientierung: Tutorial-Kiosk, Wegweiser, `TopResourceBar`, `GoalPill` (unterhalb der Roblox-Topbar!), `TutorialHudBtn` (`[H]`).
3. Erste Kreatur (inkl. Golden-Glowfin-Opening-Hook nahe Plot-Tor) aufnehmen → `CarryPill` sichtbar (kein Abschneiden!) → auf eigener Basis ablegen.
4. Einnahmen ticken hoch → `CollectVaultBtn` einsammeln → Kreatur auf Pedestal deployen, sperren (`Lock`) und wieder ablegen (`Unequip`).
5. **3-zu-1-Fusion** durchführen (deterministische Evolution, keine Zufallsboxen).

### B. 3-Etagen-Basis & Holo-Lift (`MA-03` + `RC9-04`)
1. Basis auf Floor 2 und Floor 3 upgraden.
2. Über `JumpPad_1` → Floor 2 und `JumpPad_2` → Floor 3 fahren.
3. **Neu in RC9 (`RC9-04`):** Über `DescendPad_3` → Floor 2 und `DescendPad_2` → Floor 1 sauber zurückfahren (kein Sprung vom Balkon nötig!).
4. Zweiter Spieler testet `JumpPad_1` an fremder Basis mit geschlossenem Tor / aktivem Shield / `VisitorsAllowed = false` → **muss blockiert werden (`MA-03`)!**

### C. Multiplayer (2 / 4 / 8 Spieler) & Fair-Raid
1. Gleichzeitiger Join von 2/4/8 Spielern → jeder erhält einen **eindeutigen** Plot (`1..8`), keine doppelte Belegung.
2. Raid-Versuch während des **120s Newcomer-Shields** → **muss blockiert werden**.
3. Nach Shield-Ablauf: Tor aufbrechen (`GateBreach`) → Vault-Energie stehlen (`<= 46` Studs) → Verteidiger fängt Raider ab (`Intercept`) → Energie kehrt zurück.
4. **Disconnect während laufendem Heist:** Raider verlässt Server → gestohlene Transit-Energie wird dem Opfer **automatisch zurückerstattet**.
5. **Rejoin / Ghost-Base-Check:** Spieler verlässt Server → Plot wird freigegeben (keine Ghost-Base) → schneller Rejoin stellt Energy, Shards, Kreaturen & Locks exakt wieder her, **keine doppelten UIDs**, kein dauerhafter Session-Lock.

### D. Mobile (`390×844` Portrait & `844×390` Landscape)
1. **Kein** UI-Element hinter dem Roblox-Menü-/Chat-Button (`y < 58px`).
2. `TopResourceBar`: Alle 5 Chips (`Energy`, `Shards`, `Income`, `Shield`, `Vault`) passen lesbar hinein (kein Überlaufen).
3. `CarryPill`: Links und rechts vollständig im Bildschirm (`390px` Breite!).
4. `844×390` Landscape: `BottomDock` lässt unten links (`DynamicThumbstick`) und unten rechts (`JumpButton`) frei; `QuickActionCluster` liegt kompakt horizontal **über** dem `JumpButton`.
5. `OpenTutGuideBtn` & `SkipTutBtn` lassen sich bequem per Daumen treffen (`>= 36px` hoch).
6. **Low-Graphics-Toggle** in `Settings` testen und subjektive Flüssigkeit notieren.

### E. Gamepad-Only (ohne Maus/Tastatur)
1. Bewegung (Linker Stick), Kamera (Rechter Stick), Sprung (`A`/`Cross`), Interaktion (`X`/`Square` an ProximityPrompts).
2. `DPadLeft` (Inventory), `DPadRight` (Crafting), `DPadUp` (Worlds), `DPadDown` (Home TP).
3. **Neu in RC9 (`RC9-03`):** Beim Öffnen eines Panels springt der Roblox-Auswahlrahmen **automatisch** auf den ersten Button im Panel (`GuiService.SelectedObject`).
4. **Neu in RC9 (`RC9-03`):** `LB` / `RB` wechseln die 12 Tabs **auch dann**, wenn ein Button im Panel fokussiert ist!
5. `B`/`Circle` schließt Bestätigungsmodal → Tutorial → Panel → (im Freien: Dash). `L2` Dash, `Y` Shield, `X` Vault, **`R2` Boss-Beam-Angriff**, `L3` Tutorial-Guide.

### F. Live-DataStore-Persistenz (Privater Test-Place, `PlaceId > 0`)
1. `F9` Server-Console prüfen: `[DataService] Initialized with live ProfileStore session locking` (oder Studio-isolierter Store). **KEIN** `[CRITICAL] LIVE_PROFILESTORE_INIT_FAILED`.
2. Energy & Shards sammeln, Kreatur fangen, Base-Theme ändern → Server verlassen → alle Spieler raus (Server-Shutdown triggert parallelen `BindToClose`-Flush) → neu beitreten → **100 % des Fortschritts erhalten**.
3. Negativtest: Bestehendes Profil darf bei kurzzeitigem Ladefehler **niemals** durch ein leeres Default-Profil überschrieben werden.

### G. Shop-Schilder & 9 `ExpectEnum`-Remotes (`MA-01` & `MA-02`)
1. In-World-Schilder prüfen: `THE FUSION LAB`, `GEAR SHOP`, `STARTER SHOP` sauber lesbar, kein fehlender Text, kein Boot-Error.
2. Alle 9 reparierten Remotes testen: Grafikprofil wechseln, Emote auslösen, Audio-Mood wechseln, Clan-Aktion, Welt-Teleport, Colorblind-Modus, Inventar-Sortierung, Party-Aktion, Social-Ping.

---

## 5. Feedback-Vorlage für Beta-Tester (Copy & Paste)

```markdown
### Beta-Feedback — STEAL & SURVIVE 2027 (v3.0.0-rc9)
- **Roblox-Benutzername:**
- **Datum / Uhrzeit (UTC):**
- **Gerät / Hardware:** (z. B. PC Athlon 3000G + GT 1030 / iPhone 14 / Android ...)
- **Eingabegerät:** [ ] Maus+Tastatur  [ ] Touch (Portrait/Landscape)  [ ] Gamepad
- **Spielzeit:** ca. ___ Minuten | **Spieler im Server:** ___ / 8
- **Verstand ich in den ersten 30 Sekunden, was zu tun ist?** (1–5): ___
- **UI-Lesbarkeit & keine Überlappungen?** (1–5): ___
- **Leistung / FPS (`Shift+F5`, falls PC):** min ___ / avg ___ FPS | Ruckler? Ja/Nein
- **Spaßfaktor Kernloop (Sammeln, Fusion, Basis, Raid):** (1–5): ___
- **Was hat am meisten Spaß gemacht?**
- **Was war verwirrend, frustrierend oder kaputt?**
```

---

## 6. Bug-Report-Vorlage

```markdown
### Bug-Report — STEAL & SURVIVE 2027 (v3.0.0-rc9)
- **Schweregrad:** [ ] Blocker/Crash  [ ] High (Datenverlust/Exploit)  [ ] Medium  [ ] Low/Visuell
- **Gerät / Auflösung / Input:**
- **Server-Spielerzahl:**
- **Kurztitel:**
- **Schritte zur Reproduktion:**
  1.
  2.
  3.
- **Erwartetes Verhalten:**
- **Tatsächliches Verhalten:**
- **`F9`-Konsole (Client/Server-Fehlermeldung) / Screenshot / Video-Link:**
```

---

## 7. Rollback-Plan (sofort ausführbar, CHF 0)

Sollte während der Private Beta ein kritischer Fehler auftreten:

1. **Sofortige Server-Eindämmung:** Creator Hub → Experience → `Access Settings` → auf `Private (Owner only)` setzen (keine Daten löschen!).
2. **Place-Version zurückrollen (ohne Datenverlust):**
   - Im Creator Hub unter `Places → Version History` die vorherige stabile Version wiederherstellen **ODER**
   - Lokales unverändertes Backup-Release laden:
     - **`v3.0.0-rc8`:** Commit `0133de8928d681000a4419e2581adb6669bbb4dd` (`releases/StealAndSurvive2027.rbxlx`, SHA-256 `962385c49787271dbbaf4f01e245efeb45c69e6d288a4859288a617342d6f9a7`, `SourceKit.zip` `9e89441da250ea6135f59c5479d8c2cd7821aa27cc174ffa8abb50150cd627b0`)
     - **`v3.0.0-rc7`:** Commit `1c620966ba` (vollständig erhalten)
     - **`v3.0.0-final-rc`:** Commit `4f5fd208` (letzter historisch im Studio geprüfter Tag)
3. **DataStore-Sicherheit:** `v3.0.0-rc9` enthält **keine destruktive Schema-Migration** gegenüber `v3.0.0-rc8` — alle Profile bleiben abwärts- und aufwärtskompatibel (`DataService.MigrateData`). Details zur Notfallwiederherstellung siehe `DATASTORE-RECOVERY.md`.
4. **Neuer Fix-Zyklus:** Fehler reproduzieren → in lokalem Test suite (`tests/run_v30_launch_suite.luau`) als Regressionstest absichern → `scripts/run-tests.sh` grün → neuen RC bauen.

---

## 8. Exit-Kriterien von Private Beta → Freigabeentscheidung

Die Private Beta gilt erst dann als **bestanden**, wenn:
- `0` offene `CRITICAL`/`HIGH`-Bugs (insbesondere Datenverlust, Duping, Crash, Raid-Bypass)
- `G02, G04, G05, G06, G11, G12, G13, G17, G18, G21, G23` mit echten Studio-/Geräte-Logs & Screenshots auf `PASS` stehen
- Mindestens `1` voller `8P`-Server-Test + `BindToClose`-Persistenztest erfolgreich protokolliert wurde
- Ziel-PC (`Athlon 3000G / 8 GB RAM / GT 1030`) und Low-End-Mobile akzeptable, flüssige Frame-Times zeigen
- Der Owner **`G24`** explizit freigibt (`public_launch_allowed` bleibt bis dahin `false`).
