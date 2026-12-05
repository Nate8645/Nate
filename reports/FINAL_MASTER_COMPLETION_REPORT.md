# FINALER MASTER-ABSCHLUSSBERICHT — `STEAL & SURVIVE 2027` (`v3.0.0-rc8`)

**Mission:** `STEAL & SURVIVE 2027 — ULTIMATE FINAL MASTER MISSION`  
**Repository:** `Nate8645/Nate` · **Branch:** `arena/b75b80b7-nate`  
**Ausgangs-Tag / Commit:** `v3.0.0-rc7` (`1c620966baacadae2ab5e6fec6960df91db78efe`)  
**Neuer Release Candidate:** **`v3.0.0-rc8`** (GitHub Pre-Release, vorherige Releases bleiben unberührt)  
**Datum (UTC):** `2026-12-04` · **Ausgaben / Budget:** **`CHF 0,00`** (strikt kostenlos)  
**Sicherheits-Flags:** `studio_verified: false` · `public_launch_allowed: false` · `auto_publish_enabled: false`

> **Ehrliches Gesamturteil:** **`NOT FINAL RELEASE READY` (Offline-Code, Sicherheit, Assets & Build-Paket auf `v3.0.0-rc8` gehärtet und `1.286/1.286` bestanden — realer Roblox-Studio-Test, 2/4/8-Client-Local-Server, Live-DataStore, Asset-Uploads, Zielhardware-FPS und Owner-Freigabe stehen außerhalb dieser Linux-Sandbox noch aus.)**

---

## Kurzzusammenfassung der 24 Abnahme-Gates (`G01–G24`)

**Erlaubte Statuswerte:** `PASS` · `FAIL` · `BLOCKED` · `NOT IMPLEMENTED` · `NOT TESTED`  
**Ergebnis:** **`11 PASS` · `0 FAIL` · `9 BLOCKED` · `0 NOT IMPLEMENTED` · `4 NOT TESTED`** *(Details in `RELEASE-CHECKLIST.md` & `studio/blockers.json`)*

| Status | Anzahl | Gates |
|---|---:|---|
| **PASS** | **11** | `G01` Repo integrity · `G03` Luau compile · `G07` 100 creatures · `G08` Collection · `G09` Ownership security · `G10` 8 bases · `G15` Economy · `G16` Raids/combat · `G19` Security audit · `G20` Regression tests (`1.286/1.286`) · `G22` Release package |
| **FAIL** | **0** | *(keine — alle 16 gefundenen Defekte `MA-01..MA-16` wurden behoben & verifiziert)* |
| **BLOCKED** | **9** | `G02` Project opens (Studio) · `G04` Runtime errors (Studio) · `G05` Spawning (Studio) · `G06` Gameplay loop (Studio) · `G14` Audio/VFX (`0/36` WAVs hochgeladen) · `G17` Live DataStore · `G18` Live 2/4/8p Multiplayer · `G23` Actual Studio QA · `G24` Owner launch approval |
| **NOT IMPLEMENTED** | **0** | *(alle geplanten Kernsysteme sind im Code implementiert)* |
| **NOT TESTED** | **4** | `G11` UI (gerendertes Studio-Layout) · `G12` Mobile Touch · `G13` Gamepad · `G21` Zielhardware-FPS (`Athlon 3000G / 8 GB / GT 1030` & Low-End Mobile) |

---

## Alle 20 Pflichtfragen — Vollständig & ehrlich beantwortet

### 1. Wie war der Ausgangszustand?
- Basis war **`v3.0.0-rc7`** (`1c620966baacadae2ab5e6fec6960df91db78efe`) auf Branch `arena/b75b80b7-nate` (`75` First-Party `.luau` = `49.490` Zeilen + `10` Vendor-Module = `85` Skripte; `1.261/1.261` Tests grün; `124` GLBs, `20` PBR-PNGs, `36` WAVs lokal vorhanden, `0/180` hochgeladen; `21/21` Monetarisierungs-IDs = `0`; `studio_verified: false`).
- Die Vor-Prüfung mit dem alten ungetypten `MockRoblox` hatte **zwei kritische Live-Bugs** sowie mehrere Sicherheits-, Audio-, Lifecycle- und Paketierungsfehler übersehen.

