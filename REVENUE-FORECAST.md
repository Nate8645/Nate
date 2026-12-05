# REVENUE FORECAST & DEVEX SIMULATOR — STEAL & SURVIVE 2027 (`v2.4.0-rc1`)

**Stand:** `2026-12-05` · **Datenherkunft:** **`SIMULATED_PROJECTION`** *(strikt getrennt von realen Laufzeitdaten!)*  
**Ausführbares Tool:** `python3 scripts/simulate-revenue.py` *(optional `--json`)*

> ⚠️ **WICHTIGER HINWEIS / KEINE EINKOMMENSGARANTIE:**  
> Alle Zahlen in diesem Dokument sind **rein mathematische Szenario-Projektionen** auf Basis offen ausgewiesener Annahmen. Sie sind **keine Prognose, kein Versprechen, keine Garantie und keine Steuer-/Finanzberatung**. Reale Einnahmen können **$0** betragen, hängen von tatsächlichem Spieler-Traffic, Retention, Produkt-ID-Konfiguration, regionaler Preisgestaltung, Steuern, Bankgebühren, Wechselkursen und der alleinigen DevEx-Prüfung durch Roblox ab.

---

## 1. Offizielle Rechengrundlagen (verifiziert `2026-12-04`)

| Parameter | Wert | Hinweis |
|---|---|---|
| **Roblox Marketplace-Gebühr** | **`30 %`** | Creator erhält **`70 %`** als *Earned Robux* |
| **Standard DevEx-Kurs** *(seit 05.09.2025)* | **`$0.0038 USD / R$`** | `$114.00 USD` pro `30.000` Earned R$ |
| **U.S. 18+ DevEx-Kurs** *(seit 08.06.2026)* | **`$0.0054 USD / R$`** | `$162.00 USD` pro `30.000` Earned R$ *(nur `R15 Only`, altersgeprüfte 18+-US-Spieler ohne VPN)* |
| **DevEx-Mindestbetrag** | **`30.000 Earned R$`** | Nur *Earned Robux* (keine gekauften Robux, Trades oder Geschenkkarten!) |
| **Creator Rewards (optional)** | **`5 R$ / Tag`** | Pro *Active Spender* (`>=$9.99`/60d) mit `10+ Min.` in einem der ersten 3 Spiele/Tag *(60 Tage Haltefrist)* |
| **USD → CHF Spot-Kurs** *(Macrotrends, 04.12.2026)* | **`0.8533 CHF`** | Volatiler Referenzkurs *(2026-Jahresdurchschnitt: `0.8026 CHF`, 52W-Spanne `0.7614–0.8533`)* |
| **Monatsbasis** | **`30 Tage`** | Brutto vor Einkommenssteuer / AHV / Bankgebühren |

---

## 2. Monatliche Szenario-Tabellen (`100` bis `1.000.000` DAU)

### A. Konservatives Szenario *(Cosmetic-Only: `0.8 %`/Tag Käufer, ARPPU `120 R$`, `4 %` CR-Anteil, `5 %` US-18+)*

| DAU | Brutto R$ / Mo. | Gebühr (−30 %) | Netto IAP R$ (70 %) | DevEx `30k`? | USD (Std `$0.0038`) | CHF (Spot `0.8533`) | CHF inkl. CR + US-18+ |
|---:|---:|---:|---:|:---:|---:|---:|---:|
| **100** | 2,880 | 864 | 2,016 | *14.9 Mo.* | $7.66 | 6.54 CHF | 8.62 CHF |
| **1,000** | 28,800 | 8,640 | 20,160 | *1.5 Mo.* | $76.61 | 65.37 CHF | 86.20 CHF |
| **10,000** | 288,000 | 86,400 | 201,600 | **JA** | $766.08 | 653.70 CHF | 862.01 CHF |
| **100,000** | 2,880,000 | 864,000 | 2,016,000 | **JA** | $7,660.80 | 6,536.96 CHF | 8,620.10 CHF |
| **1,000,000** | 28,800,000 | 8,640,000 | 20,160,000 | **JA** | $76,608.00 | 65,369.61 CHF | 86,201.05 CHF |

