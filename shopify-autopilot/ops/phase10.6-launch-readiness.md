# Phase 10.6 — Caelora MagGo: Launch-Readiness-Bericht

Stand 2026-12-05. Hauptprodukt **Caelora MagGo** (Powerbank, ID 11478949822807, Status DRAFT, 6 Varianten).
**Nichts veröffentlicht, keine Bestellung, keine Ads/Ausgaben, keine kostenpflichtigen Dienste, keine anderen Produkte verändert, keine erfundenen Daten.**

Orchestrierung: CEO koordiniert; nur real ausführbare Agenten-Aufgaben erledigt (keine unnötigen Schleifen, kostenbewusst). Nicht ausführbares ehrlich als BLOCKED markiert.

## 1. DSers Auto-Pricing-Schutz  — PARTIAL (nur du ausführbar)
Risiko: DSers kann beim Sync unsere manuellen VK (44.90/54.90) überschreiben.
**Nicht aus dieser Session steuerbar (kein DSers-Tool).** Anleitung für dich in DSers:
- DSers → **Setting → Pricing Rule**: entweder deaktivieren ODER so setzen, dass Mapping den Verkaufspreis nicht zurückschreibt.
- Pro Produkt im Mapping: **„Push to Shopify" für Preis deaktivieren** / „Override existing price" AUS.
- Danach einmal Testsync beobachten, ob 44.90/54.90 erhalten bleiben.
→ Bis bestätigt: **Preise könnten bei Sync überschrieben werden.**

## 2. Versandkosten & Lieferzeit CH (6 Varianten) — BLOCKED
Keine DSers-/Lieferanten-API in der Session → **echte Versandkosten & Lieferzeit = UNKNOWN**. Nicht erfunden.
Methode (du): DSers-Produkt → Versandmethode nach CH wählen (z. B. AliExpress Standard/CnE) → Kosten + Lieferzeitfenster je Variante ablesen und hier eintragen.
| Variante | Versand CH (CHF) | Lieferzeit |
|---|---|---|
| 5000mAh ×3 Farben | UNKNOWN | UNKNOWN |
| 10000mAh ×3 Farben | UNKNOWN | UNKNOWN |

## 3. Tatsächliche Nettomarge — PARTIAL
Mit echten Daten berechenbar **bis vor Versand**; Netto nach Versand erst nach Punkt 2.
| Variante | VK | Einkauf | Gebühr* | DB vor Versand | Marge% | nach Versand |
|---|---|---|---|---|---|---|
| 5000mAh | 44.90 | 19.32 | 1.60 | 23.98 | 53.4% | UNKNOWN |
| 10000mAh | 54.90 | 20.97 | 1.89 | 32.04 | 58.4% | UNKNOWN |
\* Gebühr-Annahme 2.9%+0.30 CHF (CH-Satz nicht verifiziert).

