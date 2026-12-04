# ARCHITECTURE.md — Technische Systemarchitektur

> **Stand `v2.0.0-rc1` (Schema `v3` — siehe auch `GLOBAL_ARCHITECTURE.md`):** **18 Server-Services** (+`AuditLogService`, `CrossServerService`, `MatchmakingService`, `LiveOpsService`, `CraftingService`, `ClanService`), **7 Client-Controller** (+`AtmosphereController`), **60 Scripts** im `.rbxlx` (**65** `.luau`-Dateien gesamt kompiliert), vendored `ProfileStore@45c9847` (Apache-2.0) & **7× `Sleitnick/RbxUtil@5437776`** (`Signal`, `Trove`, `Spring`, `Shake`, `TableUtil`, `TaskQueue`, `Option`, MIT), `StreamingEnabled = true` (`96/512`), `LoadStringEnabled = false`, `HttpEnabled = false`.

## 1. Architekturprinzipien
- **100 % Server-Autoritär:** Währungen (`Energy`, `Shards`, `VaultEnergy`), Kreaturen-Spawns, Inventar-UIDs, Fusionen, Raid-Ergebnisse, Schilde, Upgrades, Prestige und Robux-Käufe werden **ausschließlich serverseitig** berechnet und validiert.
- **Zero-Trust Networking:** Clients senden nur **Absichten (Intents)** wie `PurchaseUpgrade("ShieldLevel")` — niemals Beträge, Preise, Schadenswerte oder Belohnungen.
- **Pure Shared Calculation:** `EconomyCalc.luau` besitzt null Engine-Seiteneffekte und wird identisch von Server, Client-UI-Vorschau und headless Luau-Unit-Tests genutzt (kein UI-vs-Server-Drift!).
- **Strict Luau (`--!strict`):** Alle 34 First-Party-Module erzwingen strikte Typisierung.
- **Entkoppelte Services via Callback-Injection:** Keine zyklischen `require()`-Abhängigkeiten.

## 2. Roblox DataModel Mapping (`default.project.json`)

```text
DataModel (StealAndSurvive2027)
├── Workspace (StreamingEnabled=true, Gravity=196.2, FilteringEnabled=true)
│   ├── SS27_World/              (runtime: CentralNexus, Biomes[4], Speedways[8], AstralSecretIsland, EasterEggs[3])
│   ├── SS27_Bases/              (runtime: Base_Plot1..8 inkl. DomeShield, Gate, Vault, Pedestals, Decor, Trophies)
│   ├── SS27_WildCreatures/      (runtime: bis 22 wilde Kreaturen mit ProximityPrompt)
│   └── SS27_Events/             (runtime: Meteor-Warnringe, Shards, Secret Portal, Titan, Void Boss + 4 Prisms)
├── ReplicatedStorage
│   ├── Shared/                  (src/shared/)
│   │   ├── Constants.luau
│   │   ├── Types.luau
│   │   ├── Config/              (Rarities, Creatures, Upgrades, Events, Monetization, AudioConfig)
│   │   ├── Net/Remotes.luau
│   │   ├── Util/                (MathUtil, Sanitizer, EconomyCalc)
│   │   └── Procedural/CreatureModelBuilder.luau
│   ├── UI/                      (src/ui/: Theme.luau, Components.luau)
│   └── SS27_Remotes/            (runtime: 29 RemoteEvents, serverseitig erstellt)
├── ServerScriptService (LoadStringEnabled=false)
│   └── Server [Script]          (src/server/init.server.luau)
│       ├── Services/            (11 modulare Services)
│       └── Vendor/ProfileStore  (Apache-2.0, commit 45c9847)
├── ServerStorage                (Templates/, BackupData/)
├── StarterGui                   (LandscapeSensor)
├── StarterPlayer (WalkSpeed=20, JumpPower=54, AutoJump=true, MouseLock=true)
│   └── StarterPlayerScripts/
│       └── Client [LocalScript] (src/client/init.client.luau)
│           └── Controllers/     (6 Client-Controller)
├── Lighting                     (Future, ClockTime=17.6 + Atmosphere/Bloom/ColorCorrection/SunRays)
├── SoundService                 (RespectFilteringEnabled=true)
└── HttpService                  (HttpEnabled=false)
```

