# ROBLOX STUDIO VISUELLER TEST-LEITFADEN (DE) — `v3.0.0-rc5` (`PREMIUM QUALITY EDITION`)

> **Neu in `v3.0.0-rc6` (1-Klick Studio Auto-QA):** Drücke im Play-Modus **`[F8]`** und klicke oben auf **`▶ RUN AUTO-QA`** (Client-Check). Für den vollständigen **17-Punkte-Server-Check** füge `scripts/studio-auto-qa.luau` in die **SERVER Command Bar** ein — oder nutze Open Cloud (`MCP-STUDIO-SETUP-DE.md`).

**Projekt:** *STEAL & SURVIVE 2027* (`FINAL VISUAL TRANSFORMATION — RC4 + RC5`)  
**Datei:** `releases/StealAndSurvive2027.rbxlx` *(sofort per `F5` spielbar!)* · **Split-GLB-Pack:** `releases/StealAndSurvive2027-Creatures100-GLB.zip` (`100` optimierte `.glb`-Kreaturen, `1.03 MB`)  
**Ziel:** Echte manuelle Solo- & Multiplayer-Prüfung (2 / 4 / 8 Clients) in **echtem Roblox Studio** vor jedem öffentlichen Publish.

> ⚠️ **Ehrlicher Hinweis:** Alle automatisierten Tests (**`1,226 / 1,226 PASS`, `0` Fehler**) liefen offline in der Luau-`0.748`-VM. Offline-Vorschauen (`all_100_creatures_catalog.png`, `world_map_topdown_render.png`) sind **KEINE echten Roblox-Studio-Screenshots**. `studio_verified` steht ehrlich auf **`false`**, bis du diesen Test durchführst!

---

## Schnell-Checkliste `v3.0.0-rc5` (ca. 5–10 Min. in Roblox Studio)

1. **Solo-Start (`F5`):** `StealAndSurvive2027.rbxlx` öffnen → `View → Output` einschalten (0 rote Fehler prüfen!) → **`F5`**. Prüfe, dass der **neue branded Loading-Splash** kurz erscheint und ohne Wartezeit ausblendet.
2. **Alle 5 Welten & 5 versteckte Orte (`2,795` Parts):**
   - [ ] **World 1 — Nexus:** *Sanctuary Windmill* (`+64, -184`, **drehende Flügel!**) + *Blossom Wishing Well* (`-102, +178`).
   - [ ] **World 2 — Solar Spire:** *Sun-Pyramid Temple* (`+182, -104`, **rotierende Sonnen-Scheibe!**) + *Oasis Bazaar* (`+102, -178`).
   - [ ] **World 3 — Cryo Vault:** *Alpine Ice-Lodge + Snowman* (`-182, -104`, **schwebendes Eis-Prisma!**) + *Frost Shrine* (`-102, -178`).
   - [ ] **World 4 — Verdant Dome:** *Druid Treehouse* (`22.5°, r=162`) + *Fairy-Ring Toadstools* (`+186, +102`).
   - [ ] **World 5 — Void Caldera:** *Astral Observatory* (`157.5°, r=162`, **orbitierendes Astrolabium!**) + *Runic Stone Circle* (`-186, +102`).
3. **8 Premium Spieler-Basen (`VillaPremium_rc5`):**
   - [ ] `Marble`-Boden, solide `Plaster`-Wände, Erkerfenster, `WedgePart`-Satteldach-Torhaus, **eigene heraldische Plot-Banner-Farben** (`GateBanner_L/R`), vergoldetes **`VaultPediment` + `VaultCrownOrb`**, `VillaSideTable`/`TableLamp`, `TrophyGalleryShelf`. Floor 1→2→3 Upgrade testen.
4. **Alle 100 Kreaturen & flüssige Bewegung (`rc2`):**
   - [ ] Tageslicht-Cartoon-Augen, individuelle Kopfbedeckungen/Kragen/Schweife/Eye-Moods, flüssiges Gleiten ohne Ruckeln; Codex (`[3]`) & Fusion (`[4]`) prüfen.
