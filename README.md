# STEAL & SURVIVE 2027 — `v2.3.0-rc1` (`NEXT GENERATION VISUAL EXPERIENCE`)

> **Release Candidate Status:** **Pre-Release** · **`852 / 852` automatisierte Luau-`0.748`-Tests BESTANDEN (`0` Fehler)** · **`0` Security-Errors / `0` Warnings** · **Budget: CHF 0**  
> ⚠️ **Gate 10 (echte Roblox Studio visuelle Verifikation)** und **Gate 11 (echte Roblox Studio Multiplayer-Verifikation)** sind **PENDING** — eine Live-Veröffentlichung auf Roblox erfolgt erst nach manueller Prüfung in Roblox Studio (siehe `STUDIO-VISUAL-TEST-GUIDE-DE.md`).

---

## Highlights in `v2.3.0-rc1` (Phase 7)

- **Original Art Direction (`ART-DIRECTION.md`, `ArtPalette.luau`):** *Luminous Rift-Futurism 2027* — helle, kontraststarke Tageslicht-Paletten (`ClockTime = 14.0`), `0` Default-Bloom, `0` Neon/ForceField/Glass in Welt & Basen, **100 % RC4 Zero-Z-Fighting-konform** (`>= 0.14` Studs Trennung, `0` 3D-OBB-Überschneidungen).
- **Grand Nexus Redesign (`WorldLandmarkBuilder.luau`):**
  - **Grand Market District & Creature Exhibition Gallery (`67.5°`):** Marmor-Deck, 2 Marktstände mit `SurfaceGui`-Schildern, 3 Ausstellungs-Podeste mit stilisierten Kreaturen-Trophäen & Pflanzenkübeln.
  - **Upgrade Lab, Evolution Lab, Leaderboard Tower & Live Event Stage (`112.5°`):** Forschungsgebäude, globale Ranglisten-Säule und 2-stufige Event-Bühne.
  - **Interactive 3-Tier Fountain Garden & Social Amphitheater (`247.5°`):** 3-stufiger Brunnen, Holz-Sitzreihen & 4 Parkbäume.
- **4 visuell eigenständige Biome (`r = 138`, keine Farb-Kopien!):**
  - **Solar Spire (`337.5°`):** `Sandstone`-Terrasse, 5-stufige goldene Pyramide + begehbare Front-Rampe, Solar-Spiegel-Array, Oasen-Palmen.
  - **Cryo Vault (`202.5°`):** `Snow`-Deck, Frozen Research Lab mit Radar, 4 Gletscher-Eisspitzen, Eis-Torbogen.
  - **Verdant Dome (`22.5°`):** `Grass`-Deck, Wasserfall-Klippe mit Vorhang & Kiesel-Becken, 2 riesige 3-stufige Fantasie-Bäume, bemooster Stein-Ruinenbogen.
  - **Void Caldera (`157.5°`):** `Basalt`-Deck, 3-stufiger Obsidian-Vulkan mit `CrackedLava`-Kern, Magma-Risse, 2 Rift-Obelisken, 3 schwebende Basalt-Inseln.
- **Erhöhtes Gelände, Himmelsbrücken & geheime Relikte (`r = 178`):** 8 äußere Klippen-Plateaus mit 5-stufigen Rampen (`step <= 1.2` Studs), 8 `WoodPlanks`-Himmelsbrücken mit Geländern & **4 geheime Erkundungs-Relikte** (`SolarMesa`, `CryoRidge`, `VerdantBluff`, `VoidCrag`) inkl. DE/EN-Hinweisen.
- **PvP-Arena-Stadion (`292.5°`):** 2 dreistufige Zuschauertribünen, sichere Vorbereitungszonen (`SAFE PREP A/B`), symmetrische Deckungspfeiler & Scoreboard (`OPT-IN • FAIR • NO P2W`).
- **Sichtbare Basis-Progression (`BaseService.luau`):** Floor 1 (Starter HQ: Brüstungsfinnen) → Floor 2 (Advanced HQ: Energie-Bogen) → Floor 3 (Citadel HQ: goldene Krone + Sky-Beacon-Spire) über alle 8 Spieler-Plots.
- **Alle 100 Kreaturen + Evolutionen (`CreatureModelBuilder.luau`):** 10 visuelle Archetypen, 100 einzigartige `VisualSignature`-Kombinationen (Wangen, Ohren/Hörner, Rückenkamm, Schwanz-Ornament), dramatische Evolution (`Mk.I → Mk.II → Mk.III`: Krone, Spitzen, Schulterpanzerung, Hörner, Flügelkämme, Orbital-Kristalle, Brustmedaillon).
- **15-State Animations-Engine (`AnimationController.luau`):** `idle`, `walking`, `running`, `jumping`, `flying`, `sleeping`, `eating`, `happiness`, `surprise`, `collection`, `evolution`, `celebration`, `following`, `returning`, `rare_reveal` + **3-Band-Distanz-Drosselung** (`1× / 0.5× / 0.25× / 0×`).
- **Komfort-Kamera (`CameraController.luau`):** Optionale Übergänge (`Inspect`, `Evolution`, `BaseShowcase`, `Intro`, `Victory`), garantiert immer Rückgabe an `Enum.CameraType.Custom`, `ReducedMotion`-konform.
- **3 Grafik-Profile (`LOW` / `MEDIUM` / `HIGH`):** Adaptive FPS-Anpassung + manueller Override, gezielt optimiert für **Athlon 3000G / GT 1030 / 8 GB RAM / Low-End-Android**; kontrollierte Einmal-Partikelbudgets (`12 / 28 / 48`, `Rate = 0`).
- **36 originale WAV-Dateien & 4-Kanal-Mixer (`SoundController.luau`):** 24 bestehende + 12 neue WAVs (4 Biom-Ambientes, 4 Kreaturen-Stimmungen, 4 Fanfaren), unabhängige Lautstärken für `Music`, `SFX`, `UI`, `Environment`. **Alle `AssetId = nil`** (keine erfundenen IDs!).
- **Upload-fertiges 2026-Roblox-Branding (`assets/marketing/roblox_ready/`):** 4 neue originale Konzept-Artworks + exakt skalierte Exporte (`512×512` Icons, `1920×1080` JPGs **`< 550 KB`**, weit unter dem `3 MB`-Limit). *Hinweis: Konzept-/Promo-Artwork, keine In-Game-Screenshots.*
- **100 % Erhalt aller Phase-6-Systeme:** 100 Kreaturen, 6 Tutorial-Kapitel (`[H]` + permanenter Button, First-5-Minutes-Blueprint), 12 UI-Panels, 14 faire Monetarisierungs-Produkte (`0` Fake-IDs, `0` P2W, `0` Gambling), DataStore-Härtung, Anti-Cheat, Raid-Locks, `EconomyLedgerService`, `SocialService`, `ServerHealthService` & `F8`-Dev-Overlay.

