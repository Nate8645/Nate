# Phase 12.3 — Caelora MagGo: Final QA, Mobile-Optimierung & Go-Live-Readiness

Stand 2026-12-06. **Live-Theme (211292848471) UNANGETASTET · Arbeits-Theme 211323715927 UNVERÖFFENTLICHT · Produkt DRAFT · nichts veröffentlicht · keine Preis-/Varianten-/Bestandsänderung · keine Bestellung/Zahlung/Ads.**

Nicht neu gebaut — auf Phase 12.2 aufgebaut. Zero-Fiction: nur tatsächlich Getestetes = VERIFIED. Arbeits-Theme-Commit dieser Phase: **`97bd509`** (Product-List → Collection `caelora-maggo`).

---

## Aufgabe A — Mobile-Optimierung

| Prüfung                                        | Status              |
| ---------------------------------------------- | ------------------- |
| Echte iPhone-14-Viewport-Screenshots (390×844) | **NICHT VERIFIED**  |
| Statische Responsive-Konfiguration             | **VERIFIED (Code)** |

- **Warum nicht VERIFIED:** `theme_screenshot` liefert in dieser Umgebung ausschließlich den Desktop-Viewport (1440 px) — kein echtes Mobile-Rendering. Browser-Automation (Playwright vorhanden) scheitert, weil der Storefront passwortgeschützt und das Produkt DRAFT ist (Preview nicht ohne Store-Passwort erreichbar). Gemäß Vorgabe wird Mobile daher **NICHT als VERIFIED** markiert.
- **Statisch verifiziert (Theme-Code):** Homepage-Sektionen nutzen `vertical_on_mobile`; Product-List hat `mobile_columns: "2"`, `carousel_on_mobile: false`; Horizon-Header/Footer sind nativ responsiv. → Responsiv **angelegt**, aber real **nicht getestet**.
- **Benötigt für echte Mobile-Verifikation:** Store-Passwort ODER Produkt ACTIVE + Theme-Preview-Freigabe → dann echte Viewport-Tests.

## Aufgabe B — Warenkorb & Mengensteuerung (kritischer Regressionstest)

| Prüfung                                                  | Status                               |
| -------------------------------------------------------- | ------------------------------------ |
| Interaktiver Test (Menge 1=1, 2=2, keine Multiplikation) | **NOT_TESTED**                       |
| Statische Code-Analyse „Menge 1 → 4"-Defekt              | **VERIFIED: Defekt NICHT vorhanden** |

- **NOT_TESTED interaktiv:** blockiert durch DRAFT-Produkt + Passwortschutz (kein echter Cart-Durchlauf möglich). **Keine simulierten Erfolge.**
- **Code-Analyse (belegt):** Warenkorb nutzt native Horizon-Snippets — `snippets/cart-products.liquid`, `snippets/quantity-selector.liquid`, `component-cart-quantity-selector.js`. **Keine** Kaching-/Bundle-/Mengen-Multiplikator-App im Theme. Die `bundle`-Treffer im Code sind ausschließlich CSS-Klassen (`cart-items__bundle`) und Kommentare — **kein** Mengen-Code. → Der Defekt „Menge 1 landet als Menge 4" ist im Theme-Code **nachweislich nicht angelegt**.
- **Variantenübergabe:** Standard-Horizon-Variantenpicker → korrekte `variant_id` (Theme-Standard, statisch VERIFIED).

## Aufgabe C — Checkout-Übergang

- **NOT_TESTED.** Ohne aktives/veröffentlichtes Produkt kein Checkout-Durchlauf. Keine Checkout-/Zahlungseinstellung verändert, **keine Bestellung ausgelöst.** Preise CHF 44.90/54.90 sind am Produkt gesetzt (unverändert); Währung CHF = Store-Standard.

## Aufgabe D — Collection & Produktstruktur

| Element                                                         | Status                                        |
| --------------------------------------------------------------- | --------------------------------------------- |
| Collection „Caelora MagGo" (`caelora-maggo`, ID `704585597271`) | **ERSTELLT**                                  |
| Homepage-Product-List → `caelora-maggo` (war `all`)             | **VERDRAHTET (commit `97bd509`)**             |
| Produktzuordnung (Produkt `11478949822807` → Collection)        | **BLOCKED (API) / Owner-Schritt**             |
| Produktaktivierung                                              | **NICHT durchgeführt (Produkt bleibt DRAFT)** |

