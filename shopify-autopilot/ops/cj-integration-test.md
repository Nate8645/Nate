# Phase 10.2 — CJdropshipping Verbindungstest & Integration

Stand 2026-12-05. Methodik: real geprüft (Tool-Suche + Shopify-Live-Query). **Keine erfundenen Preise/Lieferzeiten. Fehlende Daten = UNKNOWN. Keine Bestellung, kein Publish, keine Live-Shop-Änderung.**

## Testergebnisse (LIVE / PARTIAL / FAILED)
| # | Test | Status | Beleg |
|---|---|---|---|
| 1 | CJ authentifiziert & für DIESE Session erreichbar | **FAILED** | Tool-Suche „cjdropshipping/CJ/supplier" → kein CJ-Connector; CJ ist weder in den Tools noch in der Auth-/Fehlerliste dieser Session. |
| 2 | Produktrecherche/-suche via CJ (durch mich) | **FAILED** | Kein CJ-Tool vorhanden → kein programmatischer Zugriff. |
| 3 | Aurora-Projektor: Einkaufspreis/Varianten/Lager/Standort/Versand CH/Lieferzeit/Bilder/Links | **UNKNOWN** | Shopify-Live-Query: `productsCount=5`, alle = Fauna-Atelier-Entwürfe. **Kein CJ-Produkt importiert.** Nichts Echtes abrufbar → nicht erfunden. |
| 4 | Tatsächliche Gewinnmarge | **UNKNOWN** | Hängt an #3 (echte Einkaufs-/Versandkosten fehlen). |
| 5 | CJ in Agenten + Autopilot integriert | **PARTIAL** | Datenfluss-Design + Agenten-Konsum dokumentiert (unten). Keine Live-Bindung mangels Connector/Daten. |
| 6 | Andere Agenten rufen CJ-Daten ab | **FAILED** | Noch keine CJ-Daten in Shopify → nichts abrufbar. |

## Was „CJ verbunden" tatsächlich bedeutet
CJ ist (sehr wahrscheinlich) über die **CJ-Shopify-App mit deinem Shop** verbunden — nicht als API-Tool mit dieser Claude-Session. Beide sind verschiedene Verbindungen.

## Integrationsdesign (so fließen echte CJ-Daten zu den Agenten)
**Empfohlener Weg (kein Zusatz-Tool nötig, bleibt in Entwürfen):**
1. Du importierst in der **CJ-App** den gewählten Aurora-Projektor **als Entwurf** in Shopify (kein Publish, keine Bestellung).
2. CJ schreibt dabei echte Felder ins Shopify-Produkt: **`inventoryItem.unitCost`** (Einkaufspreis), **Varianten**, **Bilder/Media**, Beschreibung, ggf. Lagerinfos.
3. Ich lese das dann **live über die Shopify-Admin-API (MCP)** — dieselbe Query, die oben schon lief (`unitCost`, `variants`, Media).
4. Agenten-Konsum:
   - **sa-pricing** liest `unitCost` + Versandprofil → Kostenbasis.
   - **sa-finance** rechnet echte Marge: `VK − unitCost − Versand − Zahlungsgebühr(~2.9%+0.30) − CH-Einfuhr-MWST`.
   - **sa-quality-control** prüft Varianten-Vollständigkeit/Bilder/Beschreibung.
   - **sa-shopify-manager** pflegt den Entwurf; **sa-store-designer** nutzt die CJ-Bilder.
   - Persistenz/Queue über `orchestration/autopilot.py` (Task „P10 Lieferanten … Preise+Versand" bleibt bis dahin OPEN/BLOCKED).

**Alternativer Weg (direkter CJ-API-Zugriff durch mich):** CJ-API-Key (CJ-Dashboard → API) über die **sichere Zugangsdaten-Anfrage** hinterlegen; dann rufe ich Katalog/Preise/Versand direkt ab. (Frühere Key-Anfrage wurde abgelehnt — nur auf deinen Wunsch erneut.)

**Nicht-Weg:** Ich werde **keine** Preise/Lieferzeiten schätzen und als echt ausgeben.

## Versand/Zoll-Hinweis (für echte Marge einzurechnen)
CH = Nicht-EU → **Schweizer Einfuhr-MWST** auf Sendungen; EU streicht 2026 die 150-€-Freigrenze. CJ-EU-Lager verkürzt Lieferzeit und vereinfacht Zoll — bei Import prüfen, welches CJ-Lager/welche Versandmethode für CH gewählt wird.

## Nächster konkreter Schritt (du)
Importiere den Aurora-Projektor in der CJ-App **als Entwurf** nach Shopify (nicht veröffentlichen). Sag mir danach Bescheid — ich ziehe sofort die echten Werte und liefere die tatsächliche Marge (Test #3–#6 → dann LIVE).
