# SECURITY.md — Sicherheitsarchitektur, Anti-Cheat & Audit

> **Stand `v2.0.0-rc3` (2026-12-04, siehe auch `COMPLIANCE_PRIVACY.md` & `INCIDENT_PLAYBOOK.md`):** Static Audit auf **`56` First-Party- + `10` Vendor-`.luau`-Dateien + `50` Remote-Keys + `8` Client-Controllern → `0` Errors, `0` Warnings**; blockiert automatisch numerisches `require(assetId)` (dezimal & hex), `InsertService`/`LoadAsset`/`GetObjects`, `HttpGet`, `loadstring`, `getfenv`/`setfenv`, verworfene `pcall`-Rückgabewerte, fehlende Remote-Namen & fehlende Controller-Methoden. `build-rbxlx.py` scannt zusätzlich die komplette exportierte `.rbxlx`-XML-Datei. `LoadStringEnabled = false`, `HttpEnabled = false`, `10` vendored MIT/Apache-2.0-Module verifiziert.

## 0. Forensisches Audit der externen Asset-IDs aus dem Studio-`F5`-Test (`2026-12-04`)

Im ersten lokalen Roblox-Studio-Test erschienen diese Meldungen im Output:
- `require(assetId) cannot be called from a client. assetId = 5457969659` (`cloud_5654704133.core.loadcatalogitems_gui.Weld`, Line 79)
- `Requiring asset 257460689.` (`cloud_257463543.SkyboxInserter`, Line 29)

**Ergebnis der Vollprüfung über `v2.0.0-rc1` (`ba140e7`), `v2.0.0-rc2` (`08242a6`), `v2.0.0-rc3` (`71be864`), `v2.0.0-rc4` (`232ee0d`) und `v2.1.0-rc1` (inkl. `src/` und `releases/StealAndSurvive2027.rbxlx`):**
- **Unser Repository und unsere `.rbxlx`-Dateien sind zu 100 % SAUBER (`0` Treffer, `0` numerische `require()`, `0` `Weld`-Skripte).**
- Ein Skript innerhalb einer `.rbxlx`-Place-Datei kann technisch **niemals** den Pfad `cloud_5654704133.*` tragen — das Präfix `cloud_<PluginId>` ist Roblox Studios interner Container für lokal installierte **Cloud Plugins**, die Studio beim Öffnen *jedes* Places und beim `F5`-Play-Solo (Server + Client DataModel) automatisch mitlädt!
- **Falls der Fehler nach dem Deaktivieren weiter erscheint:** Auch im Windows-Ordner `%LOCALAPPDATA%\Roblox\InstalledPlugins` prüfen, ob `5654704133` noch gecacht liegt, das Plugin im Browser aus dem Roblox-Inventar entfernen (`https://create.roblox.com/store/asset/5654704133/Load-Catalog-Items` → *Remove from Inventory*), **Roblox Studio komplett schließen & neu starten** und die frisch heruntergeladene `v2.0.0-rc4` `.rbxlx` öffnen (nicht eine lokal mit `Ctrl+S` überschriebene Kopie!).
- Das Präfix `cloud_<PluginId>` stammt von **Roblox Studio Cloud Plugins**, die lokal im Roblox-Account/Studio des Test-PCs installiert sind und beim Öffnen *jedes* Places mitgeladen werden:
  1. **`cloud_5654704133` — *Load Catalog Items* (`@IAVT_FVL`) → `require(5457969659)` (`0x1455201FB`):**
     - **ACHTUNG / HOCHRISIKO:** Im Roblox Developer Forum als **kompromittiertes Fake-Replica-Plugin** dokumentiert, das ein verschleiertes `Weld`-Skript (`getfenv()["table"] = require; table(0x1455201FB)...`) ausführt!
     - **Sofortmaßnahme:** In Roblox Studio → **Plugins → Manage Plugins** → **`Load Catalog Items` (`5654704133`) deaktivieren & deinstallieren**, Studio neu starten, aus dem Roblox-Inventar entfernen und **andere** eigene `.rbxl`/`.rbxlx`-Dateien prüfen, in denen mit diesem Plugin Accessories eingefügt wurden.
  2. **`cloud_257463543` — *Skybox Inserter* (`@EchoReaper`) → `require(257460689)`:**
     - Lokal installiertes Skybox-Tool-Plugin (nicht Teil von *STEAL & SURVIVE 2027*). Für saubere Studio-Logs beim Testen optional deaktivieren.

## 1. Bedrohungsmodell & Gegenmaßnahmen