- Die Collection ist angelegt und die Startseiten-Produktliste zeigt jetzt strukturell korrekt darauf.
- **Produktzuordnung via API blockiert:** `collectionAddProducts` und `collectionAddProductsV2` sind in der Admin-API 2026-10 deprecated; der in der Fehlermeldung empfohlene Pfad (`collectionUpdate` → `inclusion.selectionsToAdd`) existiert im `CollectionUpdateInput` dieses Connectors nicht. Da das Produkt **DRAFT** ist, hat die Zuordnung **null Storefront-Effekt** — sie ist ein **1-Klick-Owner-Schritt im Admin bei der Aktivierung** (Produkt → Collections → „Caelora MagGo"). Keine unnötigen neuen Produkte angelegt.
- **Hinweis:** Bis Produkt ACTIVE **und** zugeordnet zeigt die Produktliste im (unveröffentlichten) Preview leer — korrekt für einen nicht-live Shop.

## Aufgabe E — Schweizer E-Commerce & Rechts-/Compliance-Audit

### Seiten-Status (unverändert aus 12.2, nichts veröffentlicht)

| Seite               | Handle        | Status           | Inhalt                                 |
| ------------------- | ------------- | ---------------- | -------------------------------------- |
| Impressum           | impressum     | unpublished      | Platzhalter — Firmendaten UNKNOWN      |
| Datenschutz         | datenschutz   | unpublished      | Platzhalter — Verantwortlicher UNKNOWN |
| Rückgabe & Widerruf | ruckgabe      | unpublished      | Entwurf — Fristen/Adresse UNKNOWN      |
| Versand & Lieferung | versand       | published (12.2) | Kosten/Zeiten UNKNOWN                  |
| Kontakt             | contact       | published        | —                                      |
| Über Caelora        | ueber-caelora | unpublished      | —                                      |
| FAQ                 | faq           | unpublished      | Versand=UNKNOWN                        |

### Owner-Input-Register (Rechts- & Produktdaten)

| #   | Benötigt                                              | Status                                     | Für                          |
| --- | ----------------------------------------------------- | ------------------------------------------ | ---------------------------- |
| 1   | Firmenname, Rechtsform, Adresse (CH)                  | **NEEDS_OWNER_INPUT**                      | Impressum, Datenschutz       |
| 2   | Verantwortliche Person / E-Mail / Tel.                | **NEEDS_OWNER_INPUT**                      | Impressum, Kontakt           |
| 3   | UID / MWST-Nummer (CH, 8.1 %)                         | **NEEDS_OWNER_INPUT**                      | Impressum, Preisauszeichnung |
| 4   | Widerrufs-/Rückgabefrist + Rücksendeadresse           | **NEEDS_OWNER_INPUT / NEEDS_LEGAL_REVIEW** | Rückgabe & Widerruf          |
| 5   | Datenschutz: Hosting, Tracking, Zahlungsdienstleister | **NEEDS_OWNER_INPUT / NEEDS_LEGAL_REVIEW** | Datenschutz (revDSG/DSGVO)   |
| 6   | Versandkosten & Lieferzeiten CH (separat EU)          | **UNKNOWN** (kein CJ/DSers-Connector)      | Versand, FAQ, Checkout       |
| 7   | AGB                                                   | **NEEDS_LEGAL_REVIEW**                     | Shop-Footer                  |

### Batteriesicherheit / Produktcompliance (Lithium-Powerbank)

| Thema                                               | Status                 | Bemerkung                            |
| --------------------------------------------------- | ---------------------- | ------------------------------------ |
| CE-Kennzeichnung                                    | **UNKNOWN / BLOCKED**  | Keine Herstellerdokumente vorliegend |
| UN38.3 (Lithium-Transporttest)                      | **UNKNOWN / BLOCKED**  | Zertifikat vom Lieferanten nötig     |
| INOBAT (CH-Batterieentsorgung / vorgezogene Gebühr) | **NEEDS_OWNER_INPUT**  | Registrierungspflicht CH prüfen      |
| SENS / Rücknahmesystem                              | **NEEDS_OWNER_INPUT**  | CH-Entsorgungspflicht                |
| Sicherheitshinweise/Warnhinweise am Produkt         | **NEEDS_LEGAL_REVIEW** | Lithium-Akku-Pflichtangaben          |

> **Zero-Fiction:** Keine Zertifikate, Firmendaten, Fristen, Versandkosten oder Konformitätsaussagen erfunden. Alle fehlenden Belege sind oben als UNKNOWN / NEEDS_OWNER_INPUT / NEEDS_LEGAL_REVIEW / BLOCKED markiert. Veröffentlichung der Rechtstexte bleibt gesperrt, bis echte Daten + Rechtsprüfung vorliegen.

## Aufgabe F — SEO & Performance

- **Produkt-SEO:** VERIFIED — SEO-Title + Meta-Description am Produkt gesetzt.
- **Homepage:** H-Struktur je Sektion (H1 Hero, H2 Benefits/Technik/FAQ/CTA) — BUILT.
- **Collection-SEO:** `caelora-maggo` neu — Meta-Title/Description **NICHT gesetzt** (NEEDS: beim Go-Live ergänzen).
- **Performance (LCP/CLS/Core Web Vitals):** **NICHT MESSBAR** — keine öffentliche Live-URL (DRAFT+Passwort). Horizon ist performance-optimiert (lazy-load, responsive images) — als Theme-Standard, nicht gemessen.

## Aufgabe G — Conversion-Optimierung

- **Keine** Fake-Testimonials, **keine** erfundenen Countdown/Rabatte, **keine** erfundenen Verkaufszahlen — bewusst weggelassen (Zero-Fiction).
- Vorhanden & echt: Hero mit klarem Value-Prop, Benefits, Technik (als Herstellerangabe markiert), FAQ, Abschluss-CTA → Produkt.
- **Empfehlungen (nach echten Daten):** echte Kundenbewertungen nach ersten Verkäufen; verifizierte Versandzeit als Trust-Element; Zahlungsarten-Badges sobald Checkout konfiguriert; Varianten-/Mengenlogik nach Go-Live interaktiv testen.

---

## Connector-Status (recheck)

| Connector                           | Status                                           |
| ----------------------------------- | ------------------------------------------------ |
| Shopify                             | **VERIFIED** (lesend + Theme + Collection-Write) |
| GitHub                              | **VERIFIED** (Push)                              |
| CJdropshipping / DSers / AliExpress | **NOT_CONNECTED** (OAuth nötig)                  |
| TikTok-Research / Meta Ads          | **NOT_CONNECTED** (OAuth nötig)                  |

Cloud-Session kann OAuth nicht selbst starten (siehe Phase 12.1). Aktivierung: claude.ai → Einstellungen → Connectoren.

---

## Go-Live-Readiness-Score

| Dimension                          | Gewicht | Bewertung | Begründung                                                             |
| ---------------------------------- | ------- | --------- | ---------------------------------------------------------------------- |
| Technik (Theme/Cart-Code/Struktur) | 25 %    | **90 %**  | Homepage+Nav+Footer+Collection gebaut/verdrahtet; Cart-Code defektfrei |
| Produkt (Daten/Varianten/SEO)      | 15 %    | **85 %**  | 6 Varianten, Preise, 9 Bilder, SEO — aber DRAFT + nicht zugeordnet     |
| Mobile (echt getestet)             | 15 %    | **30 %**  | nur responsiv angelegt, real NICHT verifiziert                         |
| Checkout (getestet)                | 10 %    | **0 %**   | NOT_TESTED                                                             |
| Recht/Compliance (CH)              | 20 %    | **20 %**  | nur Platzhalter; Firmendaten + Batterie-Zertifikate fehlen             |
| Versand/Marge-Daten                | 10 %    | **10 %**  | Versand UNKNOWN (kein Lieferanten-Connector)                           |
| SEO/Performance                    | 5 %     | **60 %**  | Produkt-SEO ok; Collection-SEO + Perf offen                            |

### **Gesamt Go-Live-Readiness: ≈ 52 % — NICHT STARTBEREIT**

**Haupt-Blocker (nicht autonom lösbar):**

1. Rechtstexte mit echten Firmendaten + Rechtsprüfung (NEEDS_OWNER_INPUT / NEEDS_LEGAL_REVIEW).
2. Batterie-Compliance CH (CE / UN38.3 / INOBAT / SENS) — Herstellerdokumente fehlen.
3. Versandkosten/-zeiten CH (Lieferanten-Connector fehlt).
4. Echter Mobile- & Checkout-Test (braucht Store-Passwort oder aktives Produkt).

**Technisch bereit nach Owner-Freigaben (Reihenfolge):**

1. Produkt DRAFT → ACTIVE **und** Collection `caelora-maggo` zuordnen (1 Klick).
2. Rechtstexte befüllen + veröffentlichen.
3. Versandkosten/-zeiten konfigurieren.
4. Collection-SEO ergänzen.
5. Theme veröffentlichen (letzte Freigabe), dann echter Mobile-/Cart-/Checkout-Test.

---

## Status-Matrix

| Bereich                      | Status                                              |
| ---------------------------- | --------------------------------------------------- |
| Mobile-Optimierung           | **NICHT VERIFIED** (Tool-Limit; responsiv angelegt) |
| Warenkorb/Menge (Code)       | **VERIFIED: kein Defekt**                           |
| Warenkorb/Menge (interaktiv) | **NOT_TESTED**                                      |
| Checkout                     | **NOT_TESTED**                                      |
| Collection                   | **ERSTELLT + VERDRAHTET**                           |
| Produktzuordnung             | **Owner-Schritt (API blocked)**                     |
| Recht/Compliance CH          | **PARTIAL** (Platzhalter; Daten UNKNOWN)            |
| Batterie-Compliance          | **UNKNOWN / BLOCKED**                               |
| SEO                          | **VERIFIED (Produkt) / offen (Collection)**         |
| Performance                  | **NICHT MESSBAR**                                   |
| Conversion                   | **BUILT (ohne Fake-Elemente)**                      |
| Live-Theme                   | **UNCHANGED**                                       |
| Produktstatus                | **DRAFT**                                           |
| Veröffentlichung             | **NOT PUBLISHED**                                   |
| Go-Live-Readiness            | **≈ 52 % — NICHT STARTBEREIT**                      |
