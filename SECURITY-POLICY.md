# SECURITY POLICY — STEAL & SURVIVE 2027 (`v3.0.0-rc1`)

**Gültig für:** `Nate8645/Nate` · **Verantwortlich:** Security Engineer (#16), Anti-Cheat Engineer (#17), Compliance Specialist (#55)

## 1. Kernprinzipien (Zero-Trust)
- **Server-Autorität:** Client sendet ausschließlich Absichten (z. B. *„Möchte Kreatur aufheben“*). Sämtliche Validierungen (Distanz, Cooldown, Besitz, Kontostand, Quittungen, Locks) laufen auf dem Server.
- **Keine geheimen Daten im Repo:** Niemals API-Keys, Roblox-Cookies (`.ROBLOSECURITY`), Open-Cloud-Tokens, Passwörter oder private E-Mail-Adressen committen.
- **Keine dynamische Code-Ausführung:** Verbot von `loadstring()`, `getfenv()`, `setfenv()`, unsicherem numerischem `require(assetId)` und fremden unauditierten Plugins *(bekanntes externes Plugin `5654704133` bleibt deaktiviert)*.
- **Keine unautorisierten HTTP-Aufrufe:** `HttpService` wird ausschließlich für JSON/GUID genutzt — keine externen Tracking- oder Dritt-API-Server.
- **Kein öffentlicher Admin-Remote:** `LiveOpsService`-Admin-Allowlist ist im Quellcode leer; es existieren keine geheimen Backdoor-Befehle.

## 2. Spieler-Datenschutz & Kinderschutz (Roblox Standards Nov. 2026)
- **Zero-PII:** Keine Sammlung von Klarnamen, E-Mail, Alter, Adresse, Telefonnummern oder IPs.
- **GDPR / Right-to-be-Forgotten:** `rawProfile:AddUserId(userId)` + `DataService.ErasePlayerDataRTBF(userId)` implementiert.
- **Keine In-Game-Fremdlinks:** Null Discord-/TikTok-/YouTube-/Telegram-URLs im Spiel. Offizielle Social Links gehören **ausschließlich** auf die Roblox-Detailseite (von Roblox automatisch `16+` age-gated).
- **Sicherer Chat & Preset-Pings:** Nur offizieller `TextChatService` + feste altersgerechte Preset-Pings (`wave`, `gg`, `help_boss`, `visit_base`, `nice_creature`).
- **Einwilligung bei Captures & Invites:** `CaptureAndInviteController.luau` startet niemals automatische Screenshots oder Einladungen.

## 3. Verpflichtende Sicherheitsprüfungen vor jedem Release
1. `bash scripts/run-tests.sh` (inkl. `static-security-audit.py` über `src/`, `Vendor/` **und** eingebettete `.rbxlx`-XML-Scripts).
2. `0` Errors & `0` Warnings — Security hat **Veto-Recht**.
3. Manuelle Prüfung jeder Änderung an `MonetizationService.luau`, `DataService.luau`, `RaidService.luau`, `SecurityService.luau` und `LiveOpsService.luau`.

## 4. Schwachstellen melden
Private Sicherheitsmeldungen direkt an den Repository-Owner über **GitHub Security Advisories** *(keine öffentlichen Exploit-Anleitungen vor Behebung!)*. Reaktion nach `INCIDENT-RESPONSE.md`.
