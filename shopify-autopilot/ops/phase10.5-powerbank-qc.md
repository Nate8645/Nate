# Phase 10.5 — Caelora Powerbank: Optimierung & QC-Bericht

Stand 2026-12-05. Shop `wp63jj-qa.myshopify.com` (Währung **CHF**).
**Nichts veröffentlicht, keine Bestellung, keine Lieferantenkäufe, keine Ads, keine kostenpflichtigen Dienste. Fauna-Entwürfe unangetastet. Nur das importierte Powerbank-Produkt geändert.**

## 1. Erkanntes Produkt (keine Dubletten)
- **Caelora MagGo – Magnetische Wireless-Powerbank für MagSafe iPhone**
  - Product-ID `gid://shopify/Product/11478949822807`
  - Vorher: Titel „10000mAh Alloy Macsafe Powerbank…", Vendor „Mein Shop", Status **ACTIVE**
  - 9 Produktbilder (via DSers importiert, in Shopify-CDN), 6 Varianten
  - Optionen: Color (Grey/Green/Purple) × Battery Capacity (5000mAh/10000mAh)

## 2. Technische Daten (Herstellerangabe, aus Importbeschreibung)
PD20W bidirektional · 15W magnetisch kabellos · USB-C + Lightning-Eingang · Alu-Gehäuse · LED-Display · ~170 g · Maße 104×68×9 mm (5000) / ×15 mm (10000) · MagSafe iPhone 12–16 · CE/RoHS/UL (Herstellerangabe).

## 3. Preis-/Margenanalyse (echte Daten aus DSers-Import)

| Variante | Einkauf (DSers, CHF) | Alt-VK (CHF) | Alt-Vergleichspreis | Neu-VK (CHF) | Shopify-Gebühr* | **DB vor Versand** | Marge % | Versand | DB nach Versand |
| -------- | -------------------- | ------------ | ------------------- | ------------ | --------------- | ------------------ | ------- | ------- | --------------- |
| 5000mAh (Grey/Green/Purple) | 19.32 | 19.32 | 19.32 (=Einkauf, falsch) | **44.90** | 1.60 | **23.98** | 53.4 % | **UNKNOWN** | UNKNOWN |
| 10000mAh (Grey/Green/Purple) | 20.97 | 20.97 | 20.97 (=Einkauf, falsch) | **54.90** | 1.89 | **32.04** | 58.4 % | **UNKNOWN** | UNKNOWN |

\* Gebühr-Annahme: 2.9 % + CHF 0.30 (Standard-PSP-Annahme, als Annahme markiert; echter CH-Satz nicht verifiziert).

### Kritischer Importbefund
DSers hatte **Einkaufspreis = Verkaufspreis = Vergleichspreis** gesetzt → vorher **0 Marge** und ein **falscher „Vergleichspreis"** (in Wahrheit der Einkaufspreis).

### Preisentscheidung
- Markup ~2.3× (5000mAh) bzw. ~2.6× (10000mAh) auf den Einkaufspreis → attraktiv, nicht überzogen.
- **Vergleichspreis entfernt** (auf null), statt einen Fantasie-UVP zu erfinden.
- **Geschätzte vs. tatsächliche Marge:** DB **vor Versand** ist mit echten Daten berechnet (tatsächlich). DB **nach Versand = UNKNOWN**, da DSers-Versandkosten nicht in Shopify vorliegen.
- **Währungshinweis:** `unitCost` ist in Shop-Währung (CHF) gespeichert. Ob DSers von USD umgerechnet hat, ist **UNKNOWN**; bei ~Parität bleibt die Marge jedenfalls gesund.

## 4. Durchgeführte Änderungen (Shopify)
- Titel → „Caelora MagGo – Magnetische Wireless-Powerbank für MagSafe iPhone"
- Beschreibung → saubere Caelora-Verkaufstexte + „Technische Daten (Herstellerangabe)"; keine unbelegten Speed-/Kompatibilitätsversprechen
- Vendor „Mein Shop" → **Caelora**; productType → „Powerbank"; Tags → Caelora/Powerbank/MagSafe/…
- SEO-Titel + Meta-Description gesetzt
- Varianten-Preise: 5000mAh 44.90 / 10000mAh 54.90; compareAtPrice → null
- **Status ACTIVE → DRAFT** (Sicherheit: „nichts veröffentlichen")
- Einkaufspreise (unitCost) **unverändert** gelassen

## 5. DSers↔Shopify-Sync
- Import erfolgt: 1 Produkt, 6 Varianten, 9 Bilder, unitCost gesetzt. **Keine Dubletten** (nur dieses eine Powerbank-Produkt vorhanden).
- Lieferantenzuordnung lebt in DSers; aus der Session **nicht** einsehbar (kein DSers-Tool) → als UNKNOWN markiert.
- **Hinweis:** Künftige DSers-Preis-Pushes könnten manuelle VK überschreiben → in DSers Auto-Pricing prüfen (nicht aus Session steuerbar).

## 6. LIVE / PARTIAL / BLOCKED
- **LIVE (erledigt & verifiziert):** Branding, Beschreibung, SEO, Verkaufspreise, Vergleichspreis-Bereinigung, Status=DRAFT. DB vor Versand real berechnet.
- **PARTIAL:** Gesamtmarge (Versandkosten fehlen → nur „vor Versand" belastbar); Gebührensatz als Annahme.
- **BLOCKED:** Echte Versandkosten/Lieferzeit + Lieferantenzuordnung (kein DSers-Zugriff in Session); verifizierte CH-Zahlungsgebühr.

## 7. Noch benötigte Entscheidungen
1. DSers-Versandkosten (CH) liefern → dann exakte Netto-Marge.
2. DSers Auto-Pricing so einstellen, dass es die Caelora-VK nicht überschreibt.
3. Freigabe, Produkt live zu schalten (aktuell bewusst DRAFT).
