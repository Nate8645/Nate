# Caelora — Preisstrategie & Margenmodell (Phase 10.4)

Stand 2026-12-05. **Keine erfundenen Einkaufspreise oder Margen. Fehlende Lieferantenkosten = UNKNOWN.**

## Verkaufspreise (strategisch festgelegt)
| Artikel | VK (CHF) |
| ------- | -------- |
| Projektor Standard | 39.90 |
| Projektor Premium | 49.90 |
| Bundle A Cozy Night | 44.90 |
| Bundle B Ultimate Ambience | 64.90 |
| Bundle C Gift Edition | 59.90 |

## Margenmodell (Formel — Werte offen)
`DB = VK − Einkauf(CJ) − Versand(CH) − Zahlungsgebuehr(~2.9% + 0.30) − ggf. MwSt/Zoll`

| Position | Wert |
| -------- | ---- |
| Einkaufspreis (CJ) | **UNKNOWN** (kein CJ-Zugriff) |
| Versand nach CH | **UNKNOWN** |
| Lieferzeit | **UNKNOWN** |
| Zahlungsgebuehr | ~2.9% + CHF 0.30 (PSP-Annahme, als Annahme markiert) |
| Deckungsbeitrag | **nicht berechenbar bis Einkauf/Versand vorliegen** |

## Richtwert zur Validierung (NICHT als Fakt verwenden)
Branchenueblich im Impuls-Dropshipping: VK ca. 2.5–3.5x Landed Cost. Daraus **zulaessiger** Landed Cost bei VK 39.90 ca. CHF 11–16 — **Hypothese zur Pruefung**, kein Ist-Wert.

## Naechste Schritte (blockiert)
1. CJ-Produkt als DRAFT importieren → `unitCost`/Varianten/Versand via Shopify lesbar.
2. Dann echte DB/Marge je Variante & Bundle berechnen und Tabelle fuellen.
3. Break-even-CAC und Ziel-ROAS erst nach echten Margen ableiten.
