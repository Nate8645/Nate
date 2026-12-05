# STUDIO MASTERPLAN — STEAL & SURVIVE 2027 (`v3.0.0-rc1` — `GLOBAL LAUNCH 2027`)

**Stand:** `2026-12-05` · **Repository:** `Nate8645/Nate` (`arena/b75b80b7-nate`) · **Budget:** **`CHF 0`**

---

## 1. Unabhängiges Implementierungs-Inventar (Phasen 1–10)

*Klassifikation exakt nach Phase-10-Standard: `VERIFIED OPERATIONAL` (offline & in echtem Studio `v2.0.0-rc4` bestätigt), `IMPLEMENTED BUT UNVERIFIED` (Code vorhanden & `1,166/1,166` VM-Tests PASS, aber neuester Stand noch nicht im echten Roblox Studio geöffnet), `PARTIALLY IMPLEMENTED`, `MISSING`, `BLOCKED`, `DEPRECATED`.*

| Phase | System / Feature | Primäre Dateien | Klassifikation | Ehrlicher Nachweis / Offener Punkt |
|---:|---|---|---|---|
| **1** | Spawning, SafeZone, Bewegung, Carry-Home, Vault | `WorldBuilder.luau`, `BaseService.luau`, `CreatureService.luau` | `IMPLEMENTED BUT UNVERIFIED` *(Basis in `rc4` Studio-verifiziert)* | Alle VM-Tests PASS; Re-Check in Studio für `v3.0.0-rc1` ausstehend (Gate 16) |
| **1–2** | Base-Claiming, Floor 1–3, Upgrades, Shields, Raids, Intercept | `BaseService.luau`, `RaidService.luau`, `Upgrades.luau` | `IMPLEMENTED BUT UNVERIFIED` | `V30-011..028` PASS; echter 2/4/8p-Studio-Test pending (Gate 17) |
| **2–3** | **100** originale Kreaturen, 3-zu-1-Evolution, Locking | `Creatures.luau`, `CreaturePacks/`, `CreatureModelBuilder.luau` | `IMPLEMENTED BUT UNVERIFIED` | `Creatures.GetCount()==100` PASS; visuelle 3D-Prüfung in Studio pending |
| **2–3** | Crafting, Quests, Achievements, Prestige, Clans, PvP Arena | `CraftingService`, `QuestService`, `ClanService`, `WorldLandmarkBuilder` | `IMPLEMENTED BUT UNVERIFIED` | VM-Tests PASS; opt-in PvP standardmäßig AUS |
| **3** | LiveOps Remote-Config, Feature-Flags & Rollback | `LiveOpsService.luau` | `IMPLEMENTED BUT UNVERIFIED` | **Bugfix in Phase 10:** `MinClientVersion` von stale `"2.0.0-rc1"` → `"3.0.0-rc1"` + 4 neue Flags! |
| **3** | Player-to-Player Trading (`TradingEnabled`) | `LiveOpsService.luau` | `PARTIALLY IMPLEMENTED` *(bewusst gesperrt)* | Feature-Flag `false` bis unabhängiges Scam-/Compliance-Review |
| **4** | RC4 Zero-Z-Fighting, OBB-Disjointness, Daylight `14.0`, No-Neon | `run_v2_rc4_visual_suite.luau`, `WorldBuilder.luau` | `VERIFIED OPERATIONAL` *(Architektur in `rc4` bestätigt + SAT-OBB PASS)* | 0 Overlaps, 0 Neon/Glass/ForceField; visuelle Re-Prüfung mit v2.3-Landmarks pending |
| **5** | 6-Kapitel-Tutorial (`[H]`, HUD-Button, Anti-Replay-Rewards) | `TutorialController`, `TutorialData`, `QuestService` | `IMPLEMENTED BUT UNVERIFIED` | `TutorialRewardsClaimed` verhindert Doppel-Belohnung (`V30-012` PASS) |
| **6** | `DataService` (`ProfileStore`), Studio/Prod-Isolation, Backup | `DataService.luau`, `Vendor/ProfileStore.luau` | `IMPLEMENTED BUT UNVERIFIED` | `StealAndSurvive2027_StudioDev_v1` ≠ `PlayerData_v1`; echter Live-DataStore pending (Gate 19) |
| **6** | `CrossServerService`, `MatchmakingService`, `ServerHealthService` (`[F8]`) | `src/server/Services/*` | `IMPLEMENTED BUT UNVERIFIED` | Graceful Degradation PASS; echte Multi-Server-Tests erst nach Private Publish |
| **7** | 4 Biome-Landmarks, 15-State-Anim, Camera, `LOW/MED/HIGH` | `WorldLandmarkBuilder`, `AnimationController`, `CameraController` | `IMPLEMENTED BUT UNVERIFIED` | Echte GT-1030/Mobile-FPS nur in Studio messbar |
| **7** | **36 originale WAV-Audio-Dateien** | `assets/audio/*.wav`, `AudioConfig.luau` | `PARTIALLY IMPLEMENTED` | WAVs lokal fertig & nil-guarded; **`AssetId = nil`** bis Creator-Upload (gratis!) |
| **8** | **21 faire Produkte** (8 Passes, 13 DevProducts), `HandleReceipt`-Rollback | `Monetization.luau`, `MonetizationService.luau` | `PARTIALLY IMPLEMENTED` | Code + Rollback PASS; **`21/21` IDs = `0`** (`UNAVAILABLE` im Live-Shop) bis Creator Hub Setup |
| **8** | 24 Kosmetiken (`StatModifier=0`), 15 Base-Themes, VIP Lounge | `CosmeticsCatalog.luau`, `Upgrades.luau` | `IMPLEMENTED BUT UNVERIFIED` | 100 % kosmetisch, `0` P2W |
| **9** | Highlights, Invite-Anti-Abuse, 2P/4P-Koop, 10 Global-Events | `HighlightService`, `CaptureAndInviteController`, `SocialService`, `LiveEventCampaignService` | `IMPLEMENTED BUT UNVERIFIED` | Consent-strikt, `FakeScarcity=false` |
| **9** | **13 Sprachen** (+`pl`, +`sq`, `ar` RTL) + Roblox CSV | `Localization.luau`, `localization/*.csv` | `IMPLEMENTED BUT UNVERIFIED` | `en`/`de` geprüft; `11` Sprachen `NeedsNativeReview = true` |
| **9** | **7 ethische A/B-Experimente** (`GrowthExperiments.luau`) | `src/shared/Config/GrowthExperiments.luau` | `IMPLEMENTED BUT UNVERIFIED` | Alle `7/7` bewusst `EnabledInProduction = false` |
| **9** | Marketing-Assets (`45` Dateien inkl. 6 neue `1920×1080` Thumbs) | `assets/marketing/roblox_ready_v25/` | `IMPLEMENTED BUT UNVERIFIED` | **Promotional Concept Art** — echte Studio-Screenshots nach F5 ergänzen! |
| **9** | Echte Trailer-MP4-Videos (`15s / 30s / 60s`) & Gameplay-Clips | `TIKTOK-CONTENT-FACTORY.md`, `scripts/marketing-ops.py` | `BLOCKED` *(kein Studio/OBS/FFmpeg in Sandbox)* | Skripte & FFmpeg-Befehl fertig; Aufnahme auf Creator-PC pending |
| **10** | Privater/Öffentlicher Roblox-Publish & Closed Beta | `CREATOR-HUB-LAUNCH-GUIDE-DE.md`, `PRIVATE-BETA-GUIDE.md` | `BLOCKED` *(Account & Owner-Freigabe nötig)* | 20-Schritte-Sequenz & 23 Gates dokumentiert |
| **1–3** | Veraltete Doku-Referenz `MONETIZATION_ACTIVATION_GUIDE.md` & `"SETUP ID"`-Text | `src/client/init.client.luau`, `PanelsController.luau` | `DEPRECATED` *(in Phase 10 bereinigt!)* | Ersetzt durch `IsStudio()`-Guard & sauberes `"UNAVAILABLE"` |

