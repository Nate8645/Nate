# RELEASE CHECKLIST — STEAL & SURVIVE 2027 (`v2.4.0-rc1`)

**Version:** `2.4.0-rc1` (`ROBUX MONETIZATION & BUSINESS EMPIRE`)  
**Branch:** `arena/b75b80b7-nate` · **Datum:** `2026-12-05` · **Budget:** `CHF 0`  
**Release-Typ:** **GitHub Pre-Release** *(noch **nicht** live auf Roblox veröffentlicht, bis Gates 10, 11 & 12 manuell in Roblox Studio bestanden sind!)*

---

## Die 12 Release-Abnahme-Gates

| Gate | Bezeichnung | Prüfung / Nachweis | Status |
|---:|---|---|---|
| **1** | **Baseline & System-Erhalt (Phase 1–7)** | 100 Kreaturen + Evolutionen, 4 Biome, 8 Spieler-Basen, 6 Tutorial-Kapitel (`[H]`), 12 UI-Panels, 36 WAVs (`AssetId=nil`), 9 Roblox-Ready-Exporte & alle Multiplayer-Systeme vollständig erhalten | **PASS** *(Offline)* |
| **2** | **2026-Markt-, Policy- & GitHub-Recherche** | Offizielle 2026-Roblox-Regeln (DevEx `$0.0038`/`$0.0054`, `30 %` Fee, Creator Rewards, Regional Pricing, May-2026 Paid Random Items) + **`26` Phase-8-GitHub-Repos live verifiziert** *(plus `45` aus Phase 6/7)* | **PASS** |
| **3** | **Monetarisierungs-Katalog (21 Items)** | `8` Game Passes + `13` Dev Products (`14` erhalten + `7` neu), **alle `ID = 0`**, `ProposedPricingAudit` (14 Konzepte), `0` P2W, `0` bezahlte Zufalls-Items, `0` Fake-Rabatte/Countdowns | **PASS** *(Offline)* |
| **4** | **Kauf-Sicherheit & Atomic Rollback** | **Kritischer Bug behoben:** `HandleReceipt` rollt `CosmeticPrisms`, Listen & `ProcessedReceipts` bei `profile:Save()`-Fehler vollständig zurück (`V24-036/037`); Idempotenz, Duplikat-Schutz (`260 Prisms`), `RestorePlayerPurchases` | **PASS** *(Offline)* |
| **5** | **VIP-System & 3D VIP Social Lounge** | `GetVipCosmeticBenefits` (`IncomeMultiplier=1.0`, `PvpDamageMultiplier=1.0`, `ShieldBonusSeconds=0`) + neuer 3D-Pavilion (`67.5°, r=138`, RC4-08 clean: `0` Neon/Glass/ForceField) | **PASS** *(Offline)* |
| **6** | **Kreaturen-Kosmetik & 15 Basis-Themes** | `CosmeticsCatalog.luau` (`8` Slots, `24` Items, gratis + premium, `StatModifier=0`) + `Upgrades.luau` (`7` bestehende + `8` ikonische visuelle Themes, `0` Stat-Boni) | **PASS** *(Offline)* |
| **7** | **Zero-Z-Fighting & Geometrie-Audit** | `RC4-01..RC4-10`: **`0`** 3D-OBB-Überschneidungen, **`0`** koplanare Top-Flächen (`< 0.14` Studs), **`0`** sichtbare `Neon`/`ForceField`/`Glass` inkl. VIP Social Lounge | **PASS** *(Offline)* |
| **8** | **Zero-PII-Analytics, Retention & Simulator** | `RevenueAnalyticsService` (`DataOrigin="REAL_RUNTIME"`, Studio/`CreatorId`-gated), `RetentionService` (7-Tage-Streak + 1 Tag Schonfrist, `10-Min`-Meilenstein, `0` bezahlter Streak-Repair), `scripts/simulate-revenue.py` (`100..1M` DAU, USD/CHF) | **PASS** *(Offline)* |
| **9** | **Syntax, Sicherheit, Tests & Artefakte** | `91/91` `luau-compile`, `12/12` `luau-analyze --mode=strict`, **`0` Errors / `0` Warnings** (`68` 1st-Party + `10` Vendor + `78` XML-Scripts), **`979 / 979` Tests PASS** (`+120` neu), `.rbxlx` + `SourceKit.zip` + SHA-256 geprüft | **PASS** *(Build)* |
| **10** | **Echte Roblox Studio Visuelle Verifikation** | Manuelles Öffnen von `StealAndSurvive2027.rbxlx` in Roblox Studio, `F5`-Prüfung von Welt, VIP Social Lounge, Biomen, Basen, Rampen, Mobile-UI & FPS (`STUDIO-VISUAL-TEST-GUIDE-DE.md`) | **PENDING** *(Studio nicht in Sandbox)* |
| **11** | **Echte Roblox Studio Multiplayer-Verifikation** | Local Server Test (`2 / 4 / 8` Spieler) + `scripts/studio-multiplayer-qa.luau` | **PENDING** *(Studio nicht in Sandbox)* |
| **12** | **Echte Creator-Hub-IDs & Studio-Testkäufe** | Anlegen der 21 Produkte im Roblox Creator Hub, Aktivieren von Regional Pricing, Ersetzen von `0`-IDs, Testkäufe (0 R$ in Studio) & Player-Emulator-Check für UK/NL/BE/AU/BR (`MONETIZATION-SETUP-GUIDE-DE.md`) | **PENDING** *(Autorisierung & Studio erforderlich)* |
