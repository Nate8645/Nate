# TEST_REPORT.md — STEAL & SURVIVE 2027 (`v2.2.0-rc1`)

> **Ausführungsdatum:** 2026-12-05 · **Runtime:** Offizielle **Luau `0.748` CLI VM** (Linux-Sandbox, standalone)  
> **Pipeline:** `bash scripts/run-tests.sh` (**7 automatisierte Gates**, Laufzeit: **`4,92 s`**, Exit-Code: **`0`**)  
> **Ehrlichkeits-Hinweis:** Alle `737` Tests sind reale, deterministische Ausführungen in der Luau `0.748` VM gegen unveränderten `src/`-Code + `MockRoblox`. **Sie ersetzen KEINE echten Roblox-Studio-Multiplayer-Tests** (Gate 10 = **`PENDING STUDIO VERIFICATION`**).

---

## 1. Gesamtergebnis der 7 Verification-Gates

| Gate | Befehl / Werkzeug | Ergebnis | Details |
|---:|---|---|---|
| **1/7** | `stylua --check` | **SKIP** | Binary nicht in Sandbox installiert (`Vendor/` ausgeschlossen) |
| **2/7** | `luau-compile --binary` | **PASS** | **`83 / 83`** `.luau`-Dateien (`0` Syntaxfehler) |
| **3/7** | `luau-analyze --mode=strict` | **PASS** | **`10 / 10`** reine Strict-Module (`0` TypeErrors) |
| **4/7** | `python3 scripts/static-security-audit.py` | **PASS** | `62` First-Party + `10` Vendor · `55` Remote-Namen (+1 Folder) · `10` Client-Controller → **`0` Errors, `0` Warnings** |
| **5/7** | `python3 scripts/run-luau-tests.py` | **PASS** | **`737 / 737 PASSED (0 FAILED)`** über **7 Suites** |
| **6/7** | `python3 scripts/build-rbxlx.py` | **PASS** | `.rbxlx` (`98` Instanzen, `72` Skripte, `SS27_StarterSafeZone` OK) + `SourceKit.zip` |
| **7/7** | `static-security-audit.py --audit-rbxlx` + Simulatoren | **PASS** | **`72`** eingebettete XML-Skripte (`0` Errors) + Economy-Sim + Scale-Sim **PASS** |

---

## 2. Aufschlüsselung aller 7 Luau-Test-Suites (`737 / 737 PASS`)

| # | Suite-Datei | Bestanden | Fehlgeschlagen | Schwerpunkt |
|---:|---|---:|---:|---|
| 1 | `tests/run_all.luau` | `55` | `0` | Kernspiel, DataStore, Raids, Co-op-Boss, Quests, 24 Audio-Keys, 8p-Tick-Benchmark |
| 2 | `tests/run_v2_suite.luau` | `313` | `0` | 100 Kreaturen, Cross-Server, LiveOps, Crafting, Clans, Schema-Migration `v1→v4`, GDPR, Soaks |
| 3 | `tests/run_v2_rc2_suite.luau` | `209` | `0` | 12 UI-Panels, Accessibility/12 Locales, Security-Sanitizer, Monetarisierungs-Compliance |
| 4 | `tests/run_v2_rc3_hotfix_suite.luau` | `17` | `0` | Non-blocking Boot, `pcall`-Integrität, `AssetId == nil`, Version |
| 5 | `tests/run_v2_rc4_visual_suite.luau` | `10` | `0` | Null Z-Fighting, 3D-Höhenstaffelung (`>= 0,14` Studs), StarterSafeZone-Handoff, Default-OFF-Flags |
| 6 | `tests/run_v21_premium_suite.luau` | `18` | `0` | 6-Kapitel-Tutorial (`H`, HUD-Button, 3D-Pfeil, DE/EN), Meilensteine, Wayfinders, Mk.II/III-Kronen |
| 7 | `tests/run_v22_infra_suite.luau` (**NEU**) | **`115`** | `0` | Phase-6-Global-Infrastruktur (Sektionen A–H: DataStore-Recovery, 8p+Overflow, atomare Raid-Locks, `EconomyLedgerService`, Server-Discovery/Routing, `SocialService`, 8 Event-Templates, Anti-Cheat-Tiers, Dev-Only `ServerHealthService`) |
| — | **SUMME** | **`737`** | **`0`** | **100 % PASS (`+115` neue Tests gegenüber `v2.1.0-rc1`)** |

