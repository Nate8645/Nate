# RELEASE_CHECKLIST — STEAL & SURVIVE 2027 (`v1.0.0-rc2` → `v1.0.0` Live)

## Phase A — Automatisierte lokale Gates (ERLEDIGT ✅)
- [x] StyLua Formatting (`stylua --check src/ tests/ --glob '!src/**/Vendor/**'`)
- [x] Luau Bytecode Compilation (`46 / 46` `.luau`-Dateien, 0 Syntaxfehler)
- [x] `luau-analyze --mode=strict` (`9 / 9` reine Standalone-Module, 0 TypeErrors)
- [x] Statisches Security- & Anti-Pattern-Audit (`37 / 37` First-Party-Dateien, 0 Errors, 0 Warnings)
- [x] Lokale Luau 0.748 VM Unit- & Integrationstests (**`55 / 55 PASS`**, inkl. `Sleitnick/RbxUtil`)
- [x] 8-Spieler Performance-Benchmark (`94,37 ms` / 1.000 Ticks = **`0.094 ms/tick`**)
- [x] `releases/StealAndSurvive2027.rbxlx` gebaut & per XML-Roundtrip validiert (`64` Instanzen, `42` Scripts)
- [x] `releases/StealAndSurvive2027-SourceKit.zip` gebaut & vollständig gepackt
- [x] 0 Fake Game-Pass-/Dev-Product-IDs (`ID = 0`), 0 Paid Random Items, 0 Pay-to-Win, 0 Secrets
- [x] OSS-Lizenzen beigelegt (`ProfileStore.LICENSE` Apache-2.0, `RbxUtil.LICENSE` MIT)
- [x] 6 Windows Studio Bridge PowerShell-Skripte im Root angelegt (Skip-Already-Installed!)
- [x] Fremde Projekte im Repo (`.claude-plugin/`, `ultra-enterprise-os/`, alte Skills) **unverändert**
- [x] GitHub Pre-Release `v1.0.0-rc2` gepusht & Downloads byte-verifiziert

## Phase B — Echte Roblox Studio QA auf Windows PC (OFFEN ⬜)
- [ ] `.\START-ROBLOX.ps1` → `StealAndSurvive2027.rbxlx` öffnen
- [ ] **S1–S12** in [`docs/STUDIO_QA_PLAYBOOK.md`](docs/STUDIO_QA_PLAYBOOK.md) vollständig abhaken (`0 / 12`)
- [ ] **Game Settings → Avatar → R15** festlegen (U.S. 18+ DevEx `$0.0054/R$`)
- [ ] **Game Settings → Security → Enable Studio Access to API Services** (für `ProfileStore`)
- [ ] Optional: `.\CONNECT-STUDIO.ps1` testen (Rojo Live-Sync + `%LOCALAPPDATA%\Roblox\mcp.bat`)
- [ ] Echte Studio-Screenshots aufnehmen (ersetzen AI-Konzeptbilder `preview_*.png` & optional `thumbnail_1_heist.png`)

## Phase C — Creator Hub & Live-Publish (NUR nach expliziter Nutzer-Freigabe ⬜)
- [ ] Privaten Erst-Publish auf Roblox auslösen
- [ ] 13 WAV-Dateien aus `assets/audio/` im Creator Hub hochladen → IDs in `AudioConfig.luau`
- [ ] 7 Game Passes & 7 Dev Products gemäß `MONETIZATION.md` anlegen → **Regional Pricing** aktivieren → IDs in `Monetization.luau`
- [ ] `.\BUILD-GAME.ps1` + `.\RELEASE-CHECK.ps1 -AllowConfiguredIds` ausführen
- [ ] Studio-Test **S11** (Live Dynamic Pricing + Testkauf + Idempotenz + Celebration) verifizieren
- [ ] Maturity & Compliance Questionnaire im Creator Hub ausfüllen (0 Paid Random Items!)
- [ ] Experience auf **Public** schalten & v1.0.0 Release-Notes veröffentlichen
