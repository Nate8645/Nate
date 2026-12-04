# TEST_REPORT.md — Verifikationsbericht (`v2.0.0-rc1`)

> **Ausführungsdatum:** 2026-12-04 · **Umgebung:** Debian 12 `x86_64` (`2 vCPU`, `3,8 GiB RAM`) · **Toolchain:** `luau 0.748`, `stylua 2.6.0`, `python 3.11.2`.  
> **WICHTIG:** Alle **314** Tests liefen lokal in der offiziellen **Luau 0.748 CLI VM** mit `tests/MockRoblox.luau`. **Echte Roblox Studio Playtests (`S1–S20`) stehen noch aus (`0/20 OFFEN`)!**

## 1. Gesamtergebnis der 6 automatisierten Gates (`bash scripts/run-tests.sh`)

| Gate | Prüfung | Ergebnis | Details |
|---|---|---|---|
| **[1/6]** | **StyLua Format Check** (`stylua --check`, ohne `Vendor/`) | **PASS** | 0 Format-Abweichungen |
| **[2/6]** | **Luau Bytecode Compilation** (`luau-compile`) | **PASS** | **`65 / 65`** `.luau`-Dateien, `0` Syntaxfehler |
| **[3/6]** | **Strict Type Check** (`luau-analyze --mode=strict`) | **PASS** | **`9 / 9`** engine-unabhängige Module, `0` TypeErrors |
| **[4/6]** | **Static Security & Policy Audit** (`static-security-audit.py`) | **PASS** | **`52`** First-Party-Dateien, **`0` Fehler, `0` Warnungen** |
| **[5/6]** | **Luau 0.748 VM Test Suite** (`run-luau-tests.py`) | **PASS** | **`314 / 314` PASS, `0` FAIL** (`55` Baseline + `259` v2) |
| **[6/6]** | **Place & SourceKit Build** (`build-rbxlx.py`) | **PASS** | `.rbxlx` (`60` Scripts, `83` Instanzen) + `SourceKit.zip` + SHA-256 |

## 2. Aufschlüsselung der **314** Luau-VM-Tests

### A. Baseline Suite (`tests/run_all.luau`) — **55 / 55 PASS**
Deckt Kern-Ökonomie, 8-Plot-WorldBuilder, Base-Upgrades, 3-zu-1-Fusion, faires Raiding (22%-Cap, Neulingsschutz, Holo-Echo, Disconnect-Rückgabe), EventService, QuestService, Seasons, Prestige 2.0, ProfileStore, SecurityService, `RbxUtil` (`Signal`/`Trove`/`Spring`/`Shake`) und 8p×1.000-Tick-Soak (`100,93 ms` = `0,101 ms/Tick`) ab.

### B. Million-Player v2.0 Suite (`tests/run_v2_suite.luau`) — **259 / 259 PASS**

