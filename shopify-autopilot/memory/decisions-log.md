# Decisions & Event Log

> Chronologisch. Entscheidungen, Freigaben, Fehler, Wiederherstellungen.
> Jede Zeile mit Datum (YYYY-MM-DD).

- 2026-12-04 | SETUP | Plugin shopify-autopilot angelegt, 15 Agenten importiert (Quelle: msitarzewski/agency-agents, MIT).
- 2026-12-04 | PHASE4 | Shopify-MCP-Verifizierung: BLOCKED — Connector abgemeldet ("needs you to sign in again"). Lesender Testaufruf store_info nicht moeglich. Nutzer muss Shopify-Connector in den claude.ai Connector-Einstellungen neu autorisieren; danach store_info/graphql_query (lesend) erneut testen.
- 2026-12-04 | SETUP | Merchant-Skills importiert (Quelle: Shopify/claude-for-commerce-examples, Apache-2.0). Plugin in nate-marketplace registriert.
