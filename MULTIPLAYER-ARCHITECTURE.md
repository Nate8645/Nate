# MULTIPLAYER-ARCHITECTURE.md — STEAL & SURVIVE 2027 (`v2.2.0-rc1`)

> **Edition:** `v2.2.0-rc1 — GLOBAL INFRASTRUCTURE EDITION`  
> **Datum:** 2026-12-05 · **Branch:** `arena/b75b80b7-nate` · **Budget:** CHF 0 (Free-First)  
> **Ehrlichkeits-Hinweis:** Alle automatisierten Multiplayer-Abläufe wurden in der lokalen Luau `0.748` VM (`MockRoblox`) mit `737/737 PASS` geprüft. Echte Multi-Client-Sitzungen in Roblox Studio (2/4/8 Spieler) sind **PENDING STUDIO VERIFICATION** (siehe `STUDIO-TEST-GUIDE-DE.md`).

---

## 1. Architektur-Überblick (Server-Autoritär, 8 Basen / Server)

`STEAL & SURVIVE 2027` nutzt eine strikt **server-autoritäre Service-Architektur** (`21` Server-Services unter `src/server/Services/`, `10` Client-Controller unter `src/client/Controllers/`, `55` RemoteEvent-Namen in `src/shared/Net/Remotes.luau`). Kein Client kann direkt Währungen, Inventare, Basis-Eigentum, Raid-Beute oder Event-Belohnungen verändern.

```text
+-------------------------------------------------------------------------+
|                    ROBLOX CLOUD EXPERIENCE (1..N SERVERS)               |
|  +-----------------------+     +-------------------------------------+  |
|  | Server Instance A     |     | Shared Roblox Platform Services     |  |
|  | Max 8 Active Bases    |<--->| • DataStoreService (ProfileStore)   |  |
|  | + Lobby Visitor Guard |     | • MemoryStoreService (Shards & TTL) |  |
|  |                       |     | • MessagingService (Unified 2026)   |  |
|  | [21 Server Services]  |     | • TeleportService (Worlds/Reserved) |  |
|  +-----------------------+     +-------------------------------------+  |
|             ^                                     ^                     |
|             | 55 RemoteEvents (Sanitizer + TokenBucket)                 |
|             v                                     |                     |
|  +-----------------------+            +-----------------------+         |
|  | Clients (PC/Mob/Pad)  |            | Server Instance B..N  |         |
|  | 10 Client Controllers |            | Adaptive T1-T4 Shards |         |
|  +-----------------------+            +-----------------------+         |
+-------------------------------------------------------------------------+
```

---

## 2. Vollständiger Spieler- & Basis-Lebenszyklus

