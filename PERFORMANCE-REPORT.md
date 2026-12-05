# PERFORMANCE-REPORT.md — STEAL & SURVIVE 2027 (`v2.2.0-rc1`)

> **Ziel-Hardware:** Schwächere Windows-PCs (**NVIDIA GT 1030**, **AMD Athlon 3000G**, **8 GB RAM**), Smartphones & Tablets — bei gleichzeitig hoher visueller Klarheit und **null Z-Fighting**.  
> **Mess-Transparenz:** VM-CPU-Benchmarks wurden am **2026-12-05** in der echten **Luau `0.748` CLI VM** (standalone ohne Hintergrundlast) gemessen. Echte GPU-FPS & Frame-Times in Roblox Studio sind **PENDING STUDIO VERIFICATION**.

---

## 1. Verifizierte Luau `0.748` VM Benchmarks (`v2.2.0-rc1` vs. `v2.1.0-rc1`)

| Benchmark | `v2.1.0-rc1` (Baseline) | `v2.2.0-rc1` (Aktuell) | Budget-Ziel | Status |
|---|---:|---:|---:|---|
| **Server-Boot (Full Stack, Mock VM)** | ~15 ms | **`12 – 17 ms`** (`0` FailedSteps) | `< 1.000 ms` | **PASS** |
| **Client-Boot (`10` Controller, Mock VM)** | ~18 ms | **`18 – 20 ms`** | `< 1.000 ms` | **PASS** |
| **8 Spieler × 1.000 Economy-Ticks** | `98,68 ms` (`0,099 ms/tick`) | **`81,73 ms`** (`0,082 ms/tick`) | `< 250 ms` | **PASS** |
| **10.000 gebatchte 64-Shard-Ops** | `2,96 ms` | **`2,89 ms`** | `< 50 ms` | **PASS** |
| **100-Spieler Load → Mutate → Save → Release Soak** | `12,71 ms` (`0,127 ms/p`) | **`17,81 ms`** (`0,178 ms/p`) | `< 500 ms` | **PASS** |
| **8 Spieler × 1.000 v2 Omega Soak** | `63,84 ms` (`0,064 ms/tick`) | **`55,01 ms`** (`0,055 ms/tick`) | `< 250 ms` | **PASS** |
| **Gesamte 7-Gate-Testpipeline (`737` Tests)** | `5,12 s` (`622` Tests) | **`4,92 s`** (`737` Tests!) | `< 30 s` | **PASS** |

*Hinweis: Ein einmaliger Ausreißer während paralleler Netzwerklast beim Baseline-Lauf (`3543 ms`) war reiner Sandbox-Host-CPU-Contention geschuldet; jeder isolierte Standalone-Lauf liegt stabil unter `100 ms`.*

---

## 2. Optimierungen für schwache PCs (`GT 1030` / `Athlon 3000G` / `8 GB RAM`) & Mobile

### A. Rendering & Beleuchtung (GPU-freundlich + RC4 Null-Z-Fighting)
- **`VISUAL_STABILITY_MODE = true`** standardmäßig aktiv:
  - `Bloom = false` (spart Fullscreen-Post-Processing-Pass auf GT 1030!)
  - `DynamicWeather = false` (keine ständigen Partikel-Emissionen)
  - `CameraShake = false` (ruhige Kamera, Accessible)
  - `PulsingNeon = false` (kein ständiges Material-Property-Replikations-Rauschen; in `v2.2.0-rc1` auch für `RaidService` `CoreOrb` vereinheitlicht!)
  - `LightingAnimations = false` (stabile Beleuchtung bei `ClockTime = 14.0`, `Technology = ShadowMap`)
- **Adaptives FPS-Tiering (`AtmosphereController`):** Passt Effekte dynamisch auf schwächeren Geräten an.
- **Saubere 3D-Höhenstaffelung (`>= 0,14` Studs vertikaler Abstand, null Volumen-Überschneidungen):**
  - `BackupArenaFloor`: `topY = -25.0`
  - `MainIslandSlab` (`420 × 12 × 420`): `[-12.0, 0.0]`
  - `Road_1..8`: `[0.00, 0.40]`
  - `NexusRing_1..3`: `[0.00, 0.50]` / `[0.50, 0.95]` / `[0.95, 1.40]` (`Wayfinders` auf `topY = 0.50`)
  - `PlotPad_1..8` (`r = 138`): `[0.00, 0.50]` → `FloorSlab_1`: `[0.50, 1.50]`
  - `SS27_StarterSafeZone` (2 Parts) wird atomar beim Boot entfernt (`RetireStarterSafeZone()`).

