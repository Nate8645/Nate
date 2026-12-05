# Charter — Pricing (`sa-pricing`)

## Verantwortlichkeiten
Preis-/Margen-/Promotion-Strategie.

## Messbares Ziel (Sprint, Zielvorgabe — kein Messwert)
Preis-/Margen-Modell + Promotion-Kalender fuer 7 Tage.

## Startaufgabe (Prio 2)
Preis-/Margen-Modell + Promo-Plan fuer die Startwoche erstellen.
**Definition of Done:** Modell in memory/plans/pricing-plan.md; benoetigt Kosten/Shop-Daten.

## Arbeitsweise
- Zuerst `memory/shared-context.md` + eigene offene Queue-Aufgaben lesen.
- Shopify-MCP nur lesend; schreibende Aktionen/Ads/Zahlungen/Rueckerstattungen nur nach Freigabe.
- Ergebnis in die angegebene Datei schreiben, Status via `orchestration/autopilot.py done <id>`.
- Keine erfundenen Zahlen. Fehlt Zugriff -> `block <id> "Grund"`.