---

## 2. 60-Rollen Autonomous Game Studio (5 Departments — ehrlich koordiniert)

*Hinweis: Keine parallelen Echtzeit-Subagenten, kein versteckter 24/7-Daemon. Alle 60 Rollen sind klar zugeordnete Fachverantwortungen mit Datei-Ownership.*

### Executive Department (1–8)
`1.` **CEO** *(Go/No-Go, 0-CHF-Guard)* · `2.` **CTO** *(Architektur, Strict-Luau, Toolchain)* · `3.` **CFO** *(Budget CHF 0, DevEx, Fee-Warnung `1,000 R$`)* · `4.` **CMO** *(Global-Growth, Discovery, Brand)* · `5.` **COO** *(Tages-/Wochen-/Monatsabläufe)* · `6.` **Executive Producer** *(Phasen-Integration 1–10)* · `7.` **Game Director** *(Core-Loop, Fairness, Spaß)* · `8.` **Product Director** *(30-Min-Onboarding, Store-Page, `v3.1.0`)*

### Engineering Department (9–22)
`9.` **Senior Roblox Engineer** · `10.` **Senior Luau Engineer** · `11.` **Backend Engineer** · `12.` **Multiplayer Architect** · `13.` **Network Engineer** · `14.` **Distributed Systems Engineer** · `15.` **DataStore Engineer** · `16.` **Security Engineer** *(Veto-Recht)* · `17.` **Anti-Cheat Engineer** *(Veto-Recht)* · `18.` **Performance Engineer** · `19.` **Mobile Engineer** · `20.` **DevOps Engineer** · `21.` **Automation Engineer** · `22.` **AI Integration Engineer** *(MCP `.mcp.json.example`, `studio-ops.py`)*