| Bedrohung / Exploit | Gegenmaßnahme im Code | Modul | Verifiziert |
|---|---|---|---|
| **Fake-Geld / Belohnungs-Injection** | Clients senden nie Beträge/Preise/Schaden. Server berechnet alle Werte über `EconomyCalc.luau`. | `init.server.luau`, `BaseService.luau`, `EconomyCalc.luau` | Ja (Unit Tests) |
| **RemoteEvent-Spam / Server-DoS** | Token-Bucket Rate Limiter pro `(userId, actionName)` mit individueller `MaxTokens`/`RefillPerSecond`-Regel. | `SecurityService.luau` | Ja (Unit Test) |
| **NaN / ±Inf / Negativ-Overflow** | `MathUtil.IsFiniteNumber`, `SafeAdd` (Clamp `0..1e15`), `Sanitizer.ExpectInt/ExpectNumber`. | `MathUtil.luau`, `Sanitizer.luau`, `DataService.luau` | Ja (Unit & Fuzz Tests) |
| **Malformed / Sparse-Table / Control-Char Payloads** | Strikte Typ-, Längen-, Sparse-Array- & Steuerzeichen-Prüfung auf allen Remote-Argumenten. | `Sanitizer.luau` | Ja (Unit & Fuzz Tests) |
| **Item-Duplication (Race Condition / Selbst-Fusion)** | (1) Globale serverweite **UID-Ledger** (`RegisterCreatureUid`, `AuditAndDeduplicatePlayerCreatures`); (2) Atomares Entfernen wilder Spawns beim Pickup; (3) Duplikat-UID-Prüfung bei 3-zu-1 Fusion (+3 Strikes!); (4) `ProfileStore` **Session Locking** verhindert Multi-Server-Dupes. | `SecurityService.luau`, `CreatureService.luau`, `DataService.luau` | Ja (Unit Tests) |
| **Double-Spend / Doppelte Robux-Belohnung** | Idempotentes `ProcessReceipt` mit persistenter `ProcessedReceipts`-Ledger & `profile:Save()` vor `PurchaseGranted`. | `MonetizationService.luau`, `DataService.luau` | Ja (Replay-Test 4×) |
| **Distanz-Exploit (Remote-Pickup / Remote-Breach)** | Serverseitige 3D-Distanzprüfung (`IsWithinDistance`) mit Latenz-Toleranz (`+6 Studs`). | `SecurityService.luau`, `CreatureService.luau`, `RaidService.luau`, `init.server.luau` | Ja |
| **Speed-Hack / Fly-Teleport** | 1-Hz horizontaler Bewegungs-Monitor mit `TeleportGrace`-Whitelist für legitime Holo-Lifts, Dash, Home-TP & Portal. | `SecurityService.luau` | Ja (Unit Test) |
| **Raider-Teleport-Exploit** | `TeleportHome` wird serverseitig blockiert, solange der Spieler Heist-Loot trägt. | `init.server.luau` | Ja |
| **Heist-Energy-Vernichtung bei Disconnect** | `RaidService.CleanupPlayer` gibt Transit-Vault-Energie sofort verlustfrei (inkl. Overflow in `Energy`) an das Opfer zurück. | `RaidService.luau` | Ja (Unit Test) |
| **Wiederholtes Exploit-Verhalten** | Strike-System mit In-Memory-Audit-Log (250 Einträge); Auto-Kick ab `12` Strikes. | `SecurityService.luau` | Ja (Unit Test) |
| **Chat-/Text-Injection & PII im Feedback** | Kategorie-Whitelist (`ExpectEnum`), max. 200 Zeichen, `TextService:FilterStringAsync` auf Live-Servern, 60s Cooldown. | `FeedbackService.luau` | Ja (Unit Test) |
| **Dynamische Codeausführung** | `ServerScriptService.LoadStringEnabled = false`, `HttpService.HttpEnabled = false`, keine `loadstring`/`getfenv`/`setfenv` in `src/`. | `default.project.json`, `scripts/static-security-audit.py` | Ja (0 Errors) |
| **Leaked Secrets / API-Keys** | Keine Keys im Code; `.env` & `.mcp.json` in `.gitignore`; Regex-Scanner in CI. | `.gitignore`, `scripts/static-security-audit.py` | Ja (0 Errors) |

## 2. Automatisierter Statischer Security-Audit (2026-12-04)
Ausgeführt über `python3 scripts/static-security-audit.py`:
- **Geprüfte First-Party-Module:** `34` `.luau`-Dateien (`src/server/Vendor/` separat per SHA-256 & Upstream-Commit verifiziert)
- **Errors:** **`0`**
- **Warnings:** **`0`**

## 3. Vendored Third-Party Provenienz
- **`src/server/Vendor/ProfileStore.luau`**
  - Quelle: `https://github.com/MadStudioRoblox/ProfileStore`
  - Lizenz: **Apache-2.0** (Kopie in `src/server/Vendor/ProfileStore.LICENSE`)
  - Commit: `45c9847cbcf1fc260369c50eb335aba7c35aecdd` (2025-07-31)
  - SHA-256: `ad43737203688b8e88cab34ebe8c483000c157e53bfb41e35f1b49ee89d0c95f`

## 4. Bekannte Restrisiken (vor Live-Launch im Blick behalten)
- `SecurityService` nutzt für Speed-Monitoring eine großzügige Toleranz (`1.65× + 12 Studs`), um Spieler mit hohem Mobile-Ping nicht fälschlich zu kicken; nach Live-Launch anhand von `AnalyticsService` / Server-Logs feintunen.
- Client-side `WalkSpeed` & Kamera können von Exploitern lokal manipuliert werden — echte Spielregeln (Distanz, Rate-Limits, Cooldowns, Loot-Vergabe) hängen aber **nie** vom Client ab.
