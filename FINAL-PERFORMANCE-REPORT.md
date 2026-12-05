# FINAL PERFORMANCE & HARDWARE COMPATIBILITY REPORT (`v3.0.0-rc2` — Creature Performance Hotfix)

## Update `v3.0.0-rc7` (`2026-12-05`) — Offline-Luau-VM-Messungen *(KEINE echten Roblox-GPU-FPS!)*

- **8 Spieler × 1.000 Ökonomie-Ticks:** `94,95 ms` (`0,095 ms/Tick`)
- **10.000 FNV-1a-Experimentzuweisungen:** `115,14 ms`
- **40 Multi-Part-Kreaturen × 60 Frames (`BulkMoveTo`, `MEDIUM`, lokale `luau 0.748` VM):** `195,36 ms` (`3,256 ms/Frame`)
- **Biom-Ambience-Erkennung (`rc6`):** Auf **2 Hz** (`0,5 s` Akkumulator) gedrosselt — vernachlässigbare CPU-Last.
- **Echte Zielhardware-FPS (Athlon 3000G / GT 1030 / 8 GB RAM / Mobile / Tablet):** **`BLOCKED` / noch in Roblox Studio mit `[F8]` zu messen!**


**Stand:** `2026-12-05`  
> ⚠️ **Wichtige Klarstellung:** Die Zahlen in Abschnitt 1 sind **Offline-CPU-Messungen in der Luau-`0.748`-CLI-VM** — **KEINE echten Roblox-Studio-/GPU-FPS!** Echte FPS, Frame-Times & Kreaturen-Update-Zeiten misst du direkt in Roblox Studio mit **`[F8]`** (bzw. dem Studio-Button **`PERF [F8]`** unten links).

---

## 1. Behobene Echtzeit-Ursachen aus dem Studio-Test von `v3.0.0-final-rc`

Im echten Roblox-Studio-Test bestanden **alle 8 Basis-Gameplay-Checks**, aber die **Kreaturen-Bewegung war sichtbar ruckelig, abgehackt und unnatürlich**. Das Tiefen-Audit identifizierte folgende echte Engine-Ursachen — alle in **`v3.0.0-rc2`** behoben:

1. **4-Hz-Server-`PivotTo`-Teleporting entfernt:** `CreatureService` (`TrailModel`), `RaidService` (`HeistEcho`/`HeistCore`) und `EventService` (`GiantTitanParade`) riefen in einer `task.wait(0.25)`-Schleife (4×/s!) serverseitig `model:PivotTo()` auf — getragene Kreaturen & der Titan sprangen **~4–5 Studs pro Tick** und replizierten `18–38` verankerte Parts 4×/s! → Ersetzt durch clientseitige **RenderStepped-Interpolation & begrenzte Dead-Reckoning (`<= 0.35 s`)**; Server bleibt 100 % autoritativ.
2. **Globales Frame-Skipping für nahe Kreaturen entfernt:** `AnimationController` übersprang unter `54 FPS` jeden 2. Frame (`~20–25 Hz`) und unter `32 FPS` 2 von 3 Frames (`~8–10 Hz`) für **ALLE** Kreaturen — selbst direkt vor der Kamera! → **Nahe Kreaturen (`LOD 0`, `<= 42 %` Cull-Distanz) und getragene Kreaturen laufen jetzt auf `LOW`, `MEDIUM` und `HIGH` JEDEN Render-Frame flüssig.**
3. **Batch-Rendering statt per-Model-`PivotTo()`:** Pre-cached lokale Part-Offsets (`ToObjectSpace`), `ObjectPool`-Rig-Wiederverwendung, **ein einziger `workspace:BulkMoveTo(..., Enum.BulkMoveMode.FireCFrameChanged)`-Aufruf pro Frame** statt Dutzender Einzel-`PivotTo`-Traversals.
4. **Physik-Broadphase entlastet:** `CanTouch = false` & `Massless = true` auf allen Kreaturen-Parts (`CreatureModelBuilder`).
5. **Kamera-gekoppeltes `RenderStepped`:** Client nutzt jetzt `RunService.RenderStepped` statt `Heartbeat` (eliminiert 1 Frame Latenz/Jitter relativ zur Kamera).
6. **Natürliche Animation statt „Mikrowellen-Drehteller“:** Statt endlosem `360°`-Spinnen wechseln Boden-Kreaturen weich (`smoothstep`, `0.28 s`) zwischen **`idle`** (Atmen, Kopf-Umschauen, Schwanzwedeln) und begrenztem **`walking`** (`<= 2.6` Studs Radius — sicher in Server-Pickup-Toleranz `< 16` Studs!), Flieger gleiten in sanften Achten mit Schulter-Flügelschlag, Schlangen/Fische schlängeln segmentweise, Köpfe & Augen teilen einen gemeinsamen Pivot (kein Ablösen!).
7. **Frustum-Culling + GPU-LOD für GT 1030:** Off-Screen-Kreaturen (außerhalb Sichtkegel + `18`-Stud-Nahblase) werden übersprungen; dynamische `PointLight`s strikt budgetiert (**`LOW = 4` / `MEDIUM = 10` / `HIGH = 20`**); `RaritySparkles`-Rate skaliert; Mikro-Details (`EyeGlint`, `SpeciesCheekMark_*`, `EvolutionSpire_*`, `EvolutionOrbitalShard_*`) per `LocalTransparencyModifier = 1` auf Distanz ausgeblendet.
8. **Kein Rebuild-Spike in der Basis:** `BaseService.RefreshDeployedCreatures` diffed bestehende Modelle per `DeployKey` statt `ClearAllChildren()`.
9. **`LOW | MED | HIGH` endlich im Settings-Menü & Server verdrahtet** (`UpdateSettings("GraphicsProfile", ...)`).

