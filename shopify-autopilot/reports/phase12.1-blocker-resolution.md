# Phase 12.1 — Blocker Resolution (Queue #17 / #19 / #21)

Stand 2026-12-06. **Keine erfundenen Werte. Tasks bleiben BLOCKED, bis echte Connector-Daten vorliegen — jeder Task hat jetzt einen klaren nächsten Schritt.**

---

## #17 — sa-winning-product-research — Produktvalidierung — **BLOCKED**

- **Blocker:** Kein TikTok-/Ads-Research-Connector verbunden.
- **Was fehlt:** Native TikTok-Markt-/Trenddaten; Meta-Ads-Benchmark.
- **Verfügbare Alternative:** Öffentliche Web-Recherche (WebSearch/Exa) kann Marktinteresse & Konkurrenz **teilweise** abdecken — ohne TikTok-native Signale.
- **Nächster Schritt:**
  1. User verbindet TikTok-/Meta-Connector (claude.ai-Connectoren) **ODER**
  2. Freigabe, Produktvalidierung über öffentliche Web-Recherche (Nachfrage/Konkurrenz für „MagSafe Powerbank CH") als PARTIAL-Beleg durchzuführen.
- **DoD-Status:** offen (Nachfrage/Sättigung noch nicht belegt).

---

## #19 — sa-pricing — Lieferanten CJ/DSers Preise + Versand CH/EU — **BLOCKED**

- **Blocker:** Kein CJ-/DSers-/AliExpress-Connector verbunden.
- **Bekannte (historische) Daten im Repo:** EK **19.32 CHF** (5000 mAh) / **20.97 CHF** (10000 mAh) aus früheren DSers-Daten. **Kein Live-Zugriff** zur Verifikation/Aktualisierung.
- **Versand CH/EU:** **UNKNOWN** — ohne Lieferanten-Connector nicht verifizierbar. EU-Daten getrennt zu behandeln (nicht vermischen).
- **Nächster Schritt:** User verbindet CJ **und/oder** DSers; danach EK + Versand CH (und separat EU) live auslesen und Vergleichstabelle erstellen.
- **DoD-Status:** offen (Live-Vergleichstabelle fehlt).

---

## #21 — sa-finance — Echte Marge nach Lieferantendaten — **PARTIAL (rechenbar bis auf Versand/Ads)**

Berechnung mit **belegten** Werten (VK aus Shopify, EK aus historischen DSers-Daten, Shopify-Gebühr als transparente Annahme). **Versand & Werbung = separat/UNKNOWN.**

| Variante  | VK (CHF) | EK (CHF) | Zahlungsgebühr¹ | DB vor Versand/Ads | DB-%   |
| --------- | -------- | -------- | --------------- | ------------------ | ------ |
| 5000 mAh  | 44.90    | 19.32    | 1.60            | **23.98**          | 53.4 % |
| 10000 mAh | 54.90    | 20.97    | 1.89            | **32.04**          | 58.4 % |

¹ Annahme Shopify-Zahlungsgebühr ≈ 2,9 % + 0,30 CHF (plan-/länderabhängig — als Annahme gekennzeichnet, nicht als Fakt).

**Noch offen für echte Netto-Marge (nicht erfunden):**

- **Versandkosten CH** (aus #19, UNKNOWN) — mindern DB direkt.
- **Werbekosten/CAC** (aus #17/Meta, UNKNOWN) — separat.
- **MwSt CH 8,1 %** ist im Bruttopreis enthalten und durchlaufend (abzuführen) — kein Margenbestandteil, aber bei Netto-Betrachtung zu berücksichtigen.

- **Nächster Schritt:** Sobald #19 echte Versandkosten liefert → Netto-Marge finalisieren = DB vor Versand/Ads − Versand − anteilige Ads.
- **DoD-Status:** Teil-erfüllt (DB mit Quelle vorhanden); Netto-Marge erst nach Versanddaten final.

---

## Zusammenfassung

| Task | Agent                       | Status  | Nächster Schritt (konkret)                                |
| ---- | --------------------------- | ------- | --------------------------------------------------------- |
| #17  | sa-winning-product-research | BLOCKED | TikTok/Meta verbinden **oder** Freigabe für Web-Recherche |
| #19  | sa-pricing                  | BLOCKED | CJ/DSers verbinden → EK+Versand CH/EU live                |
| #21  | sa-finance                  | PARTIAL | DB berechnet; Netto-Marge nach #19-Versanddaten           |

**Kein Task auf DONE gesetzt — DoD nicht erfüllt (keine simulierten Erfolge).**