### 2. Was war kaputt oder fehlerhaft?
Insgesamt wurden **16 reale Defekte (`MA-01` .. `MA-16`)** forensisch nachgewiesen (vollständiges Protokoll in `reports/FINAL_MASTER_AUDIT.md`):
- **2× CRITICAL:**
  - **`MA-01` (`Sanitizer.ExpectEnum`):** Erwartete ein Dictionary `{ [string]: boolean }`, während **alle 9 Server-Remotes** (`GraphicsProfile`, `TriggerEmote`, `EquipAudioMood`, `ClanAction`, `WorldTeleport`, `ColorblindMode`, `SetInventorySort`, `PartyAction`, `SocialPing`) Arrays übergaben → lieferte **immer `nil`**, alle 9 Features waren live tot!
  - **`MA-02` (`WorldVisualRebuild.addShopSign`):** 3 Aufrufe (`WindmillDoor`, `BazaarCounter`, `LodgeDoor`) übergaben nur **4 statt 6 Argumente** → **15 ungültige Property-Zuweisungen** (`SurfaceGui.Face = string`, `Color3 = nil`, `TextLabel.Text = Color3`), harter Boot-Crash in echtem Roblox Studio!
- **6× HIGH:**
  - **`MA-03`:** `Holo-Lift` (`BaseService.luau:1019`) ließ Fremde ohne Prüfung in Obergeschosse (umging Tor, Dome-Shield & `VisitorsAllowed=false`).
  - **`MA-04`:** `TryStealVaultCore` & `TryStealCreatureEcho` ohne Distanzprüfung; gelöschter `HumanoidRootPart` umging Range-Checks; `InterceptRaider` ohne Live-Positionsprüfung.
  - **`MA-05`:** Fehlender `if not player.Parent`-Check nach asynchronem `DataService.LoadPlayerProfile` (Ghost-Plots & Session-Lock-Leaks bei Disconnect während Load).
  - **`MA-06`:** `math.clamp(NaN, ...)` ließ `NaN`/`Inf` in `UiScale` & allen 6 `Upgrades.*Level` durch; Audio-Lautstärken unsanitisiert.
  - **`MA-07`:** `TriggerPrestige` während Carry/Raid möglich ohne `AbortRaidsAgainstVictim`; `TeleportHome` mit wilder Kreatur; `UnequipCreature` während aktivem Echo-Heist.
  - **`MA-16`:** `scripts/build-rbxlx.py` packte projektfremde `OMNI WORLD`-Dateien (`reports/SUPREME_VERIFICATION_REPORT.md`, `reports/logs/`) in `StealAndSurvive2027-SourceKit.zip`.
- **7× MEDIUM & 1× LOW:** Unregistrierter Sound `"event_fanfare"` + doppeltes `boss_phase` + stumme Boss-Treffer (`MA-08`), toter `base_tier_upgrade`-Key `BaseTier`/`Floors` (`MA-09`), fehlende Ledger-Buchungen bei Clan-Create & PvP + rohes `+=` in `CraftingService` + Float in `BulkLockRarity` + `0`-Cooldowns bei Start + `9.99B`-UserId-Cap (`MA-10`), `FastTravelBiome` ohne Cooldown/Spawn-Check (`MA-11`), rohe `SpeciesId` im Podest-Prompt (`MA-12`), `MONETIZATION.md`-Dateiname im Spieler-Toast (`MA-13`), fixe `520px`/`420px`-Banner clippen auf Mobile (`MA-14`), `3×` unwrapped `string.gsub` + `3` ungenutzte Locals (`MA-15`).

### 3. Was wurde konkret behoben?
**Alle 16 Defekte (`MA-01` .. `MA-16`)** wurden direkt im Code bzw. Build-Skript behoben — minimal-invasiv, ohne Architektur-Umbruch, ohne Vendor-Änderungen und ohne Duplikate. Jeder Fix ist durch mindestens einen neuen automatisierten Test (`V30-156..180`) abgesichert.

### 4. Was wurde darüber hinaus verbessert?
- **Strikte Property-Typprüfung im Live-Luau-VM-Audit** für alle `4.188` Welt-Instanzen, alle `300` Kreaturenmodelle (`100 × 3` Stufen) und alle `8` Spielerbasen (`V30-158..160`).
- **25 neue automatisierte Tests (`V30-156..180`)**, inkl. expliziter **2-, 4- und 8-Spieler-Isolationstests** (`V30-174..176`) und Anti-Double-Spend-Replay-Test (`V30-177`).
- **Vorallokierte `table.freeze`-Allowlists** in `init.server.luau` (O(1)-Lookup, null GC-Allokation pro Remote-Aufruf).
- **24-Gate-Release-Matrix (`G01–G24`)** in `RELEASE-CHECKLIST.md` & `studio/blockers.json` mit automatischer Status-Validierung in `scripts/studio-ops.py`.
- **Mobile-Responsiveness** für `EventBanner` und `RaidAlert` via `UISizeConstraint`.
- **Boss-Kampf-Feedback:** Floating-Damage `-{dmg} 💥` auf jedem nicht-tödlichen Treffer.
- Korrektur eines alten Copy-Paste-Testzählers in `studio/checkpoints.json` für den historischen `v3.0.0-rc7`-Eintrag (`1246` → `1261`).