### Creative Department (23–35)
`23.` **Creative Director** · `24.` **Art Director** · `25.` **World Designer** · `26.` **Level Designer** · `27.` **Creature Designer** · `28.` **3D Artist** · `29.` **Animation Engineer** · `30.` **Visual Effects Artist** · `31.` **Lighting Artist** · `32.` **UI Designer** · `33.` **UX Designer** · `34.` **Audio Director** · `35.` **Sound Designer**

### Business Department (36–48)
`36.` **Monetization Director** · `37.` **Game Economy Designer** · `38.` **Revenue Analyst** · `39.` **Pricing Strategist** · `40.` **Roblox Marketplace Specialist** · `41.` **Player Retention Specialist** · `42.` **Growth Director** · `43.` **Marketing Strategist** · `44.` **TikTok Specialist** · `45.` **YouTube Specialist** · `46.` **Community Manager** · `47.` **Creator Partnership Manager** · `48.` **Market Researcher**

### Operations Department (49–60)
`49.` **Live Operations Director** · `50.` **Seasonal Content Designer** · `51.` **Event Manager** · `52.` **Analytics Engineer** · `53.` **Customer Support Specialist** · `54.` **Localization Specialist** · `55.` **Compliance Specialist** *(Veto-Recht)* · `56.` **Quality Assurance Director** *(Veto-Recht)* · `57.` **Automated Testing Engineer** · `58.` **Release Manager** · `59.` **Incident Response Engineer** · `60.` **Final Quality Control Director** *(Veto-Recht)*

---

## 3. Global Tool, Skill, Plugin & MCP Audit (**`50` live via `api.github.com` verifizierte Repos + offizielle Plattform-Tools**, `2026-12-05`)

### A. Aktuell in der Sandbox installierte & verifizierte Werkzeuge
| Tool | Pfad | Status | Zweck |
|---|---|---|---|
| `luau`, `luau-compile`, `luau-analyze` (`0.748`) | `/home/user/.local/bin/` | **INSTALLIERT & VERIFIZIERT** | Bytecode-Check (`98`), `--mode=strict` (`14`), `1,166` VM-Tests |
| `python3` (`3.11`) | `/usr/bin/python3` | **INSTALLIERT & VERIFIZIERT** | `.rbxlx`-Build, Security-Audit, Simulatoren, CSV, `marketing-ops.py`, `studio-ops.py` |
| `ImageMagick` (`convert`, `identify`) | System-PATH | **INSTALLIERT & VERIFIZIERT** | Export & Verifikation der Marketing-Assets (`< 435 KB`) |
| `git` & `gh` | System-PATH | **INSTALLIERT & VERIFIZIERT** | Branch-Management & GitHub Pre-Releases (`codeload`-Verifikation) |
| `node` & `npm` | `/usr/local/bin/` | **INSTALLIERT** *(nicht benötigt)* | Keine unnötigen JS-Pakete installiert (Free-First & Minimal-Surface) |
| *Nicht in Sandbox:* Roblox Studio, FFmpeg, OBS, Blender, Rojo, Wally, Rokit, Lune, Selene, StyLua | — | **NICHT INSTALLIERT** | Windows-Setup via `INSTALL-TOOLS.ps1` / `rokit.toml` dokumentiert |

