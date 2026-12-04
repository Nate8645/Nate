# SCALING_PLAN.md — Stufenweiser Skalierungsplan (100 → 5.000.000 CCU)

> **Wichtiger Hinweis:** Alle Quoten stammen aus der offiziellen Roblox-Dokumentation (Stand Juli/Mai 2026) und wurden mit `scripts/simulate-scale.py` lokal berechnet. **1M / 5M CCU sind rechnerische Architekturziele — kein live getesteter Nachweis.**

## 1. Offizielle Roblox-Plattformlimits (Stand Dez 2026, kodiert in `BudgetTracker.luau`)

| Dienst | Offizielles Limit | Quelle |
|---|---|---|
| **DataStore Read (Experience)** | `300 + 40 × CCU` Req/min (vereint In-Game + Open Cloud) | Roblox DevForum Juli 2026 |
| **DataStore Write (Experience)** | `300 + 20 × CCU` Req/min | Roblox DevForum Juli 2026 |
| **DataStore Server-Budget** | `60 + 40 × players` Req/min (Write konservativ auf `18 × players` gedrosselt!) | Roblox Docs 2026 |
| **OrderedDataStore Write** | `30 + 5 × players` Req/min | Roblox Docs 2026 |
| **DataStore Storage** | `500 MB + 1 MB × lifetime users` (max. `4 MB` pro Key) | Roblox DevForum Juli 2026 |
| **MemoryStore RU/min** | `1.000 + 120 × CCU` RU/min (Single Structure max. `100.000` RU/min / `100 MB` / `1M` Items; Partition `~30.000` RU/min) | Roblox MemoryStore Docs 2026 |
| **MemoryStore Speicher** | `64 KB + 1,2 KB × CCU` | Roblox MemoryStore Docs 2026 |
| **MemoryStore HashMap Key** | `~5.000` Writes/min, `~15.000` Reads/min pro einzelnem Key | Roblox MemoryStore Docs 2026 |
| **MessagingService Send** | `600 + 240 × players` / min / Server (`<= 1 KiB`, Topic `<= 80` Zeichen) | Roblox DevForum Mai 2026 |
| **MessagingService Recv** | `40 + 80 × servers` / Topic / min · `400 + 200 × servers` / Game / min | Roblox DevForum Mai 2026 |

## 2. Skalierungsstufen & konkrete Trigger

| Stufe | CCU | Server (8p) | DataStore-Strategie | MemoryStore / Sharding | MessagingService | Action-Trigger vor nächster Stufe |
|---|---:|---:|---|---|---|---|
| **S0 Studio / QA** | 1–8 | 1 | MemoryFallback / Studio API | 1 HashMap, 64 Shards, 25s Flush | Voll-Broadcast (5s Cooldown) | Alle `S1–S20` Studio-Tests PASS |
| **S1 Private Beta** | 100 | 13 | ProfileStore + 180s±45s Jitter | 1 HashMap, 64 Shards, 25s Flush | Voll-Broadcast | 0 Datenverlust, Error-Rate `<0,1%` |
| **S2 Soft Launch** | 1.000 | 125 | ProfileStore + Delta-dirty LB | 1 HashMap, 64 Shards, 25s Flush | Voll-Broadcast (5s Cooldown) | D1/Session-Daten & Mobile FPS verifiziert |
| **S3 Growth** | 10.000 | 1.250 | ProfileStore + `BudgetTracker` 75% Soft-Cap | 1 HashMap, 64 Shards (`46,9 W/m/Key`) | Sampled rare drops (`<= 6/min` global) | Erste Wave-2 Sub-Places aktivieren |
| **S4 Front-Page** | 100.000 | 12.500 | ProfileStore + CircuitBreaker | **64 Shards zwingend** (1-Key würde bei `30.000 W/m` crashen!) | Regionale/geclusterte Topics (`SS27_V2_ANNOUNCE_<region>`) | Flush-Intervall per LiveOps auf 90s erhöhen |
| **S5 Viral Peak** | 1.000.000 | 125.000 | Multi-Place (Start + 6 Sub-Places) | **Adaptive 512 Shards + 300s Flush** (sonst 64s@25s = `4.687 W/m/Key`, knapp am Limit!) | Regional-Sharding + 1 Highlight / 10s (`7,5%` Budget) | Open-Cloud Aggregator optional evaluieren |
| **S6 Hyper-Scale** | 5.000.000 | 625.000 | Vollständige 12-Welt-Aufteilung | **4 separate HashMaps** + 2.048 Shards + 300s Flush | Strikte Region-Cluster-Topics | Nur mit Roblox Enterprise/Live-Telemetry |

## 3. Verhinderte typische Million-Player-Ausfälle

1. **Thundering Herd nach Update-Neustart:** Gelöst durch `AUTOSAVE_JITTER_MAX = 45s` (`DataService`) und `LEADERBOARD_SYNC_JITTER_MAX = 15s` (`LeaderstatsService`).
2. **Globaler Hot-Key bei Community-Goals:** Ein einziger Key bricht schon ab **~17.000 CCU** (`~5.000 W/min`). `CrossServerService` shardet über `Resilience.MakeShardedKey()` (FNV-1a 32-Bit) auf `64` Keys — und Puffert alle Spieleraktionen lokal für 25s in **einen** `UpdateAsync`.
3. **Unkontrollierte Leaderboard-Writes:** `LeaderstatsService.SyncDirtyPlayersOnce()` überspringt unveränderte Scores (`lastSyncedScore[uid] == score`) und stoppt bei `75%` Soft-Cap.
4. **Kaskadierende Cloud-Timeouts:** Unabhängige `CircuitBreaker` pro Dienst (`DataStore_Profile`, `OrderedDataStore_LB`, `MessagingService`, `MemoryStoreService`, `TeleportService`) degradieren elegant statt Server-Threads zu blockieren.
5. **VIP-Server-Spam durch bezahlte Events:** `600s` Server-Cooldown + `2/Stunde` pro Spieler in `MonetizationService`.

## 4. Reproduzierbarer Kommando-Check

```bash
python3 scripts/simulate-scale.py
# Oder unter Windows:
.\BENCHMARK-GAME.ps1
```
