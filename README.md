# STEAL & SURVIVE 2027 — `v2.4.0-rc1` (`ROBUX MONETIZATION & BUSINESS EMPIRE`)

> **Release Candidate Status:** **Pre-Release** · **`979 / 979` automatisierte Luau-`0.748`-Tests BESTANDEN (`0` Fehler)** · **`0` Security-Errors / `0` Warnings** · **Budget: CHF 0**  
> ⚠️ **Gate 10 (Studio Visuell)**, **Gate 11 (Studio Multiplayer `2/4/8`)** und **Gate 12 (Studio Testkäufe nach realen Creator-Hub-IDs)** sind **PENDING** — eine Live-Veröffentlichung auf Roblox erfolgt **erst** nach manueller Prüfung (siehe `MONETIZATION-SETUP-GUIDE-DE.md` & `STUDIO-VISUAL-TEST-GUIDE-DE.md`).

---

## Highlights in `v2.4.0-rc1` (Phase 8 — Monetarisierung & Business)

- **Vollständiger fairer Produktkatalog (`src/shared/Config/Monetization.luau`):** **`8` Game Passes + `13` Developer Products = `21` Items** (alle 14 bestehenden Produkte erhalten + 7 neue kosmetische/Supporter-Produkte), **`ProposedPricingAudit`** (alle 14 Konzeptpreise bewertet), **100 % `ID = 0` (`TODO_CREATOR_HUB`)**, **0 Pay-to-Win**, **0 bezahlte Zufalls-Lootboxes**, **0 falsche Rabatte/Countdowns**.
- **Kritischer Kauf-Sicherheits-Fix (`MonetizationService.luau` + `DataService.luau`):** Atomarer **In-Memory-Rollback** (`rollbackMemory()` + `DataService.UnrecordProcessedReceipt()`) bei fehlgeschlagenem `profile:Save()` in `ProcessReceipt` — verhindert falsches `PurchaseGranted` bei DataStore-Störungen! Plus `EconomyLedgerService`-Anbindung, Duplikat-Schutz (`260 Prisms` bei erneutem Theme-Kauf) & erweiterte `RestorePlayerPurchases()`.
- **Live Regional Pricing (`GetRegionalPriceInfo`):** TTL-Cache (`300 s`) über `MarketplaceService:GetProductInfo(id, InfoType).PriceInRobux` sobald echte IDs gesetzt sind; ehrlicher Fallback (`IsConfigured = false`, `AvailableForPurchase = false`) bei `ID = 0`.
- **Rein kosmetisches VIP & 3D VIP Social Lounge (`WorldLandmarkBuilder.luau`):** `GetVipCosmeticBenefits()` erzwingt `IncomeMultiplier = 1.0`, `PvpDamageMultiplier = 1.0`, `ShieldBonusSeconds = 0`. Neuer **VIP Social Lounge Pavilion** bei **`67.5°, r = 138`** (Marmor/Gold/Fabric, **0 `Neon`/`Glass`/`ForceField`**, **0 3D-OBB-Überschneidungen**).
- **Kreaturen-Kosmetik-Katalog (`src/shared/Config/CosmeticsCatalog.luau`, `--!strict`):** Alle **8** Kategorien (`Color`, `Accessory`, `Armor`, `Wings`, `Crown`, `Trail`, `IdleAnim`, `Celebration`), **`24` Items** (kostenlos erspielbar **+** premium), **`StatModifier = 0`** durch `ValidateNoGameplayStats()`.
- **15 visuelle Basis-Themes (`src/shared/Config/Upgrades.luau`):** Alle 7 bestehenden + **8 neue ikonische Themes** (`Cyberpunk Headquarters`, `Golden Palace`, `Crystal Fortress`, `Ancient Temple`, `Space Station`, `Tropical Paradise`, `Frozen Citadel`, `Void Sanctuary`) — **0** Verteidigungs- oder Einkommensbonus.
- **Privacy-bewusste Revenue-Analytics (`RevenueAnalyticsService.luau`):** Zero-PII-Tracking (`DAU`, `MAU`, Returning Rate, Session-Dauer, Tutorial-Rate, Shop-Besuche, Conversion, `ARPPU`, `ARPDAU`, `70 %` Creator-Netto-Robux, Top-Produkte, Kauf-Fehlergründe), explizit **`DataOrigin = "REAL_RUNTIME"`**, Zugriff auf Studio / `game.CreatorId` beschränkt.
- **Ethische Player Retention (`RetentionService.luau`):** Kostenlose **7-Tage-Login-Serie** mit **1 Tag Schonfrist (`48 h`)** & gratis Day-7-Kosmetik (`acc_explorer_scarf`), **0 bezahlte Streak-Reparatur**, **10-Minuten-Entdecker-Meilenstein** (abgestimmt auf Roblox Creator Rewards), freundlicher Welcome-Back-Bonus (`>= 24 h`).
- **Ethische Shop-UI (`Components.luau` + `PanelsController.luau`):** `CreateShopProductCard` (`OWNED` / `FREE TRIAL` / `SETUP PENDING` / `Regional`, `PREVIEW`, `>= 48 px` Touch-Ziele) & `CreatePurchaseConfirmModal`, weiterhin exakt **12 registrierte Panels**.
- **Transparenter Revenue- & DevEx-Simulator (`scripts/simulate-revenue.py`):** `100` bis `1.000.000` DAU × 3 Szenarien mit offiziellen 2026-Roblox-Raten (`−30 %` Gebühr, **`$0.0038`** Standard / **`$0.0054`** US-18+ `R15` DevEx, `30.000 R$` Minimum, Creator Rewards, **`1 USD = 0.8533 CHF`** Stand 04.12.2026) — **ohne Einkommensgarantie!**
- **100 % Erhalt aller Phase-1–7-Systeme:** 100 Kreaturen + Evolutionen, 4 Biome, 8 Spieler-Basen, AAA-Landmarks, RC4 Zero-Z-Fighting, 15-State-Animation, 36 originale WAVs, 9 Roblox-Ready-Branding-Exporte, Tutorial (`[H]` + neuer Monetarisierungs-Guide), Anti-Cheat & Multiplayer-Infrastruktur.