## 3. Service-Schicht & Lebenszyklus (`src/server/init.server.luau`)

```text
Boot Order:
  1. Remotes.EnsureServerRemotes()
  2. DataService.Init() & LeaderstatsService.Init()
  3. WorldBuilder.Build(onEasterEggFound)
  4. BaseService.Init(cbs) -> CreatureService.Init(cbs) -> RaidService.Init(cbs)
     -> EventService.Init(cbs) -> MonetizationService.Init(cbs)
  5. Initial Wild Creature Seeding (10 Nexus + 8 Biome = 18 sofort sichtbar!)
  6. bindRemote() mit Token-Bucket Rate Limiter + pcall-Isolation
  7. Players.PlayerAdded / PlayerRemoving + Early-Join Loop
  8. Loops:
       - 1.0 Hz: Income-Tick, Shield-Visuals, StateSync
       - 4.0 Hz: Carry-Companion-Follow, Auto-Deposit, Auto-Intercept, Event-Step, Wild-Spawn
       - 1.0 Hz: SecurityService Speed-Monitor
       - 45 s:   OrderedDataStore Leaderboard Sync
       - 180 s:  ProfileStore Auto-Save
  9. game:BindToClose -> DataService.FlushAllOnShutdown()
```

## 4. Persistenz- & Datenfluss (`DataService.luau`)
- **Live / Studio (API Services AN):** `ProfileStore.New("StealAndSurvive2027_PlayerData_v1", template)` → `StartSessionAsync` mit Exponential Backoff (3 Versuche), `AddUserId` (DSGVO/GDPR), `Reconcile()`, `MigrateData()` (Schema v0 → v1), `AuditAndDeduplicatePlayerCreatures()`, `OnSessionEnd` Kick bei Lock-Übernahme.
- **Studio (API Services AUS) / Headless Tests:** Nahtloser Wechsel auf isoliertes Session-Lock-Memory-Backend (Spiel startet und testet sofort ohne Crash!).

## 5. Netzwerk-Vertrag (`src/shared/Net/Remotes.luau`)
- **Server → Client (8 Events):** `StateSync`, `Toast`, `SoundEvent`, `VisualEffect`, `RaidAlert`, `EventUpdate`, `GlobalAnnouncement`, `BossDamageFeedback`.
- **Client → Server (21 Events):** `RequestState`, `CollectVault`, `PurchaseUpgrade`, `ActivateShield`, `ToggleCreatureLock`, `DeployCreature`, `UnequipCreature`, `FuseCreatures`, `ApplyTheme`, `ToggleDecoration`, `ApplyCreatureSkin`, `TriggerPrestige`, `TeleportHome`, `RequestDash`, `RequestPurchasePass`, `RequestPurchaseProduct`, `UpdateSettings`, `SubmitFeedback`, `AttackBoss`, `TriggerEmote`, `InterceptRaider`.

## 6. Mobile & Performance-Architektur
- `StreamingEnabled = true` (`MinRadius = 96`, `TargetRadius = 512`).
- Alle Kreaturen-Animationen laufen **clientseitig** über `CollectionService`-Tags (keine unnötige Server-Physik-Replikation!).
- Distanz-Culling (`210` Studs normal, `115` Studs im **Mobile Low-GFX Mode**) + Frame-Halbierung im Low-GFX Mode.
- `CastShadow = false` bei Neon-, Partikel- & Kreaturen-Teilen; PointLights auf max. `20` Studs ohne Schatten begrenzt.
- `ResponsiveScale` (`UIScale`) passt das HUD automatisch an kleine Smartphones (`<=420px`), Tablets und 4K-Monitore an; Touch-Buttons >= `48px` (Quick-Action Cluster `58px`).
