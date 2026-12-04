# RELEASE_CHECKLIST.md — Pre-Release & Live-Launch Gate (`v2.0.0-rc1`)

## A. Automatisierte lokale Checks (Sandbox — `v2.0.0-rc1`)
- [x] StyLua Formatierung (`src/`, `tests/`, ohne `Vendor/`) — **0 Abweichungen**
- [x] Luau 0.748 Kompilation — **`65 / 65` Dateien, 0 Syntaxfehler**
- [x] Strict Type Check — **`9 / 9` Module, 0 TypeErrors**
- [x] Static Security & Policy Audit — **`52` First-Party-Dateien, 0 Fehler / 0 Warnungen**
- [x] Luau 0.748 VM Test Suite — **`314 / 314` PASS (`55` Baseline + `259` v2)**
- [x] Offline Economy-Simulation (`simulate-economy.py`) — **`0,0 %` P2W-Abstand (30/90/365d)**
- [x] Offline Scale-Simulation (`simulate-scale.py`) — **`100 → 5M CCU` Quoten geprüft**
- [x] Keine veralteten Teleport-APIs (`ReserveServer*` = `0`)
- [x] Fair Monetization 3.0 Audit (`SHARD_PACK_*` entfernt, `PRISM_PACK_*` kosmetisch, `600s` & `2/h` Cooldown, Pass Free Trial, 0 Lootboxen)
- [x] DSGVO / RTBF (`ErasePlayerDataRTBF` + `PurgeUserEntries`), `TradingEnabled = false`
- [x] `releases/StealAndSurvive2027.rbxlx` (`60` Scripts) + `SourceKit.zip` + SHA-256 gebaut
- [x] Alle 13 Windows-PowerShell-Bridge-Skripte vorhanden (`START-ROBLOX.ps1` + 12 Tools)
- [x] AI-Konzeptbilder (`game_logo.png`, `preview_*.png`) ehrlich als **AI Concept Art** beschriftet

## B. Pflichtschritte auf Windows PC / Roblox Studio (VOR öffentlichem Launch!)
- [ ] `.\RUN-TESTS.ps1`, `.\VALIDATE-MONETIZATION.ps1`, `.\VERIFY-ASSETS.ps1`, `.\RELEASE-CHECK.ps1` ausführen
- [ ] `.\RUN-STUDIO-QA.ps1` — alle **20 Studio-Playtests (`S1–S20`)** durchführen & Report prüfen
- [ ] **Avatar-Typ R15** in *Game Settings → Avatar* bestätigen
- [ ] **13 WAV-Audios** (`assets/audio/*.wav`) im Creator Hub hochladen & IDs in `SoundController.luau` setzen
- [ ] **Echte Roblox-Studio-Screenshots** aufnehmen (ersetzt `preview_*.png` & `thumbnail_1_heist.png` mit Münzmotiv!)
- [ ] **7 Game Passes + 7 Developer Products** im Creator Hub anlegen & echte IDs in `src/shared/Config/Monetization.luau` eintragen (Managed/Regional Pricing optional aktivieren)
- [ ] **Offiziellen Experience-Maturity-Questionnaire** (Alterseinstufung) im Creator Hub wahrheitsgemäß ausfüllen
- [ ] Private Beta (10–30 echte Spieler) für 7 Tage: Onboarding Funnel, `F9` Errors, Low-End Mobile FPS prüfen
- [ ] Optional: Wave-2 Sub-Places anlegen & echte `PlaceId`s in `src/shared/Config/Worlds.luau` eintragen
- [ ] **Creator Rewards & Audience Expansion** prüfen (ID-Verifizierung, Attribution-Link für 35 % Bonus)
- [ ] Erst nach grünem Private-Beta-Gate: **Public Launch** (immer vom Creator selbst ausgelöst — kein automatisches Publishing!)
