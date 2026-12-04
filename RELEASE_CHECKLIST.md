# RELEASE_CHECKLIST.md — Pre-Release & Live-Launch Gate (`v2.0.0-rc2`)

## A. Automatisierte lokale Checks (Sandbox — `v2.0.0-rc2` — `2026-12-04`)
- [x] StyLua `2.6.0` Formatierung (`src/`, `tests/`, excl. `Vendor/`) — **0 Abweichungen**
- [x] Luau `0.748` Bytecode-Kompilation — **`72 / 72` Dateien, 0 Syntaxfehler**
- [x] Strict Type Check (`luau-analyze --mode=strict`) — **`9 / 9` Module, 0 TypeErrors**
- [x] Static Security & Policy Audit — **`56` First-Party-Dateien, 0 Fehler / 0 Warnungen**
- [x] Luau `0.748` VM Test Suite — **`577 / 577` PASS (`55` + `313` + `209`, 0 FAIL)**
- [x] `100` einzigartige Kreaturen (`Packs 01–06`, `300` Evo-Namen, `24` 3D-Shapes, `0` fehlende `NativeCreatures`)
- [x] Alle **12 UI-Panels** verdrahtet (**0 tote Buttons!**) + Gamepad-Support + `12/12` Wetter-Presets + `12` Sprachen (`ar` RTL)
- [x] Offline Economy-Simulation (`simulate-economy.py`) — **`0,0 %` P2W-Abstand (30/90/365d, 100 Spezies)**
- [x] Offline Scale-Simulation (`simulate-scale.py`) — **Adaptive `T1–T4` Multi-HashMap Policy (`100 → 5M CCU`)**
- [x] `CrossServerService` Adaptive Tiers, DLQ, sharded `SortedMap`s, `GlobalEventSync`, idempotente Transaktionen + Rollback
- [x] **Schema v4** Migration + Outage-Snapshot-Buffer + Matchmaking Recovery Tokens
- [x] Fair Monetization 3.0 + Purchase Confirmation Modal (`spr`) + `RestorePurchases` + **`docs/MONETIZATION_ACTIVATION_GUIDE.md`**
- [x] **`20` originale PCM-`.wav`-SFX** (`assets/audio/`, `1.7 MB`)
- [x] **`14` PNGs (`assets/marketing/`, 10 Thumbnails, `thumbnail_1_heist.png` OHNE Münzmotiv — alle ehrlich AI Concept Art!)**
- [x] **`LAUNCH_PLAN_30_DAYS.md`** (30-Tage-Plan, Trailer, 30 TikToks, 30 YouTube Shorts)
- [x] **`14` Windows-PowerShell-Bridge-Skripte** (inkl. 8-Schritte **`LAUNCH-GAME.ps1`**!)
- [x] `releases/StealAndSurvive2027.rbxlx` (`89` Inst., `66` Scripts) + `SourceKit.zip` + SHA-256 gebaut & byte-verifiziert

## B. Pflichtschritte auf Windows PC / Roblox Studio (VOR öffentlichem Launch!)
- [ ] **`.\LAUNCH-GAME.ps1`** ausführen (8 Schritte, öffnet Studio automatisch!)
- [ ] **`.\RUN-STUDIO-QA.ps1`** — alle **25 Studio-Playtests (`S1–S25`)** durchführen (`docs/STUDIO_QA_PLAYBOOK.md`)
- [ ] **Avatar-Typ R15** in *Game Settings → Avatar* bestätigen
- [ ] **20 WAV-Audios** (`assets/audio/*.wav`) im Studio Asset Manager hochladen & `rbxassetid://` in `Config/AudioConfig.luau` setzen
- [ ] **Echte Roblox-Studio-Screenshots** & 30s-Trailer aufnehmen (ergänzt AI Concept Art!)
- [ ] **7 Game Passes + 7 Developer Products** gemäß [`docs/MONETIZATION_ACTIVATION_GUIDE.md`](docs/MONETIZATION_ACTIVATION_GUIDE.md) anlegen & im privaten Studio-Test prüfen
- [ ] **Experience Guidelines Questionnaire** wahrheitsgemäß ausfüllen (`Paid Random Items: NO`)
- [ ] **Manuell veröffentlichen** (Arena.ai veröffentlicht niemals automatisch!)
