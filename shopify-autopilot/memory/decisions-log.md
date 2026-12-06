# Decisions & Event Log

> Chronologisch. Entscheidungen, Freigaben, Fehler, Wiederherstellungen.
> Jede Zeile mit Datum (YYYY-MM-DD).

- 2026-12-04 | SETUP | Plugin shopify-autopilot angelegt, 15 Agenten importiert (Quelle: msitarzewski/agency-agents, MIT).
- 2026-12-04 | PHASE4 | Shopify-MCP-Verifizierung: BLOCKED — Connector abgemeldet ("needs you to sign in again"). Lesender Testaufruf store_info nicht moeglich. Nutzer muss Shopify-Connector in den claude.ai Connector-Einstellungen neu autorisieren; danach store_info/graphql_query (lesend) erneut testen.
- 2026-12-04 | SETUP | Merchant-Skills importiert (Quelle: Shopify/claude-for-commerce-examples, Apache-2.0). Plugin in nate-marketplace registriert.
- 2026-12-05 | PHASE5 | Orchestrierung (persistente Queue, Agentenkommunikation, Checkpoints, Recovery) implementiert und per CLI real getestet (seed/claim/msg/block/done/checkpoint/recover). 15 Rollen-Charters + Seed-Aufgaben angelegt.
- 2026-12-05 | PHASE5 | Shopify-Re-Auth weiterhin noetig: Shop-Inventar (#2) BLOCKED. Live-Shop-Analyse wartet auf Lesezugriff. Keine Shop-Daten erfunden.
- 2026-12-05 | PHASE5 | 7-Tage-Umsatzplan (Framework) + Infra/MCP-Recherche abgelegt. Empfehlung 24/7: Claude Code Scheduled Task im bestehenden Abo ruft /autopilot; Zustand im Git. LLM-Token-Nutzung ist nicht gratis.
- 2026-12-05 | PHASE7 | CEO-Nischenentscheidung: Print-on-Demand (Gelato), Nische "Custom Pet-Portrait & Pet-Parent Gifts". 5 Nischen/22 Produkte verglichen (niche-decision.md). Freigabe-Paket erstellt (launch-package.md). Queue 15/15 DONE.
- 2026-12-05 | PHASE7 | Scheduled Task trig_01MkKs992qKocBGucCPKr2pS angelegt: alle 4h (cron 51 */4 * * *), Cloud/geraeteunabhaengig, naechster Lauf 2026-12-05T20:51Z. EINSCHRAENKUNG: Task ohne MCP-Connector -> Cloud-Laeufe ohne Shopify-Zugriff. Abhilfe: via claude.ai Routines-UI mit Shopify-Connector neu anlegen.

## 2026-12-05 — Phase 8: Build & Launch (Fauna Atelier)
- ⚖ Markenname **gewechselt zu "Fauna Atelier"**. Grund: Markenprüfung "PAWTRAIT" negativ (mehrere eingetragene/angemeldete US-Marken im Tierporträt-Bereich, u.a. Serial 99776163 = KI-Tierporträt-SaaS, April 2026). User-Entscheid via AskUserQuestion: "Fauna Atelier".
- ◆ 5 Produkte als **DRAFT** in Shopify angelegt (productSet), POD-fähig (tracked=false), CHF-Preise, SEO gesetzt:
  - T-Shirt 39 (S–XXL) — gid://shopify/Product/11478754591063
  - Hoodie 69 (S–XXL) — 11478754623831
  - Poster 25/35/49 (A4/A3/A2) — 11478754656599
  - Tasse 27 (330ml) — 11478754722135
  - Socken 32 (36–40/41–46) — 11478754754903
- ◆ 4 Collections angelegt, **unveröffentlicht**: Bestseller (704526090583), Kleidung (704526123351), Wohnen & Deko (704526156119), Geschenke unter CHF 40 (704526188887).
- ◆ Brand-Assets: logo-primary.svg, logo-mark.svg, BRAND.md (Palette Tannengrün/Sandcreme/Terrakotta, Fonts Cormorant/Inter).
- ◆ Storefront-Texte (COPY.md): Startseite, PDP-Vorlage, Richtlinien. Ehrlich: kein Fake-Testimonial-Block, keine Fake-Streichpreise.
- ◆ Marketing (GROWTH.md): SEO-Keywords + organische TikTok-7-Tage-Strategie (0 CHF Ads).
- ◆ Finance (pricing-margins.md): transparente Margen (ESTIMATE), alle >45%.
- ◆ Ops (launch-readiness.md): Checkout-Audit (read-only), Connector-Fix (Routines-UI), Vercel-Fix (Root Directory in Vercel-Settings).
- ⚠ Offen für Inhaber: Gelato verbinden, Zahlung/Versand/Steuer aktivieren, Impressum/Datenschutz mit echten Daten, finale Freigabe vor Veröffentlichung.

## 2026-12-05 — Phase 10: Pivot zu Viral Dropshipping
- ⚖ Geschäftsmodell gewechselt: Fauna Atelier/Pet-POD **eingestellt** (Daten gesichert, nicht gelöscht). Neu: autonomes Viral-Dropshipping, EIN Hauptprodukt.
- ○ Produktrecherche: 50+ gescreent, 12 bewertet (Scoring-Matrix). Alle Marktzahlen = aggregierte Signale, keine verifizierten Verkaufsdaten.
- ⚖ CEO-Entscheid Hauptprodukt: **Aurora-/Sternenprojektor** (Ambiente-Licht). Alt1 Flamme-/Aurora-Luftbefeuchter, Alt2 Heatless-Curler-Set.
- ⚠ Echte Marge/Lieferant = Day-2-Validierung (braucht CJ/AliExpress/DSers-Account oder Connector; derzeit nicht verfügbar).
- ◆ Phase-10-Queue geseedet (15 Agenten-Aufgaben), Launchplan + 7-Tage-Plan dokumentiert.
- 🔒 Gesperrt: Ads/Zahlungen/Refunds/Abos/Publish/Live-Produktänderungen/Bestellungen — alles nur vorbereitet.

## 2026-12-05 — Phase 10.2: CJ-Verbindungstest
- ○ CJ-Connector in Session: FAILED (kein CJ-Tool). Shopify-Live-Query: 5 Produkte, alle Fauna-Entwürfe → kein CJ-Produkt importiert.
- ⚖ Erkenntnis: CJ↔Shopify (App) ≠ CJ↔Claude-Session. Echter LIVE-Pfad: CJ-Produkt als Entwurf importieren → CJ schreibt unitCost/Varianten/Bilder → ich lese via Shopify-MCP → sa-pricing/sa-finance rechnen echte Marge.
- ⚠ Preise/Lieferzeiten bleiben UNKNOWN bis CJ-Daten in Shopify oder CJ-API-Key vorliegt. Keine Schätzung als echt ausgegeben.
- 📄 Doku: ops/cj-integration-test.md (Status-Matrix LIVE/PARTIAL/FAILED).

## 2026-12-05 — Phase 10.3: Non-CJ-Deliverables
- ◆ Wettbewerbsanalyse (5 reale Marken: Govee, BlissLights, Sega Homestar, Encalife, Pococo) mit Quellen → research/phase10-competitors.md.
- ◆ Markenstrategie „Caelora" (Aurevia verworfen wg. Klasse-11-Beleuchtungskonflikt) + Logo-SVGs → brand/caelora/. Markenfreigabe AUSSTEHEND.
- ◆ 30 TikTok-Ideen + 10 Skripte → marketing/phase10-tiktok-content.md.
- ◆ TikTok+Instagram-Strategie → marketing/phase10-social-strategy.md.
- ◆ SEO-Keyword-Map (Volumina offen, kein Tool) → marketing/phase10-seo-keyword-map.md.
- ◆ CEO-Koordination + QC (alle PASS) → ops/phase10.3-qc.md.
- Queue: DONE 23 / BLOCKED 3 (winning-product, pricing, finance) / OPEN 4 (shopify-manager, conversion, meta-ads, support). Checkpoint phase10.3.

## Phase 10.4 — Caelora Commerce Build (2026-12-05)
- Aurora-Projektor als DRAFT in Shopify angelegt (ID gid://shopify/Product/11478905291095, Varianten 39.90/49.90 CHF, unitCost=null=UNKNOWN, tracked=false Dropship). Nicht veröffentlicht.
- Deliverables: product-and-bundles, homepage-pdp, pricing-margin (Marge UNKNOWN bis CJ), meta-ads (vorbereitet, NICHT aktiv), tiktok-instagram-v2, customer-service, phase10.4-qc.
- Queue 23/24/28/29 DONE; Checkpoint phase10.4 gesetzt.
- BLOCKED bis CJ-Zugriff: echte Margen, Specs, Versandzeit, Bundle-Inhalte. BLOCKED bis Firmendaten: Rechtstexte. Separate Freigabe nötig: Werbe-Budget.

## Phase 10.5 — Caelora Powerbank (2026-12-05)
- Importiertes Produkt Caelora MagGo (ID 11478949822807): Branding/Beschreibung/SEO Caelora, Vendor Caelora, Status ACTIVE→DRAFT.
- Preise: 5000mAh 44.90 / 10000mAh 54.90 CHF. Einkauf (DSers) 19.32 / 20.97 CHF. Falscher Vergleichspreis (=Einkauf) entfernt (null).
- DB vor Versand: 23.98 (53.4%) / 32.04 (58.4%). Versand=UNKNOWN → Netto-Marge PARTIAL. DSers-Lieferantenzuordnung BLOCKED (kein Tool).
- Einkaufspreise/unitCost unverändert. Keine anderen Produkte/Preise berührt.

## Phase 10.6 — Caelora MagGo Launch Readiness (2026-12-05)
- Launch-Readiness-Doc erstellt (10 Prioritäten, LIVE/PARTIAL/BLOCKED).
- BLOCKED (kein Tool/Session): DSers Versand+Lieferzeit, DSers Auto-Pricing-Schutz, Zertifikatsprüfung, echtes Videofootage.
- PARTIAL: Netto-Marge nach Versand, PDP/Homepage-Theme, Checkout (nicht live getestet, keine Bestellungen).
- Keine Veröffentlichung/Ads/Bestellung; keine anderen Produkte verändert; keine erfundenen Daten.

## Phase 11 — Caelora MagGo Store Build (2026-12-06)
- Arbeit im unveröffentlichten Theme „Kopie von Horizon" (211323715927); Live-Theme 211292848471 unberührt.
- Homepage-Hero auf Caelora umgebaut (Theme-Commit 3dea2b5, nicht publiziert), Desktop+Mobile verifiziert.
- 3 Seiten erstellt: Über Caelora (unpub), FAQ (unpub), Versand (pub, UNKNOWN-Werte).
- PDP-Template product-information bereit (6 Varianten/9 Bilder); PDP-Screenshot BLOCKED (Produkt DRAFT).
- PARTIAL: Navigation/Footer/Hero-Bild/weitere Sections. Nichts veröffentlicht; keine erfundenen Daten.

## 2026-12-06 — Phase 11.1 Final Store Polish (Option B)
- Kopie-Theme 211323715927: caelora-menu im Header verdrahtet (Startseite/MagGo/Über Caelora/FAQ/Kontakt), Premium-Footer (Caelora + Service&Info-Links), Announcement auf Caelora. Theme-Commit 32aa800 (NICHT publish).
- Eigenes Menü statt main-menu, damit Live-Theme unberührt bleibt.
- "Mein Shop" = globaler Shop-Name, nicht theme-editierbar → bewusst nicht geändert (Nutzer-Aktion nötig).
- Report: ops/phase11.1-final-polish.md. Nichts veröffentlicht, Produkt DRAFT.

## 2026-12-06 — Phase 11.2 Store Completion (Kopie-Theme 211323715927)
- TASK A BLOCKED: keine MagGo-Collection; product-list=all+alle DRAFT → Platzhalter. Produkt DRAFT → nicht sichtbar. Vorschlag erstellt, nichts angelegt (Freigabe nötig).
- TASK B VERIFIED: Hero-Subheading ergänzt (templates/index.json), Theme-Commit 78b8399 (nicht publish).
- TASK C VERIFIED: PDP-Daten vollständig (6 Varianten, Preise 44.90/54.90, 9 Bilder, SEO, Specs als Herstellerangabe). Standard-Horizon-PDP, keine Layoutfehler. Keine Produktdaten geändert.
- TASK D PARTIAL: theme_screenshot liefert nur Desktop-Viewport; echte Mobile-QC (390x844) nicht möglich.
- TASK E: JSON valide; theme-check-Binary fehlt. Broken-Link-Fix: Kontakt-Links (caelora-menu+footer) → /pages/contact (published). Über/FAQ unpublished → Go-Live-Publish braucht Freigabe.
- Report: ops/phase11.2-store-completion.md. Live-Theme unchanged, nichts veröffentlicht.
