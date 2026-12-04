# GLOBAL_ECONOMY.md — 30/90/365-Tage-Simulation & Finanzmodell (`v2.0.0-rc1`)

> **Strikte Ehrlichkeit:**  
> 1. Alle Wirtschaftsdaten unten sind **deterministische lokale Simulationsergebnisse** (`python3 scripts/simulate-economy.py`, 2026-12-04) — **keine Live-Daten**.  
> 2. Alle Robux-/USD-Szenarien in Abschnitt 3 sind **rein hypothetische Rechenbeispiele — KEINE Umsatzgarantie und KEINE tatsächlichen Einnahmen!**

## 1. Fair-Play Währungstrennung (Phase-3-Audit-Fix!)

| Währung | Wie verdient? | Kaufbar mit Robux? | Verwendung |
|---|---|---|---|
| **Energy** | Kreaturen-Einkommen, Quests, Events, faire Vault-Heists | **NEIN** | Basis-Upgrades, Prestige, Crafting-Sink, Clan-Gründung (500) |
| **Starlight Shards** | Quests, Events, Codex, Easter Eggs, Prestige, Crafting-Refinement | **NEIN** *(v1 `SHARD_PACK_*` entfernt!)* | Deterministische 3-zu-1-Fusion, kostenlose Themen & Dekos, Crafting |
| **Cosmetic Prisms** *(NEU v2.0)* | Direkt via `PRISM_PACK_SMALL` (49 R$) / `MEDIUM` (129 R$) | **JA (100% direkt, 0 RNG)** | **AUSSCHLIESSLICH** visuelle Themes, Trails, Skins & Dekos — **0% Gameplay/Fusion!** |
| **World Resources (7)** | Events & Biome (`nexus_quartz` .. `seasonal_starlight`) | **NEIN** | 12 deterministische Crafting-Rezepte |

## 2. Exakte 30 / 90 / 365-Tage-Simulation (`scripts/simulate-economy.py`)

**Automatischer Zero-P2W-Invariant-Check (`Regular_F2P` vs. `Regular_Cosmetic_Spender` mit 1.299 R$ Spend):**  
**`PASS — 0,0 % Gameplay-Abstand` an Tag 30, Tag 90 UND Tag 365!**

| Archetyp | Min/Tag | Tag | Prestige | IPS (Energy/s) | Verdient (Gesamt) | Sink-Quote | Shards | Cosmetic Prisms | Codex |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **Casual_F2P** | 15 | 30 | 7 | `3.119,9` | `44.863.645` | `97,2%` | 123 | 0 | 14/50 |
| **Casual_F2P** | 15 | 90 | 9 | `10.850,3` | `453.323.431` | `90,6%` | 58 | 0 | 32/50 |
| **Casual_F2P** | 15 | 365 | 11 | `34.174,9` | `6.649.830.316` | `62,1%` | 54 | 0 | 49/50 |
| **Regular_F2P** | 45 | 30 | 8 | `5.526,4` | `284.350.830` | `47,9%` | 153 | 0 | 20/50 |
| **Regular_F2P** | 45 | 90 | 10 | `17.095,9` | `2.730.781.026` | `47,6%` | 153 | 0 | 39/50 |
| **Regular_F2P** | 45 | 365 | 12 | `52.699,2` | `35.277.698.665` | `37,3%` | 153 | 0 | 50/50 |
| **Regular_Cosmetic_Spender** *(1.299 R$)* | 45 | 30 | **8** | **`5.526,4`** | **`284.350.830`** | **`47,9%`** | **153** | **519** | **20/50** |
| **Regular_Cosmetic_Spender** *(1.299 R$)* | 45 | 90 | **10** | **`17.095,9`** | **`2.730.781.026`** | **`47,6%`** | **153** | **519** | **39/50** |
| **Regular_Cosmetic_Spender** *(1.299 R$)* | 45 | 365 | **12** | **`52.699,2`** | **`35.277.698.665`** | **`37,3%`** | **153** | **519** | **50/50** |
| **Hardcore_F2P** | 180 | 30 | 10 | `9.603,0` | `1.714.486.752` | `78,1%` | 198 | 0 | 23/50 |
| **Hardcore_F2P** | 180 | 90 | 12 | `26.110,6` | `15.036.298.466` | `88,6%` | 164 | 0 | 42/50 |
| **Hardcore_F2P** | 180 | 365 | 14 | `81.006,7` | `202.945.516.526` | `66,3%` | 514 | 0 | 50/50 |