---

## 3. Verifizierte Offline-Simulatoren

### A. 5-Archetypen-Ökonomie-Simulation (`scripts/simulate-economy.py`, 1 / 7 / 30 / 90 Tage)
- **F2P-Spielstärke-Parität:** **`100,0 %`** (`0 %` P2W, `HAS_PAID_RANDOM_ITEMS = false`)
- **Negative Kontostände:** **`0`** · **Overflow-Ereignisse (`> 1T`):** **`0`**
- **Day-90-Ergebnisse:** `New`: `1,33M` (`88,1 %` Sink/Src, Prestige `2`) · `Casual`: `10,37M` (`86,8 %`, Prestige `4`) · `Daily`: `60,35M` (`89,0 %`, Prestige `6`) · `Competitive`: `107,60M` (`97,8 %`, Prestige `7`, `0,010760 %` des `1T`-Limits) · `Long-Term`: `62,82M` (`93,9 %`, Prestige `7`).

### B. 2026 Roblox-Quota-Skalierungsmodell (`scripts/simulate-scale.py`, `100`..`1.000.000` CCU)
- `100` CCU (`14` Server, `T1`): **SAFE** (`DS 2,3 %`, `MS-RU 1,2 %`, `KeyRU 1,1`, `Msg 7,2 %`)
- `1.000` CCU (`139` Server, `T1`): **SAFE** (`DS 2,9 %`, `MS-RU 1,3 %`, `KeyRU 10,4`, `Msg 7,5 %`)
- `10.000` CCU (`1.389` Server, `T1`): **SAFE** (`DS 3,0 %`, `MS-RU 1,3 %`, `KeyRU 104,2`, `Msg 7,5 %`)
- `100.000` CCU (`13.889` Server, `T1`): **SAFE** (`DS 3,0 %`, `MS-RU 1,0 %`, `KeyRU 1.041,7`, `SM 40,0 %`, `Msg 7,5 %`)
- `1.000.000` CCU (`138.889` Server, `T3`, `512` Shards, `240 s` Flush): **SAFE** (`DS 3,0 %`, `MS-RU 0,4 %`, `KeyRU 135,6`, `SM 50,0 %`, `Msg 7,5 %`)

---

## 4. Benchmarks (Luau `0.748` CLI VM, standalone)

- `8p × 1.000` Economy-Ticks: **`81,73 ms`** (`0,082 ms/tick`, Limit `< 250 ms`)
- `10.000` gebatchte 64-Shard-Ops: **`2,89 ms`**
- `100p` Load → Mutate → Save → Release Soak: **`17,81 ms`** (`0,178 ms/Spieler`)
- `8p × 1.000` v2 Omega Soak: **`55,01 ms`** (`0,055 ms/tick`)

---

## 5. Vor Release gefundener & behobener Fehler

- `V22-009` deckte auf, dass der neue `RequestServerHealth`-Handler und `DevDiagnosticsController.luau` `Remotes.GetEvent(...)` statt `Remotes.GetServerEvent(...)` / `Remotes.WaitForClientEvent(...)` aufriefen. Sofort behoben und vollständig neu getestet (`737/737 PASS`).

---

## 6. Offene Tests (`PENDING STUDIO VERIFICATION`)

- Roblox Studio Solo-Playtest (`F5`) für `v2.2.0-rc1` (Hinweis: `v2.0.0-rc4` war zuvor in Studio verifiziert).
- Roblox Studio Local Server mit **2, 4 und 8 Spielern** + Ausführung von `scripts/studio-multiplayer-qa.luau`.
- Echte GPU-FPS-Messung auf **NVIDIA GT 1030 / AMD Athlon 3000G / 8 GB RAM** & Mobile-Emulator.
- Optionaler echter Live-DataStore-Rejoin-Test auf einem **privaten** Roblox-Place (`Enable Studio Access to API Services`).
