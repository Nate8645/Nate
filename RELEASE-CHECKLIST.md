# RELEASE CHECKLIST — STEAL & SURVIVE 2027 (`v2.3.0-rc1`)

**Version:** `2.3.0-rc1` (`NEXT GENERATION VISUAL EXPERIENCE`)  
**Branch:** `arena/b75b80b7-nate` · **Datum:** 2026-12-04 · **Budget:** CHF 0  
**Release-Typ:** **GitHub Pre-Release** (noch **nicht** als finale Live-Produktion deklariert, bis Gates 10 & 11 in echtem Roblox Studio bestanden sind!)

---

## Die 11 Release-Abnahme-Gates

| Gate | Bezeichnung | Prüfung / Nachweis | Status |
|---:|---|---|---|
| **1** | **Baseline & System-Erhalt** | Alle 100 Kreaturen, 6 Tutorial-Kapitel (`[H]` + permanenter Button), 12 UI-Panels, 14 faire Monetarisierungs-Produkte, 24+ Audio-WAVs & alle Phase-6-Multiplayer-Systeme vollständig erhalten | **PASS** *(Offline)* |
| **2** | **Art Direction & Marktrecherche** | `ART-DIRECTION.md` + `ArtPalette.luau`, 8 Top-Roblox-Referenzspiele analysiert, **`45` GitHub-Repos live verifiziert** (`≥ 30` gefordert), `0` IP-/Lizenzverstöße | **PASS** |
| **3** | **3D-Welt, Nexus, 4 Biome & Gelände** | `WorldLandmarkBuilder.luau`: Market District, Labs & Leaderboard, Fountain Garden, 4 architektonisch & materiell getrennte Biome, PvP-Stadion, 8 erhöhte Klippen + Rampen (`<= 1.2` Studs) + Brücken + 4 geheime Relikte | **PASS** *(Offline)* |
| **4** | **Kreaturen, Evolutionen & Animation** | 100/100 einzigartige `VisualSignature`s, 10 Archetypen, `Mk.I → Mk.II → Mk.III` Evolutionen (Panzerung, Hörner, Flügel, Medaillon), 15-State-Animation + 3-Band-Distanz-Drosselung | **PASS** *(Offline)* |
| **5** | **UI/UX, Kamera & First-5-Minutes** | `Theme.luau` + `Components.luau` (Evolution-Vergleichskarte, Grafik-Strip), `CameraController.luau` (garantiert `CameraType.Custom`, `ReducedMotion`), `FirstFiveMinutes`-Blueprint | **PASS** *(Offline)* |
| **6** | **Grafik-Profile, VFX & Audio** | `LOW`/`MEDIUM`/`HIGH` + adaptiv + manueller Override, 11 One-Shot-VFX (`Rate=0`, `12/28/48`), **4-Kanal-Audio-Mixer** + **36 originale WAVs** (alle `AssetId = nil`) | **PASS** *(Offline)* |
| **7** | **Zero-Z-Fighting & Geometrie-Audit** | `RC4-01..RC4-10`: **`0`** 3D-OBB-Überschneidungen, **`0`** koplanare Top-Flächen (`< 0.14` Studs), **`0`** sichtbare `Neon`/`ForceField`/`Glass` in Welt & allen 8 Floor-3-Basen | **PASS** *(Offline)* |
| **8** | **Sicherheit, Syntax & Automatisierte Tests** | `87/87` `luau-compile`, `11/11` `luau-analyze --mode=strict`, **`0` Errors / `0` Warnings** (Source + `.rbxlx`), **`852 / 852` Tests PASS** (`+115` neu) | **PASS** *(Offline)* |
| **9** | **Branding, Docs & Release-Artefakte** | 4 neue Konzept-Artworks + 9 upload-fertige 2026-Roblox-Exporte (`512×512`, `1920×1080 < 550 KB`), alle 12 Dokumente komplett, `.rbxlx` + `SourceKit.zip` gebaut, SHA-256 geprüft, Pre-Release `v2.3.0-rc1` verifiziert | **PASS** *(Build)* |
| **10** | **Echte Roblox Studio Visuelle Verifikation** | Manuelles Öffnen von `StealAndSurvive2027.rbxlx` in Roblox Studio auf Windows/macOS, `F5`-Inspektion von Beleuchtung, Materialien, Biome, Basen, Kreaturen, Rampen, UI, Mobil-Vorschau & FPS (`STUDIO-VISUAL-TEST-GUIDE-DE.md`) | **PENDING** *(Studio nicht in Sandbox)* |
| **11** | **Echte Roblox Studio Multiplayer-Verifikation** | Local Server Test (`2 / 4 / 8` Spieler) + `scripts/studio-multiplayer-qa.luau` (Plots, Raids, Disconnects, DataStore-Isolation, keine Duplikate) | **PENDING** *(Studio nicht in Sandbox)* |

---

## Ausstehende Creator-Aktionen vor Live-Publikation

1. **`releases/StealAndSurvive2027.rbxlx`** in Roblox Studio öffnen & **`STUDIO-VISUAL-TEST-GUIDE-DE.md`** (Gates 10 & 11) abarbeiten.
2. Optional: 36 WAV-Dateien (`assets/audio/*.wav`) im Studio *Asset Manager* hochladen und echte `rbxassetid://<ID>` in `AudioConfig.luau` eintragen.
3. Optional: Upload-fertige Branding-Assets (`assets/marketing/roblox_ready/`) + 2–3 echte In-Game-Studio-Screenshots auf der Roblox Experience-Seite hochladen.
4. Optional: GamePass-/DevProduct-IDs in `Monetization.luau` eintragen (standardmäßig sicher `0`).
5. Erst **nach** bestandenem Gate 10 & 11 bewusst selbst auf Roblox veröffentlichen!
