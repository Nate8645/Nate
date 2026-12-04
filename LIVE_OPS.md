# LIVE_OPS.md — Live-Operations, Feature Flags & 12-Monats-Kalender (`v2.0.0-rc1`)

## 1. Implementierte LiveOps-Kontrollen (`src/server/Services/LiveOpsService.luau`)

- **Versionierte Remote-Config:** Jede Änderung erhöht `Version` und speichert den Vorzustand in einem **10-stufigen Rollback-Stack** (`LiveOpsService.Rollback(adminUserId)`).
- **Deterministische Feature Flags (`0–100%` Gradual Rollout):** Hashing über `Resilience.GetRolloutBucket("flag:" .. name, userId)` — derselbe Spieler erhält serverübergreifend konsistent denselben Zustand.
- **Gesperrte Admin-Allowlist:** Standardmäßig **leer** (`adminAllowlist = {}`); kein öffentliches Admin-RemoteEvent, kein `loadstring`/RCE! Im Live-Betrieb wird `game.CreatorId` automatisch autorisiert; weitere Admins nur explizit im Server-Code via `ConfigureAdmins({ ... })`.
- **Harte Sicherheits-Clamps:** `GlobalIncomeMultiplier` ∈ `[0.5, 3.0]`, `GlobalShardMultiplier` ∈ `[0.5, 2.5]` — verhindert versehentliche `99999x`-Economy-Tippfehler!
- **Maintenance Mode & Purchase Kill-Switch:** Sofortiges Pausieren von Robux-Kaufprompts (`PurchasesEnabled = false`) ohne Server-Redeploy.

### Aktive Feature Flags (Defaults in `v2.0.0-rc1`)

| Flag | Default | Rollout | Zweck |
|---|---:|---:|---|
| `RaidsEnabled` | `true` | `100%` | Faire Vault-Heists & Dome-Shield-Verteidigung |
| `ClansEnabled` | `true` | `100%` | TextService-gefilterte Clans & Turniere |
| `CraftingEnabled` | `true` | `100%` | 12 deterministische Crafting-Rezepte (0 RNG) |
| `PvpArenaEnabled` | `true` | `100%` | Optionale Opt-In PvP-Arena (pro Spieler standardmäßig AUS!) |
| `CrossServerBroadcasts` | `true` | `100%` | Globale Rare-Drop-Highlights (`MessagingService`) |
| `SeasonalEventsEnabled` | `true` | `100%` | Kalenderbasierte Jahreszeiten-Atmosphäre |
| `PurchasesEnabled` | `true` | `100%` | Master Kill-Switch für Robux-Prompts |
| **`TradingEnabled`** | **`false`** | **`0%`** | **ABSICHTLICH GESPERRT bis unabhängiges Anti-Scam- & Policy-Review abgeschlossen ist!** |
| `AdaptiveMobileLod` | `true` | `100%` | Auto-Scaling der Grafikqualität bei `< 32 FPS` |
| `DynamicWeather` | `true` | `100%` | Rotierende stilisierte Wetterzyklen |

## 2. Wöchentlicher Saturday-Live-Rhythmus (Zero-Cost, hohe Retention)

| Tag | Aktion | Ziel |
|---|---|---|
| **Mo–Mi** | Interne Entwicklung, Luau VM Tests (`bash scripts/run-tests.sh`), Balancing | Stabilität |
| **Do** | Studio QA Pass (`.\RUN-STUDIO-QA.ps1`) + Preview-Clip (15s Short) | Vorfreude |
| **Fr** | Soft-Rollout (Staging / Private Beta) + Roblox Event-Ankündigung (`Events` Tab) | Notify-Opt-Ins |
| **Sa 17:00 UTC** | **Saturday Live-Event Finale** (`SaturdayLiveFinale` + 10 min vorher Countdown) | Peak-CCU & Virality |
| **So** | Community-Goal-Auswertung, Feedback-Sichtung, Fix-Backlog | Bindung |

## 3. 12-Monats-Content-Kalender (Planung 2027)

| Monat | Saison | Haupt-Update | Neue Kreaturen (Ziel) | Welt-Meilenstein |
|---|---|---|---|---|
| **Jan** | Frost Season | Launch / `v2.0` Stabilisierung + Glacier Wyrm Turnier | +5 (55) | Start Place Polish (3 Flagships) |
| **Feb** | Frost → Bloom | Neon Hearts Clan-Festival + 3 Crafting-Dekos | +5 (60) | Wave-2 Preview |
| **Mär** | Verdant Bloom | **Wave 2 Release:** `Neon Tokyo` Sub-Place | +10 (70) | Welt 4 live (`TeleportAsync`) |
| **Apr** | Verdant Bloom | `Crystal Forest` Sub-Place + Frühlings-Schatzsuche | +10 (80) | Welt 5 live |
| **Mai** | Verdant Bloom | `Lava Underworld` Sub-Place + Obsidian Boss | +10 (90) | Welt 6 live |
| **Jun** | Solar Zenith | Sommer-Community-Goal (64-Shard MemoryStore) | +10 (100) | 100-Kreaturen-Meilenstein! |
| **Jul** | Solar Zenith | **Wave 3:** `Ocean Atlantis` Sub-Place | +10 (110) | Welt 7 live |
| **Aug** | Solar Zenith | `Sky Islands` Sub-Place + Tailwind-Rennen | +10 (120) | Welt 8 live |
| **Sep** | Astral Dusk | `Cyber Metropolis` Sub-Place + Clan-Meisterschaft | +10 (130) | Welt 9 live |
| **Okt** | Astral Dusk | Shadow Masquerade Festival + `Ancient Temple` | +12 (142) | Welt 10 live |
| **Nov** | Astral Dusk | `Lunar Colony` Sub-Place + Low-G Event | +12 (154) | Welt 11 live |
| **Dez** | Frost Season | **Jahresfinale:** `Secret Void Dimension` + Anniversary | +16 (170+) | Alle 12 Welten live! |
