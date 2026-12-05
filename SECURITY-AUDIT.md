# SECURITY-AUDIT.md — STEAL & SURVIVE 2027 (`v2.2.0-rc1`)

> **Audit-Datum:** 2026-12-05 · **Zielversion:** `v2.2.0-rc1 — GLOBAL INFRASTRUCTURE EDITION`  
> **Scanner:** `scripts/static-security-audit.py` (Quellcode **und** `--audit-rbxlx` verpacktes XML)  
> **Ergebnis:** **`0` Errors · `0` Warnings** über `62` First-Party- + `10` Vendor-`.luau`-Dateien (`72` eingebettete Skripte im `.rbxlx`).

---

## 1. Umfang des Audits

| Prüfbereich | Geprüfte Artefakte | Befunde (Errors / Warnings) | Status |
|---|---|---:|---|
| **First-Party-Quellcode** (`src/`) | `62` `.luau`-Dateien (inkl. `EconomyLedgerService`, `SocialService`, `ServerHealthService`, `DevDiagnosticsController`) | `0 / 0` | **PASS** |
| **Vendor-Module** (`src/*/Vendor/`) | `10` `.luau`-Dateien (`ProfileStore` Apache-2.0, `Sleitnick/RbxUtil` MIT) — **NICHT vom Scan ausgeschlossen!** | `0 / 0` | **PASS** |
| **RemoteEvent-Referenzen** | `55` Keys in `Remotes.Names` (+1 Folder-Konstante im Regex) | `0 / 0` | **PASS** |
| **Client-Controller-Aufrufe** | `10` Client-Controller in `src/client/init.client.luau` | `0 / 0` | **PASS** |
| **Verpacktes `.rbxlx` XML** | `releases/StealAndSurvive2027.rbxlx` (`72` eingebettete Skripte, `98` Instanzen) | `0 / 0` | **PASS** |
| **Verbotene Muster** | `loadstring`, `getfenv`, `setfenv`, numerisches `require(id)`, `InsertService`, `LoadAsset`, `GetObjects`, `HttpGet(Async)`, Secrets/API-Keys, gefälschte `rbxassetid://` | `0` Code-Treffer | **PASS** |
| **Bekannte Kommentar-Zeile** | `AudioConfig.luau` Doc-Kommentar erklärt das Format `"rbxassetid://123456789"` (kein ausführbarer Code; alle 24 `AssetId = nil`) | Dokumentiert | **OK** |

---

## 2. Während Phase 6 gefundener & sofort behobener Bug

Während der Ausführung der neuen `v2.2.0-rc1` Testsuite (`V22-009`) wurde ein **echter Laufzeitfehler vor Release abgefangen**:
- **Fund:** `src/server/init.server.luau` (`RequestServerHealth`-Handler) und `src/client/Controllers/DevDiagnosticsController.luau` riefen ursprünglich `Remotes.GetEvent(...)` auf; `Remotes.luau` exportiert jedoch `Remotes.GetServerEvent(...)` (Server) bzw. `Remotes.WaitForClientEvent(...)` (Client).
- **Behebung:** Beide Stellen sofort auf die echten exportierten Methoden umgestellt und mit `V22-009` + vollem `737/737 PASS` verifiziert.

---

## 3. Server-Autorität & Anti-Cheat-Architektur (`SecurityService.luau`)

- **Zero-Trust-Eingaben:** Jeder `RemoteEvent`-Handler läuft über `bindRemote()` → `SecurityService.CheckRateLimit(userId, action)` → `Sanitizer.Expect*` (Typ, Bereich, Länge, Enum-Whitelist) → Distanz-/Besitzprüfung.
- **Konfigurierte Token-Buckets (Auszug inkl. `v2.2.0-rc1`):**
  - `RequestServerHealth`: `4` Burst / `0.5/s` + strikte `ServerHealthService.IsAuthorizedDeveloper(player)`-Prüfung!
  - `PartyAction`: `6` Burst / `1.0/s` (nur Whitelist: `create`, `join`, `leave`, `prep_travel`).
  - `SocialPing`: `4` Burst / `0.35/s` + `6 s` Per-Sender-Cooldown (nur 5 sichere Preset-Enums!).
  - `RestartTutorial`: `2` Burst / `0.1/s` · `ClaimMilestone`: `6` Burst / `1.5/s`.
