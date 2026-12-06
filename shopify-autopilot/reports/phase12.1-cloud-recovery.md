# Phase 12.1 — Cloud Recovery & Routine-Diagnose

Stand 2026-12-06. **Zero-Fiction. Keine simulierten Erfolge. Keine Veröffentlichung, keine Kosten.**

## Hauptfrage: Warum hat die Cloud-/Scheduled-Session keinen Zugriff auf externe Integrationen?

**Diagnose (belegt):**
Die Cloud-Session hat **nur die Connectoren, die im claude.ai-Workspace autorisiert sind**. In dieser Session sind das **Shopify** und **GitHub** (beide VERIFIED). Die für den Autopilot nötigen Dropshipping-/Marketing-Integrationen (**CJdropshipping, DSers/AliExpress, TikTok-Research, Meta Ads**) sind **nicht als Connectoren verbunden** → es existieren schlicht **keine aufrufbaren Tools** dafür.

**Das ist kein Code-Bug.** Es gibt nichts im Repository zu „reparieren", das diese Verbindungen herstellt. Diese Connectoren können **ausschließlich durch eine Nutzeraktion** (OAuth-Autorisierung in den claude.ai-Connector-Einstellungen) aktiviert werden — eine Cloud-Session kann den OAuth-Flow nicht selbst starten.

## Untersuchte Punkte

| Bereich                        | Befund                                                                                                                                             |
| ------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| Scheduled-Task-Konfiguration   | Orchestrierung lokal via `orchestration/autopilot.py` + `queue.json`; kein serverseitiger Scheduled-Task vorhanden, der externe Connectoren trüge. |
| Verfügbare Connectoren (Cloud) | Shopify ✅, GitHub ✅; CJ/DSers/TikTok/Meta ❌ (nicht verbunden).                                                                                  |
| Session-Sources                | GitHub `Nate8645/Nate` berechtigt; Shopify-Store verbunden.                                                                                        |
| Agent-Berechtigungen           | Lokale `sa-*`-Rollen sind Repo-Artefakte, keine externen Auth-Träger.                                                                              |
| MCP-Konfiguration              | Mehrere MCP-Server verbunden; CJ/DSers/TikTok-Research/Meta nicht darunter.                                                                        |
| Authentifizierungsstatus       | Shopify + GitHub authentifiziert; übrige Integrationen nicht.                                                                                      |
| Fehlerprotokolle               | `orchestration/messages.log` vorhanden; Blocker-Grund der Tasks = fehlende Connectoren (konsistent).                                               |
| Repository-Berechtigungen      | Push VERIFIED (0/0, kein 403).                                                                                                                     |

## Was tatsächlich repariert/erledigt wurde

1. Repo + Branch verifiziert, Push bestätigt (kein 403).
2. Connectoren einzeln auditiert (siehe `phase12.1-connector-audit.md`).
3. Ursache des „fehlenden Zugriffs" eindeutig diagnostiziert: fehlende **verbundene Connectoren**, kein Code-Defekt.
4. Reproduzierbare Verbindungstests je Integration dokumentiert.
5. Blockierte Tasks mit konkretem nächsten Schritt versehen (siehe `phase12.1-blocker-resolution.md`).
6. Veraltetes Launch-Package auf Caelora MagGo aktualisiert.

## Fehlende Nutzeraktionen (BLOCKED — nur per User lösbar)

1. **CJdropshipping** verbinden (falls als claude.ai-Connector verfügbar) → Lieferantenpreise/Versand.
2. **DSers/AliExpress** verbinden → Einkaufspreise/Versand.
3. **TikTok**-Research-Datenquelle verbinden → Produkt-/Marktvalidierung.
4. **Meta Ads** verbinden (OAuth) → Kampagnen-Read (kein Budget).

Aktivierungspfad generell: **claude.ai → Einstellungen → Connectoren** autorisieren; danach stehen die Tools in der nächsten Session zur Verfügung. Diese Session kann den OAuth-Flow nicht selbst auslösen.

## Reproduzierbarer Cloud-Routinetest

`python3 orchestration/autopilot.py status` zeigt den Queue-Zustand; Shopify-/GitHub-Tests siehe Connector-Audit. Externe Connectoren erst nach Autorisierung testbar.
