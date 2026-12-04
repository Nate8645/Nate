# TEST_REPORT.md — Ehrlicher Verifikations- & Testbericht

**Datum:** 2026-12-04  
**Version:** `0.9.0-rc1`  
**Pipeline-Befehl:** `bash scripts/run-tests.sh`

> **Ehrlichkeits-Deklaration:** In diesem Bericht werden **statische Prüfungen**, **lokale Luau-VM-Tests (mit gemockten Roblox-Services)** und **echte Roblox-Studio-Live-Tests** strikt getrennt. Es wird **nicht** behauptet, dass das Spiel bereits in Roblox Studio live gelaufen ist — diese Prüfung steht auf Windows/macOS noch aus!

---

## 1. Statische Tests — BESTANDEN

| Gate | Tool & Version | Geprüfter Umfang | Ergebnis | Details |
|---|---|---|---|---|
| **Formatierung** | `stylua 2.6.0` | `src/` (ohne Vendor), `tests/` | **PASS** | 0 Formatverstöße |
| **Syntax & Bytecode** | `luau-compile 0.748` | Alle `.luau`-Dateien (`src/`, `tests/`, `scripts/`) | **PASS** | **39 / 39** Dateien fehlerfrei kompiliert (inkl. `ProfileStore.luau` = 35.680 B) |
| **Strict Typecheck** | `luau-analyze 0.748 --mode=strict` | 7 standalone Module (`Constants`, `Types`, `MathUtil`, `Upgrades`, `Events`, `Monetization`, `AudioConfig`) | **PASS** | **0 TypeErrors** (+ Negativtest verifiziert) |
| **Security & Anti-Pattern Audit** | `scripts/static-security-audit.py` | 34 First-Party `.luau`-Dateien in `src/` | **PASS** | **0 Errors, 0 Warnings** |
| **Place-XML-Validierung** | `scripts/build-rbxlx.py` (`xml.etree.ElementTree`) | `releases/StealAndSurvive2027.rbxlx` | **PASS** | Gültiges `<roblox version="4">` XML, **56 Instances, 35 Scripts**, Round-Trip geparst |
| **Selene Roblox Lint** | `selene 0.33.0` | `src/` | **NICHT AUSGEFÜHRT (Sandbox)** | Binary in `rokit.toml` & GitHub Actions CI konfiguriert (`release-assets.githubusercontent.com` in Sandbox gesperrt) |
| **luau-lsp Roblox API Check** | `luau-lsp 1.70.1` | `src/` | **NICHT AUSGEFÜHRT (Sandbox)** | In `rokit.toml` für VS Code / Windows konfiguriert |

---

## 2. Lokale Laufzeit-Tests (Offizielle Luau 0.748 VM + `MockRoblox.luau`) — **35 / 35 BESTANDEN**

Ausgeführt gegen die **unveränderten** Spielmodule in `src/shared/`, `src/server/`, `src/ui/` und `src/client/`:

| Suite | Tests | Ergebnis | Geprüfte Kernfunktionen |
|---|---:|---|---|
| 1. Config, Rarities, 15 Kreaturen & Compliance | 5 | **5/5 PASS** | 8 Rarities = exakt 100.0 %, 15 Kreaturen über alle Tiers, 3D-Model-Builder für alle 15, 0 Fake-Monetarisierungs-IDs, 13 WAV-Mappings |
| 2. Math, Economy & Sanitizer | 4 | **4/4 PASS** | NaN/±Inf/Negativ-Schutz, FormatCompact/Timer, Sparse-Array/Control-Char-Filter, Stage/Variant/Prestige/IonStorm-Formeln, VIP = 0 P2W-Bonus, 2h Offline-Cap |
| 3. Security, Rate Limiting & Anti-Duplication | 4 | **4/4 PASS** | Token-Bucket Burst & Refill, globale UID-Ledger + Deduplikation, Speed-Monitor + Teleport-Grace, Auto-Kick bei 12 Strikes |
| 4. DataStore, Session Locking & Migration | 2 | **2/2 PASS** | Schema-Migration v0→v1 (`Coins→Energy`), NaN-Sanitizing, Foreign-Server-Lock-Blockade, Save & Reload bei Reconnect |
| 5. World, Base Building, Upgrades & Prestige | 2 | **2/2 PASS** | 8 Plots, Nexus, 4 Biome, Secret Island, 3 Easter Eggs, Income-Tick, Vault-Collect, Floor-Voraussetzung für Slot #5, Prestige (+40 Shards, Locked-Schutz) |
| 6. Spawning, Carry-Home, Codex & Fusion | 3 | **3/3 PASS** | **10.000 gewichtete Rolls** (Common 44 %, Secret 0.25 %), Free-Pity, Wild-Pickup Race-Condition-Schutz, 3-zu-1 Fusion + **Selbst-Fusion-Exploit blockiert (+3 Strikes)** |
| 7. Fair Raid / Steal & Anti-Griefing | 2 | **2/2 PASS** | 120s Newcomer-Shield, Gate-Breach-Pflicht, 22 % Vault-Heist (gebankte Energy unberührt), Intercept + 100 % Rückgabe + Bounty, Locked-Immunität, Holo-Echo ohne Original-Verlust, 90s Post-Raid-Shield, 120s Same-Target-Cooldown, **Disconnect-Rückgabe** |
| 8. Viral Events, Co-op Boss & Easter Eggs | 2 | **2/2 PASS** | Co-op Void Boss mit 2 Spielern besiegt + gemeinsame Trophäen, alle 3 Easter Eggs (kein Double-Claim) |
| 9. Monetization Idempotency & Policy | 2 | **2/2 PASS** | `ID==0` Graceful Fail, **`ProcessReceipt` 4× Replay ohne Double-Grant**, unbekanntes Produkt & Offline-Spieler → `NotProcessedYet`, VIP Cosmetic Grant, `PolicyService` regulierte Region |
| 10. Skalierung (100+), UX, Fuzz & Performance | 9 | **9/9 PASS** | `RegisterCreature()` bis **100 Kreaturen**, manuelles Schutzschild + Gate-Reseal + Cooldown, Themes/Decor Shard- & VIP-Gates, Deploy/Unequip/Lock/Skin, alle 6 Events + Overlap-Schutz, Fuzzing ungültiger Inputs, `Theme`/`SoundController` Nil-Guard, `FeedbackService` + Cooldown, **8-Spieler × 1.000 Ticks Benchmark** |

