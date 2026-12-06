# Phase 12.4 — Owner-Approval-Pack (Go-Live-Freigabekette)

Stand 2026-12-06. Caelora MagGo. **Nichts veröffentlicht/aktiviert. Keine Kosten verursacht.**

## Was JETZT technisch fertig ist (autonom)
- Homepage (6 Sektionen), Navigation, Footer, Rechtstext-Entwürfe (unpubliziert).
- Collection `caelora-maggo` (ID 704585597271) erstellt, **SEO gesetzt**, Homepage-Produktliste darauf verdrahtet.
- Produkt: 6 Varianten, Preise 44.90/54.90, 9 Bilder, SEO — Status DRAFT (unverändert).
- Cart-Code defektfrei (statisch verifiziert). Mobile-Testskript bereit.

## Fehlende Owner-Eingaben / Freigaben (exakt, in Reihenfolge)
| # | Aktion | Schaltet frei | Typ |
| - | ------ | ------------- | --- |
| 1 | **Storefront-Passwort** geben ODER temporär deaktivieren | Echte Mobile-QA (Homepage/Nav/Footer) | Eingabe |
| 2 | Produkt DRAFT→ACTIVE **+** Collection zuordnen (1 Klick) | Produktliste, PDP, Cart/Checkout-Test | Freigabe |
| 3 | Firmendaten (Name/Rechtsform/Adresse/UID/MWST/Kontakt) | Impressum, Datenschutz | Eingabe |
| 4 | Rechtsprüfung der Texte (Impressum/DS/Rückgabe/AGB) | Rechtstexte veröffentlichen | NEEDS_LEGAL_REVIEW |
| 5 | CE-Konformitätserklärung + UN38.3 vom Lieferanten | Batterie-Compliance | Beschaffung |
| 6 | INOBAT-Registrierung + VEG; SENS/VREG | CH-Batteriepflicht | Owner-Aktion |
| 7 | Versandtarife + Lieferzeiten konfigurieren | Versand, Checkout, Marge | Owner-Aktion |
| 8 | CJ/DSers/TikTok/Meta Connectoren verbinden | Lieferant/Validierung/Marge | OAuth (claude.ai) |
| 9 | Vercel „nate": Root Directory korrigieren o. Repo trennen | Deployment-Fehler | Vercel-Einstellung |

## Veröffentlichungs-Reihenfolge (nach Freigaben, NICHT autonom)
1. Rechtstexte befüllen → veröffentlichen.
2. Über/FAQ/Kontakt veröffentlichen.
3. Produkt ACTIVE + Collection-Zuordnung.
4. Versandtarife setzen.
5. Theme veröffentlichen (letzte Freigabe).
6. Echter Mobile-/Cart-/Checkout-/Lighthouse-Test im Live-Zustand.
