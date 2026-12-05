# SCALABILITY-ROADMAP.md — STEAL & SURVIVE 2027 (`v2.2.0-rc1`)

> **Ziel-Architektur:** `100` → `1,000,000+` gleichzeitige Spieler (CCU) bei **CHF 0 externen Serverkosten** (100 % native Roblox-Cloud-Dienste).  
> **Stand der Roblox-Plattform-Quotas:** Live verifiziert am **2026-12-05** anhand der offiziellen 2026-Dokumentation (vereinheitlichte MessagingService-Limits vom **11. Mai 2026** & DataStoreService-Limits vom **29. Juli 2026**).

---

## 1. Wichtige Unterscheidung: Kapazitäts-Ebenen (100 % ehrlich!)

| Ebene | Bedeutung | Status in `v2.2.0-rc1` |
|---|---|---|
| **A. Theoretische Quota-Rechnung** | Mathematischer Abgleich mit offiziellen 2026 Roblox-Limits | **VERIFIZIERT** (`scripts/simulate-scale.py`) |
| **B. Offline-VM-Simulation** | Luau `0.748` Benchmarks (`8p×1000`, `10k` Shard-Ops, `100p` Soak) | **VERIFIZIERT** (`737/737 PASS`) |
| **C. Studio Local Server (2–8p)** | Echte Engine-Multi-Client-Physik & Replikation | **PENDING STUDIO VERIFICATION** |
| **D. Live-Produktionskapazität** | Echte Spielerlast auf Roblox-Servern (100 → 1M CCU) | **NICHT GETESTET** (Spiel noch nicht veröffentlicht) |

*Niemals wird eine Offline-Simulation als bewiesene 1M-CCU-Produktionslast ausgegeben.*

---

## 2. Offizielle 2026 Roblox-Plattform-Quotas (verifiziert)

1. **DataStoreService** *(vereinheitlicht Engine + Open Cloud, 29. Juli 2026)*:
   - Request-Budget: `300 + CCU × Multiplikator` Anfragen/min (konservativ im Simulator mit `300 + 10 × CCU` RPM für `UpdateAsync` modelliert).
   - Speicher-Quota: **`500 MB + 1 MB × Lifetime Players`** (bei `10 Mio.` Spielern ≈ `10 TB`; Ø Profil `~14 KB` → `~140 GB` = **`1,4 %`** Belegung!).
2. **MemoryStoreService** *(2026 Per-Partition- & Experience-Limits)*:
   - Arbeitsspeicher: `64 KB + 1,2 KB × CCU`.
   - Request Units (RU): `1.000 + 120 × CCU` RU/min.
   - **Kritischer Hotspot #1 (HashMap pro Key):** ca. **`5.000` Write-RU/min** / `15.000` Read-RU/min (`UpdateAsync` kostet mind. `2` RU). → Gelöst durch **64 → 2.048 Key-Sharding**!
   - **Kritischer Hotspot #2 (SortedMap / Queue):** einzelne Partition, max. `1.000.000` Items / `100 MB`, Drosselung ab ca. **`30.000–50.000` RPM**. → Gelöst durch **1 → 16 geshardete Leaderboard-SortedMaps**!
3. **MessagingService** *(vereinheitlicht Engine + Open Cloud, 11. Mai 2026)*:
   - Max. Payload: **`1.024 Bytes`**, max. Topic-Länge: **`80 Zeichen`**.
   - Senden/Server: `600 + 240 × Spieler` / min.
   - Empfangen/Topic: `40 + 80 × Server` / min.
   - Empfangen/Spiel: `400 + 200 × Server` / min.
   - Subscriptions/Server: `20 + 8 × Spieler`.

---

## 3. Adaptive Sharding-Stufen (implementiert in `CrossServerService.luau`)

| Tier | CCU-Bereich | HashMaps | Shards / Map | Gesamt-Shards | Flush-Intervall | SortedMap-Shards | Regionale Topics |
|---|---:|---:|---:|---:|---:|---:|---|
| **`T1_Standard`** | `0 – 100.000` | `1` | `64` | **`64`** | `25 s` | `1` | Nein |
| **`T2_FrontPage`** | `100.001 – 500.000` | `2` | `128` | **`256`** | `90 s` | `4` | Ja |
| **`T3_MillionScale`** | `500.001 – 1.500.000` | `2` | `256` | **`512`** | `240 s` | `8` | Ja |
| **`T4_HyperScale`** | `1.500.001 – 10.000.000` | `4` | `512` | **`2.048`** | `300 s` | `16` | Ja |

---