- **Proportionale Durchsetzung (`GetEnforcementTier`) — KEIN 1-Signal-Auto-Ban!**

| Strike-Summe | Stufe | Aktion | Begründung |
|---:|---|---|---|
| `0` | `NONE` | Normalbetrieb | Keine Auffälligkeit |
| `1 – 2` | `LOG_ONLY` | Nur Audit-Log | Lag, Paketverlust oder UI-Doppelklick niemals bestrafen |
| `3 – 5` | `SOFT_THROTTLE` | Sanfte Drosselung | Reduziert Auto-Farm-/Spam-Gewinn ohne Fehlkick |
| `6 – 11` | `TEMP_COOLDOWN` | Erweiterter Cooldown + Warnung | Wiederholte Anomalie unter Beobachtung |
| `>= 12` | `SESSION_KICK` | Temporärer Session-Kick (Rejoin erlaubt!) | Schutz der Mitspieler; **kein** automatischer Permaban |

---

## 4. Transaktions-, Duplikations- & Raid-Sicherheit

1. **Kreatur-UID-Ledger (`SecurityService.RegisterCreatureUid`):** Global eindeutige UID pro Kreatur verhindert Item-Duplizierung.
2. **Economy-Transaktions-Ledger (`EconomyLedgerService`):**
   - Eindeutige `txId` + bounded Dedup-Cache (`1.024` IDs) blockiert Replay- & Doppelbuchungen.
   - Blockiert `NaN`, `+Inf`, `-Inf`, `<= 0`, Überziehungen (`current < amount`) und Überschreiten von `MAX_CURRENCY_BALANCE = 1.000.000.000.000` (`1T`).
   - Ring-Buffer auf `500` Einträge begrenzt (kein unbegrenztes RAM-Wachstum).
3. **Atomare Raid-Locks (`RaidService`):**
   - `vaultLocks[victimUserId]` verhindert gleichzeitiges doppeltes Ausrauben desselben Tresors (`V22-053`).
   - `echoLocks[creatureUid]` verhindert gleichzeitiges doppeltes Kopieren desselben Sockels (`V22-062`).
   - Disconnect, Tod, Timeout und Dome-Schild geben `100 %` der Beute zurück (`VaultEnergy` + Overflow sicher in `Energy`).
4. **Deterministische Event-Rewards (`EventService`):**
   - `ComputeDeterministicEventInstanceId(eventId, unix, bucketSec)` + `TryClaimEventRewardSlot(instanceId, uid)` verhindern doppelte Event-Belohnungen.

---

## 5. Datenschutz, Jugendschutz & Monetarisierungs-Compliance

- **Kein unmoderierter Custom-Chat:** `SocialService.SendPresetPing` akzeptiert ausschließlich `wave`, `gg`, `help_boss`, `visit_base`, `nice_creature`. Freitext wird serverseitig abgelehnt (`V22-100`).
- **Keine unnötige PII:** Keine E-Mails, IPs, Klarnamen oder externe Tracker; nur numerische Roblox-`UserId`s im flüchtigen RAM + GDPR `AddUserId` & `ErasePlayerDataRTBF(userId)` in `DataService`.
- **Dev-Diagnose-Schutz (`ServerHealthService`):** Normale Spieler erhalten bei `RequestServerHealth` **keinerlei Daten** (`IsAuthorizedDeveloper == false` + Strike `+1`). Keine Secrets, Tokens oder Quittungen im Snapshot.
- **Faire Monetarisierung:** `HAS_PAID_RANDOM_ITEMS == false` (keine Lootboxen / Glücksspiel), alle `14` Produkt-IDs stehen ehrlich auf `0` (keine erfundenen IDs, 100 % F2P-Spielstärke).

---

## 6. Externe Plugin-Warnung (Studio)

Wie bereits im Studio-Test von `v2.0.0-rc4` bestätigt, stammte früherer Output-Spam von einem lokal installierten externen Studio-Plugin (`5654704133` — nicht Teil dieses Repos!). Installiere **keine** zufälligen oder unverifizierten Roblox-Studio-Plugins.