---

## Direkter Download (`v2.3.0-rc1`)

- **Roblox Studio Place (`.rbxlx`):** `https://github.com/Nate8645/Nate/raw/v2.3.0-rc1/releases/StealAndSurvive2027.rbxlx`
- **Komplettes SourceKit (`.zip`):** `https://github.com/Nate8645/Nate/raw/v2.3.0-rc1/releases/StealAndSurvive2027-SourceKit.zip`
- **GitHub Pre-Release:** `https://github.com/Nate8645/Nate/releases/tag/v2.3.0-rc1`

---

## Lokale Verifikation ausführen

```bash
bash scripts/run-tests.sh
```

| Gate | Prüfung | Ergebnis (`v2.3.0-rc1`) |
|---|---|---|
| `[1/7]` | StyLua Formatierung | Skip (nicht installiert) |
| `[2/7]` | `luau-compile` (alle `.luau`) | **87 / 87 PASS** (`0` Syntaxfehler) |
| `[3/7]` | `luau-analyze --mode=strict` | **11 / 11 PASS** (`0` TypeErrors) |
| `[4/7]` | Statisches Security-Audit | **0 Errors, 0 Warnings** (`65` First-Party + `10` Vendor + `11` Client-Controller) |
| `[5/7]` | Luau `0.748` VM Test-Suiten (8 Suiten) | **852 / 852 PASS** (`737` bestehend + `115` neu) |
| `[6/7]` | `.rbxlx` + `SourceKit.zip` Build | **101 Instanzen, 75 Scripts** |
| `[7/7]` | Gepacktes XML-Audit + Simulatoren | **0 Errors** · Economy (90d) & Scale (1M CCU) PASS |

---

## Dokumentations-Übersicht (12 Kern-Dokumente)

1. `README.md` — Projektübersicht & Schnellstart
2. `CHANGELOG.md` — Vollständige Versionshistorie
3. `ART-DIRECTION.md` — Visuelle Identität, Paletten, Marktanalyse & 45 GitHub-Repos
4. `WORLD-DESIGN.md` — Nexus, 4 Biome, Gelände, Brücken, PvP-Stadion & Basen
5. `CREATURE-DESIGN.md` — 100 Arten, 10 Archetypen, Evolutionen & 15-State-Animationen
6. `ASSET-MANIFEST.md` — Vollständiges Inventar (36 WAVs, 18 PNGs, 9 Roblox-Ready-Exporte) inkl. SHA-256
7. `GRAPHICS-OPTIMIZATION.md` — Unified Lighting, 3 Grafik-Profile (`LOW/MEDIUM/HIGH`) & Budgets
8. `UI-UX-GUIDELINES.md` — Designsystem, 12 Panels, Kamera, Barrierefreiheit & First-5-Min-UX
9. `STUDIO-VISUAL-TEST-GUIDE-DE.md` — Schritt-für-Schritt-Testanleitung auf Deutsch (Gate 10 & 11)
10. `SECURITY-AUDIT.md` — Quellcode- & `.rbxlx`-XML-Sicherheitsbericht
11. `PERFORMANCE-REPORT.md` — Offline-Benchmarks vs. noch offene Hardware-Messungen
12. `RELEASE-CHECKLIST.md` — Alle 11 Release-Abnahme-Gates (ehrlicher Status)