---

## 2. Gemessene Offline-Luau-VM-Benchmarks (`luau 0.748`, `2026-12-05`)

| Benchmark | Typische Zeit (local VM) | Pro Einheit | Budget-Ziel | Status |
|---|---:|---:|---:|---|
| `40 Multi-Part-Kreaturen × 60 Frames (BulkMoveTo, MEDIUM)` | **`~108 ms`** | **`~1.80 ms/Frame`** *(reines Lua-Mock)* | `< 2,000 ms` | **PASS** |
| `8 Spieler × 1,000 Economy-Ticks` | `~95–136 ms` | `~0.10–0.14 ms/Tick` | `< 250 ms` | **PASS** |
| `10,000 batched 64-Shard Community-Ops` | `~2.8–3.1 ms` | `0.0003 ms/Op` | `< 50 ms` | **PASS** |
| `100-Spieler load → mutate → save → release` | `~16–21 ms` | `~0.16–0.21 ms/Spieler` | `< 200 ms` | **PASS** |
| `8-Spieler × 1,000-Tick v2 Omega Soak` | `~59–77 ms` | `~0.06–0.08 ms/Tick` | `< 250 ms` | **PASS** |
| `10,000 FNV-1a Experiment-Zuweisungen` | `~114–121 ms` | `~0.012 ms/Spieler` | `< 250 ms` | **PASS** |

---

## 3. Grafik-Profile für Ziel-Hardware (`Athlon 3000G / GT 1030 / 8 GB RAM`)

| Grafik-Profil | Cull-Distanz | Nahe Kreaturen (`LOD 0`) | Max. `PointLight`s | Partikel-Skalierung | Detail-LOD |
|---|---:|---|---:|---:|---|
| **`LOW`** | **`105` st** | **Jeder Frame** (`<= 44` st) + Primär-Gliedmaßen | **`4`** | `0.25×` (nur `<= 28` st) | Versteckt `> 42` st |
| **`MEDIUM`** *(Default)* | **`165` st** | **Jeder Frame** (`<= 69` st) + volle Artikulation | **`10`** | `0.60×` | Versteckt ab `LOD 2` |
| **`HIGH`** | **`235` st** | **Jeder Frame** (`<= 99` st) + Artikulation bis `LOD 1` | **`20`** | `1.00×` | Alle sichtbar |

