# MILLION_PLAYER_MODEL.md — Kapazitäts-, Speicher- & Bottleneck-Modell

> **Klassifizierung:** **SIMULIERTES MATHEMATISCHES MODELL** (erzeugt durch `python3 scripts/simulate-scale.py` am 2026-12-04). Keine Live-Lastmessung gegen Roblox-Server!

## 1. Exakte Simulations-Ergebnisse (`100` → `5.000.000` CCU, `8` Spieler/Server)

Parameter: `AVG_PROFILE_KB = 18.5 KB`, `AUTOSAVE = 180s (+0..45s Jitter)`, `SESSION_AVG = 22 min`, `LB_SYNC = 60s (65% dirty)`, `RARE_BROADCAST = sampled 6/min`.

| CCU | Server (8p) | DS Read % | 10× Join-Spike R% | DS Write % | Naive 1-Key W/min | 64-Shard W/min/Key | Adaptiv MS RU % | Msg Recv % | Architektur-Status |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| **100** | 13 | `0,1%` | `1,2%` | `1,7%` | 31 | `0,5` | `0,53%` | `7,2%` | OK (64 Shards, 1 Map) |
| **1.000** | 125 | `0,1%` | `1,3%` | `2,0%` | 300 | `4,7` | `0,55%` | `7,5%` | OK (64 Shards, 1 Map) |
| **10.000** | 1.250 | `0,1%` | `1,3%` | `2,0%` | 3.000 | `46,9` | `0,55%` | `7,5%` | OK (64 Shards, 1 Map) |
| **100.000** | 12.500 | `0,1%` | `1,3%` | `2,0%` | **30.000 (OVERFLOW 6×!)** | `468,8` | `0,19%` | `7,5%` | OK (64 Shards, 1 Map) |
| **1.000.000** | 125.000 | `0,1%` | `1,3%` | `2,0%` | **300.000 (OVERFLOW 60×!)** | `4.687,5` (93,8%!) | `0,09%` | `7,5%` | **Adaptive Sharding (300s Flush, 512 Shards)** |
| **5.000.000** | 625.000 | `0,1%` | `1,3%` | `2,0%` | **1.500.000 (OVERFLOW 300×!)** | **23.437,5 (OVERFLOW!)** | `0,09%` | `7,5%` | **Adaptive Sharding (4 HashMaps, 300s Flush)** |

## 2. Ehrliche Bottleneck-Analyse (ohne Schönfärberei)

1. **DataStore Read/Write ist NICHT der erste Engpass:** Dank `180s` Auto-Save + Session-Lock-Caching liegt selbst ein **10× Saturday-Live-Event Join-Spike** bei nur **`1,3%`** des Juli-2026-Read-Limits (`300 + 40 × CCU`). Speicherverbrauch bei 20 Mio. Lifetime-Usern (1M CCU × 20): `~361 GB` vs. `20.000 GB` Limit (**`1,8%`**).
2. **MemoryStore Single-Key & Single-Structure IST der echte Engpass:**
   - Ohne Sharding (`1` Key): Throttling ab **~16.700 CCU** (`2.083` Server × `2,4` Flushes/min = `5.000 W/min`).
   - Mit `64` Shards bei `25s` Flush: Single-Structure-Cap (`100.000 RU/min`) wird rechnerisch bei **~166.000 CCU** (`20.833` Server × `2,4` × `2 RU` = `100.000 RU/min`) erreicht!
   - **Lösung vor 150K CCU:** `CROSS_SERVER_FLUSH_INTERVAL` auf `90s–300s` anheben und oberhalb `1M CCU` auf `4` HashMaps aufteilen (`SS27_CommunityGoals_0..3`).
3. **Globaler Rare-Drop-Broadcast (`MessagingService`):**
   - Wenn `125.000` Server ungedrosselt `0,08` Drops/min senden (`10.000` Publishes/min), würde jeder Server von Bannern überflutet **und** das Topic-Limit (`80 × servers`) sprengen.
   - **Lösung:** Client-UX + Plattformlimit verlangen **Sampling / regionale Topics** (`max. 6` Highlights/min = 1 alle 10s → nur **`7,5%`** Topic-Auslastung!).
4. **Multi-Place-Split als Spieler-Entlastung:** 12 Welten reduzieren Client-RAM, Streaming-Radius und Teleport-Hotspots (Start Place bleibt bei `8` Basen).

## 3. Verbleibende Risiken (erst in echter Produktion messbar)

- Roblox-interne DataStore-Key-Partitionslatenz bei sehr schnellen Server-Hops (`ForceSteal` Session-Lock-Übergabe).
- Tatsächliche Client-RAM-Spitzen bei 8 voll ausgebauten 3-Etagen-Basen mit `12 × Celestial`-Partikeln auf 2-GB-RAM-Android-Geräten.
- Regionale MessagingService-Latenzschwankungen zwischen EU/NA/APAC/SA.
