# Phase 12.4 — Warenkorb & Checkout QA

Stand 2026-12-06. Zero-Fiction. Keine Bestellung ausgelöst.

## Statische Code-Analyse (VERIFIED)
- Warenkorb nutzt **native Horizon-Snippets**: `snippets/cart-products.liquid`, `snippets/quantity-selector.liquid`, Asset `component-cart-quantity-selector.js`.
- **Keine** Kaching-/Bundle-/Mengen-Multiplikator-App im Theme. `bundle`-Treffer = nur CSS-Klasse `cart-items__bundle` + Kommentare.
- Variantenpicker = Standard-Horizon → korrekte `variant_id`-Übergabe.
- **Fazit:** Der Defekt „Menge 1 → 4" ist im Theme-Code **nachweislich nicht angelegt.**

## Interaktiver Regressionstest (Menge 1=1, 2=2, erhöhen/reduzieren/entfernen, Checkout öffnen)
- **NOT_TESTED** — doppelt blockiert: (1) Storefront passwortgeschützt, (2) Produkt **DRAFT** → nicht in den Warenkorb legbar/kaufbar. **Keine simulierten Erfolge.**

## 6 verifizierte Varianten-IDs (für späteren Test)
| Variante | ID | Preis |
| -------- | -- | ----- |
| Grey / 5000mAh | 56205494321495 | 44.90 |
| Green / 5000mAh | 56205494288727 | 44.90 |
| Purple / 5000mAh | 56205494419799 | 44.90 |
| Grey / 10000mAh | 56205494255959 | 54.90 |
| Green / 10000mAh | 56205494387031 | 54.90 |
| Purple / 10000mAh | 56205494354263 | 54.90 |

## Minimaler Owner-Schritt für echten Test
1. Storefront-Passwort (siehe mobile-qa) **und**
2. Produkt temporär DRAFT→ACTIVE (separate Freigabe) **oder** ein Test-Produkt.
Danach interaktiver Cart-/Checkout-Durchlauf (Menge-Prüfung, bis Checkout-Seite, ohne Bestellung).