**Ehrliche Balancing-Beobachtung aus der Simulation:**  
Bei `Regular_F2P` sinkt die Energie-Sink-Quote an Tag 365 auf `37,3%` (da `PRESTIGE_COST_GROWTH = 3.2` zwischen Prestige 12 und 13 große Sparphasen erzeugt). **Empfohlene Live-Tuning-Option (erst nach echten Beta-Daten):** weitere kosmetische Monument-Sinks (`500M–5B Energy`) in Wave 2/3 ergänzen, damit Langzeit-Spieler oberhalb von Prestige 11 optionale Trophäen-Ziele haben.

## 3. Offizielle Roblox-Creator-Rewards (Stand 2025/2026) & Hypothetisches Finanzmodell

- **Plattformgebühr (In-Experience Passes & Dev Products):** `30%` Roblox-Anteil → **`70%` Netto-Robux** beim Creator.
- **Regional / Managed Pricing:** Automatische Kaufkraft-Anpassung (`30–100%`) im Creator Hub aktivierbar (erhöht globale Konversion bei geringeren R$/Kauf in Emerging Markets).
- **Creator Rewards** *(ersetzen seit 24. Juli 2025 die alten Engagement-Based Payouts!)*:
  - **Daily Engagement:** **5 Robux/Tag** pro qualifiziertem Active Spender (`>= $9,99 USD` in letzten 60 Tagen, `>= 10 min` Spielzeit, Experience unter den ersten 3 gestarteten in 24h).
  - **Audience Expansion:** **35%** der Robux-Käufe in den ersten 2 Monaten für attribuierte neue/zurückkehrende Nutzer (`60+` Tage inaktiv, `>= 10 min` am Join-Tag; erfordert ID-Verifizierung + `>= 100` Ø-DAU über 60 Tage).
- **DevEx-Wechselkurs:** Abhängig vom jeweils aktuellen offiziellen Roblox-DevEx-Programm *(Auszahlung unterliegt Mindest-Robux, Steuern, ID-Verifizierung & Policy-Prüfung — hier rein rechnerisch mit `0,0035 USD/R$` als konservativem Basiswert; aktuellen Kurs vor Planung auf `create.roblox.com/docs/production/earning-on-roblox` prüfen!)*.

### Rein hypothetische Monatsszenarien *(KEINE Prognose, KEIN Ist-Umsatz — aktueller Ist-Umsatz = `0 R$`!)*

Annahmen (hypothetisch): `DAU ≈ 8 × Avg-CCU`, Konversionsrate rein kosmetisch `1,0%–2,2%` DAU, Regional-Pricing-Mix senkt Brutto-ARPPU auf `~120 R$`/Monat, zzgl. hypothetischer Daily Engagement Rewards.

| Szenario *(HYPOTHETISCH)* | Ø-CCU | DAU (gesch.) | Brutto-IAP R$/Monat | Netto-IAP R$ (×0,70) | Creator Rewards R$/Monat *(grobe Schätzung)* | Gesamt Netto R$/Monat |
|---|---:|---:|---:|---:|---:|---:|
| **Ist-Stand (Pre-Launch)** | **0** | **0** | **0** | **0** | **0** | **0** |
| **A — Nische / Beta** | 100 | 800 | ~1.500–3.500 | ~1.050–2.450 | ~1.000–3.000 | ~2.050–5.450 |
| **B — Solider Hit** | 1.000 | 8.000 | ~20.000–55.000 | ~14.000–38.500 | ~12.000–36.000 | ~26.000–74.500 |
| **C — Break-Out** | 10.000 | 80.000 | ~240.000–650.000 | ~168.000–455.000 | ~120.000–360.000 | ~288.000–815.000 |
| **D — Front-Page Ziel** | 100.000 | 800.000 | ~2,5M–7,0M | ~1,75M–4,9M | ~1,2M–3,6M | ~2,95M–8,5M |

*Steuern, Gruppen-Splits, Rückerstattungen und Wechselkursänderungen sind NICHT abgezogen. Keine Spielwährung hat einen simulierten Echtgeldwert!*