### Gemessene Performance (Luau 0.748 VM, 2 vCPU Linux)
- **8 gleichzeitige Spieler (je 4 Kreaturen) × 1.000 Economy- & Shield-Ticks:** **`96.64 ms`** (**`0.097 ms/Tick`** — weit unter dem 16.6-ms-Frame-Budget!).
- **9. Spieler bei 8 belegten Plots:** Sauber abgewiesen (`nil`), kein Absturz.

### Durch Tests gefundene & bereits behobene echte Bugs
1. **`RaidService.luau` (`returnLootToVictim`):** Zurückeroberte Vault-Energie wurde abgeschnitten, wenn der Vault des Verteidigers während der Verfolgung voll lief → **Behoben:** Überlauf wird jetzt verlustfrei direkt dem sicheren `Energy`-Konto gutgeschrieben.
2. **`CreatureModelBuilder.luau`:** Versehentlicher `scale.Magnitude`-Aufruf auf einem `number` → **Behoben**.

---

## 3. Visuelle Asset-Prüfung — BESTANDEN
Alle 4 generierten Bilder wurden direkt per `read_file` inspiziert:
- `assets/marketing/game_icon.png` — Scharfe 1:1-Komposition (Voltpup + Energiekern + Schild + Portale), kein Text.
- `assets/marketing/thumbnail_1_heist.png` — 16:9 Heist-Szene mit R15-Charakteren, Holo-Vinedrake & Laser-Tor, kein Text. *(Prüfhinweis: Münz-Motive oben links bei Creator-Hub-Moderation prüfen.)*
- `assets/marketing/thumbnail_2_creatures.png` — 16:9 Kreaturen-Showcase über alle 4 Biome, kein Text.
- `assets/marketing/thumbnail_3_boss_meteor.png` — 16:9 Co-op Boss + Meteor-Survival unter Schilden, kein Text.

---

## 4. Echte Roblox-Studio-Tests — **AUSSTEHEND (Windows/macOS erforderlich)**

| # | Testfall in Roblox Studio | Status | Notizen nach Test |
|---:|---|---|---|
| S1 | `releases/StealAndSurvive2027.rbxlx` öffnet ohne XML-Importfehler | **OFFEN** | |
| S2 | Solo Play (F5): 0 rote Fehler im Output-Fenster | **OFFEN** | |
| S3 | 3D-Welt: Nexus, 4 Biome, 8 Speedways, Lighting/Bloom sehen hochwertig aus | **OFFEN** | |
| S4 | 30s-Loop: Kreatur greifen → Guide Beam → Home Drop-Pad → Vault sammeln → Upgrade | **OFFEN** | |
| S5 | Lokaler Server-Test (2 Clients): Gate breach, Raid-Alarm, Vault-Core, Intercept, Holo-Echo | **OFFEN** | |
| S6 | Schutzschild (Taste `F`) blockt Eindringling & färbt sich bei <8s bernsteinfarben | **OFFEN** | |
| S7 | 3-zu-1 Fusion + Etage 2 Holo-Lift + Theme-Wechsel + Prestige | **OFFEN** | |
| S8 | DataStore Save & Rejoin mit *Studio Access to API Services = ON* | **OFFEN** | |
| S9 | Studio Test-Kauf (Game Pass & Dev Product nach ID-Eintragung) | **OFFEN** | |
| S10 | Device Emulator (iPhone SE / Android Phone): Touch-Buttons, Lesbarkeit, FPS, Low-GFX | **OFFEN** | |
| S11 | Gamepad-Navigation & Player Emulator (UK/NL/BE Policy-Check) | **OFFEN** | |
| S12 | Lune `.rbxl`-Check (`lune run tests/lune_check.luau`) & `selene src/` | **OFFEN** | Läuft auch automatisch in GitHub Actions CI |
