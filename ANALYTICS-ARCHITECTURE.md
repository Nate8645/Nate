# ANALYTICS ARCHITECTURE — STEAL & SURVIVE 2027 (`v2.5.0-rc1`)

**Stand:** `2026-12-05` · **Module:** `RevenueAnalyticsService.luau`, `AnalyticsServiceWrapper.luau`, `ServerHealthService.luau`, `DevDiagnosticsController.luau` (`[F8]`)

---

## 1. Strikte Trennung: Mock vs. Test vs. Produktion *(keine erfundenen Zahlen!)*

| Datenquelle | Kennzeichnung | Ort | Zweck |
|---|---|---|---|
| **Offline-Simulatoren** | `"SIMULATED_PROJECTION"` | `scripts/simulate-{economy,scale,revenue}.py` | Mathematische Szenarien (`0` echte Spielerdaten!) |
| **Studio / VM Tests** | `DataOrigin = "REAL_RUNTIME"`, `EnvironmentMode = "STUDIO_TEST"` | `RunService:IsStudio() == true` | Lokale Funktions- & QA-Prüfung |
| **Live-Roblox-Server** | `DataOrigin = "REAL_RUNTIME"`, `EnvironmentMode = "PRODUCTION"` | Live-Experience nach Publish | Echte aggregierte Spieler-Metriken |

---

## 2. Vollständige Metrik-Matrix (`RevenueAnalyticsService.GetDashboardSnapshot`)

| Kategorie | Erfasste Felder | Ausrichtung auf Roblox Discovery 2026 |
|---|---|---|
| **Reichweite & Kohorten** | `NewPlayers`, `DAU`, `MAU`, `ReturningPlayers`, `ReturnRate` | Basis für Wachstum & Sticky-Ratio (`DAU/MAU`) |
| **Retention** | `D1Retained`, `D7Retained`, `D30Retained` | Spiegelt 28-Tage-Discovery-Update *(15. Juni 2026)* |
| **Erst-Session & Bounce** | `BounceUnder60s`, `Bounce61To180s`, `BounceRateUnder60s`, `AvgSessionDurationSec` | Exakte Roblox-Bounce-Segmente (`<60s` & `61–180s`!) |
| **Onboarding-Funnel** | `TutorialCompletions`, `TutorialCompletionRate`, `FirstCreatureCollections`, `FirstBaseUpgrades` | Zeigt sofort, wo neue Spieler stecken bleiben |
| **Social & Viral** | `FriendInvitesSent`, `VerifiedInviteJoins`, `CoopObjectivesCompleted`, `LiveEventParticipants`, `HighlightsTriggered` | Misst *Intentional Co-Play Days* & Event-Spaß |
| **Monetarisierung** | `ShopVisitsTotal`, `UniqueShopVisitors`, `PurchaseAttempts`, `VerifiedPurchases`, `UniquePayingUsers`, `PurchaseConversionRate`, `GrossRobuxTotal`, `NetCreatorRobuxTotal` (`70 %`), `ARPPU_GrossRobux`, `ARPDAU_GrossRobux`, `EstimatedStandardDevExUSD`, `TopProducts`, `FailureCounts` | Transparente, faire Shop-Analyse |
| **Technik & Gesundheit** | `TechnicalErrors`, `AvgServerFrameMs` | Frühwarnung bei Lag/Fehlern *(ignoriert `NaN`/negativ)* |

---

## 3. Datenschutz, Zugriffsschutz & native Roblox-APIs

- **Zero-PII:** Keine E-Mails, Klarnamen, Chat-Texte, IPs oder Standortdaten. Intern nur aggregierte Zähler und flüchtige numerische Session-IDs im Server-RAM.
- **Autorisierter Zugriff (`IsAuthorized`):** Auf Live-Servern (`IsStudio() == false`) erhalten **normale Spieler `nil`** — **nur `game.CreatorId`** (bzw. Studio-Tester) können den Snapshot abrufen (**geprüft in Test `V25-113`!**).
- **Keine externen HTTP-Analytics-SDKs:** Alle offiziellen Events laufen über Roblox' natives `AnalyticsService` via `AnalyticsServiceWrapper.luau` (Onboarding, Economy, Progression, Custom Events) → **0** externe Tracking-Server, **0 CHF** Kosten, **0** HTTP-Leck-Risiko.
