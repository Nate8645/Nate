---
name: shopify-integration
description: Verbindet das Shopify-Autopilot-Team mit dem Shopify-MCP-Connector. Nutze diese Skill fuer jeden Zugriff auf Shop-Daten (Katalog, Bestellungen, Kunden, Analytics) und fuer die Vorbereitung schreibender Aktionen. Lesend by default; schreibende Aktionen nur nach Freigabe.
---

# Shopify-Integration (MCP)

## Verbindung pruefen (immer zuerst, lesend)
- `mcp__Shopify__store_info` — bestaetigt die verbundene Store-Identitaet.
- `mcp__Shopify__graphql_schema` / `mcp__Shopify__graphql_query` — gezielte Lese-Abfragen
  (Produkte, Collections, Bestellungen, Kunden, Analytics). Vor jeder Query ggf. Schema pruefen.

## Lese-Beispiele (sicher)
- Katalog: `graphql_query` auf `products(first: N){ nodes{ title handle priceRangeV2 } }`
- Bestellungen (aggregiert): Umsatz/Anzahl je Zeitraum.
- Nie IDs raten — immer per Query/Search aufloesen.

## Schreibende Aktionen (NUR nach Freigabe)
`graphql_mutation` und schreibende Built-in-Tools (Produkt anlegen/aendern, Preis, Bestand,
Theme, Bestellung, Rueckerstattung) sind **gesperrt**, bis der Nutzer ausdruecklich zustimmt.
Vorgehen: Mutation vollstaendig vorbereiten -> dem Nutzer Zusammenfassung + exakte Felder
zeigen -> auf "ja" warten -> erst dann ausfuehren -> Ergebnis in decisions-log.md protokollieren.

## Harte Verbote ohne Freigabe
Werbeausgaben, Zahlungen, Rueckerstattungen, Loeschungen, Massen-Updates.

## Fallback
Ist der Shopify-MCP nicht verbunden, melde das ehrlich und nenne dem Nutzer den Weg
(claude.ai Connector-Einstellungen). Keine Shop-Daten erfinden.
