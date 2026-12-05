# DATASTORE-RECOVERY.md — STEAL & SURVIVE 2027 (`v2.2.0-rc1`)

> **Ziel:** Maximale Datensicherheit, nachvollziehbare Fehlerdiagnose & sichere Wiederherstellung bei Roblox-DataStore-Störungen.  
> **Ehrlichkeits-Hinweis:** Kein verteiltes Cloud-System kann absolut „0,00 % Datenverlust unter allen Umständen“ garantieren (z. B. bei einem harten Rechenzentrums-Ausfall von Roblox vor Abschluss eines `UpdateAsync`). Dieses System **minimiert** Datenverlust-Risiken nach industriellen Best Practices (ProfileStore Session-Locking, Fencing, Checksums, Notfall-Snapshots, Backups).

---

## 1. Persistenz-Architektur (`src/server/Services/DataService.luau`)

| Schutzschicht | Implementierung | Verifiziert durch Test |
|---|---|---|
| **Session-Locking** | Offizielles Apache-2.0 `MadStudioRoblox/ProfileStore` (`UpdateAsync` + `MessagingService`-Release) | `run_all`, `run_v2_suite`, `V22-029` |
| **Studio/Prod-Isolation** | Studio: `StealAndSurvive2027_StudioDev_v1` · Prod: `StealAndSurvive2027_PlayerData_v1` (`ResolveDataStoreName`) | `V22-003`, `V22-016`, `V22-017` |
| **Schema-Versionierung** | `DATA_SCHEMA_VERSION = 4`, deterministische Migration `v1 → v2 → v3 → v4` + `Reconcile()` | `run_v2_suite`, `V22-002` |
| **Niemals mit Defaults überschreiben** | Bei transientem Ladefehler (`UNAVAILABLE` / `TIMEOUT`) gibt `LoadPlayerProfile()` `nil, err` zurück — bestehender Speicherstand bleibt 100 % unberührt! | `V22-026`, `V22-027` |
| **Stale-Session-Fencing** | Monotone `SessionEpoch` + `FencedSave(userId, expectedSessionId)` lehnt verspätete Writes alter Sitzungen ab | `V22-030`, `V22-031` |
| **Integritäts-Checksum** | Deterministische 32-Bit-FNV-1a-Checksumme (`ComputeProfileChecksum`) über Kernfelder | `V22-018`..`V22-021` |
| **Korruptions-Erkennung & Reparatur** | `ValidateAndRepairProfile()` erkennt & repariert `NaN`, `±Inf`, negative Stände, Overflow `> 1T`, fehlende Tabellen | `V22-022`..`V22-025` |
| **Retry + Circuit Breaker** | 3 Lade-Versuche mit exponentiellem Backoff (`0.75 s`, `1.5 s`) + Breaker (`5` Fehler → `30 s` Cooldown) | `run_v2_suite`, `V22-028` |
| **Autosave + Jitter** | Gestaffelter Timer (`AUTOSAVE_INTERVAL + random * JITTER`) gegen Flotten-Save-Stürme | `StartAutoSaveLoop` |
| **Failed-Save-Diagnose** | Begrenzter Ring-Buffer (`200` Einträge): `GetFailedSaveLog()`, `GetFailedSaveCount()`, sichtbar in `F8` Dev Diagnostics | `V22-028`, `V22-113` |
| **Notfall-Snapshots** | RAM-Puffer + `RetryEmergencySnapshots()` nach Schließen des Circuit Breakers | `run_v2_suite` |
| **Safe Shutdown** | `game:BindToClose` flusht Cross-Server-Deltas + `DataService.FlushAllOnShutdown()` | `V22-045`, `V22-046` |
| **Backup & Restore** | `CreateBackupSnapshot(userId)` + checksum-geprüftes `RestoreBackupSnapshot(userId, snap)` | `V22-032`, `V22-033` |
| **GDPR / RTBF** | `AddUserId(userId)` + `ErasePlayerDataRTBF(userId)` für Löschanfragen | `run_v2_suite` |

---

## 2. Persistierte Spielerdaten (`Types.PlayerProfileData`)

Vollständig gespeichert werden: `SchemaVersion`, `Energy`, `Shards`, `CosmeticPrisms`, `VaultEnergy`, `Prestige`, `Creatures` (inkl. `Uid`, `SpeciesId`, `Variant`, `Stage`, `SlotIndex`, `Locked`), `Resources`, `CraftedRecipes`, `Codex`, `CodexMutations`, `Trophies`, `EasterEggs`, `ClanId`, `Upgrades` (`6` Tracks), `Cosmetics`, `Stats`, `Settings`, `Accessibility`, `OnboardingStep`, `TutorialCompleted`, `Milestones`, `Quests`.