5. **HUD, 12 Menüs, Floating-Texte & Kamera:**
   - [ ] Pill-Chip-Topbar, reduzierte `BillboardGui`-Distanzen, dezenter Tutorial-Pfeil.
   - [ ] Alle 12 Menüs im `BottomDock` öffnen → **weicher `ModalBackdrop`-Scrim**, Gradient-Header, gold-cyan `HeaderAccentBar`, sanftes Pop-In; Klick ausserhalb schliesst. Auch im **`Device Emulator`** (Handy/Tablet) prüfen!
   - [ ] Standard-R6/R15-Avatar unverzerrt, angenehmes **`FOV = 62` / Zoom `7..38`**, Kamera frei steuerbar.
6. **Performance (`[F8]`):** FPS & Frame-Time auf **`LOW`**, **`MEDIUM`**, **`HIGH`** prüfen (Zielhardware: Athlon 3000G, GT 1030, 8 GB RAM, Smartphone).
7. **Multiplayer-Test (`Test → Clients and Servers`):** Mit **2** (und falls Hardware erlaubt **4 / 8**) Clients testen: verschiedene heraldische Plot-Farben, Kreaturen-Sync, Sammel-Konflikte, Raids & Schild.
8. **Optionaler Asset-Import:** Siehe `ASSET-INTEGRATION-REPORT.md` für `StealAndSurvive2027-Creatures100-GLB.zip` (`Home → Import 3D`) und `assets/audio/` (`36` `.wav` via `Asset Manager`).

---

## Abschnitt 0: `v3.0.0-rc3.1` Detail-Prüfliste (Basis-Checks weiterhin gültig)

1. **Datei laden & starten (ca. 1 Min.):**
   - Lade **`StealAndSurvive2027.rbxlx`** aus dem GitHub Pre-Release **`v3.0.0-rc3.1`** herunter.
   - Doppelklick → öffnet direkt in **Roblox Studio**.
   - Öffne **`View -> Output`** (auf rote Fehler achten) und drücke **`F5` (Play)**.
2. **Säule 1 — Central Plaza & Terrain (`rc3`):**
   - [ ] Heller sonniger Tageslicht-Look (`ClockTime = 14.0`), `Grass`-Insel, umgebender Türkis-Ozean (`Terrain`), 4 Biome-Horizontgebirge, volumetrische Wolken.
   - [ ] 3 Satteldach-Gebäude (*Nursery, Guild Hall, Café*), Teiche & Bogenbrücken, abgerundete Bäume, Blumenbeete, Laternen, kein Z-Fighting / Flackern.
3. **Säule 2 — Neue modulare Spieler-Basis-Villa (`rc3.1`):**
   - [ ] Folge dem Wegweiser zu deiner zugewiesenen Basis (`Plot 1..8`).
   - [ ] Prüfe: **`Marble`-Boden**, **solide warme `Plaster`-Wände** (nicht mehr durchsichtig!), Erkerfenster, **`Slate`-Satteldach-Torhaus (`WedgePart`)**, goldene Säulenkapitelle + warme Laternen, 2 Eingangspflanzkübel, 2 Innenhofbänke, `PorchWelcomeStep`.
   - [ ] Teste: Basis-Upgrade (`BASE [1]` → Floor 2/3), Vault einsammeln, Schild & Besucher-Klingel.
4. **Säule 3 — Erste 10 Flaggschiff-Kreaturen (`rc3.1`):**
   - [ ] Beobachte *Voltpup, Mosshopper, Pebblecore, Glowfin, Sparkowl, Frostmite, Amberlynx, Vinedrake, Prismjelly, Prismfox*.
   - [ ] Prüfe: Mehrschichtige **Tageslicht-Cartoon-Augen** (dunkle Kontur, farbige Iris, Pupille, 2 Glanzlichter), rosige Wangen, charakteristische Details (Blitz-Schal, Spross-Krone, Kristall-Tiara, Blattflügel, 3 Fuchsschwänze usw.).
   - [ ] Prüfe: **Flüssige `rc2`-Bewegung** (kein Ruckeln/Stottern!).
