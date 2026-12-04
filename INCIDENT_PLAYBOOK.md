# INCIDENT_PLAYBOOK.md — Störfall-Handbuch (SEV-1 bis SEV-3) (`v2.0.0-rc1`)

## 1. Schweregrade

| Level | Definition | Reaktion | Erstmaßnahme |
|---|---|---|---|
| **SEV-1 (Kritisch)** | Datenverlust, aktive Dupe-/Exploit-Lücke, Kauf ohne Lieferung, Totalausfall | Sofort (`< 5 min`) | `PurchasesEnabled = false` + `MaintenanceMode = true` oder Version-Rollback |
| **SEV-2 (Hoch)** | DataStore/MemoryStore-Throttling `> 85%`, Server-Crash-Spikes, Event-Bug | `< 30 min` | Betroffenes Feature-Flag auf `0%` setzen (`RaidsEnabled`, `CraftingEnabled`, `ClansEnabled`) |
| **SEV-3 (Normal)** | UI-Darstellungsfehler, Übersetzungs-Typo, Audio-Asset fehlt, Balance-Detail | Nächster Release-Zyklus | Issue anlegen, in Staging testen, mit Samstags-Update ausrollen |

## 2. Runbooks für die 5 häufigsten Live-Störfälle

### Runbook A — Roblox DataStore Outage / Throttling
1. **Symptome:** `CircuitBreaker` `DataStore_Profile` wechselt in Zustand `OPEN`; `BudgetTracker` meldet `DataStoreWrite >= 75%`.
2. **Automatische Reaktion im Code:** `LeaderstatsService` pausiert OrderedDataStore-Syncs; `DataService` retryed mit Exponential Backoff + Jitter; neue Käufe liefern `NotProcessedYet` (keine verlorenen Robux!).
3. **Manuelle Aktion:** Prüfe `status.roblox.com`. **Keine** Panik-Server-Restarts (`Shutdown All` würde eine Thundering-Herd-Welle auslösen!). Warte bis Roblox DataStore wieder grün ist; `CircuitBreaker` schaltet nach `30s` selbstständig auf `HALF_OPEN` -> `CLOSED`.

### Runbook B — Verdacht auf Exploit / Item-Dupe / Speed-Hack
1. **Symptome:** Häufung von `SecurityService` Strikes oder auffällige Einträge in `AuditLogService.GetRecent()`.
2. **Sofortmaßnahme:**
   - Falls `Crafting`/`Clans`/`Raids` betroffen: jeweiliges Feature-Flag in `LiveOpsService` auf `false`.
   - `TradingEnabled` bleibt ohnehin **gesperrt (`false`)**, daher kann kein Dupe über Handel verbreitet werden!
3. **Analyse:** Prüfe `AuditLogService.GetForUser(userId)` (Ring-Buffer, letzte 500 Ereignisse). Korrigiere Root Cause im serverseitigen Service, ergänze Regressionstest in `tests/run_v2_suite.luau`, führe `bash scripts/run-tests.sh` aus.
4. **Moderation:** **Niemals** Massen-Auto-Bans auf Basis von Latenz! Nutze Roblox `Players:BanAsync` nur bei eindeutig verifizierten Server-Logs (mit Begründung & Einspruchsweg).

### Runbook C — Robux-Kauf ohne Gewährung (`ProcessReceipt`)
1. **Sofortmaßnahme:** Setze `LiveOpsService` Flag `PurchasesEnabled = false`.
2. **Prüfung:**
   - Sind die echten Produkt-IDs in `src/shared/Config/Monetization.luau` (`DeveloperProducts`) statt `0` eingetragen?
   - Liegt `receiptId` in `data.ProcessedReceipts`? Falls **nein**, wiederholt Roblox `ProcessReceipt` automatisch beim nächsten Join (bis 3 Tage, danach automatische Roblox-Rückerstattung!).
   - Prüfe `.\VALIDATE-MONETIZATION.ps1` auf Konfigurationsfehler.

### Runbook D — MemoryStore Hot-Key / Community-Goal-Überlast (> 150K CCU)
1. **Symptome:** `CrossServerService` CircuitBreaker öffnet; Warnung in Server-Logs bei `FlushPendingGoals`.
2. **Sofortmaßnahme:** `CrossServerBroadcasts` auf `false` oder Flush-Intervall in `Constants.CROSS_SERVER_FLUSH_INTERVAL` von `25s` auf `90s–300s` erhöhen (vgl. `SCALING_PLAN.md`). Spieler-Spielfluss bleibt **100 % unbeeinträchtigt** (Graceful Degradation!).

### Runbook E — DSGVO / Right-to-be-Forgotten (RTBF) Löschanfrage
1. Roblox sendet offizielle `Right to Erasure`-Meldung per Creator-Hub-Benachrichtigung / Webhook mit `UserId`.
2. Führe im autorisierten Server-Kontext / Studio-Command-Bar aus:
   - `DataService.ErasePlayerDataRTBF(userId)` (entfernt Profil + OrderedDataStore-Einträge).
   - `AuditLogService.PurgeUserEntries(userId)` (anonymisiert/entfernt Audit-Einträge).
3. Dokumentiere Zeitpunkt & Ticketnummer (ohne Speicherung personenbezogener Daten!).

## 3. Post-Mortem-Regel (nach jedem SEV-1 / SEV-2)
- Innerhalb von 48 Stunden: sachlich (blameless) festhalten — *Was ist passiert? Was war die Ursache? Welcher neue automatisierte Test verhindert eine Wiederholung?*
