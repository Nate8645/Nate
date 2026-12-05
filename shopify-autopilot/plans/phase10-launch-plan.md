# Phase 10 — 7-Tage-Launchplan & 15-Agenten-Zuordnung

**Gesperrt bis Freigabe:** Werbeausgaben · Zahlungen · Rückerstattungen · kostenpflichtige Abos · Shop-Veröffentlichung · Live-Produktänderungen · Bestellungen/Lieferantenkäufe. Neue Produkte nur als **Entwürfe**. Fauna-Atelier-Daten bleiben gesichert (nicht gelöscht).

## 7-Tage-Plan (Verantwortliche = sa-* Agenten; überprüfbare Ergebnisse)
| Tag | Fokus | Owner(s) | Überprüfbares Ergebnis |
|---|---|---|---|
| 1 | Produktrecherche & Entscheidung | sa-product-research, sa-winning-product-research, sa-competitor-intelligence, sa-ceo | `research/phase10-product-research.md` (erledigt) |
| 2 | Lieferant & Wirtschaftlichkeit validieren | sa-pricing, sa-quality-control, sa-finance | Lieferanten-Vergleich + echte Marge (braucht Account/Connector) |
| 3 | Marke & Shop aufbauen | sa-store-designer, sa-shopify-manager | Markenidentität + Logo + Startseite-Entwurf; Hauptprodukt als DRAFT |
| 4 | Produktseiten & Checkout | sa-conversion-optimization, sa-seo, sa-shopify-manager | PDP + Bundles/Upsells (Entwurf), Checkout-Audit, SEO-Map |
| 5 | TikTok/Instagram-Content | sa-tiktok, sa-marketing | 30 Ideen, 10 Skripte, Hooks, Kalender, Hashtags, Reels-Adaption |
| 6 | Marketing-Tests vorbereiten | sa-meta-ads | Zielgruppen/Creatives/Texte/Kampagnenstruktur/Testbudget (0 Spend) |
| 7 | Launch nach Freigabe | sa-ceo | Freigabe-Paket; erst nach „veröffentlichen" live |

## 15-Agenten-Zuordnung (konkrete Aufgabe · DoD · KPI)
1. **sa-ceo** — Orchestrierung, QC, Konsolidierung, Freigabe-Paket.
2. **sa-product-research** — Longlist 50 + Shortlist-Scoring (✓).
3. **sa-winning-product-research** — Live-Nachfrage/Sättigung validieren (TikTok/Ads) → bis Tool/Account **BLOCKED**.
4. **sa-competitor-intelligence** — 5 Wettbewerber-Shops + Ad-Angles + Preisbänder.
5. **sa-pricing** — Lieferantenpreise/Versand CH+EU (CJ/AliExpress/DSers).
6. **sa-quality-control** — Qualität/Retouren/Lieferantenratings; QC aller Deliverables.
7. **sa-finance** — echte Marge nach Lieferantendaten; Break-even/CAC-Rahmen.
8. **sa-store-designer** — Markenidentität, Logo, Startseite, Mobile-First.
9. **sa-shopify-manager** — Produkt/Bundles als Entwürfe, Automatisierung prüfen.
10. **sa-conversion-optimization** — PDP, Upsells, Trust, Warenkorb, Checkout.
11. **sa-seo** — Keyword-Map, Meta, strukturierte Daten.
12. **sa-tiktok** — 30 Ideen, 10 Skripte, 3-Sek-Hooks, UGC-Konzepte, Kalender, Hashtags.
13. **sa-marketing** — Instagram-Reels-Adaption, organischer Wachstumsplan.
14. **sa-meta-ads** — Zielgruppen, Creatives, Texte, Kampagnenstruktur, Testbudget+Skalierung (Vorbereitung, **kein** Spend).
15. **sa-customer-support** — Support-Workflows, FAQ, Kundenbenachrichtigungen.

## Automatisierung (nur kompatibel/frei; Vorbereitung)
Produktimport & Order-Sync via Lieferanten-App (CJ/DSers) → nach Lieferantenwahl. Fulfillment-Tracking, Bestands-/Preisüberwachung, Umsatz-/Gewinnbericht via Shopify Admin API (MCP) + `orchestration/autopilot.py` (persistente Queue, Checkpoints, Recovery) + GitHub (Persistenz) + Scheduled Tasks (⚠️ Connector-Limit dokumentiert in `ops/launch-readiness.md`). GitHub Actions nur Free-Tier. **Keine kostenpflichtigen Erweiterungen ohne Freigabe.**

## Infrastruktur (erhalten)
GitHub (Branch `claude/ignitic-repo-setup-msoinz`), Shopify Admin API via MCP, persistente Queue, Scheduled Tasks (geräteunabhängig, Connector-Fix offen), Free-Cloud. Abo-Limits beachten; bei Blockade andere Aufgaben weiterführen.

## Abschlusskriterien-Status
- [x] Hauptprodukt datenbasiert gewählt (+2 Alternativen)
- [ ] Lieferant geprüft (Day 2 — braucht Account/Connector)
- [ ] Markenidentität (Day 3 — nach Validierung)
- [ ] Neuer Shop vorbereitet (Entwürfe)
- [ ] Produkt/Lieferant wirtschaftlich bestätigt (echte Zahlen)
- [ ] Marketingmaterial
- [ ] Alle 15 Agenten mit echten Ergebnissen
- [ ] Automatisierungen getestet
- [x] Vollständiger Launchplan