### 5. Was funktioniert nachweislich? *(Offline-Verifikation)*
- **Kompilierung & Qualität:** `101/101` `.luau`-Dateien kompilieren (`0` Fehler), `15/15` Pure-Strict-Module typgeprüft, `StyLua 2.6.0` clean, `0` Secrets.
- **Welt & 8 Basen:** `WorldBuilder.Build()` + `WorldLandmarkBuilder` + `WorldVisualRebuild` erzeugen `4.188` Instanzen (`2.808` Parts, `0` Neon, `0` Typfehler); `8/8` Basen (`1.280` Parts, `0` Typfehler) inkl. Floors 1–3, Holo-Lift-Schutz, lesbarer Podest-Namen & sicherem 9.-Spieler-Overflow (`nil`).
- **100 Kreaturen:** `100/100` eindeutige IDs, Namen & Identity-Signaturen, `10/10` positive Raritätsgewichte (`Σ = 100.0`), `300/300` Stage-1–3-Prozeduralmodelle (`30–58` Parts, Ø `41.8`, `0` Typfehler), `100/100` `.glb`-Dateien Khronos-valide (`0/0/0/0`).
- **Sicherheit & Ökonomie:** `41/41` C→S-Remotes mit Rate-Limit, `0` `OnServerInvoke`, `static-security-audit --audit-rbxlx` (`0/0`), `0` Fake-Robux-IDs (`21/21` auf `0`), `0` P2W, atomare Vault-/Echo-Locks, Distanz- & HRP-Checks, `EconomyLedgerService` idempotent.
- **Testsuite:** **`1.286 / 1.286` Luau-VM-Tests PASS (`0` FAIL)** + offline Economy/Scale/Revenue-Simulatoren + 13-Sprachen-CSV + Open-Cloud-Dry-Run (`180` Assets).
- **Build-Artefakte:** Valide `releases/StealAndSurvive2027.rbxlx` (`1.617,7 KB`, `85` Skripte, `0` XML-Fehler), `Creatures100-GLB.zip` und bereinigte `SourceKit.zip` (`0` geleakte `OMNI WORLD`-Dateien).

### 6. Was ist unvollständig oder noch nicht live integriert?
- **`0 / 180` lokale Assets** sind zu Roblox Creator Hub hochgeladen (`36` WAVs, `20` PBR-PNGs, `100` Kreaturen-GLBs, `24` Umgebungs-GLBs haben `AssetId = nil`). Das Spiel nutzt daher aktuell **100% prozedurale 3D-Modelle** und ist **stumm**, bis der Upload erfolgt.
- **`21 / 21` Monetarisierungs-IDs** stehen absichtlich auf `0` (Preview-Sperre bis Owner-Freigabe).
- **11 von 13 Lokalisierungen** tragen das Flag `NeedsNativeReview` (`en` und `de` sind Basis-geprüft).
- **Marketing-Thumbnails** sind Konzeptgrafiken; echte Studio-Screenshots & Gameplay-Trailer (OBS/MP4) existieren noch nicht.
- **Clans** leben aktuell im Server-Speicher (kein Cross-Server-Clan-DataStore).
- **`StreamingEnabled`** steht auf `false` (bei `~5.760` Parts im vollen 8-Spieler-Server bewusst kompakt; nach echtem GT-1030-Test optional evaluierbar).

