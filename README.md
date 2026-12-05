# STEAL & SURVIVE 2027 — `v2.5.0-rc1` (`GLOBAL GROWTH EDITION`)

> **Release Candidate Status:** **Pre-Release** · **`1,106 / 1,106` automatisierte Luau-`0.748`-Tests BESTANDEN (`0` Fehler)** · **`0` Security-Errors / `0` Warnings** · **Budget: CHF 0**  
> ⚠️ **Gates 11–14 (echtes Roblox Studio Visuell, Multiplayer `2/4/8`, Testkäufe mit realen Creator-Hub-IDs & Private Beta)** sind **PENDING** — eine Live-Veröffentlichung auf Roblox erfolgt **erst** nach manueller Prüfung und deiner ausdrücklichen Freigabe.

---

## Highlights in `v2.5.0-rc1` (Phase 9 — Viral Growth & Global Marketing Empire)

- **Viral Gameplay Highlight Engine (`src/server/Services/HighlightService.luau`, NEU):** 9 teilbare organische Spielmomente (`LegendaryDiscovery`, `RareMutation`, `SpectacularEvolution`, `BaseDefenseVictory`, `CoopBossVictory`, `HiddenBiomeDiscovery`, `CollectionMilestone`, `SeasonalReward`, `BaseUpgradeMilestone`), Rate-Limit (`8 s`), Ring-Buffer (`<= 40`), opt-in `CaptureSuggested`.
- **Consent-strikter Invite- & Capture-Controller (`src/client/Controllers/CaptureAndInviteController.luau`, NEU):** Offizielle Roblox `SocialService:PromptGameInvite` (`LaunchData <= 200` Zeichen) & `CaptureService:CaptureScreenshot` / `PromptSaveCapturesToGallery` — **100 % spieler-initiiert**, blockiert jeden automatischen Spam/Aufnahme (`V25-114/115`), respektiert Ablehnung.
- **Anti-Abuse Friend Invites & 2P/4P-Koop (`src/server/Services/SocialService.luau`):** `RegisterVerifiedInviteJoin` (kein Self-Invite, Account `>= 7 Tage`, Spielzeit `>= 300 s`, `1×` pro Freund, max. **`3/Tag`**) + server-autoritative `2P`/`4P` Koop-Missionen (`CreateCoopObjective`, `RecordCoopProgress`, `ClaimCoopReward` — Solo-Spieler bleiben unbeschränkt!).
- **10 Globale Live-Event-Kampagnen (`src/server/Services/LiveEventCampaignService.luau`, NEU):** `Legendary Rift Invasion`, `Golden Creature Festival`, `Frozen Dimension`, `Meteor Storm`, `Community Boss Battle`, `Secret Portal Weekend`, `Mutation Festival`, `Galactic Treasure Hunt`, `Creator Celebration`, `Global Collection Challenge` — echte UTC-Zeitfenster (`FakeScarcity = false`), Anti-Duplikat-Schutz, max. `3` gleichzeitige Events.
- **13-Sprachen-Lokalisierung + Roblox-CSV (`Localization.luau` + `localization/StealAndSurvive2027_RobloxLocalization.csv`):** Alle 12 geforderten Zielsprachen (**NEU: Polnisch `pl`!**) + erhaltenes `sq`, Arabisch **`RTL`**, transparente `NeedsNativeReview`-Markierungen (`11` Sprachen), `33 Keys × 13 Sprachen` UTF-8 CSV (`scripts/export-localization-csv.py`).
- **Ethisches A/B-Experiment-Framework (`src/shared/Config/GrowthExperiments.luau`, NEU, `--!strict`):** 7 nicht-manipulative UX-Experimente, deterministischer 32-Bit-FNV-1a-Hash, **alle `EnabledInProduction = false`** bis zur expliziten Freigabe (`0` Spending-Manipulation!).
- **Long-Term Retention & 30-Min-Erst-Session (`src/shared/Config/RetentionGoals.luau`, NEU, `--!strict`):** 16 kostenlose Ziele (Weekly, Monthly, Career, Exploration, Evolution, Base, Coop2P, Coop4P) + 5-stufiger Erst-Session-Funnel (`10s / 60s / 5m / 15m / 30m`).
- **Erweiterte 2026-Discovery-Analytics (`RevenueAnalyticsService.luau`):** `NewPlayers`, `D1/D7/D30`, **`<60s` & `61–180s` Bounce Rate** *(Juni-2026-Update)*, `FirstCreature`, `FirstUpgrade`, Invites, Koop, Live-Events, Highlights, `TechnicalErrors`, `AvgServerFrameMs`, `DataOrigin = "REAL_RUNTIME"`, `EnvironmentMode = "STUDIO_TEST" | "PRODUCTION"`, Creator-only-Gate.
- **Neue originale Promotional Concept Artworks (`assets/marketing/roblox_ready_v25/`):** **6** distincte `1920×1080` Thumbnails (`< 375 KB`, Pflicht seit 19.10.2026!), neues Volt-Pup-Icon (`512×512` + `150×150`-Test), Social-Avatar (`1080×1080`), 9:16-Vertikal-Vorlage (`1080×1920`) & Update-Banner *(ehrlich als Concept Art gekennzeichnet — keine In-Game-Studio-Screenshots!)*.
- **Persistentes Marketing-OS (`scripts/marketing-ops.py` + `marketing/`):** `ops-state.json` (`CHF 0`, `auto_publish_enabled: false`, `autonomous_24_7_daemon: false`), `competitor-tracker.json` (`23` Spiele), `creator-partnerships.csv` (`0` private E-Mails) + fertiger 9:16-FFmpeg-Befehlsgenerator.
- **100 % Erhalt aller Phase-1–8-Systeme:** 100 Kreaturen + Evolutionen, 4 Biome, 8 Basen, 15 Themes, 24 Kosmetiken, 21 faire Monetarisierungs-Produkte (`ID = 0`, atomarer `HandleReceipt`-Rollback), VIP Social Lounge, RC4 Zero-Z-Fighting, 36 originale WAVs (`AssetId = nil`), Anti-Cheat & `DevEx`-Simulator.