### B. `12` neu in Phase 10 live verifizierte Kern-Toolchain- & Security-Repos (`api.github.com`, `2026-12-05`)
*(Kombiniert mit den **`38` live verifizierten Phase-9-Repos** in `GLOBAL-GROWTH-STRATEGY.md` §4 = **`50` live-verifizierte GitHub-Repositories**!)*

| # | Repository (`https://github.com/...`) | Stars | Lizenz | Letzter Push | Security / Status | Integration |
|---:|---|---:|---|---|---|---|
| 1 | `luau-lang/luau` | 6,194 | MIT | 2026-12-04 | Offiziell, sicher | **INSTALLIERT (`0.748`) & aktiv** |
| 2 | `rojo-rbx/rokit` | 534 | MIT | 2026-09-27 | Aktiv, ersetzt `aftman` | Konfiguriert (`rokit.toml`) |
| 3 | `UpliftGames/wally` | 524 | MPL-2.0 | 2026-10-12 | Aktiv, sauber | Konfiguriert (`wally.toml`) |
| 4 | `Kampfkarren/selene` | 857 | MPL-2.0 | 2026-11-30 | Aktiv, Linter | Konfiguriert (`selene.toml`, Creator-PC) |
| 5 | `JohnnyMorganz/StyLua` | 2,365 | MPL-2.0 | 2026-12-01 | Aktiv, Formatter | Konfiguriert (`stylua.toml`, Creator-PC) |
| 6 | `Roblox/testez` | 210 | Apache-2.0 | 2024-03-05 | **ARCHIVIERT** | Ersetzt durch leichtgewichtige `MockRoblox` + 11 Luau-Suiten |
| 7 | `MadStudioRoblox/ProfileStore` | 373 | Apache-2.0 | 2025-07-31 | Sicher, Session-Lock | **INTEGRIERT (`src/server/Vendor/ProfileStore.luau`)** |
| 8 | `Sleitnick/RbxUtil` | 481 | MIT | 2026-11-21 | Sicher, auditiert | **INTEGRIERT (`7` Module in `Vendor/`)** |
| 9 | `JohnnyMorganz/luau-lsp` | 581 | MIT | 2026-12-05 | Aktiv, IDE-LSP | Optional in VS Code auf Creator-PC |
| 10 | `gitleaks/gitleaks` | 31,565 | MIT | 2026-11-25 | Secret-Scanner | Optional lokal; `static-security-audit.py` deckt Source + XML |
| 11 | `trufflesecurity/trufflehog` | 29,875 | AGPL-3.0 | 2026-12-04 | Secret-Scanner | Optional lokal auf Creator-PC |
| 12 | `semgrep/semgrep` | 18,203 | LGPL-2.1 | 2026-12-04 | SAST-Referenz | Optional lokal (0 CHF OSS) |

*Offizielle Plattform-Ressourcen (verifiziert `2026-12-05`):* Roblox Studio · Roblox Creator Hub (`create.roblox.com`) · Roblox Open Cloud APIs · Roblox Built-in MCP (`.mcp.json.example`) · GitHub *(Hinweis: `.github/workflows/` benötigt Token-Scope `workflow`, daher lokal via `bash scripts/run-tests.sh` ausgeführt)*.  
*Archivierte/ausgeschlossene Repos (nicht installieren!):* `boshyxd/robloxstudio-mcp` (archiviert), `Roblox/testez` (archiviert), `aftman` (archiviert), `Sleitnick/Knit` (archiviert), `pepeeltoro41/ui-labs` (GPL-3.0).

---

## 4. Kontinuierlicher Entwicklungs-Workflow (ehrlich dokumentiert)
- **Persistenter Zustand in Git:** `studio/task-queue.json`, `studio/checkpoints.json`, `studio/blockers.json`, `marketing/ops-state.json`, `PROJECT_MEMORY.md`.
- **CLI-Steuerung:** `python3 scripts/studio-ops.py --status | --next-task | --validate`.
- **Einschränkung:** In dieser Umgebung existiert **kein** durchlaufender 24/7-Hintergrunddienst zwischen Sessions. Stattdessen ist der Workflow **vollständig wiederaufnehmbar (resumable)** über Git-Checkpoints, Prioritäts-Queues und menschliche Freigabe-Gates.