### 7. Welche Tests wurden ausgeführt?
Vollständige Tabelle mit Kommandos & Nachweisen in **`reports/FINAL_TEST_RESULTS.md`**:
- `stylua --check --glob '!**/Vendor/**' src/ tests/`
- `luau-compile` (`101` Dateien) & `luau-analyze --mode=strict` (`15` Module) + gezielter Diff-Scan (`6` Module)
- `scripts/static-security-audit.py` (Quellcode **und** gepacktes `.rbxlx`-XML)
- `scripts/run-luau-tests.py` (`11` Test-Suiten, **`1.286` Tests**)
- Live-VM-Property-Typ-Audit (Welt + `300` Kreaturen + `8` Basen)
- Khronos `gltf-validator` (`124` `.glb`s), Python `wave`-Header (`36` `.wav`s), PNG-Header (`20` `.png`s)
- Offline-Simulatoren (`simulate-economy.py`, `simulate-scale.py`, `simulate-revenue.py`), 13-Sprachen-CSV-Export
- `studio-ops.py --validate`, `marketing-ops.py --validate`, `roblox-open-cloud.py upload-assets --dry-run`
- Skeptische Second-Pass-QA (`QA-1`..`QA-9`: ZIP-Leak, Vendor-Diff, Sound-Keys, `ExpectEnum`/`addShopSign`, Secrets)

### 8. Welche Tests haben bestanden?
Alle **17 offline ausführbaren Prüfungen (`T01–T17`)** sowie **`1.286 / 1.286` automatisierte Luau-VM-Tests** und alle **9 Second-Pass-QA-Checks (`QA-1..QA-9`)** haben bestanden.

### 9. Welche Tests sind fehlgeschlagen?
- **Finaler Lauf:** **`0` fehlgeschlagen** (`0 FAILED`).
- **Zwischenläufe während der Entwicklung (transparent dokumentiert):** Lauf 1 hatte `3` FAIL (Vault-Radius `28`→`46` Studs; `ID = 0`-Marker im Toast), Lauf 2 hatte `13` FAIL (`V22-052..065` Test-Räuber standen bei `(0,5,0)` statt im Opfer-Plot), Lauf 3 hatte `7` Methodennamen-Tippos in den brandneuen Tests `V30-161..180`. Alle wurden sauber behoben und im finalen Lauf mit **`1.286 / 1.286 PASS`** bestätigt.
- **Nicht ausführbar (nicht `PASS`):** `T18–T20` (`BLOCKED`: Studio F5, Studio 2/4/8p Local Server, Live DataStore) und `T21–T22` (`NOT TESTED`: Zielhardware FPS, Mobile/Gamepad).

### 10. Wurde Roblox Studio geöffnet?
**NEIN.** In dieser headless Linux-Sandbox (`6.1.158+ x86_64`, keine GPU, `DISPLAY=UNSET`) existiert kein `RobloxStudioBeta`, der Arena-Connector `roblox` liefert `unsupported`, und `apis.roblox.com` ist per Firewall (TLS EOF) blockiert.

### 11. Wurde das Spiel tatsächlich gespielt?
**NEIN.** Es wurden ausschließlich automatisierte, nicht-grafische Ausführungen in der `Luau 0.748`-VM (`MockRoblox`) durchgeführt — kein interaktives menschliches Spielen in der Roblox-Engine.

### 12. Wurde Multiplayer getestet?
- **Offline in der Luau-VM:** **JA** — 2-, 4- und 8-Spieler-Szenarien (inkl. Economy-Isolation, Disconnect/Rejoin, Slot-Recycling, 9.-Spieler-Overflow, atomare Raid-Locks) in `V30-174..176`, `V30-023` & `V22-049..065` bestanden.
- **Echter Roblox-Studio-Local-Server (2/4/8 Clients mit Netzwerkreplikation & Physik):** **NEIN (`BLOCKED`)** — muss vom Owner in Studio ausgeführt werden.

### 13. Wurden Assets zu Roblox hochgeladen?
**NEIN (`0 / 180` hochgeladen).** Alle `124` `.glb`s, `20` PBR-PNGs und `36` `.wav`s sind lokal vorhanden und validiert, aber **keine** Datei wurde zu Roblox hochgeladen (kein `ROBLOX_API_KEY`, Firewall blockiert `apis.roblox.com`, keine unautorisierten Uploads). Lokale `.glb`-Dateien werden ausdrücklich **nicht** als integrierte Roblox-Meshes gezählt.

### 14. Wurde ein echtes Live-DataStore getestet?
**NEIN (`BLOCKED`).** Alle Persistenz-, Migrations-, Session-Lock- und `NaN`-Sanitisierungs-Tests liefen gegen den isolierten lokalen Mock (`PlaceId = 0`). Es wurden **keine** echten Spielerdaten angefasst.