---

## Direkter Download (`v2.5.0-rc1`)

- **Roblox Studio Place (`.rbxlx`):** `https://github.com/Nate8645/Nate/raw/v2.5.0-rc1/releases/StealAndSurvive2027.rbxlx`
- **Komplettes SourceKit (`.zip`):** `https://github.com/Nate8645/Nate/raw/v2.5.0-rc1/releases/StealAndSurvive2027-SourceKit.zip`
- **GitHub Pre-Release:** `https://github.com/Nate8645/Nate/releases/tag/v2.5.0-rc1`

---

## Lokale Verifikation ausführen

```bash
bash scripts/run-tests.sh
python3 scripts/simulate-revenue.py
python3 scripts/marketing-ops.py --validate
```

| Gate | Prüfung | Ergebnis (`v2.5.0-rc1`) |
|---|---|---|
| `[1/7]` | StyLua Formatierung | Skip *(nicht installiert)* |
| `[2/7]` | `luau-compile` (`0.748`) | **97 / 97 PASS** (`0` Syntaxfehler) |
| `[3/7]` | `luau-analyze --mode=strict` | **14 / 14 PASS** (`0` TypeErrors) |
| `[4/7]` | Statisches Security-Audit | **0 Errors, 0 Warnings** (`73` 1st-Party + `10` Vendor + `12` Client-Controller) |
| `[5/7]` | Luau `0.748` VM Tests (10 Suiten) | **1,106 / 1,106 PASS** (`981` bestehend + `125` neu) |
| `[6/7]` | `.rbxlx` + `SourceKit.zip` Build | **109 Instanzen, 83 Scripts** |
| `[7/7]` | XML-Audit + Simulatoren + CSV + Ops | **0 Errors** · Economy, Scale, Revenue, 13-Lang CSV & Marketing-OS PASS |

---

## Phase-9-Dokumentation (`v2.5.0-rc1`, alle 13 Kern-Deliverables)

1. `GLOBAL-GROWTH-STRATEGY.md` — Bestandsprüfung, 50 Rollen, **23 Roblox-Spiele**, **38 GitHub-Repos**, Marketing-OS
2. `ROBLOX-DISCOVERY-PLAN.md` — Juni-2026-Discovery-Signale, 5 Titel-/Beschreibungs-Varianten & Gewinner
3. `BRAND-GUIDELINES.md` — Farben, Typo, Maskottchen, **6 Thumbnail-Konzepte** *(Concept Art)* & Vorlagen
4. `TIKTOK-CONTENT-FACTORY.md` — **50 originale TikTok-Konzepte**, Shorts/Reels 9:16-Pipeline & 15s/30s/60s Trailer-Plan
5. `CONTENT-CALENDAR-30-DAYS.md` — 30-Tage-Kalender + Solo-Entwickler-Prioritätsspur
6. `LAUNCH-WEEK-PLAN.md` — Tag-1-bis-7 kontrollierter Launch-Plan
7. `CONTENT-ROADMAP-2027.md` — Realistische Monats-Roadmap Jan–Dez 2027
8. `COMMUNITY-PLAYBOOK.md` — 2026-Plattformregeln, FAQ, Moderation & Kinderschutz
9. `CREATOR-OUTREACH-TEMPLATES.md` — Personalisierte Vorlagen & Zero-PII-Tracker
10. `LOCALIZATION-GUIDE.md` — 13 Sprachen *(inkl. `pl` & `ar` RTL)*, Native-QA-Flags & CSV-Export
11. `ANALYTICS-ARCHITECTURE.md` — Zero-PII-Metriken, Bounce Rate, D1/D7/D30 & Daten-Trennung
12. `GROWTH-EXPERIMENTS.md` — 7 ethische A/B-Experimente (`EnabledInProduction = false`)
13. `ROAD-TO-ONE-MILLION.md` — Realistischer Pfad `10 → 1M` *(Visits vs. Unique vs. DAU vs. CCU)*

*(Frühere Dokumente aus Phase 6–8 inkl. `MONETIZATION-SETUP-GUIDE-DE.md`, `MONETIZATION-STRATEGY.md`, `REVENUE-FORECAST.md`, `COMPLIANCE-AND-SECURITY.md`, `STUDIO-VISUAL-TEST-GUIDE-DE.md`, `SECURITY-AUDIT.md`, `TEST_REPORT.md` & `RELEASE-CHECKLIST.md` bleiben vollständig erhalten & aktualisiert.)*
