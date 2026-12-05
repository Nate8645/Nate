# STEAL & SURVIVE 2027 — `RC9` Live DataStore Test Report

- **Version:** `v3.0.0-rc9` · **Testdatum (UTC):** `2026-12-04`
- **Zugehöriges Gate:** `G17` (**`BLOCKED`** — keine Roblox-Cloud-Verbindung / kein privater Test-Place in Sandbox)
- **Sicherheitsregel:** Live-DataStore-Tests **AUSSCHLIESSLICH** gegen einen **privaten Test-Place (`PlaceId > 0`, NICHT Public!)** und den **isolierten Test-Store `SS27_RC9_LIVE_QA_ISOLATED`** ausführen — **niemals** echte Spielerdaten überschreiben oder Produktions-DataStores ohne Freigabe entsperren!
- **Umgebung:** Headless Linux `6.1.158+ x86_64` (TLS EOF zu `apis/create/assetdelivery/auth.roblox.com`, kein `ROBLOX_API_KEY`, kein Roblox Studio).
- **Methode:** Offline-API-Vertragsprüfung `DataService.luau` ↔ `Vendor/ProfileStore.luau` + Offline-Session-Lock/Migration-VM-Tests + Erstellung von **`scripts/studio-datastore-qa.luau`** für den echten 7-Schritte-Test auf Windows 11.

---

## 1. Status des 7-Schritte-Live-DataStore-Zyklus

| Schritt | Beschreibung | Offline Mock-VM | Echter Roblox DataStore (Privater Test-Place) |
|---:|---|---|---|
| 1 | Profil laden (`StartSessionAsync` mit `params.Cancel`) | PASS (Mock) | **`BLOCKED`** (`DS-04`) |
| 2 | Template / `Reconcile()` & `is_mock == false` prüfen | PASS (Mock) | **`BLOCKED`** (`DS-05`) |
| 3 | Daten verändern (`Energy=42789`, `Shards=321`, `Golden Glowfin`, `Locked=true`) | PASS (Mock) | **`BLOCKED`** (`DS-06`) |
| 4 | Explizit speichern (`profile:Save()`) | PASS (Mock) | **`BLOCKED`** (`DS-06`) |
| 5 | Leave / Session-Lock freigeben (`profile:EndSession()`, `IsActive()==false`) | PASS (Mock) | **`BLOCKED`** (`DS-07`) |
| 6 | Rejoin / Neu laden aus Roblox Cloud DataStore | PASS (Mock) | **`BLOCKED`** (`DS-08`) |
| 7 | Exakte Wiederherstellung prüfen + isolierten Test-Key löschen (`RemoveAsync`) | PASS (Mock) | **`BLOCKED`** (`DS-08`, `DS-09`) |
| Extra | Paralleles `BindToClose` (`FlushAllOnShutdown`, 25 s Budget, `init.server.luau:2100`) | PASS (Mock) | **`BLOCKED`** (manuell bei Server-Stop prüfen) |
| Extra | Concurrency / Foreign-Server Session-Lock | PASS (Mock) | **`BLOCKED`** (erfordert 2 Live-Server) |
| Extra | `ProfileStore.New` Fehler-Logging & `IsProductionDataStoreHealthy()` | PASS (`V30-195`) | **`BLOCKED`** (`DS-03`) |

---

## 2. Verifizierter API-Vertrag (`DataService.luau` ↔ `Vendor/ProfileStore.luau`)

Im Turn-8-Code-Audit (`DataService.luau:615-675` vs. `Vendor/ProfileStore.luau:1096-1112, 1364-1425`) ohne Abweichung bestätigt:
- `ProfileStore.New(storeName, template)` — Signatur & Fehlerbehandlung korrekt.
- `store:StartSessionAsync(key, { Cancel = fn })` — Parameterformat korrekt.
- `profile:AddUserId(userId)` — negative Local-Server-IDs (`< 0`) werden von `ProfileStore` sauber behandelt.
- `profile:Reconcile()`, `profile:Save()`, `profile:EndSession()`, `profile:IsActive()`, `profile.OnSessionEnd`, `profile.is_mock` — alle Member vorhanden & kompatibel.
- Schema-Migrationen `pre-v1 → v1 → v2 → v4` sowie `NaN`/`Inf`/Negativ-Sanitisierung: **PASS** in Offline-VM (`scripts/run-tests.sh`).
- Bei `PlaceId == 0` (lokale `.rbxlx`) nutzt `DataService` automatisch den sofortigen lokalen Session-Locked Mock-Store (kein Studio-Timeout bei `F5`!).

---

## 3. Sicherheitsgarantien von `scripts/studio-datastore-qa.luau`

1. **Verweigert Ausführung bei `PlaceId == 0`** (bricht mit `[SS27-DS-QA] ABORTED` und JSON `status="BLOCKED"` ab).
2. **Isolierter Store-Name:** `SS27_RC9_LIVE_QA_ISOLATED` — berührt **niemals** den Spiel-Store `DataService.ResolveDataStoreName()`.
3. **Eindeutiger Test-Key:** `RC9_QA_<unix>_<rand>`, wird in `DS-09` per `RemoveAsync()` sauber entfernt.
4. **Maschinenlesbare Ausgabe:** `[SS27-DS-QA-JSON] {...}` (automatisch auswertbar über `Import-RC9-Results.ps1`).

---

## 4. Screenshots & Logs

- **Echte Live-DataStore-Logs:** **Keine vorhanden.**
- **Ziel-Log auf Windows 11:** `windows-rc9-qa-kit/results/datastore-qa.txt`.

## 5. Gefundene Bugs & angewendete Fixes

- Keine neuen DataStore-Bugs im Turn-8-Audit gefunden (alle `RC9-05`-Verbesserungen intakt).
- Neu erstellt: **`scripts/studio-datastore-qa.luau`** (kompiliert sauber mit `luau-compile` im `104/104`-Lauf).

## 6. Offene Punkte (Windows 11 — nur mit Owner-Account!)

1. `releases/StealAndSurvive2027.rbxlx` in Roblox Studio öffnen.
2. `File → Publish to Roblox As…` → **PRIVATER Test-Place** (**Privacy = Private**, NICHT Public!).
3. `Game Settings → Security → Enable Studio Access to API Services = ON` → Speichern.
4. `Play (F5)` → Command Bar auf **Server** umschalten → `scripts/studio-datastore-qa.luau` (Launcher Taste `[4]`) ausführen.
5. Output speichern als `windows-rc9-qa-kit/results/datastore-qa.txt` und zusätzlich echten Leave + Rejoin (`F5` → Energy sammeln → `Stop` → `F5`) prüfen.
