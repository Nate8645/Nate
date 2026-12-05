# ANALYTICS & ETHICAL RETENTION — STEAL & SURVIVE 2027 (`v2.4.0-rc1`)

**Stand:** `2026-12-05` · **Module:** `RevenueAnalyticsService.luau`, `AnalyticsServiceWrapper.luau`, `RetentionService.luau`

---

## 1. Revenue & Funnel Analytics (`src/server/Services/RevenueAnalyticsService.luau`)

Alle Daten sind explizit als **`DataOrigin = "REAL_RUNTIME"`** markiert — strikt getrennt vom Offline-Simulator (`"SIMULATED_PROJECTION"`).

| Metrik | Feld im Snapshot | Formel / Bedeutung |
|---|---|---|
| **DAU / MAU** | `DAU`, `MAU` | Eindeutige aktive Spieler pro UTC-Tag / 30-Tage-Fenster |
| **Returning Players** | `ReturningPlayers`, `ReturnRate` | Wiederkehrende Spieler (`not isBrandNew`) / DAU |
| **Avg. Session Duration** | `AvgSessionDurationSec` | Abgeschlossene Sessions (Fehler-Clamp bei max. `12 h = 43.200 s`) |
| **Tutorial Completion** | `TutorialCompletions`, `TutorialCompletionRate` | Anteil der DAU mit abgeschlossenem Tutorial |
| **Shop Visits** | `ShopVisitsTotal`, `UniqueShopVisitors` | Gesamte & eindeutige Shop-Öffnungen |
| **Purchase Conversion** | `PurchaseConversionRate` | `UniquePayingUsers / DAU` (Division-durch-0 sicher) |
| **Gross & Net Robux** | `GrossRobuxTotal`, `NetCreatorRobuxTotal` | Brutto vs. **70 % Creator-Anteil** (nach 30 % Roblox-Gebühr) |
| **ARPPU / ARPDAU** | `ARPPU_GrossRobux`, `ARPDAU_GrossRobux` | Brutto-R$ pro zahlendem Nutzer / pro aktivem Nutzer |
| **DevEx-Schätzung (Std)** | `EstimatedStandardDevExUSD` | `NetCreatorRobuxTotal × $0.0038` *(Referenzwert, keine Garantie)* |
| **Product Popularity** | `TopProducts` | Absteigend sortiert nach `GrossRobux`, dann `Purchases` |
| **Purchase Failures** | `FailureCounts` | Gruppiert nach Ursache (`UnknownProduct`, `GrantError`, `SaveFailed`, `Cancelled`) |

- **Zugriffsschutz:** `RevenueAnalyticsService.GetDashboardSnapshot(requesterUserId)` liefert `nil` für normale Spieler auf Live-Servern — nur **Studio** oder **`game.CreatorId`** dürfen interne Kennzahlen lesen.
- **Roblox Creator Dashboard Integration:** `AnalyticsServiceWrapper.luau` leitet Onboarding-, Economy- und Custom-Events weiterhin nativ und Studio-sicher an Roblox `AnalyticsService` weiter (kein externes HTTP-Tracking erforderlich).

---

## 2. Nachhaltige, ethische Player Retention (`src/server/Services/RetentionService.luau`)

> *Hinweis: Abschnitt 14 der Phase-8-Anfrage brach nach „Improve sustainable“ ab. Die Umsetzung liefert ein vollständiges, ethisches, 100 % kostenloses Retention-System ohne Sucht- oder Strafmechaniken.*

### A. 7-Tage-Login-Serie mit **1 Tag Schonfrist (`48 h`-Fenster)**
- **Keine bezahlte Streak-Reparatur!** `RetentionService.HasPaidStreakRepair()` gibt garantiert `false` zurück.
- Verpasst ein Spieler einen einzelnen Tag (`24–48 h` seit letztem Claim), **bleibt die Serie erhalten** (`V24-103`). Erst ab `> 48 h` startet der Zyklus freundlich wieder bei Tag 1.
- **Kalender (100 % kostenlos):**
  - Tag 1: `+150 Energy`, `+5 Shards`
  - Tag 2: `+300 Energy`, `+8 Shards`
  - Tag 3: `+500 Energy`, `+12 Shards`
  - Tag 4: `+800 Energy`, `+16 Shards`
  - Tag 5: `+1.200 Energy`, `+22 Shards`
  - Tag 6: `+1.800 Energy`, `+28 Shards`
  - **Tag 7:** `+2.600 Energy`, `+40 Shards` + **kostenlose permanente Kreatur-Kosmetik `acc_explorer_scarf` (*Rift Explorer Scarf*)!**

### B. Natürlicher 10-Minuten-Entdecker-Meilenstein (`600 s`)
- Einmal pro Session nach **10 Minuten aktivem Spiel**: `+400 Energy`, `+10 Shards` (`ClaimTenMinuteMilestone`).
- Verbindet echtes, spaßiges Spielziel mit der offiziellen **Roblox Creator Rewards `10+ Min.`-Schwelle** — ohne AFK-Zwang oder unfaire Timer.

### C. Freundlicher Welcome-Back-Bonus
- Kehrt ein Spieler nach **`>= 24 h` Abwesenheit** zurück, erhält er einmalig **`+350 Energy`, `+8 Shards`** (`ClaimWelcomeBackBonus`), streng serverseitig gegen Doppel-Claims geschützt (`V24-108`, `V24-109`).

### D. Weiterführende Retention-Hebel (Post-Launch-Roadmap)
1. Monatliche saisonale Rotationen (`Seasons.luau` bereits für alle 12 Monate implementiert) + freiwillige **Shared Server Events**.
2. Kostenloser **Freunde-Bonus** (`+10 %` pro Freund, max. `+40 %`) & **Clan-/Social-Features** (`ClanService`, `SocialService`).
3. **100 Kreaturen + `Mk.I → Mk.II → Mk.III` Evolutionen** + **24 Kosmetik-Items** (inkl. 9+ gratis erspielbar) + **15 Basis-Themes** als langfristige Sammelziele ohne Kaufzwang.