## 4. Exakte Offline-Simulation (`python3 scripts/simulate-scale.py`, Ø `7,2` Spieler/Server)

| CCU | Server | Aktives Tier | Goal-Shards | Flush | DS RPM % | MS RU % | HashMap Key RU/min (Limit `5.000`) | MS RAM % | SortedMap Part. % (Limit `30.000`) | Msg Topic % | Modell-Status |
|---:|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| **100** | `14` | `T1_Standard` | `64` | `25 s` | `2,3 %` | `1,2 %` | `1,1` | `54,8 %` | `0,0 %` | `7,2 %` | **SAFE** |
| **1.000** | `139` | `T1_Standard` | `64` | `25 s` | `2,9 %` | `1,3 %` | `10,4` | `11,4 %` | `0,4 %` | `7,5 %` | **SAFE** |
| **10.000** | `1.389` | `T1_Standard` | `64` | `25 s` | `3,0 %` | `1,3 %` | `104,2` | `4,8 %` | `4,0 %` | `7,5 %` | **SAFE** |
| **100.000** | `13.889` | `T1_Standard` | `64` | `25 s` | `3,0 %` | `1,0 %` | `1.041,7` | `4,1 %` | `40,0 %` | `7,5 %` | **SAFE** |
| **1.000.000** | `138.889` | `T3_MillionScale` | `512` | `240 s` | `3,0 %` | `0,4 %` | `135,6` | `4,1 %` | `50,0 %` | `7,5 %` | **SAFE** |

*Hinweis zu `100 CCU` MS RAM `54,8 %`: Fixkosten-Overhead der Leaderboard-Einträge (`80 KB`) gegenüber dem kleinen Start-Kontingent (`64 + 120 = 184 KB`); sinkt ab `1.000 CCU` sofort auf `11,4 %`!*

---

## 5. Backpressure, Caching & Graceful Degradation

1. **Autosave-Jitter (`DataService.StartAutoSaveLoop`):** Zufälliger Start-Versatz + Intervall-Jitter (`AUTOSAVE_JITTER_MAX`) verhindert synchronisierte Save-Stürme nach globalen Updates oder Event-Enden.
2. **Circuit Breaker (`Resilience.CreateCircuitBreaker`):** Öffnet nach `5` aufeinanderfolgenden Fehlern für `30 s` und schaltet bei `2` Half-Open-Erfolgen sauber zurück. Verhindert Retry-Kaskaden.
3. **Deduplizierung & TTL:** Eingehende MessagingService-Nachrichten werden über Nonce-Cache (`MAX_NONCES = 256`) dedupliziert; Server-Directory-Heartbeats laufen nach `65 s` TTL selbstständig aus.
4. **Dead-Letter-Schutz & Notfall-Snapshots:** Bei vorübergehendem DataStore-Ausfall puffert `DataService` Notfall-Snapshots in RAM und versucht via `RetryEmergencySnapshots()` eine automatische Nachspeicherung.
5. **Graceful Degradation:** Fällt `MessagingService` oder `MemoryStoreService` komplett aus, bleiben **alle lokalen Server-Kernfunktionen** (Basen, Kreaturen, Vault, Upgrades, Tutorial, faire Raids, lokale Events) zu 100 % spielbar!

---

## 6. Phasenweise Wachstums-Roadmap (ohne externe Kosten)

| Stufe | CCU-Ziel | Konkrete Massnahmen vor dem Sprung |
|---|---|---|
| **Phase A — Friends & Studio QA** | `1 – 8` | Studio Local Server (2/4/8 Spieler), `studio-multiplayer-qa.luau`, Asset-Upload der 24 WAVs |
| **Phase B — Soft Launch** | `100 – 1.000` | Live-Telemetrie prüfen (`F8` Dev Diagnostics + Roblox Analytics), DataStore-Latenz & Fehlerquote `< 0,5 %` |
| **Phase C — Wachstum** | `10.000 – 100.000` | Globales LiveOps-Config-Sync testen, Heartbeat-Intervall auf `45 s` anheben, `SortedMap`-Auslastung beobachten |
| **Phase D — Front Page** | `100.000 – 500.000` | Umschalten auf `T2_FrontPage` (`256` Goal-Shards, `4` Leaderboard-Shards, regionale Messaging-Topics) |
| **Phase E — Millionen-Skala** | `500.000 – 1.000.000+` | Umschalten auf `T3_MillionScale` (`512` Shards, `240 s` Flush, `8` SortedMaps, `90 s` Heartbeat-Sampling) + Sub-Places über `MatchmakingService` |