### B. Basis- / Realistisches Szenario *(Gesundes F2P: `2.0 %`/Tag Käufer, ARPPU `220 R$`, `8 %` CR-Anteil, `10 %` US-18+)*

| DAU | Brutto R$ / Mo. | Gebühr (−30 %) | Netto IAP R$ (70 %) | DevEx `30k`? | USD (Std `$0.0038`) | CHF (Spot `0.8533`) | CHF inkl. CR + US-18+ |
|---:|---:|---:|---:|:---:|---:|---:|---:|
| **100** | 13,200 | 3,960 | 9,240 | *3.2 Mo.* | $35.11 | 29.96 CHF | 35.11 CHF |
| **1,000** | 132,000 | 39,600 | 92,400 | **JA** | $351.12 | 299.61 CHF | 351.13 CHF |
| **10,000** | 1,320,000 | 396,000 | 924,000 | **JA** | $3,511.20 | 2,996.11 CHF | 3,511.36 CHF |
| **100,000** | 13,200,000 | 3,960,000 | 9,240,000 | **JA** | $35,112.00 | 29,961.07 CHF | 35,113.64 CHF |
| **1,000,000** | 132,000,000 | 39,600,000 | 92,400,000 | **JA** | $351,120.00 | 299,610.70 CHF | 351,136.36 CHF |

### C. Optimistisches Szenario *(Starkes LiveOps: `4.0 %`/Tag Käufer, ARPPU `360 R$`, `12 %` CR-Anteil, `15 %` US-18+)*

| DAU | Brutto R$ / Mo. | Gebühr (−30 %) | Netto IAP R$ (70 %) | DevEx `30k`? | USD (Std `$0.0038`) | CHF (Spot `0.8533`) | CHF inkl. CR + US-18+ |
|---:|---:|---:|---:|:---:|---:|---:|---:|
| **100** | 43,200 | 12,960 | 30,240 | **JA** | $114.91 | 98.05 CHF | 110.08 CHF |
| **1,000** | 432,000 | 129,600 | 302,400 | **JA** | $1,149.12 | 980.54 CHF | 1,100.84 CHF |
| **10,000** | 4,320,000 | 1,296,000 | 3,024,000 | **JA** | $11,491.20 | 9,805.44 CHF | 11,008.39 CHF |
| **100,000** | 43,200,000 | 12,960,000 | 30,240,000 | **JA** | $114,912.00 | 98,054.41 CHF | 110,083.89 CHF |
| **1,000,000** | 432,000,000 | 129,600,000 | 302,400,000 | **JA** | $1,149,120.00 | 980,544.10 CHF | 1,100,838.92 CHF |

---

## 3. Wechselkurs-Sensitivität & Schweizer Hinweise

- Bei **2026-Jahresdurchschnitt (`0.8026 CHF/USD`)** liegen alle CHF-Werte ca. **`−5.9 %`** unter den Spot-Werten (`0.8533 CHF/USD`). Beispiel `10,000 DAU` Basis-Szenario IAP: **`2,996.11 CHF` (Spot)** vs. **`2,818.09 CHF` (2026 Ø)**.
- **Steuern & Rechtliches (Schweiz):** Vor dem ersten DevEx-Cashout `W-8BEN` (für Nicht-US-Personen) im Roblox Tipalti/DevEx-Portal korrekt ausfüllen; mögliche kantonale/eidgenössische Einkommenssteuer-, AHV- und Bank-FX-Gebühren berücksichtigen.
- **Erweiterungspotenzial ab Launch:** Experience Subscriptions (bis `100 %` ab Monat 2 bei Fiat-Abrechnung), Roblox Plus In-Experience-Bonuszahlungen (`250 R$/Mo. × 3 Mo.`) und `Price Optimization` sind **nicht** in den Basis-Tabellen eingerechnet.