## 4. Produktseite Mobile & Desktop — PARTIAL (Inhalt LIVE, Theme-Layout offen)
LIVE in Shopify: sauberer Caelora-Titel, strukturierte Beschreibung (Highlights + „Technische Daten (Herstellerangabe)"), SEO, 9 echte Produktbilder, verständliche Varianten (Farbe × Kapazität).
Checkliste (Theme, erst bei Live/Freigabe umsetzbar — kein Theme-Push jetzt):
- Galerie zuerst, sticky „In den Warenkorb" mobil
- Varianten-Default = 10000mAh (höhere Marge), Farbe als Swatch
- Trust-Row (Zahlung/Versand/Rückgabe) — Werte erst wenn bekannt
- Komprimierte Bilder, LCP < 2.5 s

## 5. Kompatibilität / Specs / Zertifikate — PARTIAL
Herstellerangaben vorhanden & in PDP übernommen: PD20W, 15W magnetisch, USB-C+Lightning, Alu, LED, ~170 g, MagSafe iPhone 12–16, CE/RoHS/UL.
⚠️ **Zertifikate (CE/RoHS/UL) sind Herstellerangaben, NICHT unabhängig verifiziert** → in Texten nur als „laut Hersteller". Für CH/EU-Verkauf: CE-Konformität/Doku beim Lieferanten anfordern (du).

## 6. Homepage & Navigation — PARTIAL (Konzept LIVE, Theme offen)
Homepage-Struktur (siehe storefront/caelora-homepage-pdp.md) auf Powerbank anpassbar:
- Hero: „Nie wieder leerer Akku — magnetisch aufklicken & laden."
- Navigation (Entwurf): Shop · MagGo Powerbank · Über Caelora · Support/FAQ · Versand & Rückgabe
- Kollektion „Powerbanks" anlegen (erst auf Freigabe; aktuell nicht erstellt, um nichts zu veröffentlichen).

## 7. Bundle- & Upsell-Strategie Powerbank — LIVE (Konzept)
- **Bundle P1 „Power Duo":** 2× MagGo (z. B. 5000+10000) — Reise/Partner.
- **Bundle P2 „Ready to Go":** MagGo 10000 + USB-C-Kabel/Zubehör* (*Zubehör UNKNOWN bis Sortiment).
- **Upsell PDP:** 5000mAh → 10000mAh („+mehr Akku für CHF 10").
- **Cross-Sell:** Farbvarianten, Aurora-Projektor (Marken-Cross-Sell).
- Mengenrabatt „2. Powerbank −15%" nur auf Freigabe. Keine erfundenen Rabatte.

## 8. TikTok/Instagram mit echten Produktvideos — PARTIAL
- **Echtes Material vorhanden:** 9 Produktbilder (Shopify-CDN). Nutzbar für Foto-Reels/Slideshows.
- **Echte Bewegtvideos:** liegen nicht vor; KI-Videoerzeugung ist kostenpflichtig → **nicht genutzt (BLOCKED bis echtes Footage/Freigabe)**.
- Content-Hooks (kein Fake-Engagement, keine erfundenen Zahlen):
  1. „POV: dein Handy stirbt um 15% — und du klickst DAS drauf."
  2. „Magnetisch, kabellos, passt in die Hosentasche."
  3. „LED zeigt genau, wie viel Saft noch da ist."
  4. „Laden während du scrollst — ohne Kabel."
  5. „Das Reise-Gadget, das 2027 überall auftaucht."
- Plan: TikTok 1–2×/Tag (Foto-Slideshows bis Footage da), IG Reels 4–6/Woche.

## 9. Meta-Ads — PARTIAL (vorbereitet, NICHT aktiviert)
Struktur (CBO, Ziel Kauf): AdSet Breit CH · Interesse „Phone Accessories/Tech-Gadgets" · Interesse „Reisen/Pendler" · (Lookalike später).
Creatives aus echten Bildern; Copy-Entwürfe vorhanden. **Kein Budget, nicht aktiviert.** Pflicht vor Start: Pixel/CAPI, Rechtstexte live, echte Versand-/Lieferdaten, Ziel-ROAS aus Netto-Marge.

## 10. Checkout & Kundenservice — PARTIAL
- **Checkout:** Produkt DRAFT → im Live-Shop noch nicht kaufbar (gewollt). Kein Test-Checkout durchgeführt (keine Bestellungen erlaubt). Vor Live prüfen (du): Zahlungsanbieter aktiv, CH-Versandzone + Rate, Steuern, Rechtstexte.
- **Kundenservice:** Workflows/Auto-Reply/FAQ aus ops/caelora-customer-service.md gelten; Versand-/Lieferzeit-FAQ erst mit echten Daten (Punkt 2) füllbar.

## LIVE / PARTIAL / BLOCKED — Gesamt
- **LIVE:** Produkt-Branding/SEO/Preise/Beschreibung; Bundle-/Upsell-Konzept; Content-Hooks; Meta-Struktur; dieser Bericht.
- **PARTIAL:** Netto-Marge (vor Versand real, nach Versand offen); PDP/Homepage (Inhalt ja, Theme-Layout offen); Specs/Zertifikate (Herstellerangabe, nicht verifiziert); TikTok/IG (Fotos ja, Video offen); Checkout/Support (Checkliste, nicht live getestet).
- **BLOCKED:** DSers Versandkosten+Lieferzeit; DSers Auto-Pricing-Schutz (nur du in DSers); unabhängige Zertifikatsprüfung; verifizierte CH-Zahlungsgebühr; echtes Produkt-Videofootage.

## Nächste Entscheidungen (du)
1. DSers Auto-Pricing abschalten/fixieren (Preisschutz).
2. DSers-Versandkosten+Lieferzeit je Variante liefern → Netto-Marge + FAQ.
3. CE/Konformitätsdoku beim Lieferanten anfordern.
4. Freigabe: Kollektion/Theme/Live-Schaltung.
5. Echtes Videofootage oder Freigabe für Foto-Slideshow-Content.
