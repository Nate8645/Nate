# SECURITY.md — Sicherheitsrichtlinie (`v2.2.0-rc1`)

> Den vollständigen Audit-Bericht findest du in **[`SECURITY-AUDIT.md`](SECURITY-AUDIT.md)**.

## Sicherheits-Kurzstatus (`v2.2.0-rc1`, 2026-12-05)
- **Statischer Code-Scan:** `62` First-Party- + `10` Vendor-`.luau`-Dateien → **`0` Errors, `0` Warnings** (`scripts/static-security-audit.py`).
- **Verpackter XML-Scan (`.rbxlx`):** `72` eingebettete Skripte → **`0` Errors** (`--audit-rbxlx`).
- **Verbotene Konstrukte:** `0` `loadstring`, `0` `getfenv`/`setfenv`, `0` numerische `require(id)`, `0` `InsertService`/`LoadAsset`, `0` `HttpGet`, `0` hardcoded Secrets, `0` gefälschte `rbxassetid://`-IDs.
- **Vendor-Transparenz:** `ProfileStore` (Apache-2.0) und `RbxUtil` (MIT) sind **ausdrücklich in den Security-Scan eingeschlossen**.
- **Anti-Cheat:** Proportionale Stufen (`NONE` → `LOG_ONLY` → `SOFT_THROTTLE` → `TEMP_COOLDOWN` → `SESSION_KICK` ab `12` Strikes) — **niemals automatischer Permaban auf Basis eines einzelnen Signals**.
- **Datenschutz & Jugendschutz:** Kein unmoderierter Custom-Chat (nur 5 sichere Preset-Pings), keine unnötige PII, GDPR `AddUserId` & `ErasePlayerDataRTBF`, creator-/studio-gesperrte Dev-Diagnose (`F8`).
- **Faire Monetarisierung:** `HAS_PAID_RANDOM_ITEMS == false`, alle `14` Produkt-IDs auf `0`, **100 % F2P**.

## Sicherheitslücke melden
Bitte eröffne ein Issue oder melde Funde direkt dem Repository-Eigentümer (`Nate8645/Nate`) — teile **niemals** Tokens, Passwörter oder API-Keys öffentlich in Issues oder Commits.