---

## 3. Runbook: Was tun bei einem DataStore-Vorfall?

### Szenario A — Erhöhte `FailedSaves` / DataStore-Drosselung (`THROTTLE`)
1. Prüfe im Creator Hub den **Roblox Status** (`status.roblox.com`) und die DataStore-Metriken.
2. Öffne auf einem Server per **`F8`** die Dev Diagnostics: prüfe `Saves Failed`, `Emergency Snaps` und `DS` Budget Health (`DEGRADED` / `CRITICAL`).
3. **Nicht panisch alle Server sofort abschießen!** Der Circuit Breaker schützt das Kontingent automatisch und `RetryEmergencySnapshots()` speichert nach Beruhigung nach.
4. Falls ein neues Update einen Save-Sturm ausgelöst hat, führe ein Rollback über den letzten verifizierten Git-Tag durch (`ROLLBACK-RELEASE.ps1`).

### Szenario B — Ladefehler (`UNAVAILABLE` / `TIMEOUT`) beim Beitreten
- Bestehende Profile werden **nicht** mit Startwerten überschrieben (`V22-026`).
- Der Spieler sollte höflich informiert werden, in 1–2 Minuten erneut beizutreten, statt im ungespeicherten Zustand Fortschritt zu erspielen.

### Szenario C — Einzelner Spieler meldet Daten-Korruption oder Rollback-Wunsch
1. **Kein blindes Editieren in Produktion!** Erstelle zuerst ein Backup über `DataService.CreateBackupSnapshot(userId)` (inkl. FNV-1a-Checksumme) oder über die **Roblox DataStore Versioning API** (Open Cloud / Creator Hub → Data Stores Manager — kostenlos, automatische 30-Tage-Versionierung durch Roblox!).
2. Prüfe das beschädigte Profil im **Studio-Namespace** (`StealAndSurvive2027_StudioDev_v1`) mit `DataService.ValidateAndRepairProfile(raw)`.
3. Spiele den validierten Snapshot mit `DataService.RestoreBackupSnapshot(userId, snapshot)` zurück. Bei manipulierter/beschädigter Prüfsumme bricht die Funktion **automatisch** mit `BACKUP_CHECKSUM_MISMATCH` ab!

### Szenario D — GDPR / Right-to-be-Forgotten (RTBF)-Löschanfrage von Roblox
1. Nutze die offizielle UserId aus der Roblox-Benachrichtigung.
2. Rufe im autorisierten Server-Kontext `DataService.ErasePlayerDataRTBF(userId)` auf (beendet aktive Sitzung, ruft `RemoveAsync("Player_<userId>")` auf und protokolliert `GDPR_RTBF_ERASED`).

### Szenario E — Schema-Upgrade (`v4 → v5` in Zukunft)
1. **Niemals** `DATASTORE_NAME` einfach umbenennen (sonst wirken alte Spieler wie gelöscht!).
2. Erhöhe `Constants.DATA_SCHEMA_VERSION` auf `5`, ergänze eine **idempotente** Migrationsfunktion in `DataService.MigrateData()`, teste sie mit alten `v1`–`v4`-Fixtures in `tests/`, und prüfe zuerst im isolierten Studio-Namespace (`StealAndSurvive2027_StudioDev_v1`).

---

## 4. Verifizierte Failure-Simulationen (Luau `0.748` VM)

- `THROTTLE`: Laden erfolgreich, Speichern sauber abgelehnt + `FailedSaveLog` protokolliert (`V22-028`).
- `TIMEOUT`: Laden & Speichern blockiert, keine Überschreibung (`V22-027`).
- `UNAVAILABLE`: Bestehende `77.777` Energy bleiben über kompletten Ausfall hinweg 100 % erhalten und laden nach Erholung exakt wieder (`V22-026`).
- `DUPLICATE LOCK`: Fremder Server-Lock blockiert paralleles Laden (`V22-029`).
- `STALE WRITER`: Alte `SessionId` wird via `FencedSave` abgelehnt (`V22-030`).
- `TAMPERED BACKUP`: Manipulierte Prüfsumme blockiert Wiederherstellung (`V22-033`).
- `SHUTDOWN`: `FlushAllOnShutdown()` sichert alle 8 aktiven Spieler sauber (`V22-045`, `V22-046`).
