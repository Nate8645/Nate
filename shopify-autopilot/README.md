# 🛒 SHOPIFY AUTOPILOT 2027

Autonomes 15-koepfiges KI-Team fuer den Betrieb eines Shopify-Shops, als Claude-Code-Plugin.
Ein zentraler **CEO-Orchestrator** verteilt Aufgaben an spezialisierte Agenten, die ueber ein
**gemeinsames persistentes Gedaechtnis** (`memory/`) und den **Shopify-MCP-Connector** arbeiten.

## Das Team (15 Rollen → Agent)

| # | Rolle | Agent | Basis (Quelle) |
|---|-------|-------|----------------|
| 1 | CEO / zentrale Steuerung | `sa-ceo` | business-strategist |
| 2 | Shopify Manager | `sa-shopify-manager` | operations-manager |
| 3 | Product Research | `sa-product-research` | product-trend-researcher |
| 4 | Winning Product Research | `sa-winning-product-research` | cross-border-ecommerce |
| 5 | Competitor Intelligence | `sa-competitor-intelligence` | research-synthesist |
| 6 | Store Designer | `sa-store-designer` | ui-designer |
| 7 | Conversion Optimization | `sa-conversion-optimization` | growth-hacker |
| 8 | SEO | `sa-seo` | seo-specialist |
| 9 | Marketing | `sa-marketing` | social-media-strategist |
| 10 | TikTok | `sa-tiktok` | tiktok-strategist |
| 11 | Meta Ads | `sa-meta-ads` | paid-social-strategist |
| 12 | Customer Support | `sa-customer-support` | customer-service |
| 13 | Pricing | `sa-pricing` | pricing-analyst |
| 14 | Finance | `sa-finance` | financial-analyst |
| 15 | Quality Control | `sa-quality-control` | reality-checker |

## Nutzung

```
/autopilot <Ziel oder Aufgabe>
```

Der CEO plant, verteilt Aufgaben ins `memory/task-board.md`, die Fachagenten arbeiten
(parallel, wo moeglich), Quality Control prueft, der CEO konsolidiert. Nur das Endergebnis
wird geliefert; Entscheidungen landen in `memory/decisions-log.md`.

## Shopify-Integration

- Skill `shopify-integration` kapselt den Zugriff ueber `mcp__Shopify__*`.
- Zusaetzlich importierte Merchant-Skills: Katalog, Pricing/Promotions, Bestand,
  Performance-Insights, Marketing-Kampagnen (`skills/merchant-*`).

## Sicherheits-/Freigabe-Gates (hart)

Standard ist **lesender** Zugriff. Ausdrueckliche Nutzer-Freigabe noetig fuer:
Werbeausgaben, Zahlungen, Rueckerstattungen, schreibende Shop-Aenderungen
(Produkte/Preise/Bestand/Theme/Bestellungen), Loeschungen/Massen-Updates.

## Lizenz / Attribution

Integriert MIT- (agency-agents) und Apache-2.0-Komponenten (claude-for-commerce-examples).
Details in [`NOTICE`](./NOTICE).

## Status

- Phase 1 Integration: ✅ Agenten + Skills importiert, Lizenzen geprueft.
- Phase 2 Team: ✅ 15 Rollen angelegt.
- Phase 3 Autonomer Betrieb: ✅ Gedaechtnis, Aufgabenverteilung, zentrale Steuerung, MCP-Skill,
  Freigabe-Gates, Fehler-Logging angelegt.
- Phase 4 Verifizierung: Shopify-MCP-Lesezugriff wird separat verifiziert (siehe decisions-log).
