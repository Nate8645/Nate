# ROADMAP — STEAL & SURVIVE 2027

## ✅ Abgeschlossen: Phase 1 (`v0.9.0-rc1`)
- Vollständige Server-authoritative Architektur, 15 Kreaturen / 8 Raritäten, 8 Plots, faires Raiding, 6 Events + Co-op Boss, `ProfileStore`, 13 WAVs, Icon + 3 Thumbnails, 35/35 VM-Tests, Pre-Release auf GitHub.

## ✅ Abgeschlossen: Phase 2 (`v1.0.0-rc2` — Premium Production RC2)
- 14-Repo OSS-Audit + vendored `Sleitnick/RbxUtil@5437776` (`Signal`, `Trove`, `Spring`, `Shake`, MIT).
- Premium Graphics Overhaul (Nexus-Astrolab, 8 Portalbögen, 4 Biom-Landmarks, Kristall-Laternen, 1-Hz Biom-/Event-/Saison-Licht, `RbxUtil/Shake`, Celebration-Overlay + Konfetti, 8 Animationsstile, 2 AI-Look-Dev-Konzeptbilder).
- Viral Gameplay 2.0 (20 Kreaturen inkl. 3 Secrets, 6 Mutationen + `CodexMutations`, 10s-Start-Hook, 5-Schritt-Tutorial + Skip, Daily Challenges, Playtime-Gifts, Co-op Server Missions + 2× Hype Surge, Gratis-Freundesbonus +40 %, 4 Jahreszeiten, Prestige 2.0).
- Monetization 2.0 (7 Passes + 7 Dev Products, Dynamic `GetProductInfo()` Pricing, Creator-Dashboard-Tabelle).
- 6 Windows Studio Bridge PowerShell-Skripte + Official Studio MCP Setup (`%LOCALAPPDATA%\Roblox\mcp.bat`).
- 55/55 Luau-VM-Tests (`0.094 ms/tick`) + `docs/STUDIO_QA_PLAYBOOK.md` (`S1–S12`).

## ✅ Abgeschlossen: Phase 3 (`v2.0.0-rc1` — Million Player Edition)
- **Distributed Infra & Resilience:** `Resilience`, `BudgetTracker` (offizielle 2026 Limits, 75 % Soft-Cap), `ObjectPool`, `CrossServerService` (64-Shard MemoryStore + `<= 1 KiB` MessagingService), `MatchmakingService` (`TeleportAsync` + GUID `ReservedServerId`), `LiveOpsService` (Feature Flags, 10-Step Rollback, `TradingEnabled = false`), `AuditLogService` (500-Entry Ringbuffer, RTBF), Schema v3 (`DataService`), Delta-dirty `LeaderstatsService`.
- **Content Empire 2.0:** **50 Kreaturen** (3 Packs, 150 Evo-Namen, 19 `BodyShape`s), **10 Raritäten** (`100,0%`), **12 Mutationen** (`1×→10×`), **12 Welten** (`PlaceId=0`, Start Place `8` Plots), **36 Events** (`5` Co-op Bosse), **6 Easter Eggs**, **12 Zero-RNG Crafting-Rezepte**, **Clans** (`TextService` fail-closed), **12 Sprachen** (`ar` RTL), `AtmosphereController` (Wetter + Adaptive LOD + Accessibility).
- **Fair Monetization 3.0:** `SHARD_PACK_*` → `PRISM_PACK_*` (`0,0 %` P2W-Abstand), `600s` & `2/h` Event-Caps, Pass Free Trial Trennung (Dez 2026).
- **Vendored OSS:** +`TableUtil 1.2.1`, +`TaskQueue 1.0.0`, +`Option 1.0.5` (MIT, 7× `RbxUtil` + `ProfileStore`).
- **QA, Bridge & Docs:** **`314 / 314` Luau-VM-Tests PASS**, `simulate-economy.py` & `simulate-scale.py`, **`13` Windows-`.ps1`-Skripte**, `game_logo.png` (AI Concept Art), **`32` Root-Memory-Docs** (`+15` neu) & `STUDIO_QA_PLAYBOOK.md` (`S1–S20`).

## 🔜 Phase 4 (`v2.0.0` — Studio QA, UI-Polish & Soft Launch)
- Durchführung **`S1–S20`** in Roblox Studio auf Windows PC (`.\RUN-STUDIO-QA.ps1`).
- Optionaler Client-UI-Sprint: `WeatherChanged`-Client-Listener + dedizierte HUD-Dialoge für Crafting, Clans, Welten, Accessibility & PvP-Opt-In.
- Upload der 13 Audio-WAVs + Einrichtung der 14 Monetarisierungs-IDs (Regional Pricing an).
- Austausch der AI-Konzeptbilder (`game_logo.png` Vorlage, `preview_*.png`, `thumbnail_1_heist.png` Münzmotiv) gegen **echte Studio-Screenshots**.
- Private Beta (10–30 echte Spieler) → Soft Launch (erst nach Nutzer-Freigabe!).

## 🔭 Phase 5 (`v2.1.0 – v2.4.0` — Live-Ops, Wave 2–4 & 250+ Kreaturen)
- **Wöchentliche Samstags-Update-Kadenz** (siehe `LIVE_OPS.md` & `CONTENT_PIPELINE.md`):
  - `Pack04–Pack06`: Schließt die 11 offenen Wave-2–4 `NativeCreatures`-IDs in `Worlds.luau` und skaliert auf **100 → 250+ Kreaturen**.
  - **Wave 2–4 Sub-Places:** Echte `PlaceId`s für *Neon Tokyo*, *Crystal Forest*, *Lava Underworld*, *Ocean Atlantis*, *Sky Islands*, *Cyber Metropolis*, *Ancient Temple*, *Lunar Colony*, *Secret Void Dimension*.
  - **Trading (`TradingEnabled`):** Erst aktivieren nach unabhängigem Anti-Scam- & `PolicyService.IsPaidItemTradingAllowed`-Review!
  - **Scale > 150K CCU:** `CROSS_SERVER_FLUSH_INTERVAL` auf `90–300s` & `4` HashMaps gemäß `SCALING_PLAN.md`.
