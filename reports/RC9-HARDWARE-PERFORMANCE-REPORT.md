# STEAL & SURVIVE 2027 — `RC9` Hardware Performance Report

- **Version:** `v3.0.0-rc9` · **Testdatum (UTC):** `2026-12-04`
- **Zugehöriges Gate:** `G21` (**`NOT TESTED`**)
- **Ziel-Hardware (Owner-PC):**
  - **CPU:** AMD Athlon 3000G (2 Kerne / 4 Threads)
  - **RAM:** 8 GB DDR4
  - **GPU:** NVIDIA GeForce GT 1030 (+ integrierte AMD Vega iGPU — Studio zwingend auf **GT 1030** zuweisen!)
  - **OS / Speicher:** Windows 11 · NVMe SSD
- **Ist-Umgebung dieser Sandbox:** Headless Linux `6.1.158+ x86_64` (2 vCPU, 3.8 GiB RAM, **keine GPU**).
- **WICHTIG:** **Keine einzige FPS-Zahl, kein Frametime-Wert und keine GPU/RAM-Auslastung wurde erfunden!** Alle echten Hardware-Zellen stehen ehrlich auf **`NOT MEASURED`**. Optimierungen an Rendering/Streaming werden erst vorgenommen, wenn echte Messwerte einen Engpass zeigen.

---

## 1. Echte Windows-11-Messmatrix *(noch NICHT gemessen!)*

| Profil | Auflösung | Grafikstufe | Avg FPS | 1% Low FPS | Min FPS | Avg Frame (ms) | Peak Studio Mem (MB) | Task-Mgr CPU % | Task-Mgr GPU % | System RAM (GB) | Ladezeit (s) | Status |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Solo Spawn/Base | `1280×720` | Low | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | **`NOT TESTED`** |
| Solo Spawn/Base | `1280×720` | Medium | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | **`NOT TESTED`** |
| Solo Spawn/Base | `1920×1080` | Low | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | **`NOT TESTED`** |
| Solo Spawn/Base | `1920×1080` | Medium | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | **`NOT TESTED`** |
| Boss + VFX + Dash | `1280×720` | Low/Med | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | **`NOT TESTED`** |
| Multiplayer 2P/4P/8P | `1280×720` | Low | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | `NOT MEASURED` | **`NOT TESTED`** |

---

## 2. Offline-VM-Referenzwerte *(AUSDRÜCKLICH KEINE GPU-FPS!)*

Gemessen am `2026-12-04` im headless `luau 0.748` Interpreter (reine CPU-Logik ohne Roblox-Renderer/Physik):

| Metrik (Offline Luau VM) | Gemessener Wert | Kontext |
|---|---:|---|
| Server-Boot-Logik (Mock) | `37 ms` | `FailedSteps=0`, 8 Plots |
| Client-Boot-Logik (Mock) | `36 ms` | 12 Controller + HUD + Tutorial |
| `8P × 1,000` Economy-Ticks (Baseline) | `104.78 ms` (`0.105 ms/tick`) | Budget `< 250 ms` |
| `8P × 1,000` Economy-Ticks (v2 Omega) | `115.30 ms` (`0.115 ms/tick`) | Inkl. Mutationen/Boosts |
| `100P` Load→Mutate→Save→Release | `24.63 ms` (`0.246 ms/player`) | In-Memory Mock-Store |
| `40` Multi-Part-Kreaturen × `60` Frames (`BulkMoveTo`, `MEDIUM`) | `190.13 ms` (`3.169 ms/frame`) | Reiner VM-CFrame-Batch |
| `10,000` FNV-1a Experiment-Assignments | `114.90 ms` | Deterministisch |
| Workspace BaseParts (leere Starter-Basen) | `2,905` (1P) · `3,002` (2P) · `3,196` (4P) · `3,584` (8P) | Bis ca. `~5,760` voll ausgebaut (Floor 3 + Kreaturen) |
| Place-Datei `.rbxlx` Grösse | `1,686,275 B` (`1.61 MB`) | 85 Skripte, 111 Instanzen |
| `default.project.json` Rendering | `ShadowMap`, `GlobalShadows=true`, `StreamingEnabled=false`, `Bloom=false`, `DynamicWeather=false`, `PulsingNeon=false` | Visuell stabil; Streaming bewusst noch aus |

---

## 3. Hardware-spezifische Risikoeinschätzung *(Athlon 3000G / 8 GB / GT 1030)*

1. **Dual-GPU-Falle (Vega iGPU vs. GT 1030):** Windows 11 weist `RobloxStudioBeta.exe` gelegentlich der schwächeren Vega-3-iGPU zu. Vor dem Benchmark in `Einstellungen → System → Bildschirm → Grafik` explizit auf **Hohe Leistung (NVIDIA GeForce GT 1030)** stellen!
2. **8 GB DDR4 bei 8P Local Server:** Ein einzelner Solo-`F5`-Lauf passt gut in 8 GB RAM; **8 Studio-Clients gleichzeitig** auf demselben PC werden sehr wahrscheinlich RAM-Swapping auf der NVMe SSD auslösen. Alle Browser-Tabs vorher schliessen.
3. **2C/4T CPU + `ShadowMap`:** Falls `1080p Medium` unter realer Messung `< 30 FPS` fällt, liefern die `SS27-PERF-JSON`-Daten + Task-Manager-Werte sofort die echte Entscheidungsgrundlage (z. B. `StreamingEnabled` prüfen oder Schatten/Part-Dichte anpassen — **nicht** blind vorab umbauen!).

---

## 4. Screenshots & Logs

- **Echte Benchmark-Logs:** **Keine vorhanden.**
- **Ziel-Dateien auf Windows 11:** `windows-rc9-qa-kit/results/perf-720p-low.txt`, `perf-720p-med.txt`, `perf-1080p-low.txt`, `perf-1080p-med.txt`, `hardware-info.txt`.
- **Bereites Messskript:** `scripts/studio-perf-benchmark.luau` (30-Sekunden-`RenderStepped`-Sampler, Launcher Taste `[5]`).

## 5. Gefundene Bugs & angewendete Fixes

- Keine Performance-Codeänderungen auf Verdacht vorgenommen (gemäss strikter Anweisung: *nur optimieren, wo echte Messungen Probleme zeigen*).
- Neu erstellt: **`scripts/studio-perf-benchmark.luau`** + **`windows-rc9-qa-kit/Run-RC9-Studio-QA.ps1`** (automatische Hardware-Erfassung via `Get-CimInstance`).

## 6. Offene Punkte (Windows 11)

1. `Run-RC9-Studio-QA.ps1` ausführen → prüft & speichert `results/hardware-info.txt`.
2. In Studio `Play (F5)` jeweils 30 Sekunden mit Taste `[5]` (`studio-perf-benchmark.luau`) für `720p/1080p` × `Low/Med` messen und dabei aktiv herumlaufen / Basis öffnen / Boss angreifen.
3. Task-Manager CPU%, GPU%, System-RAM und Ladezeit in `results/manual-checks.json` eintragen.