| # | Test-Kategorie | Tests | Status | Kernprüfung |
|---|---|---:|---|---|
| 01 | `01_Creatures` | 55 | **PASS** | 50 Kreaturen (3 Packs), 150 Evo-Namen, 19 `BodyShape`s, 10 Rarities (`100,0%`), 12 Mutationen (`1×→10×`), 3D-Build-Test aller 50 Spezies |
| 02 | `02_Worlds` | 14 | **PASS** | 12 Welten, `PlaceId=0`-Safety, Streaming-Radien, Wave-Struktur |
| 03 | `03_Events` | 38 | **PASS** | 36 Events + 6 Easter Eggs (`160` Shards), 5 Co-op Bosse (`CoopBoss` benötigt Boss-Kill!), `SaturdayLiveFinale` |
| 04 | `04_Resilience` | 16 | **PASS** | `CircuitBreaker` (`CLOSED→OPEN→HALF_OPEN→CLOSED`), Backoff+Jitter, TTL-Cache, FNV-1a 64-Shard-Verteilung, Rollout-Hash |
| 05 | `05_ObjectPool` | 6 | **PASS** | `Acquire`/`Release`, `MaxSize`, Double-Release-Schutz, `ReuseRatio`, `Destroy` |
| 06 | `06_BudgetTracker` | 12 | **PASS** | Offizielle 2026-Quoten, `75%` Soft-Cap, Ablehnung von `0`/`-5`/`NaN` |
| 07 | `07_AuditLog` | 4 | **PASS** | 500-Entry-Ringbuffer, Detail-Trim (`<=180`), `GetForUser`, DSGVO `PurgeUserEntries` |
| 08 | `08_CrossServer` | 7 | **PASS** | 64-Shard Goal-Batching (`10.000` Ops in `2,83 ms`), `<= 1024 B` Messaging-Guard, SortedMap Rankings |
| 09 | `09_Matchmaking` | 8 | **PASS** | Nur `TeleportAsync` + GUID `ReservedServerId`, Ablehnung von `PlaceId=0`, non-sensitive `TeleportData` |
| 10 | `10_LiveOps` | 6 | **PASS** | Admin-Sperre, Multiplikator-Clamps, 10-Step Rollback, `TradingEnabled == false`, Maintenance & Purchase Kill-Switch |
| 11 | `11_Crafting` | 14 | **PASS** | 7 Ressourcen, 12 Zero-RNG-Rezepte, Ressourcen-Abzug, Fehlerbehandlung |
| 12 | `12_Clans` | 4 | **PASS** | `TextService` Fail-Closed-Filter, 500-Energy-Sink, Tag-Validation, Einladungen |
| 13 | `13_Localization` | 14 | **PASS** | 12 Sprachen × 24 Keys komplett, `ar` RTL = `true`, Fallback → `en`, Platzhalter-Formatierung |
| 14 | `14_MonetizationSec` | 23 | **PASS** | Kein `SHARD_PACK_*`, `PRISM_PACK_*` rein kosmetisch, `600s` & `2/h` Event-Caps, Pass Free Trial (`IsOwned` vs `IsTrial`), Idempotenz, 6s Purchase-Throttle + Nonce |
| 15 | `15_InfraChaos` | 38 | **PASS** | Schema `v0→v1→v2→v3`, RTBF-Löschung, Delta-dirty `LeaderstatsService`, `Option`/`TableUtil`/`TaskQueue`, Fault-Injection, 100p Lifecycle (`16,50 ms`), 8p×1.000 Omega Soak (`69,27 ms`) |

## 3. Offline-Simulatoren (`177 ms`, Exit-Code `0` — NICHT LIVE!)
- **`python3 scripts/simulate-economy.py`:** PASS — **`0,0 %` P2W-Abstand** (`Regular_F2P` == `Regular_Cosmetic_Spender` 1.299 R$ an Tag 30/90/365; siehe `GLOBAL_ECONOMY.md`).
- **`python3 scripts/simulate-scale.py`:** PASS — Quotenanalyse `100` → `5.000.000` CCU inkl. ehrlicher Hot-Key- & Single-Structure-Warnung ab `~166K CCU` (siehe `MILLION_PLAYER_MODEL.md`).

## 4. Durch Tests gefundene & behobene echte Bugs in `v2.0.0-rc1`
1. `src/server/init.server.luau`: `BudgetTracker.SetPlayerCount` → korrigiert auf `BudgetTracker.Configure({ PlayerCountFn = fn })`.
2. `src/shared/Util/BudgetTracker.luau`: `TryConsume` klemmte ungültige `cost` (`<= 0`/`NaN`) still auf `1` → gibt nun explizit `false` zurück.
3. `src/server/Services/LeaderstatsService.luau`: Falscher Bucket-Name `"DataStoreOrderedWrite"` → korrigiert auf `"OrderedWrite"`.

## 5. Offene echte Studio-Tests (`0 / 20`)
Siehe [`docs/STUDIO_QA_PLAYBOOK.md`](docs/STUDIO_QA_PLAYBOOK.md) (`S1–S20`) — ausführbar auf Windows PC via `.\RUN-STUDIO-QA.ps1`.