5. **Säule 4 — Neues HUD, aufgeräumte Floating-Texte & Kamera/Avatar (`rc3.1`):**
   - [ ] Oben: Farbcodierte **Pill-Chips** (`⚡ Energy`, `💎 Shards`, `+Income/s`, `🛡 Shield`, `🏦 VAULT`) mit feinem Glanzstreifen; nichts überlappt sich (auch im `Device Emulator` für Smartphone testen!).
   - [ ] Weniger schwebender Text-Salat aus der Ferne; Tutorial-Pfeil & Leitstrahl deutlich schlanker/dezenter.
   - [ ] **Avatar & Kamera:** Dein Standard-R6/R15-Avatar ist unverzerrt, wirkt dank **`FOV = 62`**, **`Zoom 7..38`** & leichter Kamera-Höhenanpassung größer/präsenter — Maus-Drehen & Scroll-Zoom bleiben jederzeit frei!
6. **Optional — Performance-Diagnose (`[F8]`):**
   - [ ] Drücke **`F8`** und prüfe echte FPS / Frame-Time auf deiner Hardware (*LOW / MEDIUM / HIGH* in `MENU` testen).
7. **Optional — Eigene `.glb` 3D-Meshes in Studio ansehen (keine Pflicht für `F5`!):**
   - [ ] Im entpackten **`StealAndSurvive2027-SourceKit.zip`** findest du **`assets/3d_kit/meshes/`** (24 Welt-Assets) und **`assets/3d_kit/creatures/`** (10 Flaggschiff-Kreaturen als `.glb` + `.obj`). Import via **`Home -> Import 3D`**.
8. **Deine Freigabe-Entscheidung danach:**
   - Schreibe kurz **„Prototyp freigegeben — starte `v3.0.0-rc4`“** (für die volle 5-Welten-/100-Kreaturen-Expansion) **ODER** nenne konkrete Änderungswünsche (+ gern echte Studio-Screenshots!).

---

## Historischer Detail-Leitfaden (`v2.3.0-rc1` Basis-Schritte)

> **Hinweis:** Die folgenden Detail-Schritte stammen aus `v2.3.0-rc1` und gelten ergänzend weiter (Dateipfad unverändert `releases/StealAndSurvive2027.rbxlx`).

### Schritt 1: Datei herunterladen & in Roblox Studio öffnen (ca. 1 Min.)

1. Lade **`releases/StealAndSurvive2027.rbxlx`** aus dem GitHub Pre-Release **`v3.0.0-rc3.1`** herunter.
2. Öffne die Datei direkt per Doppelklick in **Roblox Studio** (aktuelle 2026-Version).
3. Prüfe im **Explorer** unter `Lighting` (Unified Lighting):
   - Empfohlen für hellen stilisierten Look: `LightingStyle = Soft`, `PrioritizeLightingQuality = Enabled`.
   - `ClockTime = 14.0`, `Brightness = 2.0`.
4. Öffne das **Output-Fenster** (`View -> Output`).

---

## Schritt 2: Solo-Playtest starten (`F5`) & Erste 10 Sekunden prüfen

1. Drücke **`F5` (Play)**.
2. **Prüfe im Output-Fenster:**
   - Keine roten `[ERROR]`-Meldungen.
   - Server meldet: `STEAL & SURVIVE 2027 v2.3.0-rc1 is LIVE and ready ... FailedSteps=0`.
   - Client meldet: `Ready ... v2.3.0-rc1 (Tutorial [H] + 12 UI Panels + Gamepad + 12 Locales)`.
   - Audio gibt **keine** Fehler aus (alle 36 WAVs haben absichtlich `AssetId = nil` bis zum eigenen Upload).
3. **Erster visueller Eindruck (Spawn auf `NexusRing_1`):**
   - Steht deine Figur stabil auf dem Boden (kein Fallen ins Leere)?
   - Ist die Sichtlinie zum zentralen Rift-Monument frei und klar?
   - Kein Bodenflackern / Z-Fighting beim Drehen und Laufen?
   - Keine überstrahlenden Neon-Wände oder störendes Blitzen?

---

## Schritt 3: Zentralen Nexus & die 3 neuen Bezirke ablaufen

Laufe einmal im Kreis rund um den Nexus (`r ≈ 88`) und prüfe:

- [ ] **67.5° — Grand Market District & Creature Exhibition Gallery:** Marmor-Plattform, 2 Marktstände (`MARKET STALL`, `TRADE BOOTH`) mit lesbaren Schildern, 3 Ausstellungs-Podeste mit Figuren, 2 Pflanzenkübel. Kein Überlappen!
- [ ] **112.5° — Upgrade & Evolution Lab + Event-Bühne + Leaderboard-Turm:** `UPGRADE LAB`, `EVOLUTION LAB`, `GLOBAL RANKINGS`-Turm, 2-stufige `LIVE EVENTS`-Bühne. Alle Schilder scharf & lesbar?
- [ ] **247.5° — Fountain Garden & Social Amphitheater:** Kopfsteinpflaster-Platz, 3-stufiger Brunnen mit Eis-Wasserflächen, 2 Holz-Sitzreihen, 4 Parkbäume.

---

## Schritt 4: Alle 4 Biome einzeln betreten & vergleichen (`r ≈ 138`)

Prüfe, dass **jedes Biom eigene Geometrie & eigene Materialien** hat (kein Farbtausch!):

- [ ] **Solar Spire (`337.5°`):** Sandstein-Terrasse, 5-stufige goldene Pyramide mit begehbarer Front-Treppe, 2 Solar-Spiegel-Kollektoren, 2 Oasen-Palmen.
- [ ] **Cryo Vault (`202.5°`):** Schnee-Plattform, `CRYO RESEARCH LAB` mit Radar-Mast, 4 unterschiedlich hohe Gletscher-Eisspitzen, vorderer Eis-Torbogen.
- [ ] **Verdant Dome (`22.5°`):** Gras-Wiese, abgestufte Wasserfall-Klippe mit Wasser-Vorhang & Kiesel-Becken, 2 riesige 3-stufige Fantasie-Bäume, bemooster Stein-Ruinenbogen.
- [ ] **Void Caldera (`157.5°`):** Basalt-Plattform, 3-stufiger Obsidian-Vulkan mit `CrackedLava`-Kern, 2 Magma-/Violett-Risse (ohne Überlappung mit Vulkan!), 2 Rift-Obelisken, 3 schwebende Basalt-Inseln über dem Vulkan.

---

## Schritt 5: Erhöhtes Gelände, Rampen, Himmelsbrücken & geheime Relikte (`r ≈ 178`)

1. Laufe hinter einem Biom (z. B. **SolarMesa** hinter Solar Spire) zur **5-stufigen Rampe**.
2. [ ] Kommst du **ohne zu springen / ohne Hängenbleiben** flüssig die Treppe hoch?
3. [ ] Überquere die **Holz-Himmelsbrücke (`WoodPlanks`)** zur rechten Plattform — tragen Kollisionen und Geländer zuverlässig?
4. [ ] Ist das goldene **Secret Relic** auf dem Podest sichtbar?
5. Wiederhole stichprobenartig bei **CryoRidge**, **VerdantBluff** und **VoidCrag**.

---

## Schritt 6: PvP-Arena-Stadion (`292.5°`) prüfen

- [ ] Opt-in PvP-Duellring (`r = 90`) klar getrennt vom Stadion (`r = 134`).
- [ ] 2 dreistufige **Zuschauertribünen** (Team A Cyan / Team B Koralle).
- [ ] 2 **Safe Prep Zones** (`SAFE PREP A` / `SAFE PREP B`) mit lesbarer Beschriftung.
- [ ] 2 symmetrische **Deckungspfeiler** & Scoreboard-Turm (`OPT-IN • FAIR • NO P2W`).

---

## Schritt 7: Eigene Basis & sichtbare Level-Upgrades (Floor 1 → 2 → 3)

1. Folge dem Wegweiser zu deiner zugewiesenen Spieler-Basis (`PlotPad_1..8`).
2. [ ] **Floor 1 (Starter HQ):** 2 seitliche Metall-Brüstungsfinnen (`BaseTierFin_1_L/R`) sauber oben auf der Rückwand-Kante.
3. Upgrade im Basis-Menü (oder per Studio Server Command Bar für schnellen Test) auf **Floor 2** und **Floor 3**:
   - [ ] **Floor 2 (Advanced HQ):** Zentraler Metall-Energiebogen (`BaseAdvancedCrest_2`) erscheint.
   - [ ] **Floor 3 (Citadel HQ):** Goldene Zitadellen-Krone (`BaseCitadelCrown_3`) + hoher Sky-Beacon-Turm (`BaseCitadelSpire_3`) erscheinen — **null Z-Fighting!**

