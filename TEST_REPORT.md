# TEST REPORT — STEAL & SURVIVE 2027 (`v2.5.0-rc1`)

**Stand:** `2026-12-05` · **Kommando:** `bash scripts/run-tests.sh` · **Exit-Code:** **`0` (`~7.1 s`)**  
**Runtime:** Echte `luau` / `luau-compile` / `luau-analyze` `0.748` CLI-Binaries + `python3`

---

## 1. Zusammenfassung aller 7 Verifikations-Gates

| Gate | Prüfung | Ergebnis |
|---|---|---|
| `[1/7]` | StyLua Formatierung | `SKIP` *(CLI nicht in Sandbox installiert)* |
| `[2/7]` | `luau-compile` (alle `.luau`) | **`97 / 97 PASS`** (`0` Syntaxfehler) |
| `[3/7]` | `luau-analyze --mode=strict` | **`14 / 14 PASS`** (`0` TypeErrors) |
| `[4/7]` | Statisches Security-Audit | **`0 Errors, 0 Warnings`** (`73` 1st-Party + `10` Vendor + `12` Client-Controller) |
| `[5/7]` | Luau `0.748` VM Test-Suiten | **`1,106 / 1,106 PASS` (`0 FAILED`)** |
| `[6/7]` | `.rbxlx` & `SourceKit.zip` Build | **PASS** (`109` Instanzen, `83` Scripts) |
| `[7/7]` | XML-Audit + Simulatoren + CSV + Ops | **PASS** (`83` XML-Scripts clean; Economy, Scale, Revenue, 13-Lang CSV & Marketing-OS PASS) |

---

## 2. Aufschlüsselung der **10** Luau-Test-Suiten (`1,106` Tests)

| Suite | Datei | Tests | Ergebnis |
|---|---|---:|---|
| 1 | `tests/run_all.luau` *(Baseline + Phase 2)* | 55 | **55 PASS** |
| 2 | `tests/run_v2_suite.luau` *(v2.0 Expansion + L10n `pl` + 21 Catalog)* | 321 | **321 PASS** |
| 3 | `tests/run_v2_rc2_suite.luau` *(100 Kreaturen, 5 Bosse, L10n `pl`)* | 210 | **210 PASS** |
| 4 | `tests/run_v2_rc3_hotfix_suite.luau` *(Hotfix-Suite)* | 17 | **17 PASS** |
| 5 | `tests/run_v2_rc4_zfight_suite.luau` *(Zero-Z-Fighting & 3D-OBB)* | 10 | **10 PASS** |
| 6 | `tests/run_v21_premium_suite.luau` *(Tutorial & Premium UX)* | 18 | **18 PASS** |
| 7 | `tests/run_v22_infra_suite.luau` *(Multiplayer-Infrastruktur)* | 115 | **115 PASS** |
| 8 | `tests/run_v23_visual_suite.luau` *(AAA-Welt, Visuals, 36 WAVs)* | 115 | **115 PASS** |
| 9 | `tests/run_v24_monetization_suite.luau` *(Monetarisierung, Rollback, VIP)* | 120 | **120 PASS** |
| 10 | **`tests/run_v25_growth_suite.luau`** *(NEU — Growth, Social, Events, L10n, A/B)* | **125** | **125 PASS** |
| **Gesamt** | **10 Suiten** | **1,106** | **1,106 PASS (0 FAILED)** |

---

## 3. Gemessene Offline-VM-Benchmarks *(Luau `0.748` CLI, keine Studio-GPU-FPS!)*

- `8 players × 1,000 economy ticks`: **`95.06 ms`** (`0.095 ms/tick`, Limit `< 250 ms`)
- `10,000 batched 64-shard community goal ops`: **`3.04 ms`**
- `100-player load → mutate → save → release soak`: **`21.25 ms`** (`0.212 ms/player`)
- `8-player × 1,000-tick v2 omega soak`: **`59.41 ms`** (`0.059 ms/tick`)
- `10,000 deterministic FNV-1a experiment assignments`: **`118.99 ms`** (`0.012 ms/player`, Limit `< 250 ms`)

*Hinweis: Echte Hardware-FPS auf **GT 1030 / Athlon 3000G / Smartphones** sowie Live-Netzwerk-Latenz können erst in echtem **Roblox Studio** gemessen werden (Gates 11–14 `PENDING`).*
