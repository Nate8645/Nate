# DISASTER_RECOVERY.md — Backup, Rollback & Datenverlust-Prävention (`v2.0.0-rc1`)

## 1. Recovery Objectives (Zielwerte)

| Kennzahl | Ziel | Mechanismus |
|---|---|---|
| **RPO (Max. Datenverlust bei Server-Crash)** | `<= 180s` (0s bei sauberem Leave / `BindToClose`) | `ProfileStore` Auto-Save + `BindToClose` Flush + Idempotente Receipts |
| **RTO (Code-Rollback auf stabile Version)** | `<= 5 Minuten` | `ROLLBACK-RELEASE.ps1` + Git Tags (`v1.0.0-rc2`, `v2.0.0-rc1`) + Roblox Creator Hub Version History |
| **RTO (LiveOps-Notbremse ohne Redeploy)** | `< 30 Sekunden` | `LiveOpsService.Rollback()` / `SetMaintenanceMode()` / `PurchasesEnabled = false` |

## 2. Backup-Schichten

1. **Git + GitHub Releases (Code & Artefakte):**
   - Branch: `arena/b75b80b7-nate` (gesichert auf GitHub `Nate8645/Nate`).
   - Unveränderliche Release-Tags mit `.rbxlx`, `SourceKit.zip` & SHA-256-Prüfsummen (`v0.9.0-rc1`, `v1.0.0-rc2`, `v2.0.0-rc1`).
2. **Lokale Windows-Backups (`.\BACKUP-PROJECT.ps1`):**
   - Erzeugt unter `backups/` (in `.gitignore`, nie versehentlich im Repo!) sowohl ein `.zip`-Archiv (ohne `.git`/`backups`) als auch ein vollständiges `git bundle` + `SHA256.txt`.
3. **Roblox Cloud Place Version History:**
   - Jedes `Publish to Roblox` erzeugt automatisch eine unveränderliche Place-Version im Creator Hub (`Configure Place -> Version History`).
4. **Roblox DataStore Versioning & Snapshots (ab Open Cloud):**
   - Roblox speichert historische DataStore-Key-Versionen bis 30 Tage (`ListVersionsAsync` / `GetVersionAsync`).
   - Vor größeren Schema-Migrationen (`v3 -> v4`): **immer** vorwärtskompatibel migrieren (`DataService.MigrateData()`), alte Felder niemals destruktiv löschen, bevor `v4` 7 Tage stabil lief!

## 3. Sicherer Code-Rollback (Schritt-für-Schritt)

```powershell
# 1. Verfügbare Release-Tags auflisten (liest nur, verändert nichts!)
.\ROLLBACK-RELEASE.ps1 -ListTags

# 2. Altes .rbxlx eines bekannten stabilen Tags sicher in backups/rollback/ exportieren
#    (ändert NICHT den aktuellen Git-Branch!)
.\ROLLBACK-RELEASE.ps1 -Tag v1.0.0-rc2 -ExportPlace

# 3. Exportierte Datei in Roblox Studio öffnen -> Publish to Roblox
# 4. In Creator Hub -> Server -> "Migrate to Latest Update" (sanfte Übergabe)
```

> **Wichtig:** `ROLLBACK-RELEASE.ps1` führt **niemals** ein destruktives `git reset --hard` aus und wechselt **niemals** den Branch!

## 4. Datenkorruptions- & Schema-Schutz

- `ProfileStore` Session-Locking verhindert Split-Brain-Schreibvorgänge zwischen zwei Servern (`ForceSteal` mit sauberem Release).
- `DataService.MigrateData()` prüft `SchemaVersion` und klont Default-Felder (`Reconcile`), sodass selbst unvollständige Legacy-Saves (`v0/v1/v2`) verlustfrei auf `v3` gehoben werden.
- `MonetizationService` prüft **Idempotenz** via `data.ProcessedReceipts[receiptId]` (persistiert **vor** Rückgabe von `PurchaseGranted`!).
- Doppelte Auszahlungen bei DataStore-Ausfall werden blockiert: ist kein Profil geladen (`DataService.GetData(player) == nil`), liefert `ProcessReceipt` immer `NotProcessedYet`.
