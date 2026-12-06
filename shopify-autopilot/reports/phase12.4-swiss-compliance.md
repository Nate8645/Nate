# Phase 12.4 — Schweizer/EU-Compliance (Lithium-Powerbank)

Stand 2026-12-06. Zero-Fiction: **Anforderungen** aus offiziellen/branchennahen Quellen dokumentiert; **Nachweise/Zertifikate selbst sind NICHT vorhanden** und werden NICHT als erfüllt markiert.

## A. Batterieentsorgung / Rücknahme CH (recherchiert)
- **VREG** (Verordnung über die Rückgabe, Rücknahme und Entsorgung elektrischer/elektronischer Geräte) bildet den Rechtsrahmen; Revision aktuell in Diskussion.
- **Vorgezogene Entsorgungs-/Recyclinggebühr (VEG/vRB):** Hersteller/Importeure von Batterien müssen sie erheben; Koordination via **INOBAT**, Abführung u. a. an **SENS eRecycling**.
- **INOBAT-Meldepflicht:** in Verkehr gebrachte Batterien **quartalsweise** melden (auch Null-Meldung). Melde-Einheit ist die Zelle/Batterie — für Powerbanks relevant (Akku vs. Gerät zu klären).
- **Status:** **NEEDS_OWNER_INPUT** — Importeur muss sich bei INOBAT registrieren + VEG kalkulieren. Als Händler/Importeur in CH verpflichtend, sobald in Verkehr gebracht.

## B. Produktsicherheit / CE / UN38.3 (recherchiert)
- **CE + EU-Konformitätserklärung (DoC):** wird vom **Hersteller** ausgestellt; der **Importeur muss sie sich vorlegen lassen**. Für Powerbanks relevant: EU-Batterieverordnung 2023/1542, EMV-Richtlinie, RoHS. **Ein CE-Logo ersetzt die DoC NICHT.**
- **UN38.3:** Transport-Prüfstandard für Lithiumbatterien (Luft/See/Boden) — **kein** CE-Nachweis, aber für Versand/Import erforderlich; Prüfbericht vom Lieferanten.
- **CH-Produktsicherheit:** eigenes Recht (PrSG); SECO als Behörde. Nicht automatisch = EU.

## Compliance-Status-Matrix
| Thema | Status | Beleg/Nächster Schritt |
| ----- | ------ | ---------------------- |
| CE-Konformitätserklärung (DoC) | **BLOCKED** | vom Lieferanten anfordern (nicht vorhanden) |
| UN38.3-Prüfbericht | **BLOCKED** | vom Lieferanten anfordern |
| EU-BatterieVO 2023/1542 / RoHS / EMV | **NEEDS_LEGAL_REVIEW** | DoC muss diese zitieren |
| INOBAT-Registrierung + VEG | **NEEDS_OWNER_INPUT** | Importeur registriert sich bei INOBAT |
| SENS eRecycling / VREG-Rücknahme | **NEEDS_OWNER_INPUT** | Geräteliste/Tarif prüfen |
| CH-Produktsicherheit (PrSG) | **NEEDS_LEGAL_REVIEW** | Fachperson |
| Warnhinweise Lithium-Akku am Produkt | **NEEDS_LEGAL_REVIEW** | Pflichtangaben |

## Owner-Input-Register (Firmen-/Rechtsdaten)
| # | Benötigt | Status |
| - | -------- | ------ |
| 1 | Firmenname, Rechtsform, CH-Adresse | NEEDS_OWNER_INPUT |
| 2 | Verantwortliche Person, E-Mail, Tel. | NEEDS_OWNER_INPUT |
| 3 | UID / MWST-Nr. (CH 8.1 %) | NEEDS_OWNER_INPUT |
| 4 | Widerrufs-/Rückgabefrist + Rücksendeadresse | NEEDS_OWNER_INPUT / NEEDS_LEGAL_REVIEW |
| 5 | Datenschutz: Hosting, Tracking, Zahlungsdienstleister | NEEDS_OWNER_INPUT / NEEDS_LEGAL_REVIEW |
| 6 | Versandkosten/-zeiten CH (separat EU) | UNKNOWN (kein Lieferanten-Connector) |
| 7 | AGB | NEEDS_LEGAL_REVIEW |

Quellen: inobat.ch (Gebühren/Meldung), erecycling.ch (SENS Tarif-/Geräteliste), seco.admin.ch (Produktsicherheit), compliancegate.com (EU Powerbank-Normen), europa.eu youreurope (DoC/CE).