---

## Direkter Download (`v2.4.0-rc1`)

- **Roblox Studio Place (`.rbxlx`):** `https://github.com/Nate8645/Nate/raw/v2.4.0-rc1/releases/StealAndSurvive2027.rbxlx`
- **Komplettes SourceKit (`.zip`):** `https://github.com/Nate8645/Nate/raw/v2.4.0-rc1/releases/StealAndSurvive2027-SourceKit.zip`
- **GitHub Pre-Release:** `https://github.com/Nate8645/Nate/releases/tag/v2.4.0-rc1`

---

## Lokale Verifikation ausführen

```bash
bash scripts/run-tests.sh
python3 scripts/simulate-revenue.py
```

| Gate | Prüfung | Ergebnis (`v2.4.0-rc1`) |
|---|---|---|
| `[1/7]` | StyLua Formatierung | Skip (nicht installiert) |
| `[2/7]` | `luau-compile` (alle `.luau`) | **91 / 91 PASS** (`0` Syntaxfehler) |
| `[3/7]` | `luau-analyze --mode=strict` | **12 / 12 PASS** (`0` TypeErrors) |
| `[4/7]` | Statisches Security-Audit | **0 Errors, 0 Warnings** (`68` First-Party + `10` Vendor + `11` Client-Controller) |
| `[5/7]` | Luau `0.748` VM Test-Suiten (9 Suiten) | **979 / 979 PASS** (`859` bestehend + `120` neu) |
| `[6/7]` | `.rbxlx` + `SourceKit.zip` Build | **104 Instanzen, 78 Scripts** |
| `[7/7]` | Gepacktes XML-Audit + 3 Simulatoren | **0 Errors** · Economy (90d), Scale (1M CCU) & Revenue (DevEx/CHF) PASS |

---

## Dokumentations-Übersicht

### Phase 8 — Monetarisierung & Business (`v2.4.0-rc1`)
- **`MONETIZATION-SETUP-GUIDE-DE.md`** — Schritt-für-Schritt-Einrichtung & Testanleitung auf Deutsch *(Creator Hub, Regional Pricing, Testkäufe, DevEx)*
- **`MONETIZATION-STRATEGY.md`** — Produktkatalog (21 Items), Preis-Audit (14 Konzepte), 2026-Roblox-Regeln & **26** verifizierte GitHub-Repos
- **`REVENUE-FORECAST.md`** — Transparente Umsatz- & DevEx-Projektionen (`100..1M` DAU, USD & CHF, ohne Garantie)
- **`COMPLIANCE-AND-SECURITY.md`** — `HandleReceipt`-Rollback-Fix, 10 Sicherheitskontrollen, Paid-Random-Items- & Datenschutz-Compliance
- **`ANALYTICS-AND-RETENTION.md`** — Zero-PII-Analytics (`REAL_RUNTIME`) & ethische 7-Tage-Retention (+1 Tag Schonfrist)

### Kern- & Phase-7-Dokumentation (erhalten & aktualisiert)
- `README.md`, `CHANGELOG.md`, `SECURITY-AUDIT.md`, `RELEASE-CHECKLIST.md`
- `ART-DIRECTION.md`, `WORLD-DESIGN.md`, `CREATURE-DESIGN.md`, `ASSET-MANIFEST.md`, `GRAPHICS-OPTIMIZATION.md`, `UI-UX-GUIDELINES.md`, `STUDIO-VISUAL-TEST-GUIDE-DE.md`, `PERFORMANCE-REPORT.md`
- `MULTIPLAYER-ARCHITECTURE.md`, `SCALABILITY-ROADMAP.md`, `STUDIO-TEST-GUIDE-DE.md`, `DATASTORE-RECOVERY.md`
