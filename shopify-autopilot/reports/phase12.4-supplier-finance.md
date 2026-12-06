# Phase 12.4 — Lieferanten & Finanzen

Stand 2026-12-06. Zero-Fiction: keine erfundenen Lieferantenpreise/Versandkosten. Preise unverändert.

## Connector-Status (live geprüft)
| Connector | Status |
| --------- | ------ |
| Shopify | VERIFIED (read + Theme/Collection-write) |
| GitHub | VERIFIED |
| CJdropshipping / DSers / AliExpress | **NOT AVAILABLE** — nicht als Connector vorhanden/verbunden; OAuth nicht aus der Session startbar |
| TikTok Research / Meta Ads | **NOT_CONNECTED** |

→ Echte Lieferanten-Live-Daten (EK, Versand CH/EU, Lieferzeit, Verfügbarkeit, Bewertungen, Rückgabebedingungen) **nicht abrufbar**. Keine erfundenen Werte.

## Finanz-Rechnung (mit markierten Annahmen)
VK = verifiziert in Shopify. EK = **historisch** (frühere DSers-Daten, **nicht live verifiziert**). Zahlungsgebühr = Annahme ≈ 2,9 % + 0,30 CHF.

| Variante | VK | EK (hist., unverifiziert) | Zahlungsgebühr¹ | DB vor Versand/Ads | DB-% |
| -------- | -- | ------------------------- | --------------- | ------------------ | ---- |
| 5000 mAh | 44.90 | 19.32 | 1.60 | **23.98** | 53.4 % |
| 10000 mAh | 54.90 | 20.97 | 1.89 | **32.04** | 58.4 % |

**Noch offen für Netto-Marge (nicht erfunden):** Versandkosten CH (UNKNOWN), Werbekosten/CAC (UNKNOWN), Retourenreserve (UNKNOWN), MwSt CH 8,1 % (durchlaufend). → **Netto-Marge NICHT finalisierbar** ohne Lieferanten-/Versanddaten.

## Nächste Schritte
1. CJ/DSers verbinden → EK + Versand CH (separat EU) + Lieferzeit live.
2. Versandtarife im Shop konfigurieren (Owner).
3. Danach Netto-Marge = DB − Versand − anteilige Ads − Retourenreserve.
