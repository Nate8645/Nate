# Decisions & Event Log

> Chronologisch. Entscheidungen, Freigaben, Fehler, Wiederherstellungen.
> Jede Zeile mit Datum (YYYY-MM-DD).

- 2026-12-04 | SETUP | Plugin shopify-autopilot angelegt, 15 Agenten importiert (Quelle: msitarzewski/agency-agents, MIT).
- 2026-12-04 | PHASE4 | Shopify-MCP-Verifizierung: BLOCKED — Connector abgemeldet ("needs you to sign in again"). Lesender Testaufruf store_info nicht moeglich. Nutzer muss Shopify-Connector in den claude.ai Connector-Einstellungen neu autorisieren; danach store_info/graphql_query (lesend) erneut testen.
- 2026-12-04 | SETUP | Merchant-Skills importiert (Quelle: Shopify/claude-for-commerce-examples, Apache-2.0). Plugin in nate-marketplace registriert.
- 2026-12-05 | PHASE5 | Orchestrierung (persistente Queue, Agentenkommunikation, Checkpoints, Recovery) implementiert und per CLI real getestet (seed/claim/msg/block/done/checkpoint/recover). 15 Rollen-Charters + Seed-Aufgaben angelegt.
- 2026-12-05 | PHASE5 | Shopify-Re-Auth weiterhin noetig: Shop-Inventar (#2) BLOCKED. Live-Shop-Analyse wartet auf Lesezugriff. Keine Shop-Daten erfunden.
- 2026-12-05 | PHASE5 | 7-Tage-Umsatzplan (Framework) + Infra/MCP-Recherche abgelegt. Empfehlung 24/7: Claude Code Scheduled Task im bestehenden Abo ruft /autopilot; Zustand im Git. LLM-Token-Nutzung ist nicht gratis.
