# GLOBAL_ARCHITECTURE.md — STEAL & SURVIVE 2027 (`v2.0.0-rc1`)

> **Verifikationsstatus:** Architektur- & Code-Stand lokal kompiliert (`65/65` Luau-Dateien) und im Luau-0.748-VM-Harness getestet (`314/314` PASS). **Echte Roblox-Studio-Tests (`S1–S20`) sowie Private-Beta-/Produktionsdaten stehen noch aus.**  
> **Ziel:** 1.000.000 CCU als **Architektur- & Wachstumsziel** (kein nachgewiesener Live-Betrieb!).

## 1. Systemübersicht (Start Place + Multi-Place Universe)

```
┌────────────────────────────────────────────────────────────────────────────┐
│                       ROBLOX GLOBAL EDGE & MATCHMAKING                     │
│  DataModel.ServerRegion  •  Public / Reserved (GUID) / VIP Servers         │
└───────────────────────────────┬────────────────────────────────────────────┘
                                │ TeleportService:TeleportAsync()
        ┌───────────────────────┼───────────────────────┐
        ▼                       ▼                       ▼
┌───────────────────┐  ┌───────────────────┐  ┌───────────────────┐
│   START PLACE     │  │   WAVE 2 PLACES   │  │ WAVE 3–4 PLACES   │
│  (8 Safe Plots)   │  │ (PlaceId=0 ready) │  │ (PlaceId=0 ready) │
│ • Nexus City      │  │ • Neon Tokyo      │  │ • Ocean Atlantis  │
│ • Solar Kingdom   │  │ • Crystal Forest  │  │ • Sky Islands     │
│ • Frozen Empire   │  │ • Lava Underworld │  │ • Cyber Metropolis│
│ • Astral Secret   │  │  (12p recommended)│  │ • Ancient Temple  │
└─────────┬─────────┘  └─────────┬─────────┘  │ • Lunar Colony    │
          │                      │            │ • Secret Void Dim │
          └──────────────────────┼────────────┘
                                 ▼
┌────────────────────────────────────────────────────────────────────────────┐
│                 SHARED RESILIENT CLOUD DATA & COMMS LAYER                  │
│  • DataService (ProfileStore Apache-2.0, Schema v3, Session-Lock, RTBF)    │
│  • BudgetTracker (offizielle 2026 Limits, 75% Soft-Cap Backpressure)       │
│  • Resilience (CircuitBreaker, Exp. Backoff + Jitter, TTL Cache, FNV-1a)   │
│  • CrossServerService (64-Shard MemoryStore + MessagingService <= 1 KiB)   │
│  • LeaderstatsService (Delta-dirty + Jitter + OrderedDataStore Breaker)    │
│  • LiveOpsService (Versioned Config, % Rollout Flags, Locked Admin List)   │
│  • AuditLogService (500-Entry Ring Buffer, GDPR PurgeUserEntries)          │
└────────────────────────────────────────────────────────────────────────────┘
```

## 2. Modul-Inventar (`60` `src/**/*.luau` Module)

| Schicht | Verzeichnis | Anzahl | Kernverantwortung |
|---|---|---|---|
| **Server Bootstrap** | `src/server/init.server.luau` | 1 | Remote-Provisioning, Lifecycle, 1 Hz / 4 Hz Loops, `BindToClose` Flush |
| **Server Services** | `src/server/Services/*.luau` | 18 | Autoritative Spiellogik, Persistence, Anti-Cheat, Cross-Server, Clans, Crafting, Matchmaking, LiveOps |
| **Server Vendor** | `src/server/Vendor/ProfileStore.luau` | 1 | `MadStudioRoblox/ProfileStore@45c9847` (Apache-2.0, Session Locking) |
| **Shared Config** | `src/shared/Config/*.luau` + `CreaturePacks/` | 12 | 10 Rarities, 12 Mutationen, 50 Kreaturen (3 Packs), 12 Welten, 36 Events, 12 Crafting-Rezepte, 12 Sprachen, 14 Fair-Monetization-Items |
| **Shared Core/Util** | `src/shared/{Constants,Types,Net,Util,Procedural}` | 10 | `Resilience`, `ObjectPool`, `BudgetTracker`, `EconomyCalc`, `MathUtil`, `Sanitizer`, `Remotes`, `CreatureModelBuilder` |
| **Shared Vendor** | `src/shared/Vendor/*.luau` | 7 | `Sleitnick/RbxUtil@5437776` (MIT): `Signal`, `Trove`, `Spring`, `Shake`, `TableUtil`, `TaskQueue`, `Option` |
| **Client & UI** | `src/client/` + `src/ui/` | 10 | HUD, Panels, VFX, Sound, Animation, Input, `AtmosphereController` (Weather + Adaptive LOD + i18n RTL), `Theme`, `Components` |

## 3. Autoritäts- & Sicherheitsgrenzen

1. **Zero Client Trust:** Alle 29 Client→Server-Intents in `src/shared/Net/Remotes.luau` tragen ausschließlich IDs/Optionen — niemals Beträge, Preise, Rewards oder Teleport-Inventar.
2. **Kein öffentliches Admin-Remote / kein RCE:** `ServerScriptService.LoadStringEnabled = false`, `HttpService.HttpEnabled = false`, `LiveOpsService` prüft strikte `UserId`-Allowlist (Standard leer; im Live-Betrieb zusätzlich `game.CreatorId`).
3. **Moderne 2026 Teleport-APIs:** `MatchmakingService.luau` nutzt **ausschließlich** `TeleportService:TeleportAsync()` + `HttpService:GenerateGUID(false)` in `TeleportOptions.ReservedServerId` / `VipServerId` (keine veralteten `ReserveServer*`-APIs). `TeleportData` enthält ausschließlich nicht-sensitive Routing-Hints (`TargetWorldId`, `SchemaHint`).
4. **Sichere Start-Place-Plotzahl:** Bleibt bewusst bei **8 Basen** (`MAX_PLAYERS_PER_SERVER = 8`), bis größere Plotringe (12/16) in echtem Roblox Studio und Private Beta ohne FPS-/Physics-Regression verifiziert sind.
5. **Streaming & LOD:** `Workspace.StreamingEnabled = true`, `StreamingMinRadius = 96`, `StreamingTargetRadius = 512` (`default.project.json`). Jeder Sub-Place in `Worlds.luau` definiert eigene Radien.

## 4. Persistentes Datenschema (Schema v3)

Vorwärtskompatible Migrationskette in `DataService.MigrateData()`:
- **`v0 -> v1`:** Konvertiert Legacy `Coins -> Energy`, `Gems -> Shards`.
- **`v1 -> v2`:** Ergänzt `CodexMutations`, `Quests`, `TutorialRewardsClaimed`, `TutorialCompleted`.
- **`v2 -> v3` (Phase 3):** Ergänzt `CosmeticPrisms` (rein kosmetisch!), `Resources` (7 deterministische Rohstoffe), `CraftedRecipes`, `ClanId`, `Accessibility` (Colorblind, ReducedMotion, UiScale `0.85..1.30`, HighContrastHud, TextSubtitles), `Settings.PvpOptIn` (Standard `false`), `Settings.PreferredLocale` (`"auto"`), `ActivePassTrials` (Dec-2026 Pass Free Trial Trennung), `PurchaseHistory` (max. 100 Einträge).
- **DSGVO / RTBF:** `DataService.ErasePlayerDataRTBF(userId)` + `AuditLogService.PurgeUserEntries(userId)`.
- **Durchschnittliche Profilgröße:** ~18,5 KB JSON (0,45 % des offiziellen 4-MB-Key-Limits).