| Phase | Verantwortliche Services | Sicherheits- & Datenintegritäts-Garantie |
|---|---|---|
| **1. Join & Early-Boot** | `init.server.luau`, `WorldBuilder` | Spieler, die vor Ende von `WorldBuilder.Build()` eintreffen, werden auf dem eingebetteten `SS27_StarterSafeZone` gehalten. Nach Welt-Aufbau erfolgt atomarer Handoff via `RetireStarterSafeZone()` (null Z-Fighting). |
| **2. Profil-Laden** | `DataService`, `ProfileStore` | Session-Locking via `UpdateAsync`, max. 3 Retries mit exponentiellem Backoff, GDPR `AddUserId`, Schema-Migration (`v1→v2→v3→v4`), Kreatur-UID-Deduplizierung. **Bei transientem Ladefehler werden bestehende Saves niemals mit Defaults überschrieben.** |
| **3. Basis-Zuweisung** | `BaseService` | `AssignPlot(player)` nutzt atomaren Re-Entrancy-Lock (`claimingUsers[uid]`), reserviert `basesByOwner[uid]` **und** `ownerByPlot[plotIndex]` **vor** jedem 3D-Rebuild (keine doppelten Claims möglich), vergibt automatisch **120 s Newcomer-Schild**. |
| **4. Overflow (>8 Spieler)** | `BaseService` | Ab dem 9. Spieler (z. B. VIP-/Admin-/Teleport-Spitze) wird `AssignPlot()` sauber mit `nil` abgelehnt und der Spieler als sicherer **Lobby Visitor** (`overflowUsers[uid] = true`) geführt — keine bestehende Basis wird überschrieben. |
| **5. Spawn / Respawn / Void** | `init.server.luau`, `BaseService` | Sicherer Teleport auf eigene Basis (`PlotPad_1..8`, `r = 138`, `topY = 0.50`) oder `LobbySpawn` `(0, 0.75, 34)`. Void-Watchdog alle `0.25 s` rettet Spieler sicher zurück auf festen Boden. |
| **6. Fair-Play-Raids** | `RaidService`, `EconomyLedgerService` | Atomare Locks `vaultLocks[victimUid]` (max. 1 gleichzeitiger Vault-Raid pro Opfer) und `echoLocks[creatureUid]` (max. 1 Echo-Kopie pro Sockel). Eindeutige `txId` für jede Beute-Transaktion. Bank-Energie 100 % geschützt; Vault max. `22 %` ungesammelt; Originale bleiben unangetastet. |
| **7. Tod / Schild / Timeout** | `RaidService` | `OnPlayerDied(uid)`, `AbortRaidsAgainstVictim(victimUid)` (bei Dome-Schild-Aktivierung) und `StepActiveRaids()` geben Beute zu 100 % zurück (Vault + Overflow direkt in sichere Bank-Energie!) und lösen alle Locks. |
| **8. Soziale Interaktion** | `SocialService` | Private Partys (max. `4` Spieler, automatische Leader-Übergabe), **5 vordefinierte Preset-Pings** (`wave`, `gg`, `help_boss`, `visit_base`, `nice_creature`) — **kein unmoderierter Custom-Chat**, **keine unnötige PII**. Freundesbonus (+10 % / Freund, max. +40 %) mit 30 s Leave/Rejoin-Cooldown gegen Farming-Missbrauch. |
| **9. Disconnect / Cleanup** | `init.server.luau` | Geordnete Freigabe in `onPlayerRemoving`: `SocialService.CleanupPlayer` → `RaidService.CleanupPlayer` (Beute-Rückgabe als Dieb **und** Opfer-Lock-Bereinigung) → `CreatureService.CleanupPlayer` → `BaseService.ReleasePlot` → `DataService.ReleasePlayerProfile`. |
| **10. Server-Shutdown** | `game:BindToClose` | Flusht ausstehende 64..2048-Shard Community-Goal-Deltas (`CrossServerService.FlushCommunityGoalDeltas`), speichert & beendet alle aktiven Profile (`DataService.FlushAllOnShutdown`) und schreibt Audit-Eintrag. |

---

## 3. Server-Service-Inventar (`21` Services in `v2.2.0-rc1`)

| # | Service | Neu/Erweitert in `v2.2.0-rc1` | Aufgabe |
|---|---|---|---|
| 1 | `DataService` | **Erweitert** | Studio/Prod-Isolation, Checksum, Corruption-Repair, Stale-Session-Fencing, Backup/Restore, Failure-Modes |
| 2 | `EconomyLedgerService` | **NEU** | Transaktions-Ledger, `txId`-Idempotenz, Pending-Tracking, NaN/Inf/Negativ/Overflow-Schutz (`1T`) |
| 3 | `ServerHealthService` | **NEU** | Strukturierte Gesundheitsbewertung (`HEALTHY`/`DEGRADED`/`CRITICAL`), Creator/Studio-Only-Gate |
| 4 | `SocialService` | **NEU** | 4-Spieler-Partys, Preset-Pings (ohne Free-Text-Chat), Freund-Join-Cooldown, Co-op-Zähler |
| 5 | `CrossServerService` | **Erweitert** | Server-Discovery, TTL-Heartbeats (`65 s`), Region-/Freund-Routing, Adaptive T1–T4 Shards |
| 6 | `RaidService` | **Erweitert** | Atomare Vault- & Pedestal-Locks, `txId`-Buchung, `OnPlayerDied`, `AbortRaidsAgainstVictim` |
| 7 | `BaseService` | **Erweitert** | Atomarer Claim-Lock, `VerifyPlotIntegrity()` 1:1-Bijektion, 8-Basis-Kapazität & Overflow-Modus |
| 8 | `EventService` | **Erweitert** | 8 erweiterbare F2P-Event-Templates, deterministische Instanz-IDs, Duplikat-Reward-Sperre |
| 9 | `SecurityService` | **Erweitert** | Remote-Volumen-Zähler, proportionale Durchsetzungsstufen (kein 1-Signal-Auto-Ban), neue Limits |
| 10–21 | `AuditLogService`, `AnalyticsServiceWrapper`, `LeaderstatsService`, `FeedbackService`, `MatchmakingService`, `LiveOpsService`, `CraftingService`, `ClanService`, `WorldBuilder`, `CreatureService`, `MonetizationService`, `QuestService` | **Beibehalten & verifiziert** | Kernspiel, 100 Kreaturen, 64..2048-Shards, RC4-Geometrie ohne Z-Fighting, Crafting, Clans, Quests |