### 15. Was ist aktuell blockiert?
1. **`BLK-01` (P0):** Echter Roblox-Studio-F5-Solo-Playtest & visuelle Inspektion (`G02, G04–G06, G11, G23`).
2. **`BLK-02` (P1):** Echter Studio-Local-Server-Multiplayer-Test mit 2, 4 & 8 Clients (`G18, G23`).
3. **`BLK-03` (P1):** Private Veröffentlichung & Content Ratings Questionnaire (`G17, G24`).
4. **`BLK-04` (P1):** Live-`DataStoreService`-Persistenztest (Save → Disconnect → Rejoin) (`G17`).
5. **`BLK-05` (P1):** Geschlossene Beta (~10 echte Tester) + echte Zielhardware-FPS auf **AMD Athlon 3000G / 8 GB / GT 1030** & Low-End Mobile (`G12, G13, G21`).
6. **`BLK-07` (P2, optional aber empfohlen):** Upload der `180` lokalen Assets (Audio/PBR/GLB) via Open Cloud oder Asset Manager (`G14`).
7. **`BLK-06` (P2, optional):** Creator-Hub-IDs für die `21` Monetarisierungs-Einträge (nur nach Owner-Freigabe).
8. **`BLK-09` (P2, Kostenhinweis):** Standard-Veröffentlichung `16+` ist **100% kostenlos (`CHF 0`)**; optionale Erweiterung auf Alter `5–15` erfordert laut 2026-Roblox-Regel u. a. `1.000` Robux erstattbare Gebühr oder Abo → **nicht** ohne Owner-Genehmigung auslösen.

### 16. Was ist der finale Git-Commit?
- **Branch:** `arena/b75b80b7-nate`
- **Vorherige Baseline:** `1c620966baacadae2ab5e6fec6960df91db78efe` (`v3.0.0-rc7`)
- **Finaler Tag:** **`v3.0.0-rc8`** *(der exakte Commit-Hash von `v3.0.0-rc8` steht direkt im Git-Tag, in den GitHub-Release-Notes und in der finalen Chat-Zusammenfassung — ein Commit-Hash kann kryptografisch nicht in einer Datei innerhalb desselben Commits stehen).*

### 17. Wo liegt der Release Candidate?
- **GitHub Pre-Release:** `https://github.com/Nate8645/Nate/releases/tag/v3.0.0-rc8` (Tag `v3.0.0-rc8`, alle älteren Releases wie `v3.0.0-rc7`, `v3.0.0-rc6`, `v3.0.0-rc5`, `v3.0.0-final-rc` bleiben erhalten)
- **Im Repository unter `releases/`:**
  - `releases/StealAndSurvive2027.rbxlx` — direkt in Roblox Studio öffenbare XML-Place-Datei (`85` eingebettete Skripte)
  - `releases/StealAndSurvive2027-SourceKit.zip` — portables Komplettpaket inkl. Quellcode, lokalen Assets, Manifest, Tests, Build-Skripten, Guides & allen `v3.0.0-rc8`-Berichten (`0` `OMNI WORLD`-Dateien!)
  - `releases/StealAndSurvive2027-Creatures100-GLB.zip` — alle `100` Khronos-validierten Kreaturen-`.glb`-Modelle
- **Berichte unter `reports/`:**
  - `reports/FINAL_MASTER_AUDIT.md`
  - `reports/FINAL_TEST_RESULTS.md`
  - `reports/FINAL_MASTER_COMPLETION_REPORT.md`

### 18. Ist das Spiel bereit für eine **Private Beta**?
**BEDINGT — JA, direkt nach einem kurzen lokalen Studio-F5-Check (`BLK-01`).** Der Code ist offline vollständig bereinigt (`MA-01` & `MA-02` hätten in `v3.0.0-rc7` noch den Boot bzw. 9 Remotes gebrochen — jetzt gefixt!), `1.286/1.286` Tests bestehen, Monetarisierung ist sicher deaktiviert (`Id = 0`), und das prozedurale 3D-Rendering funktioniert auch ohne Cloud-Asset-Uploads. **Vor** dem Einladen der ~10 Beta-Tester muss der Owner die `.rbxlx` einmal selbst in Roblox Studio öffnen (F5 + 2-Client-Test) und privat veröffentlichen.

### 19. Ist das Spiel bereit für einen **Public Release**?
**NEIN (`public_launch_allowed: false`).** Ein öffentlicher Launch ist erst zulässig, wenn **alle** offenen `BLOCKED`- und `NOT TESTED`-Gates (`G02, G04–G06, G11–G14, G17–G18, G21, G23, G24`) mit echter Evidenz aus Roblox Studio, Live-DataStore, 2/4/8-Spieler-Test, Zielhardware-Messung, Closed Beta und expliziter Owner-Freigabe bestanden wurden.

