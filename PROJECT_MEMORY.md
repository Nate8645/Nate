# PROJECT_MEMORY.md — STEAL & SURVIVE 2027

> Kompaktes technisches Gedächtnis des Repositories `Nate8645/Nate` (Branch: `arena/b75b80b7-nate`).

## Release-Historie (verifizierte Tags)
- `v0.9.0-rc1` (`59b5360`) — Initiale Spielbasis
- `v1.0.0-rc2` (`befc0ac`) — Vollständiger Core-Loop
- `v2.0.0-rc1` (`ba140e7`) — 100 Kreaturen, Adaptive Cross-Server-Shards, Crafting, Clans, 12 Locales
- `v2.0.0-rc2` (`08242a6`) — UI-Ausbau (12 Panels), Accessibility, Security-Härtung
- `v2.0.0-rc3` (`71be864`) — Non-blocking Boot-Hotfix (`pcall`-Rückgabewert), Studio-Offline-Fallback
- `v2.0.0-rc4` (`232ee0dd`) — **In echtem Roblox Studio verifiziert** (Client & Server OK, Null Z-Fighting, externes Plugin `5654704133` deaktiviert)
- `v2.1.0-rc1` (`735d7d43`) — Phase 5: 6-Kapitel-Tutorial (`H`, HUD-Button, 3D-Pfeil, DE/EN), Meilensteine, 24 WAVs, `622/622 PASS` (`codeload` verifiziert; Studio PENDING)
- **`v2.2.0-rc1` (Phase 6 — `GLOBAL INFRASTRUCTURE EDITION`, 2026-12-05)** — **`737 / 737 PASS`**:
  - Neue Services/Controller: `EconomyLedgerService`, `SocialService`, `ServerHealthService`, `DevDiagnosticsController` (`F8`, Creator/Studio-Only, standalone `ScreenGui`)
  - Gehärtete Services: `DataService` (Studio/Prod-Isolation, FNV-1a-Checksum, Corruption-Repair, Stale-Session-Fencing, Failed-Save-Log, Backup/Restore, `THROTTLE`/`TIMEOUT`/`UNAVAILABLE`-Sim), `BaseService` (atomarer Claim-Lock, `VerifyPlotIntegrity`, Overflow-Guard), `RaidService` (atomare Vault-/Pedestal-Locks, `txId`, `OnPlayerDied`, `AbortRaidsAgainstVictim`, `CoreOrb` visual stability), `CrossServerService` (Discovery-Heartbeats, `65 s` TTL, Region-/Freund-Routing), `EventService` (`8` F2P-Templates, deterministische Instanz-IDs, Duplikat-Reward-Sperre), `SecurityService` (Remote-Volumen, proportionale Tiers)
  - Remotes: `55` Keys in `Remotes.Names` (`+RequestServerHealth`, `+ServerHealthSnapshot`, `+PartyAction`, `+SocialPing`)
  - Tutorial: `6` Kapitel unverändert + neuer bilingualer System-Guide `multiplayer_safety`
  - Skripte: `scripts/studio-multiplayer-qa.luau`, `scripts/simulate-economy.py` (5 Archetypen × 90d), `scripts/simulate-scale.py` (`100..1M` CCU, 2026 Roblox Quotas), `static-security-audit.py --audit-rbxlx`
  - Testsuite: `tests/run_v22_infra_suite.luau` (`115` Tests) → **`737 / 737 PASS`** (`0` FAIL)
  - **Gate 10:** `PENDING STUDIO VERIFICATION` (nur Release Candidate!)

## Unveränderliche Architektur-Invarianten
1. **RC4 Null-Z-Fighting:** `StarterSafeZone` atomar entfernen; `>= 0,14` Studs vertikaler Abstand; Default-OFF-Flags (`Bloom`, `DynamicWeather`, `CameraShake`, `PulsingNeon`, `LightingAnimations`).
2. **PanelsController:** Exakt **12** registrierte Modal-Panels (`TutorialController` & `DevDiagnosticsController` bleiben standalone!).
3. **Remotes API:** Server = `Remotes.GetServerEvent(name)`, Client = `Remotes.WaitForClientEvent(name, timeout)`.
4. **Sicherheit & Ethik:** `HAS_PAID_RANDOM_ITEMS == false`, alle `24` Audio-`AssetId == nil`, alle `14` Monetarisierungs-IDs `== 0`, kein unmoderierter Custom-Chat, kein 1-Signal-Auto-Ban, `Vendor/` bleibt im Security-Scan!
5. **Repo-Grenzen:** Nur Branch `arena/b75b80b7-nate`; `.claude-plugin/`, `ultra-enterprise-os/`, `.claude/` unberührt; keine Roblox-Veröffentlichung ohne Nutzer-Zustimmung; Budget **CHF 0**.
