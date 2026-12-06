# Phase 11 — Caelora MagGo: Store-Build-Spezifikation (umsetzungsreif)

Stand 2026-12-06. Ziel: vollständiger Premium-Shop für Caelora MagGo im **duplizierten, unveröffentlichten Horizon-Theme**.
**Nichts veröffentlichen, keine Bestellungen, keine Ads, keine kostenpflichtigen Dienste, keine erfundenen Versand-/Review-Daten. Live-Theme & Fauna-Entwürfe unberührt.**

## Bestandsanalyse (Theme Horizon, live, READ-ONLY geprüft)
- Architektur: Section/Block-JSON (Shopify Horizon). Templates: index, product, collection, cart, page, page.contact, blog, article, search, list-collections, 404, password.
- Homepage index.json: generischer Hero („Browse our latest products"/„Shop all") → ersetzen.
- product.json: `product-information` (Media-Gallery grid, Disclosures) → für MagGo nutzbar.
- 43 Sections, 95 Blocks verfügbar (ausreichend, keine App nötig).
- Fauna-Produkte = Shopify-Produkte (DRAFT), nicht Theme-Inhalt → unberührt.

## Design-System (Store Designer)
- Stil: minimalistisch, premium, hell, Apple-inspiriert, eigenständig.
- Farben: Weiß #FFFFFF (BG), Silber/Grau #C9CDD2 & #6E7378 (Sekundär/Text), Tiefschwarz #0B0B0C (Text/Headlines), 1 dezenter Akzent Caelora-Türkis #27E0B0 (sparsam, nur CTA/Highlights).
- Typo: große, luftige Headlines (Space Grotesk/Inter), viel Weißraum, klare Rasterbilder.
- Keine billigen Dropshipping-Elemente (keine Fake-Countdown, keine Fake-Reviews, keine grellen Störer).

## HOMEPAGE (Sections, in Reihenfolge)
1. **Hero** — Bild (echtes Produktbild), H1 „Energie, die magnetisch anhaftet." · Sub „Die Caelora MagGo lädt dein iPhone kabellos – einfach aufklicken." · CTA „MagGo entdecken" → PDP.
2. **Benefit-Trio** — Magnetisch & kabellos · LED-Ladestandanzeige · Ultraflaches Alu-Design.
3. **Produkt-Showcase** — große Bildstrecke (echte 9 Bilder), Kurztext.
4. **Varianten-Übersicht** — Farben Grey/Green/Purple · Kapazität 5.000 / 10.000 mAh · Preise 44.90 / 54.90 CHF.
5. **Technik-Block** — PD20W, 15W magnetisch, USB-C+Lightning, ~170 g (Herstellerangabe).
6. **Vertrauen** — ehrliche Elemente: „Sichere Zahlung", „14 Tage Rückgabe", „Schweizer Shop" — KEINE erfundenen Bewertungen/Kundenstimmen.
7. **FAQ** (Auszug, siehe unten) → Link zur FAQ-Seite.
8. **CTA-Band** — „Nie wieder leerer Akku unterwegs." + Button.
9. **Footer** (siehe unten).

## PRODUKTSEITE (product-information)
- Bildergalerie: alle 9 echten Bilder, Zoom an.
- Optionen: Farbe (Grey/Green/Purple) + Kapazität (5000/10000mAh); Default 10000mAh.
- Preis klar je Variante (44.90 / 54.90 CHF); kein Fake-Vergleichspreis.
- Beschreibung (bereits in Shopify gepflegt): Highlights + „Technische Daten (Herstellerangabe)".
- Kompatibilität: „MagSafe-fähige iPhones (Serie 12–16); MagSafe-kompatible Hülle nötig" (Herstellerangabe).
- Lieferinformationen: **UNKNOWN markiert** bis echte DSers-Versanddaten vorliegen.
- Disclosures: Versand/Rückgabe/Garantie (Platzhalter mit UNKNOWN wo nötig).
- Mobile Sticky Add-to-Cart: aktivieren, falls Horizon-Setting vorhanden.

## WEITERE SEITEN
- **Navigation (Header):** Shop · MagGo · Über Caelora · FAQ · Kontakt.
- **Footer:** Spalten — Shop (MagGo), Info (Über, FAQ, Kontakt, Versand & Rückgabe), Rechtliches (Impressum/AGB/Datenschutz/Widerruf = **müssen mit echten Firmendaten gefüllt werden, UNKNOWN**), Zahlungsicons.
- **Über-uns (page):** Marke Caelora – Premium-Ambiente & smartes Zubehör; ehrliche Gründungsstory ohne erfundene Fakten (Firmensitz/Jahr = UNKNOWN bis Daten).
- **Kontakt (page.contact):** Formular + Support-Hinweis (E-Mail UNKNOWN bis Postfach steht).
- **FAQ-Seite:** siehe unten.
- **Versandinfo-Seite:** Tabelle mit UNKNOWN für Kosten/Lieferzeit bis DSers-Daten.
- **Warenkorb (cart.json):** klares Layout, Trust-Row, Weiter-zum-Checkout CTA.

## FAQ (echt/ehrlich)
- Ist die MagGo mit meinem iPhone kompatibel? → MagSafe-fähige iPhones 12–16, MagSafe-Hülle nötig (Herstellerangabe).
- Wie lade ich kabellos? → Taste drücken, Powerbank magnetisch anlegen.
- Wie viel Kapazität brauche ich? → 5.000 mAh kompakt / 10.000 mAh mehr Laufzeit.
- Versandzeit? → **UNKNOWN** bis verifizierte Daten (keine Erfindung).
- Rückgabe? → 14 Tage (Rechtstext muss final gesetzt werden).

## Rechtstexte / fehlende Daten (nicht erfinden)
Impressum, AGB, Datenschutz, Widerruf, Firmensitz, Support-E-Mail, Versandkosten/Lieferzeit = **UNKNOWN** → vom Inhaber zu liefern, bevor Live.

## Umsetzungsschritte im Theme (sobald Kopie da)
1. Theme-Liste neu abfragen → unveröffentlichte Kopie identifizieren.
2. config/settings_data.json: Farbpalette/Schriften auf Caelora.
3. templates/index.json: Hero + Sections 2–9 aufbauen (echte Bilder/Texte).
4. templates/product.json: Galerie/Optionen/Disclosures/Sticky-CTA.
5. Menüs (Navigation) + Footer-Blöcke.
6. Seiten page/page.contact + FAQ/Versand (als Produkt-/Seiteninhalte).
7. theme_commit (NICHT publish). Screenshots Desktop+Mobile.
8. QC-Checkliste abarbeiten, Report.

## Sicherheit
Kein Publish, keine Bestellung/Zahlung/Ads/kostenpflichtige Dienste; Live-Theme & Fauna-Entwürfe unberührt; keine erfundenen Versand-/Review-Daten.