### 20. Was sind die exakten nächsten Schritte für den Owner (kostenlos, Schritt für Schritt)?
1. **Repo aktualisieren / ZIP laden:** `git fetch origin && git checkout arena/b75b80b7-nate && git pull` (oder `v3.0.0-rc8` über GitHub herunterladen).
2. **In Roblox Studio öffnen (Windows/macOS):** `releases/StealAndSurvive2027.rbxlx` per Doppelklick öffnen → prüfen, dass im **Output**-Fenster **0 rote Fehler** erscheinen *(insbesondere `WorldVisualRebuild` Schilder: Windmill, Oasis Bazaar, Alpine Lodge — Fix `MA-02`!)*.
3. **Solo-Playtest (`F5`) & 1-Klick-Auto-QA:**
   - **`[F5]`** drücken → prüfen: Avatar spawnt, Basis 1 steht, **3D-Schilder** sind lesbar, Podest-Prompt zeigt **echten Kreaturenamen** (`MA-12`).
   - **`[F8]` → `[RUN AUTO-QA]`** klicken (oder `scripts/studio-auto-qa.luau` in der Command Bar ausführen).
   - Die **9 reparierten Remotes (`MA-01`)** kurz testen: Grafikprofil wechseln (`LOW/MEDIUM/HIGH`), Emote auslösen, Inventar sortieren, Clan erstellen, Party erstellen, Social Ping senden, Colorblind-Modus wechseln, Audio-Mood wechseln.
4. **Device Emulator & Gamepad testen (`G11–G13`):** In Studio unter *Test → Device* ein schmales Handy (`iPhone 13 / 390×844`) wählen → prüfen, dass `EventBanner` & `RaidAlert` nicht abgeschnitten werden (`MA-14`). Optional Controller anstecken & `InputController`-Tasten prüfen.
5. **Multiplayer-Test (`G18`):** In Studio unter *Test → Clients and Servers* zuerst **2**, dann **4**, dann **8 Clients** starten → `scripts/studio-multiplayer-qa.luau` ausführen → speziell prüfen: **Holo-Lift blockiert Fremde** (`MA-03`), Raid-Distanz, Disconnect-Rollback, 8 getrennte Basen.
6. **Zielhardware-FPS messen (`G21`):** `Shift + F5` (Summary) & `Ctrl + F6` (MicroProfiler) auf **AMD Athlon 3000G / 8 GB RAM / GT 1030** (Grafikstufe `LOW` und `MEDIUM`) sowie einem Low-End-Smartphone ablesen und dokumentieren.
7. *(Optional, aber empfohlen für Sound & Custom-Meshes — `G14`)* **Assets hochladen:** In eigenem Terminal mit eigenem `ROBLOX_API_KEY`:
   ```bash
   python3 scripts/roblox-open-cloud.py upload-assets --creator-user-id <DEINE_USER_ID> --out uploaded-asset-ids.json
   python3 scripts/apply-uploaded-assets.py uploaded-asset-ids.json
   python3 scripts/build-rbxlx.py
   ```
   *(Alternativ über Roblox Studio Asset Manager — Kosten `CHF 0` für kostenlose Roblox-Audio-/Mesh-Kontingente; aktuelle Gratis-Limits im Creator Hub prüfen, da hier `UNKNOWN`.)*
8. **Privat veröffentlichen & Live-DataStore testen (`G17`):** *File → Publish to Roblox As...* (**Private / Friends only**, `16+` kostenlos), *Enable Studio Access to API Services* aktivieren, Content Ratings Questionnaire ausfüllen (`CREATOR-HUB-LAUNCH-GUIDE-DE.md`). Kreatur sammeln → verlassen → neu beitreten → prüfen, ob Spielstand erhalten bleibt.
9. **Closed Beta (~10 Tester):** Nach `PRIVATE-BETA-GUIDE.md` durchführen, echte Screenshots/Gameplay-Video aufnehmen, Feedback sammeln.
10. *(Optional)* **Monetarisierung & Public Launch (`G24`):** Nur bei expliziter Owner-Entscheidung echte Creator-Hub-Pass-/Produkt-IDs eintragen (`MONETIZATION-SETUP-GUIDE-DE.md`), kostenlos im Studio testen, danach `studio_verified: true` & `public_launch_allowed: true` setzen und öffentlich freischalten.
