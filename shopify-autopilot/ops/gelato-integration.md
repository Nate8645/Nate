# Fauna Atelier — Gelato-Integration (Phase 9, Vorbereitung)

Stand 2026-12-05. **Nichts veröffentlicht, keine Bestellung ausgelöst, kein kostenpflichtiger Dienst aktiviert, keine Produkte/Preise verändert.** Die 5 Entwürfe bleiben unangetastet.

## 1. Offizielle Gelato↔Shopify-Integration (recherchiert)

- Gelato-App im Shopify App Store: **„Gelato: Print on Demand"**, Installation **kostenlos**. Quelle: [App-Listing](https://apps.shopify.com/gelato-print-on-demand), [Gelato-Support](https://support.gelato.com/en/articles/8996407).
- **Free-Plan**: $0/Monat, unbegrenzt Produkte, keine Lager-/Setup-Kosten, „pay only when you get an order". (Gelato+ optional ~$23.99/Mt – **nicht** benötigt, nicht aktivieren.) Quelle: [Gelato Shopify-Kampagne](https://www.gelato.com/campaign/shopify).
- Nach dem Verbinden legt Gelato automatisch **App-Versandprofile** an (Shopify → Einstellungen → Versand → App-Versandprofile).

### Zwei mögliche Wege

- **A) App-Weg (Standard, empfohlen):** Du installierst die App und verbindest dein Gelato-Konto per OAuth im Shopify-Admin. **Das kann ich nicht klicken** (kein OAuth aus dieser Session). Produkt-Mapping/Mockups laufen dann im Gelato-Editor.
- **B) API-Weg (für echte Kosten/Margen jetzt):** Mit einem **Gelato-API-Key** kann ich den Katalog, Druckbereiche und **echte CH-Preise** (Produktion) sowie Versandkosten abfragen und die Margen exakt berechnen — ohne etwas zu verändern.

## 2. API-Fakten (recherchiert)

- Key-Erstellung: **Gelato Dashboard → Developer → API Keys**. Quelle: [developers.gelato.com](https://developers.gelato.com/docs/).
- Auth: Header **`X-API-KEY`** bei jedem Call. Key **nie** öffentlich teilen.
- Hosts: Katalog + **Preise/Stock** `product.gelatoapis.com`, Versand `shipment.gelatoapis.com`, Bestellungen `order.gelatoapis.com`, E-Commerce-Produkte/Templates `ecommerce.gelatoapis.com`.
- Preise lokalisierbar: `GET https://product.gelatoapis.com/v3/products/{productUid}/prices?country=CH&currency=CHF`. Quelle: [Prices-Doku](https://developers.gelato.com/docs/products/prices/).

## 3. Mapping-Vorschlag: 5 Entwürfe → Gelato-Katalog

| Shopify-Entwurf   | Gelato-Produktfamilie                                                    | Varianten-Mapping                  | Druckbereich (Standard)      |
| ----------------- | ------------------------------------------------------------------------ | ---------------------------------- | ---------------------------- |
| T-Shirt (CHF 39)  | Classic Unisex Crewneck T-Shirt (z. B. Gildan 64000 / Bella+Canvas 3001) | Grösse S–XXL → Gelato-Size-UIDs    | Front A4/A3, 300 dpi         |
| Hoodie (CHF 69)   | Unisex Premium Pullover Hoodie (z. B. Gildan 18500)                      | Grösse S–XXL                       | Front A4/A3, 300 dpi         |
| Poster (25/35/49) | Premium Matte/Semi-Gloss Poster                                          | Format A4/A3/A2 → Poster-Size-UIDs | Vollfläche, randlos, 300 dpi |
| Tasse (CHF 27)    | White Glossy Mug 330 ml / 11oz                                           | 1 Variante                         | Wrap-Around / Front, 300 dpi |
| Socken (CHF 32)   | ⚠️ **Katalog prüfen**                                                    | —                                  | —                            |

> ⚠️ **Offener Punkt Socken:** Gelato-Socken sind üblicherweise **sublimationsbedruckt**, nicht _gestrickt_. Mein Produkttext sagt aktuell „eingestrickt". Falls Gelato kein Strick-Motiv bietet, muss der Text auf „bedruckt" geändert werden — **das mache ich nur nach deiner Freigabe** (Produktänderung). Alternativ Socken aus dem Sortiment nehmen.

## 4. Echte Kosten & Margen — Status

Detaillierte CH-Preise sind **nicht öffentlich** gelistet ([Recherche bestätigt](https://www.gelato.com/print-on-demand/switzerland)); sie kommen aus der API/dem Konto. **Keine Schätzungen mehr ausgeben** — Tabelle wird nach API-Zugriff mit echten Werten gefüllt:

| Produkt   | VK (CHF) | Produktion (CH)                                       | Versand (CH) | DB    | Marge |
| --------- | -------- | ----------------------------------------------------- | ------------ | ----- | ----- |
| T-Shirt   | 39.00    | _API ausstehend_ (Basis ~€9.78 exkl. MwSt öffentlich) | _API_        | _API_ | _API_ |
| Hoodie    | 69.00    | _API ausstehend_                                      | _API_        | _API_ | _API_ |
| Poster A3 | 35.00    | _API ausstehend_                                      | _API_        | _API_ | _API_ |
| Tasse     | 27.00    | _API ausstehend_                                      | _API_        | _API_ | _API_ |
| Socken    | 32.00    | _API ausstehend_                                      | _API_        | _API_ | _API_ |

Methode steht: pro `productUid` → `/prices?country=CH&currency=CHF` (Produktion) + `shipment`-Quote (Versand CH) → DB = VK − Produktion − Versand − Zahlungsgebühr (~2.9%+0.30).

## 5. Mockups & Produktbilder

- **Realistische Mockups** entstehen im Gelato-Editor/über die API aus **Template + Artwork**. Das Artwork ist das **Haustierfoto des Kunden** (pro Bestellung) → für die Storefront werden **Beispiel-Mockups** mit Muster-Motiv erzeugt.
- Ich **fake keine Produktfotos** und nutze **keine kostenpflichtige Bild-KI** ohne Freigabe.
- **Produktbilder der Entwürfe aktualisiere ich erst nach deiner Freigabe** (= Produktänderung).

## 6. Was nur du tun kannst

1. **Kostenloses Gelato-Konto** anlegen (gelato.com).
2. Entweder **App installieren** (Weg A) **oder** im Dashboard **API-Key erzeugen** (Weg B) und über die sichere Anfrage eintragen (siehe Chat).
3. Danach: ich ziehe echte Kosten/Margen (Weg B) bzw. begleite das Mapping (Weg A).

## 7. Testergebnisse (dieser Durchlauf)

- Integrationsweg verifiziert (App kostenlos, Free-Plan deckt Verbindung). ✓
- API-Preis-/Auth-Mechanik verifiziert (X-API-KEY, CH/CHF-Lokalisierung). ✓
- Kein Gelato-Zugriff in Session → **Live-Kostenabruf blockiert bis API-Key vorliegt.** ✗ (erwartet)
- Keine Shopify-Änderung durchgeführt. ✓
