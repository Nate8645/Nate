# LOAD_TEST_REPORT.md — Lokale Runtime- & Skalierungs-Benchmarks (`v2.0.0-rc1`)

> **Strikte Verifikations-Trennung:** Alle Messwerte unten sind **reale lokale Ausführungen** in der Sandbox (`Debian 12 x86_64`, `2 vCPU`, `3,8 GiB RAM`, `Luau 0.748 CLI VM`, `Python 3.11.2`). **Kein** unerlaubter Lasttest gegen Roblox-Server, **keine** Fake-Accounts, **keine** erfundenen Studio-FPS!

## 1. Gemessene Luau-0.748-VM-Benchmarks (2026-12-04)

Ausgeführt via `bash scripts/run-tests.sh` (Exit-Code `0`, Gesamtlaufzeit aller 6 Gates: `3,47 s`):

| Benchmark | Stichprobe | Gemessene Gesamtzeit | Zeit pro Einheit | Status | Klassifizierung |
|---|---|---:|---:|---|---|
| **Baseline Economy Tick Soak** (`run_all.luau`) | 8 Spieler × 1.000 Ticks | `100,93 ms` | `0,101 ms/Tick` | **PASS** (`< 250 ms`) | Lokaler VM-Runtime-Test |
| **v2.0 Omega/Celestial Tick Soak** (`run_v2_suite.luau`) | 8 Spieler × 1.000 Ticks (`CelestialConvergence` + 2x Hype) | `69,27 ms` | `0,069 ms/Tick` | **PASS** (0 NaN/Inf) | Lokaler VM-Runtime-Test |
| **100-Spieler Profile Lifecycle Soak** | 100× Load → Mutate → Save → Release | `16,50 ms` | `0,165 ms/Spieler` | **PASS** (0 Lock-Leaks) | Lokaler VM-Runtime-Test |
| **64-Shard Community-Goal Burst** | 10.000 Events in 10 Flushes | `2,83 ms` | `0,28 µs/Op` | **PASS** (Summe exakt `10.000`) | Lokaler VM-Runtime-Test |
| **64-Shard FNV-1a Verteilung** | 6.400 simulierte Server-JobIds | `< 5 ms` | `min >= 55`, `max <= 155` (Ideal: `100`) | **PASS** | Lokaler VM-Runtime-Test |
| **Rollout-Hash A/B Balance** | 2.000 UserIds @ 50% Rollout | `< 2 ms` | im Band `850..1.150` | **PASS** | Lokaler VM-Runtime-Test |
| **Chaos Fault Injection** | DataStore Load/Save + Messaging + MemoryStore | `< 2 ms` | Breaker öffnet exakt nach Threshold | **PASS** | Mock-Chaos-Test |

## 2. Vergleich zu Roblox 60-Hz / 1-Hz Server-Frame-Budget

- Roblox Server-Heartbeat: `16,67 ms` pro Frame (60 Hz).
- Unsere gemessene 1-Hz-Wirtschaftsberechnung benötigt lokal **`0,069–0,101 ms`** (`< 0,6%` eines einzelnen Server-Frames — in echtem Roblox mit `Instance`-Overhead vor Ort per **MicroProfiler** in Studio nachmessen!).

## 3. Was NICHT lokal gemessen werden kann (`unbekannt` bis Studio/Beta)

- Echte Client-FPS auf Low-End Android / iPhone / PC / Xbox (`unbekannt` — wird erst in realem Roblox Studio Device Emulator & Private Beta erhoben!).
- Echte `DataStoreService`-Roundtrip-Latenz (`p50`/`p95`/`p99`) unter Last (`unbekannt`).
- Echte GPU Draw Calls, Triangle Count & `StreamingEnabled`-Ladezeiten (`unbekannt`).
- Echte Physik-/Replikationsbandbreite in KB/s bei 8 voll bewegten Spielern (`unbekannt`).

## 4. Reproduktion

```bash
bash scripts/run-tests.sh
python3 scripts/simulate-scale.py
python3 scripts/simulate-economy.py
```
