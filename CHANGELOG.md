# CHANGELOG — STEAL & SURVIVE 2027

## `[1.0.0-rc2]` — 2026-12-04 (Phase 2: Premium Production & Release Candidate 2)

### Hinzugefügt
- **Vendored OSS (`Sleitnick/RbxUtil@5437776`, MIT):** `Signal` (2.0.3), `Trove` (1.8.0), `Spring` (1.0.0), `Shake` (1.1.0) + `RbxUtil.LICENSE` in `src/shared/Vendor/` (SHA-256-verifiziert, kompiliert & in Luau 0.748 VM getestet).
- **14-Repo OSS-Audit & kostenlose 2026 Studio-Plugins** dokumentiert in `TOOL_REGISTRY.md` & `CAPABILITIES.md`.
- **Premium Graphics Overhaul:**
  - Nexus-Hub mit 3 gegenläufigen Astrolab-Ringen (`SS27_SpinRing`), Beacon-Partikelplume, 8 Speedway-Portalbögen, schwebenden Kristall-Laternen (`SS27_FloatingCrystal`) und saisonalem Himmel/Atmosphäre.
  - 4 Biom-Hero-Landmarks (*Solar Spire*, *Cryo Vault* Aurora-Kathedrale, *Verdant Bio-Dome*, *Void Caldera*).
  - 2 textfreie AI Look-Dev Konzeptbilder (`assets/marketing/preview_nexus_lobby.png`, `preview_biomes_bases.png` — ausdrücklich als AI-Vorschauen gekennzeichnet, **keine** Studio-Screenshots!).
  - `CreatureModelBuilder.luau`: `glimmer_stag`-Geweih, Augen-Catchlights, `Prismatic`-HSV-Shifting (`SS27_PrismaticPart`), `Voidtouched`-Aura, `astral_ink`-Skin.
  - `AnimationController.luau`: 8 Animationsstile (+`glide`, +`phase`), Spin-Ringe, Prismatic-HSV-Shift, Low-GFX-Throttle.
  - `VisualEffectsController.luau`: `RbxUtil/Shake` Kamera-Shake (mit Fallback), 1-Hz Biom-/Event-/Saison-Beleuchtungs-Tweens, holografisches `ShowCelebration`-Overlay + Konfetti.
- **Viral Gameplay 2.0:**
  - **20 originale Kreaturen** (+5 neue inkl. `prism_fox`, `glimmer_stag`, `astral_leviathan`, `chrono_seraph` — 3 Secrets across 8 Raritäten).
  - **6 Mutationen (`1x–6x`):** +`Prismatic` (5×, +30 💎 Erstfund), +`Voidtouched` (6×, +45 💎 Erstfund) mit `CodexMutations`-Tracking.
  - **10-Sekunden-Start-Hook:** `CreatureService.SpawnWelcomeCreatureNearPlot` spawnt einen glitzernden **Golden Glowfin** direkt neben dem Base-Tor jedes Neulings.
  - **`QuestService.luau` + `Config/Quests.luau`:** 3 deterministische UTC-Daily-Challenges (ohne Streak-Strafen), 5 Gratis-Playtime-Gifts (`pt_2m`..`pt_35m` + `aurora_spark`), 4 Co-op Shared Server Missions (`2.0×` Server Hype Surge für 30 s), interaktives 5-Schritt-Tutorial mit freiwilligem `SkipTutorial`, **kostenloser Freundesbonus** (`+10 %/Freund`, max. `+40 %` & `+5 %` Boss-Schaden/Freund via `IsFriendsWith`).
  - **`Config/Seasons.luau`:** 4 automatische Jahreszeiten (`winter_frost` Dez–Feb mit `1.2×` Shards, `spring_bloom`, `solar_solstice`, `astral_eclipse`).
  - **UI-Upgrade (`HudController.luau`, `PanelsController.luau`):** `[QUESTS]`-Tab im 6-Button-Dock, `NextGoal`- & Hype-Leiste, Tutorial-Leiste + `SKIP`, Saison-/Freundes-Badge, Mutations-Codex-Banner, Base-Audio-Mood-Auswahl.
  - **Schema v2 + Migration (`v1 → v2`)** in `DataService.luau` ohne Datenverlust.
  - **Neue Remotes:** S→C `Celebration`, `ServerMissionUpdate`; C→S `ClaimDailyQuest`, `ClaimPlaytimeReward`, `SkipTutorial`, `EquipAudioMood`.
- **Monetization 2.0:** 7 Game Passes (`79–499 R$`, +`SUPPORTER_BUNDLE`, +`BASE_AUDIO_RADIO`) & 7 Dev Products (`25–199 R$`, +`SHARD_PACK_MEDIUM` 180 💎, +`SERVER_PORTAL_KEY` `SecretPortal`) — alle `ID = 0`, 0 P2W, 0 paid random items; **Live Dynamic Pricing** via `MarketplaceService:GetProductInfo()`.
- **Windows Studio Bridge (6 Root-PowerShell-Skripte):** `START-ROBLOX.ps1`, `INSTALL-TOOLS.ps1` (überspringt installierte Tools!), `BUILD-GAME.ps1`, `CONNECT-STUDIO.ps1` (Official Studio MCP `%LOCALAPPDATA%\Roblox\mcp.bat` + Rojo), `RUN-TESTS.ps1`, `RELEASE-CHECK.ps1`.
- **QA & Tests:** 20 neue Luau-VM-Tests (**35 → 55/55 PASS**, `0.094 ms/tick`), `docs/STUDIO_QA_PLAYBOOK.md` mit allen 12 offenen Studio-Playtests (`S1–S12`).

### Behoben
- `CreatureModelBuilder.luau`: Beim Hinzufügen von Augen-Catchlights kurzzeitig ersetztes `RightEye` wiederhergestellt & per Unit-Test abgesichert.
- `VisualEffectsController.luau` & `HudController.luau`: Ungenutzten `RunService`-Import und totes `ONBOARDING_TIPS`-Table entfernt.
- `scripts/run-tests.sh`, `run-luau-tests.py`, `static-security-audit.py`, `build-rbxlx.py`: Saubere Einbindung von `src/shared/Vendor/` (kompiliert, gepackt & VM-getestet; ausgenommen von StyLua & First-Party-Audit).

---

## `[0.9.0-rc1]` — 2026-12-04 (Phase 1: Initial Release Candidate)

- Vollständiges MVP von **STEAL & SURVIVE 2027** (Commit `59b5360a5f56b78fa3c4bb0be4b266f84eb917b1`): 15 Kreaturen, 8 Raritäten, 8 Plots, faires Raiding, 6 virale Server-Events + Co-op Void Boss, `ProfileStore@45c9847`, 13 WAV-Audios, Icon + 3 Thumbnails, 17 Memory-Docs, 35/35 VM-Tests, Pre-Release `v0.9.0-rc1`.