- Alle 3 Profile erhalten **100 % identisches Gameplay** (`ProximityPrompt`, Pickup, Combat, Income, alle **100** Kreaturen-Spezies!).

---

## 4. Studio-Performance-Diagnose (`[F8]` / `Shift+F4` / Button `PERF [F8]`)

Nur in **Roblox Studio** (für normale Live-Spieler unsichtbar!) zeigt das Overlay live alle 7 Echtzeit-Kennzahlen:
- **Client FPS** · **Frame Time (Ø / 1s Peak ms)** · **Creature Update Time (ms) & `BulkMoveTo` Parts/Frame**
- **Active / Rendered / Stepped Creatures** (+ Frustum-/Distanz-Culled & `LOD Near/Mid/Far/Culled`)
- **Animation Update Frequency (Hz)** · **Network Update Frequency (Hz)** · **RigPool Reuse %**
- **Automatische Bottleneck-Diagnose (`Diagnosis ->`):** unterscheidet sofort zwischen `OK`, `MOVEMENT_LOGIC` (CPU > 4 ms), `NETWORK_DELAY` (veraltete Server-Snapshots), `RENDERING_GPU_OR_OTHER` (GT 1030 / Viewport / Non-Creature-Last) und `FRAME_SPIKE`.

---

## `v3.0.0-rc5` Performance-Nachtrag (Offline Luau-`0.748`-VM — KEINE echten Engine-FPS!)

- **Welt-Teile:** `2,795` sichtbare Parts (`100 % Anchored`, `CanTouch = false`, `0` `Neon`/`ForceField`/`Glass`, `0` 3D-OBB-Overlaps, `PointLight.Shadows = false`).
- **Animierte Umwelt-Skulpturen (`SS27_AnimatedEnvProp`):** `5` Props, distance-culled (`<= 110` Studs auf `LOW`, `<= 210` auf `MEDIUM`/`HIGH`) & auf `LOW` nur jeden 2. Frame aktualisiert.
- **100 Kreaturen (`BulkMoveTo` + `.glb`-Budget):** Prozedurale `rc5`-Identität fügt nur ~`4–7` leichte `Anchored`/`CanTouch=false`/`Massless`-Parts hinzu; exportierte `.glb`-Meshes liegen bei durchschnittlich **`894.2` Tris/Kreatur** (GT 1030 / Athlon 3000G / 8 GB RAM / Low-End-Smartphone-freundlich).
- **Offline-VM-Richtwerte (`run-tests.sh`):** 40 Multi-Part-Kreaturen × 60 Frames ≈ `2.87 ms/Frame` (reale Roblox-GPU/CPU-FPS stehen auf **`PENDING OWNER VERIFICATION` via `[F8]`**!).

---

## `v3.0.0-rc7` Speicher-Härtung & Aktuelle Offline-VM-Messwerte (`2026-12-04`)

> **Wichtiger Ehrlichkeitshinweis:** Alle folgenden Zahlen sind **reine Offline-Luau-0.748-CLI-VM-Timings** auf Linux x86_64 — **KEINE** echten Roblox-Client-GPU-FPS (GT 1030 / Athlon 3000G / Mobile erfordern reale Engine-Messung mit `[F8]`).

- 8 Spieler × 1.000 Ökonomie-Ticks: **`113,38 ms`** (`0,113 ms/Tick`)
- 10.000 FNV-1a-Experiment-Zuweisungen: **`112,35 ms`**
- 40 Multi-Part-Kreaturen × 60 Frames (`BulkMoveTo`, `MEDIUM`, lokale VM): **`172,74 ms`** (`2,879 ms/Frame`)
- **Neu behobene Langzeit-Speicher-Risiken (`rc7`):** `EventService.CleanupPlayer` (beseitigt `bossLastAttackAt`-Leak), `DataService` `MAX_EMERGENCY_SNAPSHOTS = 128` (älteste Verdrängung), `RevenueAnalyticsService` Bucket-Caps (`31` UTC-Tage / `12` Monate), `AtmosphereController` `biomeConn`-Disconnect bei Re-Init.
