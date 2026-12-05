# RELEASE-CHECKLIST.md — STEAL & SURVIVE 2027 (`v2.2.0-rc1`)

> **Ziel-Tag:** `v2.2.0-rc1` (**`GLOBAL INFRASTRUCTURE EDITION` — PRE-RELEASE / RELEASE CANDIDATE**)  
> **Produktionsfreigabe:** **NEIN — NUR RELEASE CANDIDATE**, da **Gate 10 (`PENDING STUDIO VERIFICATION`)** auf echter Windows/macOS Roblox-Studio-Hardware durch den Nutzer aussteht!  
> **Veröffentlichung auf Roblox:** **NICHT DURCHGEFÜHRT** (ausdrückliche Zustimmung des Nutzers erforderlich).

---

## Qualitäts-Gates 1–10 (Gesamtübersicht)

| Gate | Bereich | Prüfung / Nachweis | Ergebnis | Status |
|---:|---|---|---|---|
| **Gate 1** | **Baseline & Research** | Unabhängige Verifikation von `v2.1.0-rc1` (`622/622 PASS`) + Live-Bewertung von **26 Open-Source-Repos** (`api.github.com`) & **5 offiziellen 2026 Roblox-Quellen** (`docs/RESEARCH-EVALUATION-v22.md`) | `26` Repos + `2026` Quotas dokumentiert | **PASS** |
| **Gate 2** | **Luau Compilation & Strict Types** | `luau-compile --binary` auf allen `.luau`-Dateien (`src/`, `tests/`, `scripts/`) + `luau-analyze --mode=strict` auf `10` reinen Modulen | `83/83` Compile · `10/10` Strict (`0` Errors) | **PASS** |
| **Gate 3** | **Multiplayer-Architektur & Basis-Sicherheit** | Atomarer Claim-Lock, `VerifyPlotIntegrity()`, `2/4/8`-Spieler-Zuweisung, Overflow-Visitor (`9.`/`10.` Spieler), Join/Leave/Rejoin-Zyklen, Shutdown-Flush + `scripts/studio-multiplayer-qa.luau` | `V22-034`..`V22-048` PASS (offline VM) | **PASS** *(VM)* |
| **Gate 4** | **DataStore & Data-Loss-Schutz** | `ProfileStore` Session-Locking, Studio/Prod-Namespace-Isolation, FNV-1a-Checksum, Corruption-Repair, Stale-Session-Fencing, Backup/Restore, `THROTTLE`/`TIMEOUT`/`UNAVAILABLE`-Simulationen | `V22-016`..`V22-033` PASS | **PASS** |
| **Gate 5** | **Cross-Server & 1M-CCU-Modell** | Discovery-Heartbeats + `65 s` TTL, Region-/Freund-Routing, Adaptive T1–T4 Shards (`64..2048`), `scripts/simulate-scale.py` gegen offizielle Mai/Juli-2026-Roblox-Quotas (`100..1M` CCU) | `5/5` Stufen `SAFE` (`V22-081`..`V22-094`) | **PASS** *(Modell)* |
| **Gate 6** | **Anti-Cheat, Fair-Play-Raids & Ökonomie** | Atomare Vault-/Pedestal-Locks, `<= 22 %` Vault, Bank-Energie `100 %` sicher, Holo-Echo, `EconomyLedgerService` (`txId`-Dedup, `1T`-Cap), proportionale Stufen (kein 1-Signal-Auto-Ban), `simulate-economy.py` (5 Archetypen × 90d) | `V22-049`..`V22-080` + `V22-109`..`111` PASS; `0` P2W | **PASS** |
| **Gate 7** | **Social, Live-Events, Tutorial & Monitoring** | `SocialService` (4er-Partys, 5 Preset-Pings, **kein** Custom-Chat), `8` F2P-Event-Templates + deterministische Instanz-IDs, `6`-Kapitel-Tutorial + `multiplayer_safety`-Guide, `ServerHealthService` + `DevDiagnosticsController` (`F8`, Creator/Studio-Only) | `V22-095`..`V22-108` + `V22-112`..`114` PASS | **PASS** |
| **Gate 8** | **Statisches & XML-Sicherheits-Audit** | `scripts/static-security-audit.py` (`62` First-Party + `10` Vendor, **nicht** ausgeschlossen!) **+** `--audit-rbxlx` (`72` eingebettete Skripte) | `0` Errors · `0` Warnings | **PASS** |
| **Gate 9** | **Vollständige Automations-Suite & Doku** | `bash scripts/run-tests.sh` (7 Gates), alle `622` Bestandstests + `115` neue Phase-6-Tests, alle 10 Root-Dokumente + `.rbxlx` + `SourceKit.zip` + SHA-256 | **`737 / 737 PASS`** (`0` FAIL) | **PASS** |
| **Gate 10** | **Echte Roblox-Studio-Verifikation** | Interaktiver Test in echtem Roblox Studio (Windows/macOS): Solo (`F5`), `2/4/8` Spieler Local Server, `studio-multiplayer-qa.luau`, Disconnect/Rejoin, RC4-Grafikprüfung (null Z-Fighting), FPS auf GT 1030 / Mobile-Emulator, optionales Live-DataStore-Save | *Kein Roblox Studio Binary in Linux-Sandbox* | **PENDING STUDIO VERIFICATION** |

---

## Freigabe-Kriterien vor echter Roblox-Veröffentlichung (`v2.2.0` Final)

- [ ] **Solo-Test (`F5`):** `FailedSteps=0`, `0` rote Fehler im Output, Tutorial `[H]` + 3D-Pfeil OK, keine Grafikstreifen.
- [ ] **2-Spieler Local Server:** 2 eindeutige Basen, Newcomer-Schild aktiv, Bewegung/Sammeln/Raid-Schutz OK.
- [ ] **4-Spieler Local Server:** 4 eindeutige Basen, `scripts/studio-multiplayer-qa.luau` meldet `0 FAIL`.
- [ ] **8-Spieler-Test (oder privater Team-Test):** 8 eindeutige Basen, Disconnect/Rejoin sauber, `BindToClose`-Flush OK.
- [ ] **Dev Diagnostics (`F8`):** Nur für Creator/Studio sichtbar; `Grade = HEALTHY`, `FailedSaves = 0`.
- [ ] **Mobile/Tablet-Emulator:** Touch-Buttons `>= 48 px`, kein Überlappen, Tutorial-Button sichtbar.
- [ ] **Optionaler Audio-Upload:** 24 WAV-Dateien aus `assets/audio/` über Creator Hub importiert & IDs in `AudioConfig.luau` gepflegt (`ASSET-MANIFEST.md`).
- [ ] **Explizite Freigabe durch den Nutzer** für die Veröffentlichung auf Roblox.