### B. Speicher- & GC-Schutz (Anti-Memory-Leak!)
Jede neue Datenstruktur in `v2.2.0-rc1` besitzt eine **harte Obergrenze** und sauberes Disconnect-Cleanup:

| Struktur | Service | Harte Grenze / Cleanup |
|---|---|---|
| `ledger` (Ring-Buffer) | `EconomyLedgerService` | Max. **`500`** Einträge |
| `seenTx` / `seenOrder` | `EconomyLedgerService` | Max. **`1.024`** IDs (FIFO-Eviction) |
| `failedSaveLog` | `DataService` | Max. **`200`** Einträge |
| `auditLog` | `SecurityService` | Max. **`250`** Einträge |
| `nonceCache` | `SecurityService` / `CrossServerService` | Max. `512` / `256` Einträge + `120 s` TTL |
| `serverDirectory` | `CrossServerService` | Automatischer `65 s` TTL-Prune |
| `claimedEventRewards` | `EventService` | Max. **`128`** Event-Instanzen (FIFO) |
| `parties` / `lastPingAt` / `coopDiscoveries` | `SocialService` | Sofortiges `CleanupPlayer(uid)` |
| `vaultLocks` / `echoLocks` / `carryVisuals` | `RaidService` | Sofortige Freigabe bei Finish/Intercept/Tod/Timeout/Schild/Leave |

### C. Netzwerk & Tick-Effizienz
- Haupt-Loop läuft bewusst mit **`0,25 s` (4 Hz)** statt 60 Hz für Spawns, Void-Watchdog, Raid-Timeout & Events (drastische Server-CPU-Ersparnis!).
- Server-Heartbeat läuft nur alle **`25 s`** (bei `>= 100K` CCU skalierbar auf `45–90 s`).
- Community-Goal-Deltas werden lokal gesammelt und gebatcht alle **`25–240 s`** geflusht.
- `DevDiagnosticsController` fragt Snapshots nur ab, wenn das Fenster sichtbar ist (`F8`), und maximal alle **`3,0 s`**.
- **Remote-Größe:** Alle Payloads kompakt; MessagingService strikt `<= 1.024 Bytes`.

---

## 3. Artefakt-Größen & Ladezeit-Budget

| Artefakt | Größe | Inhalt |
|---|---:|---|
| `releases/StealAndSurvive2027.rbxlx` | **`~1,14 MB`** *(exakter Wert nach finalem Rebuild in `RELEASE-CHECKLIST.md`)* | `98` Instanzen, `72` Skripte (komplett prozedural — null schwere Fremd-Meshes!) |
| `assets/audio/` (`24` WAVs) | **`~1,51 MB`** gesamt | Original prozedurale Sounds, erst nach optionalem Creator-Hub-Upload gestreamt |
| `assets/marketing/` (`14` PNGs) | **`~39,7 MB`** gesamt | Nur für Roblox Store-Seite / Thumbnails (werden **nicht** ins `.rbxlx` geladen!) |

---

## 4. Empfohlene Live-Prüfungen in Roblox Studio (`PENDING STUDIO VERIFICATION`)

1. `Shift + F5` MicroProfiler / `Ctrl + Shift + F2` Render-Stats auf **GT 1030 / Athlon 3000G** prüfen (Ziel: stabil `>= 45–60 FPS` bei Quality `3–5`, `>= 60 FPS` bei Quality `1–2`).
2. `F8` Dev Diagnostics `Total Memory MB` über eine 10-minütige 4-Spieler-Sitzung beobachten (Ziel: kein stetiges Ansteigen nach Join/Leave-Zyklen).
3. Mobile-Device-Emulator (Phone & Tablet): Touch-Ziele `>= 48 px`, lesbare Schriften, kein Frame-Drop beim Öffnen des Tutorials (`H` / Button).