---

## 4. Client-Controller-Inventar (`10` Controller)

Alle bisherigen `9` Controller (`TutorialController`, `HudController`, `InputController`, `PanelsController` mit exakt **12** registrierten Panels, `ExpansionPanels`, `AnimationController`, `SoundController`, `VisualEffectsController`, `AtmosphereController`) bleiben unverändert stabil.  
**Neu:** `DevDiagnosticsController.luau` — eigenständiges `ScreenGui` (`SS27_DevDiagnosticsGui`, **nicht** in `PanelsController` registriert), umschaltbar via **`F8`** ausschließlich für autorisierte Studio-/Creator-Konten.

---

## 5. Multi-Server-Entdeckung & Routing

- **Heartbeat-Zyklus:** Jeder Server publiziert alle `25 s` (`SERVER_HEARTBEAT_INTERVAL_SECONDS`) einen Eintrag (`ServerId`, `Region`, `PlayerCount`, `MaxPlayers`, `ActiveEventId`, `FriendUserIds`, `HealthGrade`, `IsReserved`) mit TTL `65 s` (`SERVER_HEARTBEAT_TTL_SECONDS`).
- **Tote Server:** `PruneExpiredServers()` entfernt Einträge ohne Heartbeat automatisch nach TTL-Ablauf.
- **Reservierte Server:** Werden standardmäßig (`includeReserved = false`) aus der öffentlichen Serverliste und Freund-Suche ausgeschlossen.
- **Routing-Bewertung (`RecommendBestServerForJoin`):**
  - Gleiche Region: `+100` Punkte
  - Status `HEALTHY`: `+40` Punkte (`CRITICAL` wird vollständig übersprungen!)
  - Ideal-Auslastung nach Join (`~75 %` = 6/8 Spieler): bis `+30` Punkte
  - Pro anwesendem Roblox-Freund: `+65` Punkte
  - Freie Slots `< partySize`: harter Ausschluss (keine zerrissenen Partys!).

---

## 6. Studio-Multiplayer-QA-Harness

Die Datei `scripts/studio-multiplayer-qa.luau` dient als Copy-Paste-Skript für die **Server Command Bar** in Roblox Studio (`Test → Local Server → 2 / 4 / 8 Players`). Es prüft lesend (ohne Produktionsdaten zu verändern): Version, `VisualStabilityMode`, Beleuchtung (`ClockTime = 14.0`), Remote-Anzahl, `SS27_StarterSafeZone`-Rückbau, `BaseService.VerifyPlotIntegrity()`, Studio-DataStore-Isolation, `ServerHealthService`-Snapshot, `HAS_PAID_RANDOM_ITEMS == false`, 8 Event-Templates und Ledger-/Remote-Metriken.

**Status echter Roblox-Studio-Tests (2/4/8 Spieler):** `PENDING STUDIO VERIFICATION`.
