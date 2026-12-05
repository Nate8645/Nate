# FINAL PERFORMANCE & HARDWARE COMPATIBILITY REPORT (`v3.0.0-final-rc`)

**Stand:** `2026-12-05`  
> ⚠️ **Wichtige Klarstellung:** Die Zahlen in Abschnitt 1 sind **Offline-CPU-Messungen in der Luau-`0.748`-CLI-VM** — **KEINE echten Roblox-Studio-/GPU-FPS!** Echte FPS und RAM-Werte müssen auf realen Geräten in Roblox Studio gemessen werden (Abschnitt 3).

---

## 1. Gemessene Offline-Luau-VM-Benchmarks (`luau 0.748`, `2026-12-05`)

| Benchmark | Gemessene Zeit | Pro Einheit | Budget-Ziel | Status |
|---|---:|---:|---:|---|
| `8 Spieler × 1,000 Economy-Ticks` | `~95–136 ms` | `~0.10–0.14 ms/Tick` | `< 250 ms` | **PASS** |
| `10,000 batched 64-Shard Community-Ops` | `~3.1 ms` | `0.0003 ms/Op` | `< 50 ms` | **PASS** |
| `100-Spieler load → mutate → save → release` | `~17–21 ms` | `~0.17–0.21 ms/Spieler` | `< 200 ms` | **PASS** |
| `8-Spieler × 1,000-Tick v2 Omega Soak` | `~59–77 ms` | `~0.06–0.08 ms/Tick` | `< 250 ms` | **PASS** |
| `10,000 FNV-1a Experiment-Zuweisungen` | `~116–119 ms` | `~0.012 ms/Spieler` | `< 250 ms` | **PASS** |

---

## 2. Eingebaute Optimierungen für Ziel-Hardware

**Unterstützte Zielgeräte:** **AMD Athlon 3000G · NVIDIA GT 1030 · 8 GB RAM · Low-End-Smartphones · Tablets · moderne Gaming-PCs**

| Grafik-Profil | Partikel-Budget (`Constants`) | Adaptive Animation / Schatten | Empfohlene Geräte |
|---|---:|---|---|
| **`LOW`** | **`12`** (`PARTICLE_BUDGET_LOW`) | Kurze Distanz, reduzierte Effekte | Low-End-Smartphones, ältere Tablets, GT 1030 bei vollem Server |
| **`MEDIUM`** *(Default)* | **`28`** (`PARTICLE_BUDGET_MEDIUM`) | Ausgewogene Reichweite, klarer Tageslicht-Look | **Athlon 3000G + GT 1030 (8 GB RAM)**, Mittelklasse-Handys |
| **`HIGH`** | **`48`** (`PARTICLE_BUDGET_HIGH`) | Volle Animations- & Effekt-Distanz | Moderne Gaming-PCs & aktuelle Flaggschiff-Tablets |

- **Kompakte Servergröße:** `MAX_PLAYERS_PER_SERVER = 8` hält CPU, Replikation & Geometrie überschaubar.
- **RC4-Grafikstabilität:** Post-FX (`Bloom`), `CameraShake`, `PulsingNeon` & `LightingAnimations` sind standardmäßig **AUS** → spart GPU-Fillrate auf der GT 1030 und vermeidet Flackern.
- **Memory-Cleanup:** Alle Services führen `CleanupPlayer(userId)` bei `PlayerRemoving` aus (`HighlightService`, `MonetizationService`, `RaidService`, `CreatureService`, `BaseService`, `DataService`).
- **Mobile UI:** Responsive `UIScale`, `>= 48 px` Touch-Ziele, Reduced-Motion- & UI-Scale-Regler im Accessibility-Panel.

---

## 3. Praktische Echtgeräte-Testanleitung (`PENDING OWNER VERIFICATION`)

1. Öffne **`StealAndSurvive2027.rbxlx`** in Roblox Studio (oder privat veröffentlichtes Spiel).
2. Drücke **`Shift + F5`** (FPS-/Netzwerk-Summary) und **`Ctrl + Shift + F2`** (oder `[F8]` DevDiagnostics) sowie **`Shift + F4`** (Physics).
3. Teste **5 Minuten** in allen 3 Profilen (`LOW`, `MEDIUM`, `HIGH`) während Bewegung durch alle 4 Biome + aktive Kreaturen:
   - **Athlon 3000G / GT 1030 (`1080p`):** Ziel `>= 45–60 FPS` auf `MEDIUM`, `>= 60 FPS` auf `LOW`, RAM `< 2.5 GB`.
   - **Low-End-Smartphone (oder Studio Device Emulator):** Ziel flüssiges Scrollen in allen 12 Panels, keine abgeschnittenen Buttons, `>= 30 FPS` auf `LOW`.
   - **8-Spieler-Server:** Prüfe Server-Frame-Zeit in `[F8]` (`< 16.6 ms` = `60 Hz` Server-Heartbeat).
4. **Wenn FPS auf GT 1030 einbrechen:** Prüfe Studio **MicroProfiler (`Ctrl + Alt + F6`)**, setze `DEFAULT_GRAPHICS_PROFILE` auf `"LOW"` oder reduziere gleichzeitige Live-Event-Partikel.
