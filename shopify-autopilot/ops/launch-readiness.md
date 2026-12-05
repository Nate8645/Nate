# Fauna Atelier — Launch-Readiness, Bestellprozess-Audit & offene Fixes

## 1. Bestellprozess / Checkout-Audit (read-only)
**Verifiziert (Shopify live gelesen):**
- Shop `wp63jj-qa.myshopify.com`, Plan Basic, Währung **CHF**, Zeitzone CET, Land Schweiz.
- 5 Produkte als **DRAFT** angelegt → über die Storefront **nicht kaufbar** (gewollt, da No-Publish-Gate).
- 4 Collections angelegt, **unveröffentlicht**.

**Noch nicht testbar (benötigt Aktion des Inhabers, kein erfundenes Ergebnis):**
- **Zahlungsanbieter** (Shopify Payments / TWINT / PayPal) ist zu aktivieren — erst dann ist ein echter Checkout-Durchlauf möglich.
- **Versandzonen/-preise** für CH/EU in Shopify setzen.
- **Steuer-Einstellungen** (MWST) prüfen.
- Ein echter End-to-End-Testkauf erfordert mind. 1 veröffentlichtes Produkt + aktive Zahlung → **bewusst nicht durchgeführt** (kein unautorisiertes Publish, keine echte Zahlung).

**Empfohlener Freigabe-Testlauf (durch Inhaber, nach Freigabe):** 1 Produkt temporär aktivieren → Testbestellung mit Shopify-Test-/Bogus-Gateway → Gelato-Order-Routing prüfen → wieder auf DRAFT.

## 2. Shopify-Connector-Problem bei Cloud-Scheduled-Tasks
**Ursache (bestätigt):** In-Session erstellte Scheduled Tasks übernehmen **keine MCP-Connectors**. Cloud-Läufe von `/autopilot` haben daher **keinen Shopify-Zugriff** und können keine Live-Daten lesen/schreiben.
**Sichere Lösung (kein Workaround mit Risiko):**
- Den autonomen Loop über die **claude.ai Routines/Connectors-Oberfläche** neu anlegen und dort den **Shopify-Connector explizit anhängen** — nur so persistiert der Zugriff über Geräte-Aus hinweg.
- Bis dahin laufen Cloud-Ticks **ohne Shopify** (Research/Reporting/Orchestrierung funktionieren; Shopify-Schritte werden übersprungen statt zu faken).
- Kein automatischer Schreibzugriff ohne Freigabe — konsistent mit den Regeln.

## 3. Vercel-Build (PR-CI rot) — sichere Lösung
**Ursache (bestätigt, frühere Analyse):** Das Vercel-Projekt „nate" hat **Root Directory = `ai-command-center`**, ein Verzeichnis, das im Repo **nicht existiert**. Der Fehler ist **vorbestehend** (auch auf dem Base-Branch rot) und wird **nicht** durch die Autopilot-Änderungen verursacht.
**Sichere Optionen (keine riskante Änderung an fremder Infra):**
1. **Empfohlen (Inhaber, 1 Klick):** In Vercel → Projekt „nate" → Settings → Build & Deployment → **Root Directory leeren** (oder auf vorhandenes Verzeichnis setzen), oder das Repo vom Vercel-Projekt trennen, falls kein Deployment gewünscht ist.
2. **Alternativ (ohne Vercel-Zugriff):** Vercel-Checks als „not required" markieren, damit PRs trotzdem mergebar sind.
> Keine Änderung an der Vercel-Projektkonfiguration von hier aus — das wäre fremde Infrastruktur und nicht sicher autonom zu ändern. Repo-seitig wird **nichts** erzwungen, was den Build grün faket.

## 4. Go-Live-Checkliste (alles hinter finaler Freigabe)
- [ ] Markenname anwaltlich final freigeben + Domain/Handles sichern
- [ ] Gelato-Konto verbinden, Produkte mappen, echte Mockups + Kosten
- [ ] Zahlungsanbieter + Versandzonen + Steuer aktivieren
- [ ] Impressum/Datenschutz/AGB mit echten Firmendaten
- [ ] Freigabe-Testkauf (Test-Gateway)
- [ ] Produkte + Collections veröffentlichen (**erst nach deiner endgültigen Freigabe**)
