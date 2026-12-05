# COMPLIANCE, FAIR PLAY & PURCHASE SECURITY — STEAL & SURVIVE 2027 (`v2.4.0-rc1`)

**Stand:** `2026-12-05` · **Architektur:** `MonetizationService.luau` + `DataService.luau` + `EconomyLedgerService.luau` + `AuditLogService.luau`

---

## 1. Behobener kritischer Sicherheits-Bug in Phase 8 (`HandleReceipt` Atomic Rollback)

Während des Phase-8-Code-Audits wurde ein realer Edge-Case-Bug in `src/server/Services/MonetizationService.luau` (vormals Zeilen `426–438`) identifiziert und **vollständig behoben**:

- **Vorher (`v2.3.0-rc1`):** `HandleReceipt` mutierte `CosmeticPrisms` / Kosmetik-Listen sowie `DataService.RecordProcessedReceipt()` und `RecordPurchaseHistory()` im RAM **vor** `profile:Save()`. Wenn `profile:Save()` `false` zurückgab (z. B. temporärer DataStore-Ausfall), lieferte `HandleReceipt` zwar `NotProcessedYet`, rollte den RAM-Zustand aber **nicht** zurück. Ein erneuter Versuch in derselben Server-Session sah `HasProcessedReceipt == true` und meldete fälschlich `PurchaseGranted`, obwohl die DataStore-Speicherung fehlgeschlagen war.
- **Nachher (`v2.4.0-rc1`):**
  1. Snapshot aller relevanten Felder (`CosmeticPrisms`, `#UnlockedThemes`, `#UnlockedSkins`, `#UnlockedTrails`, `#UnlockedShieldSkins`, `ActiveShieldSkin`) **vor** der Mutation.
  2. Neue Hilfsfunktion **`DataService.UnrecordProcessedReceipt(data, purchaseId)`** entfernt bei Fehler sowohl `ProcessedReceipts` als auch den zugehörigen `PurchaseHistory`-Eintrag.
  3. Schlägt `grantOk` **oder** `profile:Save()` fehl, führt `rollbackMemory()` einen vollständigen In-Memory-Rollback durch, protokolliert `RevenueAnalyticsService.RecordPurchaseFailure("SaveFailed" | "GrantError")` und gibt **`Enum.ProductPurchaseDecision.NotProcessedYet`** zurück.
  4. Beim automatischen Roblox-Retry wird der Kauf exakt **einmal** sauber gewährt und gespeichert (**verifiziert durch Tests `V24-036` & `V24-037`**).

---

## 2. Checkliste der 10 Kauf-Sicherheits-Kontrollen

| # | Kontrolle | Implementierung | Test-Nachweis |
|---:|---|---|---|
| 1 | **Einziger serverseitiger `ProcessReceipt`-Handler** | Zentral in `MonetizationService.Init` | `run_all`, `run_v24` |
| 2 | **Persistente Receipt-IDs (Idempotenz)** | `data.ProcessedReceipts` + `HasProcessedReceipt` | `V24-038`, `run_all` |
| 3 | **Atomarer Rollback bei DataStore-Fehler** | `rollbackMemory()` + `DataService.UnrecordProcessedReceipt` | `V24-036`, `V24-037` |
| 4 | **Kein Grant auf Client-Bestätigung** | Client ruft nur Prompt an; niemals Grant aus `PromptProductPurchaseFinished` | `static-security-audit` |
| 5 | **Unbekannte / ungültige Produkt-IDs** | `FindProductById` weist `<= 0` & `NaN` ab; liefert `NotProcessedYet` | `V24-035`, `V24-039` |
| 6 | **Disconnect / Offline-Spieler** | Fehlender Spieler oder Profil → `NotProcessedYet` (sicherer Retry) | `V24-040` |
| 7 | **Duplikat-Schutz bei wiederholtem Theme-Kauf** | Zweiter Kauf von `BASE_THEME_UNLOCK` → faire `260 CosmeticPrisms` | `V24-041` |
| 8 | **Doppeltes Audit- & Economy-Ledger** | `AuditLogService.Record` + `EconomyLedgerService.Record` | `V24-036..045` |
| 9 | **Entitlement-Wiederherstellung** | `RestorePlayerPurchases()` synct Game Passes + permanente DevProduct-Bundles | `V24-047` |
| 10 | **Pass Free Trial Trennung (2026)** | Trennt dauerhaft `Owned` vs. temporär `Active` (`GetPassOwnershipAsync`) | `V24-113`, `run_v2` |

---

## 3. Regionale Richtlinien & Datenschutz

- **Zero Paid Random Items (May 2026 Update):** Keine bezahlten Lootboxes, Mystery Eggs, Spin-Wheels oder bezahlte Luck-Potions. Zusätzlich fragt `PolicyService:GetPolicyInfoForPlayerAsync` weiterhin `ArePaidRandomItemsRestricted` und `IsPaidItemTradingAllowed` ab.
- **Cross-Game-Verkäufe (seit 30.05.2026 deaktiviert):** Alle 21 Produkte müssen **direkt innerhalb derselben Roblox Experience** angelegt werden.
- **Datenschutz (Zero PII):** `RevenueAnalyticsService` speichert **keine** Klarnamen, E-Mails, IP-Adressen, Chat-Nachrichten oder Realdaten — ausschließlich aggregierte Zähler & anonyme Session-Metriken. Dashboard-Export ist über `IsAuthorized(userId)` auf Studio / `game.CreatorId` beschränkt.
- **Jugendschutz & Transparenz:** Keine dunklen Muster, keine falschen Rabatte, klare Preis- & *"100 % kosmetisch — kein P2W"*-Hinweise direkt in `CreatePurchaseConfirmModal`.
