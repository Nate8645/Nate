# PERFORMANCE REPORT — STEAL & SURVIVE 2027 (`v2.3.0-rc1`)

**Datum:** 2026-12-04 · **Laufzeitumgebung:** Linux Sandbox · Luau `0.748` CLI VM (`--!strict`).

> ⚠️ **Wichtige ehrliche Abgrenzung:** Die folgenden Messwerte sind **reproduzierbare Offline-CPU-Benchmarks** in der Luau-`0.748`-VM sowie offline simulierte Quoten-/Ökonomiemodelle. Sie sind **KEINE echten GPU-FPS-, Draw-Call- oder VRAM-Messungen** auf Roblox Studio / AMD Athlon 3000G / NVIDIA GT 1030 / Android. Echte Rendering-Messungen müssen im Rahmen von **Gate 10** laut `STUDIO-VISUAL-TEST-GUIDE-DE.md` durchgeführt werden!

---

## 1. Gemessene Offline-VM-Benchmarks (`v2.2.0-rc1` vs. `v2.3.0-rc1`)

Ausgeführt per alleinstehendem `bash scripts/run-tests.sh`:

| Benchmark | `v2.2.0-rc1` | `v2.3.0-rc1` | Budget / Ziel | Status |
|---|---:|---:|---:|---|
| 8 Spieler × 1.000 Economy-Ticks | `86.44 ms` | **`95.86 ms`** (`0.096 ms/tick`) | `< 250 ms` | **PASS** |
| 10.000 batched 64-Shard Community-Ops | `2.83 ms` | **`2.48 ms`** | `< 50 ms` | **PASS** |
| 100-Spieler Load→Mutate→Save→Release Soak | `19.49 ms` | **`15.98 ms`** (`0.160 ms/Spieler`) | `< 200 ms` | **PASS** |
| 8 Spieler × 1.000-Tick v2 Omega Soak | `59.43 ms` | **`64.54 ms`** (`0.065 ms/tick`) | `< 250 ms` | **PASS** |
| Server Full Boot (`WorldBuilder.Build` + 21 Services) | `~11 ms` | **`14–16 ms`** (`WorldBuilder`: `4–6 ms`) | `< 1.000 ms` | **PASS** |
| Client Full Boot (`11` Controller + 12 Panels) | `~18 ms` | **`19 ms`** | `< 1.000 ms` | **PASS** |
| Gesamte 7-Gate-Pipeline (inkl. 852 Tests + `.rbxlx` + `.zip`) | `5.52 s` | **`5.50 s`** | `< 30 s` | **PASS** |

---

## 2. Visuelle Architektur-Budgets (`v2.3.0-rc1`)

| Metrik | Wert | Optimierungsmaßnahme |
|---|---|---|
| Zusätzliche Landmark-3D-Teile (`WorldLandmarks_v23`) | **`>= 200` statische `Anchored`-Boxen** | `CanTouch = false`, `CastShadow = false` auf Deko/Trims/Wasser |
| Verbotene teure/instabile Materialien (Welt & Basen) | **`0`** (`Neon`, `ForceField`, `Glass`) | Reines stilisiertes PBR ohne Z-Fighting |
| Creature `AuraLight.Shadows` | **`false`** (100 % der Kreaturen) | Verhindert dynamische Schatten-Explosion bei 8 vollen Basen |
| Animations-Drosselung (`AnimationController`) | **3-Band** (`1× / 0.5× / 0.25× / 0×`) | Cull-Radien: `LOW=105`, `MEDIUM=165`, `HIGH=235` Studs |
| Partikel-Budgets (`VisualEffectsController`) | **One-Shot (`Rate = 0`)**: `12 / 28 / 48` | Kurze Lebensdauer (`0.45–1.10 s`), automatisches `Destroy()` |
| `.rbxlx`-Dateigröße | **`1,216.5 KB`** (`101` Instanzen, `75` Scripts) | Schnell ladbar in Roblox Studio (`StreamingEnabled = false`) |
| Offline-Economy- & Scale-Simulatoren | 5 Archetypen × 90d & `100..1M` CCU | **PASS** (100 % F2P, keine Quota-Überschreitung) |

---

## 3. Ziel-Hardware-Checkliste (noch offen für Gate 10 in Roblox Studio)

- [ ] **AMD Athlon 3000G / NVIDIA GT 1030 / 8 GB RAM (`LOW` & `MEDIUM`):** Ziel ≥ 45–60 FPS im Nexus.
- [ ] **Low-End Android / älteres Smartphone (`LOW`):** Ziel stabile ≥ 30 FPS ohne thermisches Throttling.
- [ ] **MicroProfiler (`Ctrl+F6`) & Memory (`F9`):** Echte Draw-Call-, Triangle- und GPU-ms-Werte erfassen.
