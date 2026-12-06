# Phase 12.4 — Mobile QA (echte Browser-Prüfung)

Stand 2026-12-06. Zero-Fiction. Live-Theme unangetastet; Produkt DRAFT; nichts veröffentlicht.

## Methode
Echtes Rendering mit Playwright + Chromium, Gerät **iPhone 14** (390×844, deviceScaleFactor Playwright-Standard).
Ziel-URL: `https://wp63jj-qa.myshopify.com/?preview_theme_id=211323715927`. Skript: `scratchpad/mobile-qa.js` (bereit zur sofortigen Wiederausführung).

## Ergebnis (belegt)
| Prüfung | Ergebnis |
| ------- | -------- |
| Netzwerk erreicht Shopify | **JA** (Playwright lud die Domain) |
| Theme-Preview gerendert | **NEIN** — Redirect auf `/password` |
| Storefront passwortgeschützt | **JA, bestätigt** (`finalUrl=/password`, title „– Mein Shop") |
| Passwort-Seite @390px: horizontales Scrollen | **Nein** (scrollWidth=clientWidth=390) |

→ Der Storefront ist **passwortgeschützt**. Das Theme (Homepage/Nav/Footer) kann real erst gerendert werden, wenn das **Storefront-Passwort** vorliegt ODER der Passwortschutz temporär deaktiviert wird. Das ist die **einzige** fehlende Eingabe für echte Mobile-Screenshots von Homepage/Navigation/Footer.

## Status
- **Mobile Homepage/Nav/Footer:** **NOT_VERIFIED (blockiert durch Storefront-Passwort)** — Skript läuft sofort nach Passwort-Eingabe.
- **Mobile Produktseite/Warenkorb:** zusätzlich durch Produkt-DRAFT blockiert (siehe cart-checkout-qa).
- **Statisch (Theme-Code):** responsive angelegt (`vertical_on_mobile`, `mobile_columns:2`, `carousel_on_mobile:false`) — nicht als VERIFIED gewertet.

## Minimaler Owner-Schritt
Storefront-Passwort bereitstellen **oder** Online Store → Preferences → Passwortschutz temporär aus. Danach: echte iPhone-14/15-Screenshots Homepage/Nav/Footer in einem Lauf.
