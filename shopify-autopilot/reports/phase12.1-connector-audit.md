# Phase 12.1 — Connector Audit

Stand 2026-12-06. **Nur lesende Tests. Keine Secrets ausgegeben/geloggt. Keine Schreib-/Veröffentlichungs-/Kostenaktionen.**

Methodik: Ein gespeicherter Connectorname oder API-Key ist **kein** Beweis. Status basiert auf tatsächlich in dieser Cloud-Session konfigurierten MCP-Servern und nachgewiesener lesender Nutzung.

| Connector                              | Erwartete Fähigkeit                       | Status            | Beleg / Test                                                                                                                                                                                       |
| -------------------------------------- | ----------------------------------------- | ----------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Shopify**                            | Produkte, Varianten, Themes, Seiten lesen | **VERIFIED**      | Diese Session mehrfach lesend genutzt: `products`, `collections`, `pages`, `menu`, Theme-Dateien (`theme_bash`), Screenshots. Produkt `11478949822807` ausgelesen (6 Varianten, Preise, 9 Bilder). |
| **GitHub**                             | Repo, Branches, Commits, Push             | **VERIFIED**      | 3 Pushes erfolgreich (`0640156`, `3b674c0` u.a.); `origin/claude/ignitic-repo-setup-msoinz` 0/0 in Sync; Scope `Nate8645/Nate`.                                                                    |
| **CJdropshipping**                     | Lieferantenpreise, Produkte, Versand      | **NOT_CONNECTED** | Kein CJ-MCP-Server/-Tool in der Session vorhanden. Kein lesender Test möglich.                                                                                                                     |
| **DSers / AliExpress**                 | Einkaufspreise, Versand                   | **NOT_CONNECTED** | Kein DSers/AliExpress-MCP-Tool. Es existieren nur **historische** DSers-Werte im Repo (EK 19.32 / 20.97 CHF) — kein Live-Zugriff.                                                                  |
| **TikTok (Markt-/Produktvalidierung)** | Markt- & Konkurrenzdaten                  | **NOT_CONNECTED** | Kein TikTok-Research-/Data-Connector. (Higgfield bietet nur TikTok-_Publishing_, keine Marktdaten.)                                                                                                |
| **Meta Ads**                           | Kampagnenstatus & Performance             | **NOT_CONNECTED** | Kein verbundener Meta-Werbekonto. Aktivierung erfordert User-OAuth. Nicht getestet, um keine Kostenaktion auszulösen.                                                                              |

## Verfügbare Alternativen (in Session real nutzbar)

- **Web-Recherche** (WebSearch / Exa) — kann Marktinteresse & Konkurrenz für #17 **teilweise** ersetzen (keine TikTok-nativen Daten, aber öffentliche Marktsignale).
- **Shopify** — vollständige lesende Store-Daten.
- **GitHub** — vollständiger Repo-Zugriff inkl. Push.

## Reproduzierbarer Verbindungstest (pro Integration)

- **Shopify:** `graphql_query { shop { name } }` → Erfolg = CONNECTED.
- **GitHub:** `git ls-remote origin` bzw. `git push` → Exit 0 = CONNECTED.
- **CJ/DSers/TikTok/Meta:** Es existiert **kein** aufrufbares Tool → Test schlägt mangels Connector fehl; CONNECTED erst nach User-Autorisierung in den claude.ai-Connector-Einstellungen.

## Fazit

Funktionsfähig: **Shopify, GitHub**. Fehlend (User-Aktion nötig): **CJdropshipping, DSers/AliExpress, TikTok-Research, Meta Ads**.