---

## Schritt 8: Kreaturen, Evolutionen & Animationen

1. Sammle 3+ wilde Kreaturen mit **`[E]`** ein und platziere sie in deiner Basis.
2. [ ] Zeigen verschiedene Arten **unterschiedliche Ohren/Kämme/Wangen/Schwanz-Details** & klare Silhouetten?
3. [ ] Führe eine **3-zu-1 Fusion** auf **Stage 2 (`Mk.II`)** und **Stage 3 (`Mk.III`)** durch:
   - `Mk.II`: Krone + 2 Spitzen + Schulterpanzerung + 2 Hörner.
   - `Mk.III`: Goldkrone + 3 Spitzen + Flügelkämme + schwebende Kristall-Splitter + Brustmedaillon.
4. [ ] Laufen Kreaturen-Animationen flüssig im Nahbereich und ohne Ruckeln in der Ferne?

---

## Schritt 9: UI, Tutorial (`[H]`), Mobil-Vorschau, Grafik-Profile & Kamera

1. Drücke **`[H]`** und teste den **permanenten Tutorial-Button**:
   - [ ] Alle 6 Kapitel + neuer Referenz-Eintrag *„Grafik-Profile, Kamera & 4-Kanal-Audio“* lesbar.
   - [ ] Überspringen & Wiederholen funktionieren **ohne doppelte Belohnungen**.
2. Öffne die **Device-Emulation** (`Test -> Device`, z. B. iPhone / kleines Android-Handy):
   - [ ] Alle Buttons groß genug (`>= 48 px`), kein abgeschnittener Text, HUD verdeckt nicht die Mitte.
3. Teste in den **Einstellungen**:
   - [ ] **Reduced Motion** ein/aus (keine unerwünschte Kamerabewegung / kein Screen Shake).
   - [ ] **Low Graphics / Grafik-Profil** (`LOW` / `MEDIUM` / `HIGH`) — keine Flacker-Fehler beim Umschalten!
4. Öffne mit **`F8`** das Dev-Diagnose-Panel (nur im Studio / für Creator sichtbar).

---

## Schritt 10: Performance-Messung auf Ziel-Hardware (z. B. GT 1030 / Android)

1. Drücke **`Shift + F3`** (Summary Stats) und **`Ctrl + F6`** (MicroProfiler).
2. Notiere echte Werte für **`LOW`**, **`MEDIUM`** und **`HIGH`**:
   - FPS im Nexus (mit Blick auf alle 4 Biome)
   - Draw Calls & Triangle Count
   - RAM / Lua Heap (`F9 -> Memory`)
   - GPU Frame Time (ms)

---

## Schritt 11: Multiplayer-Verifikation (Gate 11)

1. `Test -> Clients and Servers -> Local Server` mit **2**, **4** und (falls RAM reicht) **8 Players** starten.
2. Optional im Server Command Bar **`scripts/studio-multiplayer-qa.luau`** ausführen.
3. Prüfe: Jeder Spieler erhält eigenen Plot, faire Raids brechen bei Disconnect/Tod/Schild sauber ab, keine doppelten Kreaturen, keine Script-Fehler.

---

## Schritt 12: Optionaler Audio- & Branding-Upload (nur durch dich als Creator!)

- **36 originale WAV-Dateien** liegen in `assets/audio/`:
  - In Studio: `View -> Asset Manager -> Audio -> Bulk Import` → `assets/audio/*.wav`.
  - Zugewiesene `rbxassetid://<ID>` in `src/shared/Config/AudioConfig.luau` eintragen.
- **Upload-fertige 2026-Roblox-Branding-Dateien** liegen in `assets/marketing/roblox_ready/`:
  - Icon: `game_icon_512x512.png` (`512×512`)
  - Thumbnails: `*_1920x1080.jpg` (`1920×1080`, **alle `< 550 KB`**, weit unter dem `3 MB`-Limit!)
  - *(Hinweis: Das sind originale Konzept-/Promo-Artworks — mache für zusätzliche Authentizität gern noch 2–3 echte In-Game-Screenshots nach Schritt 3–4!)*
