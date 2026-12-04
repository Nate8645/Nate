# PERFORMANCE_BUDGET.md — Ziel-Budgets nach Geräteklasse (`v2.0.0-rc1`)

> **Ehrlichkeits-Hinweis:** Die Tabelle unten definiert **Ziel-Budgets (Design-Vorgaben)** — **KEINE** gemessenen echten Client-FPS! Reale Messungen erfolgen in Roblox Studio (`Ctrl+F6` MicroProfiler, `Ctrl+Shift+F2` Render Stats, `F9` Dev Console Memory) und in der Private Beta.

## 1. Geräteklassen-Zielbudgets

| Geräteklasse | Beispiel | Ziel-FPS | Max. Client-RAM (Ziel) | Adaptive GFX Tier (`AtmosphereController`) | Partikel-Faktor | Streaming-Radius |
|---|---|---:|---:|---|---:|---|
| **Low-End Mobile** | Android 2–3 GB RAM, älteres iPhone | `>= 30 FPS` | `<= 650 MB` | `Low` (`< 32 FPS` automatisch) | `0.25×` | Min `96` / Target `512` (auto-reduces) |
| **Mid-Range Mobile / Tablet** | iPhone 13 / Pixel 7 / iPad | `45–60 FPS` | `<= 950 MB` | `Medium` (`32–53 FPS`) | `0.60×` | Min `96` / Target `512` |
| **PC / Mac / Konsole** | Desktop / Xbox / PlayStation | `60 FPS` | `<= 1.400 MB` | `High` (`>= 54 FPS`) | `1.00×` | Min `96` / Target `512` |

## 2. Asset-, Geometrie- & Netzwerk-Budgets

| Kategorie | Ziel-Budget | Aktueller Code-Stand (`v2.0.0-rc1`) |
|---|---|---|
| **Prozedurale Kreatur-Parts** | `<= 28` Parts pro Modell | `8–24` Parts (inkl. 4 neuer Silhouetten: `mammoth`, `mech`, `griffin`, `whale`) |
| **Wilde Kreaturen gleichzeitig** | `<= 24` Modelle im Workspace | `Constants.MAX_WILD_CREATURES = 24`, Lifetime `95s` |
| **VFX Object Pool** | `<= 64` vorgewärmte Instanzen | `ObjectPool.luau` + `Constants.PERF_MAX_POOL_VFX = 64` |
| **Server StateSync Rate** | `<= 4 Hz` Burst, `1 Hz` Steady | `STATE_SYNC_MIN_INTERVAL = 0.25s`, 1-Hz-Hauptloop |
| **MessagingService Payload** | `<= 1.024 Bytes` (Plattformlimit) | Hart geprüft in `CrossServerService.ValidatePayload()` |
| **Spieler-Audio-Dateien** | `<= 2 MB` gesamt (13 PCM WAV) | `1,4 MB` (`assets/audio/*.wav`, 13 Dateien) |
| **Place XML (`.rbxlx`)** | `<= 2 MB` | `~769 KB` (`60` Skripte, `83` Instanzen) |
| **Reduced Motion Barrierefreiheit** | Paused sky drift + `0.25×` Partikel | Aktiv in `AtmosphereController.luau` |

## 3. Implementierte Performance-Maßnahmen in `v2.0.0-rc1`

1. **`Workspace.StreamingEnabled = true`** (`default.project.json`, Radien `96 / 512`).
2. **`ObjectPool.luau`:** Wiederverwendbarer generischer Pool mit `MaxSize`, `InitialSize`, `Double-Release`-Schutz & `ReuseRatio`-Metrik (vermeidet GC-Spikes bei Meteoriten/Funken/Shards).
3. **`AtmosphereController.luau`:** Misst reale `RunService.Heartbeat`-Frame-`dt` über 60 Frames und schaltet automatisch zwischen `High` / `Medium` / `Low` um (respektiert manuellen `LowGraphicsMode` + `ReducedMotion`).
4. **Sichere `8`-Plot-Obergrenze:** Kein überladener 30-Basen-Start-Place.
5. **Trove-Lifecycle (`src/shared/Vendor/Trove.luau`):** Deterministisches Aufräumen von Verbindungen & Instanzen verhindert Memory Leaks bei langen Sessions.

## 4. Checkliste für reale Studio-Profilierung

- [ ] `MicroProfiler` Dump im leeren Server & bei 4-Spieler Local-Server-Test (`Test -> Start Server & Players`).
- [ ] `F9 -> Memory -> PlaceMemory` über 15 Minuten beobachten (kein stetiger Anstieg nach 20 Spawn/Despawn-Zyklen).
- [ ] `F9 -> Network`: Recv KB/s pro Client `< 50 KB/s` im Leerlauf, `< 120 KB/s` während `VoidBossRaid`.
- [ ] Mobile Emulator (`iPhone SE` / `Generic Phone 720p`): Touch-Targets `>= 48px` (`Theme.MinTouchSize = 48`).
