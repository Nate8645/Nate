# RELEASE CHECKLIST — STEAL & SURVIVE 2027 (`v2.5.0-rc1`)

**Version:** `2.5.0-rc1` (`GLOBAL GROWTH EDITION`) · **Datum:** `2026-12-05`  
**Branch:** `arena/b75b80b7-nate` · **Budget:** **`CHF 0`**  
**Release-Typ:** **GitHub Pre-Release** *(noch **nicht** produktiv live auf Roblox veröffentlicht, bis Gates 11–14 bestanden sind!)*

---

## Alle **14** Phase-9-Release-Abnahme-Gates

| Gate | Bezeichnung | Prüfung / Nachweis | Status |
|---:|---|---|---|
| **GATE 1** | **Existing gameplay preserved** | Alle 100 Kreaturen + Evolutionen, 4 Biome, 8 Basen, 15 Themes, 24 Kosmetiken, 21 Produkte (`ID=0`), 36 WAVs (`AssetId=nil`), 6 Tutorial-Kapitel (`[H]`), 12 UI-Panels, RC4 Zero-Z-Fighting (`0` OBB-Overlaps, `0` Neon/Glass/ForceField) | **PASS** *(Offline)* |
| **GATE 2** | **Previous automated tests pass** | Alle 9 früheren Suiten vollständig bestanden (`981 / 981` + `+125` neue = **`1,106 / 1,106 PASS`**) | **PASS** *(Offline)* |
| **GATE 3** | **Growth-related gameplay systems implemented** | `HighlightService.luau` (9 Momente, Rate-Limit), `CaptureAndInviteController.luau` (opt-in Consent), `RetentionGoals.luau` (16 Ziele + 30-Min-Funnel), `GrowthExperiments.luau` (7 ethische Experimente, alle `false`) | **PASS** *(Offline)* |
| **GATE 4** | **Social features verified** | `SocialService.luau`: `RegisterVerifiedInviteJoin` (kein Self-Invite, `>=7d`, `>=300s`, `3/Tag` Cap), 2P/4P-Koop-Missionen, Preset-Pings ohne Freitext (`V25-023..036`) | **PASS** *(Offline)* |
| **GATE 5** | **Live events verified** | `LiveEventCampaignService.luau`: alle 10 Templates, UTC-Fenster (`FakeScarcity=false`), Anti-Duplikat-Claims, max. `3` aktiv (`V25-037..058`) | **PASS** *(Offline)* |
| **GATE 6** | **Analytics architecture verified** | `RevenueAnalyticsService.luau`: Zero-PII, `D1/D7/D30`, `<60s` & `61–180s` Bounce, `DataOrigin="REAL_RUNTIME"`, `STUDIO_TEST`/`PRODUCTION`, Creator-only Gate (`V25-104..113`) | **PASS** *(Offline)* |
| **GATE 7** | **Localization verified** | `Localization.luau`: **13 Sprachen** *(alle 12 Phase-9 inkl. Polnisch `pl` + `sq`, Arabisch RTL)*, Native-QA-Flags, UTF-8 Roblox CSV (`33 × 13`, `8,904 B`) verifiziert (`V25-059..078`) | **PASS** *(Offline)* |
| **GATE 8** | **Marketing assets prepared** | 6 neue `1920×1080` Concept-Thumbnails (`< 375 KB`), Volt-Pup-Icon `512×512` + `150×150`, `1080×1080` Avatar, `1080×1920` 9:16-Vorlage, Update-Banner + alle 13 Phase-9-Docs + `marketing/` OS *(ehrlich als Concept Art gelabelt!)* | **PASS** *(Concept Art)* |
| **GATE 9** | **Security audit passes** | `97/97` Compile, `14/14` Strict, **`0` Errors / `0` Warnings** (`73` 1st-Party + `10` Vendor + `83` XML-Scripts), `0` gescrapte E-Mails, `0` In-Game-Fremdlinks | **PASS** *(Offline)* |
| **GATE 10** | **Export integrity verified** | `StealAndSurvive2027.rbxlx` (`109` Inst., `83` Scripts) & `SourceKit.zip` gebaut, per `codeload.github.com` SHA-256 bitgenau geprüft | **PASS** *(Build)* |
| **GATE 11** | **Real Roblox Studio visual verification** | Manuelles `F5`-Playtesting in Roblox Studio (Windows/macOS), Beleuchtung, Biome, VIP Lounge, Rampen, Mobile-UI, GT-1030-FPS (`STUDIO-VISUAL-TEST-GUIDE-DE.md`) & echtes OBS-Gameplay-Footage | **PENDING** *(Studio nicht in Sandbox)* |
| **GATE 12** | **Real Roblox Studio multiplayer verification** | Local Server Test (`2 / 4 / 8` Spieler) + `scripts/studio-multiplayer-qa.luau` | **PENDING** *(Studio nicht in Sandbox)* |
| **GATE 13** | **Real purchase verification where applicable** | Echte `21` Creator-Hub-Produkt-IDs anlegen, Regional Pricing aktivieren, kostenlose Studio-Testkäufe + Player-Emulator (`MONETIZATION-SETUP-GUIDE-DE.md`) | **PENDING** *(Autorisierung & Studio nötig)* |
| **GATE 14** | **Private beta readiness** | Kontrollierter Test mit ersten ~10 echten Testern, Upload der 13-Sprachen-CSV, Native-QA planen, dann erst explizite Public-Launch-Freigabe | **PENDING** *(Nach Gates 11–13)* |
