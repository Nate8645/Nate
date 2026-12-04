# LOAD_TEST_REPORT — Offline Scaling & Capacity Model (`v2.0.0-rc2`)

> **STRIKTE TRANSPARENZ-TRENNUNG:**
> 1. **Mathematisches Modell (`scripts/simulate-scale.py`):** Verifiziert gegen offizielle 2026 Roblox-Dokumentation (März/Juli 2026 DataStore, Mai 2026 MessagingService, MemoryStore Partition Limits).
> 2. **Offline Luau-VM-Soak-Benchmarks (`scripts/run-luau-tests.py`):** Reale CPU-Messungen auf 2-vCPU Linux Sandbox (ohne Roblox-Netzwerk-Latenz!).
> 3. **Echte Roblox-Produktionsdaten:** **NOCH NICHT VORHANDEN** (Erfordern gestaffelte Private Beta → Soft Launch → Live-Telemetrie). Wir behaupten **KEINE** live-bewiesene 1M-CCU-Kapazität!

## 1. Implementierte Adaptive Tiers (`CrossServerService.ADAPTIVE_TIERS`)

| Tier | CCU-Bereich | HashMaps × Shards = Gesamt | Flush-Intervall | SortedMap-Shards | Messaging-Topics |
|---|---|---|---:|---:|---|
| `T1_Standard` | `0 – 100K` | `1 × 64 = 64` | `25 s` | `1` | Global |
| `T2_FrontPage` | `100K – 500K` | `2 × 128 = 256` | `90 s` | `4` | Regional |
| `T3_MillionScale` | `500K – 1.5M` | `2 × 256 = 512` | `240 s` | `8` | Regional |
| `T4_HyperScale` | `1.5M – 10M` | `4 × 512 = 2,048` | `300 s` | `16` | Regional |

*(Legacy `v2.0.0-rc1` festes `1×64 @ 25s` erreichte das `100K RU/min`-Limit einer einzelnen HashMap bei `~166K CCU` — in `v2.0.0-rc2` durch `ADAPTIVE_TIERS` + dynamischen Backpressure-Multiplikator `1×/2×/4×` + Dead-Letter-Queue abgelöst!)*

## 2. Reale Ausgabe von `python3 scripts/simulate-scale.py` (`2026-12-04`)

| CCU | Server (`8p`) | DS Read% | 10× Spike R% | DS Write% | Key W/min | Map RU/min | SM RU/min | Exp. MS RU% | Msg% | Aktiver Tier |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| **100** | 13 | 0.1% | 1.2% | 1.7% | 0.5 | 62 | 16 | 0.53% | 7.2% | `T1_Standard` |
| **1,000** | 125 | 0.1% | 1.3% | 2.0% | 4.7 | 600 | 150 | 0.55% | 7.5% | `T1_Standard` |
| **10,000** | 1,250 | 0.1% | 1.3% | 2.0% | 46.9 | 6,000 | 1,500 | 0.55% | 7.5% | `T1_Standard` |
| **100,000** | 12,500 | 0.1% | 1.3% | 2.0% | 468.8 | 60,000 | 15,000 | 0.55% | 7.5% | `T1_Standard` |
| **1,000,000** | 125,000 | 0.1% | 1.3% | 2.0% | 61.0 | 31,250 | 18,750 | 0.10% | 7.5% | `T3_MillionScale` |
| **5,000,000** | 625,000 | 0.1% | 1.3% | 2.0% | 61.0 | 62,500 | 46,875* | 0.09% | 7.5% | `T4_HyperScale` |

*Ehrlicher Hinweis (`5M CCU` SortedMap):* Bei `0.6` Schreibvorgängen/Server/min liegt `SM RU/min = 46,875` im Bereich des geschätzten Single-Partition-Limits (`~30K–50K RU/min`). Ab `>2M CCU` sollten globale Clan-Leaderboards zusätzlich auf Open Cloud Batch-Aggregation oder `32` SortedMap-Shards umgestellt werden!

## 3. Offline Luau-0.748-VM-CPU-Benchmarks (Sandbox, 2 vCPU)
- **8 Spieler × 1.000 Economy-Ticks (`run_all`):** `98.18 ms` (`0.098 ms/tick`)
- **8 Spieler × 1.000 v2-Omega-Ticks (`run_v2_suite`):** `78.21 ms` (`0.078 ms/tick`)
- **10.000 gebatchte 64-Shard Community-Goal-Ops:** `2.93 ms`
- **100-Spieler Vollzyklus (`load → mutate → save → release`):** `16.43 ms` (`0.164 ms/Spieler`)
- **200-Kreaturen-Inventar (`5×` Filter+Sort) & `3.600`-Kombo-Economy-Matrix:** beide `< 150 ms` (PASS)
