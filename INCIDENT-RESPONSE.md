# INCIDENT RESPONSE, DISASTER RECOVERY & ROLLBACK (`v3.0.0-rc1`)

**Ergänzt:** `DATASTORE-RECOVERY.md` · **Regel:** *Niemals destruktive Produktions-Aktionen ohne ausdrückliche Owner-Freigabe!*

---

## 1. Schweregrad-Definitionen

| Level | Bedeutung | Beispiel | Ziel-Reaktion |
|---|---|---|---|
| **SEV-1 (P0)** | Datenverlust, Security-Lücke, Kauf-Duplikation, Server unspielbar | Exploit, `HandleReceipt`-Fehler, Spieler fallen durch Map | **Sofort** Kill-Switch / `MaintenanceMode` / Place-Rollback |
| **SEV-2 (P1)** | Schwere Multiplayer-/Fortschrittsstörung | Raids hängen, Party defekt, schwere Lag-Spikes | Schneller Hotfix oder Feature-Flag deaktivieren |
| **SEV-3 (P2)** | Mittlerer Fehler mit Workaround | Einzelnes UI-Label falsch, Audio fehlt | Im nächsten regulären Patch beheben |
| **SEV-4 (P3)** | Kleiner Feinschliff | Tippfehler, kleine Lokalisierungs-Nuance | Backlog |

---

## 2. Notfall-Playbooks (9 Szenarien)

1. **Fehlerhaftes Game-Update:** In Roblox Creator Hub → *Version History* → vorherige bekannt-gute Version wiederherstellen + *Restart Servers for Update* *(oder lokal `ROLLBACK-RELEASE.ps1` / bekannt-gute `.rbxlx` aus GitHub Tag laden)*.
2. **Kritischer Gameplay-Bug:** Betroffenes System per `LiveOpsService.SetFlag` abschalten (`RaidsEnabled`, `PvpArenaEnabled`, `CraftingEnabled`, `ClansEnabled`, `GlobalCampaignsEnabled`) — ohne Spieler auszusperren!
3. **DataStore-Störung (Roblox Outage):** `DataService` gibt bei fehlgeschlagenem Load `nil` zurück (**überschreibt niemals** bestehende Daten!), aktiviert Exponential-Backoff & `EmergencySnapshots`. Status auf `status.roblox.com` prüfen; bei anhaltender Störung `MaintenanceMode = true`.
4. **Kauffehler (`ProcessReceipt`):** `PurchasesEnabled = false` setzen. Dank atomarem `UnrecordProcessedReceipt`-Rollback gehen fehlgeschlagene Käufe **nicht** verloren — Roblox liefert `NotProcessedYet`-Quittungen automatisch erneut aus (bis 3 Tage, danach Erstattung durch Roblox).
5. **Economy-Exploit:** Betroffenes Feature-Flag sofort `false`, betroffene Logs aus `AuditLogService` & `EconomyLedgerService` sichern, Patch + Regressionstest schreiben, erst nach Audit wieder aktivieren.
6. **Server-Instabilität / Hohe Frame-Zeit:** `AdaptiveMobileLod = true` prüfen, parallele Events reduzieren (`GlobalCampaignsEnabled = false`), `[F8]` DevDiagnostics & Studio MicroProfiler auswerten.
7. **Sicherheitsvorfall / Verdacht auf geleaktes Secret:** Token/Passwort sofort im Creator Hub / GitHub rotieren, 2FA prüfen, Git-Historie scannen, Incident dokumentieren.
8. **Asset-Moderations-Ablehnung:** Abgelehntes Bild/Audio sofort entfernen, `AudioConfig.luau` Eintrag zurück auf `AssetId = nil` *(nil-guarded — kein Absturz!)*, originales Ersatz-Asset prüfen.
9. **Fehlkonfiguration (`LiveOps` / Produkt-IDs):** `LiveOpsService.Rollback(adminUserId)` stellt den vorherigen Config-Snapshot sofort wieder her (`10` Versionen Historie). Bei falscher Produkt-ID sofort auf `0` setzen (`UNAVAILABLE`) und Place neu veröffentlichen.

---

## 3. Bekannt-gute versionierte Backup-Artefakte (GitHub Tags)

- **`v3.0.0-rc1`** — Aktueller Release Candidate (`GLOBAL LAUNCH 2027`, `1,166/1,166` VM PASS)
- **`v2.5.0-rc1`** (`675ad9ea`) — Vorheriger geprüfter Stand (`1,106/1,106` VM PASS, `.rbxlx` SHA-256 `12061b20...`)
- **`v2.4.0-rc1`** (`84e61e09`) — Phase-8-Stand (`979/979` VM PASS, `.rbxlx` SHA-256 `6e0842d8...`)
- **`v2.0.0-rc4`** (`232ee0dd`) — Letzter **interaktiv in echtem Roblox Studio** bestätigter Stand (`604/604` VM PASS)

## 4. Recovery-Checkliste nach jedem SEV-1/2
- [ ] Ursache gefunden & dokumentiert (ohne Schuldzuweisungen)
- [ ] Betroffene Spieler transparent über Community-Post informiert
- [ ] Automatisierter Regressionstest in `tests/` hinzugefügt
- [ ] `bash scripts/run-tests.sh` grün (`0` Errors / `0` Warnings)
- [ ] Post-Mortem in `PROJECT_MEMORY.md` / `CHANGELOG.md` vermerkt
