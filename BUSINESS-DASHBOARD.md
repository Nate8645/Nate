# BUSINESS & REVENUE DASHBOARD + FIRST REVENUE STRATEGY (`v3.0.0-rc1`)

**Zugriff:** Nur autorisierter Creator (`game.CreatorId` in Live-Servern via `RevenueAnalyticsService.GetDashboardSnapshot` & `[F8]` DevDiagnostics + offizielles Roblox Creator Hub Dashboard).  
**Stand:** `2026-12-05` · **Live-Spielerdaten:** **`NICHT VERFÜGBAR (vor Veröffentlichung — 0 echte Spieler / 0 R$ Umsatz!)`**

---

## 1. Autorisiertes Creator-Dashboard (Live-Felder vs. aktueller Status)

| Metrik | Quelle (`RevenueAnalyticsService` / Creator Hub) | Aktueller Live-Wert | Status / Label |
|---|---|---:|---|
| **Daily Active Players (DAU)** | `DAU` / Creator Hub Acquisition | `—` | `UNAVAILABLE (Pre-Launch)` |
| **Monthly Active Players (MAU)** | `MAU` / Creator Hub | `—` | `UNAVAILABLE (Pre-Launch)` |
| **Concurrent Players (CCU)** | Roblox Server-Instanzen / Creator Hub | `—` | `UNAVAILABLE (Pre-Launch)` |
| **Returning Players / Return Rate** | `ReturningPlayers`, `ReturnRate` | `—` | `UNAVAILABLE (Pre-Launch)` |
| **Ø Session-Dauer** | `AvgSessionDurationSec` | `—` | `UNAVAILABLE (Pre-Launch)` |
| **Bounce `< 60s` / `61–180s`** | `BounceUnder60s`, `Bounce61To180s` | `—` | `UNAVAILABLE (Pre-Launch)` |
| **Tutorial-Abschlussquote** | `TutorialCompletions`, `TutorialCompletionRate` | `—` | `UNAVAILABLE (Pre-Launch)` |
| **D1 / D7 / D30 Retention** | `D1Retained`, `D7Retained`, `D30Retained` | `—` | `UNAVAILABLE (Pre-Launch)` |
| **Robux-Umsatz (Brutto / Netto `70%`)** | `GrossRobuxTotal`, `NetCreatorRobuxTotal` | `0 R$` | `21/21 IDs = 0 (deaktiviert)` |
| **Purchase Conversion Rate** | `PurchaseConversionRate` | `—` | `UNAVAILABLE (Pre-Launch)` |
| **Beliebteste Produkte** | `TopProducts` | `—` | `UNAVAILABLE (Pre-Launch)` |
| **Server-Gesundheit / Frame-Zeit** | `AvgServerFrameMs` + `ServerHealthService` | `—` | `UNAVAILABLE (Pre-Launch)` |
| **Technische Fehler / Kauffehler** | `TechnicalErrors`, `FailureCounts` | `—` | `UNAVAILABLE (Pre-Launch)` |
| **Spieler-Feedback** | `FeedbackService` + Community-Board | `0` | `UNAVAILABLE (Pre-Launch)` |

*(Offline-Simulatoren liefern ausschließlich `SIMULATED_PROJECTION` — niemals echte Spielerwerte!)*

---

## 2. First Revenue Strategy (erster legitimer Robux-Umsatz — ohne Garantien!)

**Reihenfolge der Prioritäten:**
1. **Stabiles, unterhaltsames Gratis-Spiel zuerst:** Spieler kaufen nur optionale Kosmetik in Spielen, die ihnen kostenlos Spaß machen (`0` P0/P1-Bugs, `< 60s` Bounce senken, flüssig auf GT 1030 & Handys).
2. **Echte organische Akquise (`CHF 0`):** 2–5 starke Thumbnails, 2P/4P-Koop (*Intentional Co-Play Days*), 3×/Woche echte kurze Gameplay-Clips (TikTok/Shorts/Reels).
3. **Vertrauen & Transparenz:** 100 % kosmetisch, **0 % Pay-to-Win**, **0 bezahlte Lootboxen**, klares Bestätigungs-Modal mit exaktem Preis (`Regional Pricing` aktivieren!).
4. **Einstiegsfreundliche Produkte zuerst aktivieren (falls du klein starten willst):**
   - `PRISM_PACK_SMALL` (`49 R$`) · `SHIELD_SKIN_AURORA` (`69 R$`) · `NAMETAGS` (`99 R$`) · `SERVER_PARTY_SURGE` (`99 R$`, Geschenk für den ganzen Server!) · `VIP` (`299 R$`, rein kosmetische VIP Social Lounge!).
5. **Wiederkehrende Spieler:** Die meisten legitimen Erstkäufe kommen von **D3–D14-Wiederkehrern**, nicht in Minute 1!

---

## 3. Verifizierte **Roblox DevEx-Anforderungen 2026** *(live geprüft `2026-12-05`)*

*Quellen: `create.roblox.com/docs/production/monetization/developer-exchange`, Roblox Support (Stand 2026).*

- **Wichtige Trennung:** **Robux-Umsatz** ≠ **Netto-Earned-Robux (`70 %`)** ≠ **auszahlbares Echtgeld**! Nur *Earned Robux* aus eigenen Spielen/Verkäufen zählen (gekaufte/geschenkte Robux sind ausgeschlossen).
- **Mindestbetrag:** **`30,000` Earned Robux** pro Auszahlung (*max. 1 Antrag pro Kalendermonat*).
- **Kurse (2026):**
  - **Standard-Kurs** *(ab 05.09.2025)*: **`$0.0038 USD / R$`** → `30,000 R$ = $114 USD` *(~`97.28 CHF` bei `1 USD = 0.8533 CHF`, **vor Bank-/Tipalti-Gebühren & Schweizer Steuern/AHV!**)*.
  - **US 18+ Kurs** *(ab 08.06.2026)*: **`$0.0054 USD / R$`** → `30,000 R$ = $162 USD` *(nur qualifizierte Käufe altersgeprüfter US-Spieler 18+; **erfordert R15-Avatare** — keine R6-Option!)*.
- **Voraussetzungen:** Mind. **13 Jahre** (Minderjährige mit Zustimmung der Eltern), Account in einwandfreiem Zustand, verifizierte E-Mail, **echter gesetzlicher Name** *(keine Spitznamen!)*, gültiges DevEx-Portal-Konto (Tipalti — **innerhalb 1 Woche** nach Einladung abschließen!), **IRS-Formular W-8** *(für Nicht-US-Steuerzahler inkl. Schweiz!)*, **Spiel muss während des gesamten DevEx-Verfahrens auf Public stehen!**. *Kein Roblox Plus/Premium für DevEx erforderlich.*

---

## 4. Simulierte Szenarien (`SIMULATED_PROJECTION` — **KEINE Einkommensgarantie & kein Zeitrahmen!**)

*Aus `python3 scripts/simulate-revenue.py` (`70 %` Creator-Anteil, `$0.0038/R$`, `1 USD = 0.8533 CHF`, vor Steuern/Gebühren):*

| Szenario *(angenommene DAU)* | Konservativ *(Monat, Netto-CHF)* | Moderat / Basis *(Monat, Netto-CHF)* | Optimistisch *(Monat, Netto-CHF)* | DevEx `30k R$` Schwelle |
|---|---:|---:|---:|---|
| **100 DAU** | `~9 CHF` | `~30 CHF` | `~85 CHF` | Erst nach mehreren Monaten kumuliert |
| **1,000 DAU** | `~90 CHF` | `~300 CHF` | `~850 CHF` | Monatlich möglich *(im Basis-Szenario)* |
| **10,000 DAU** | `~900 CHF` | `~2,996 CHF` | `~8,500 CHF` | Monatlich möglich |
| **100,000 DAU** | `~9,000 CHF` | `~29,961 CHF` | `~85,000 CHF` | Monatlich möglich *(Vollzeit-Studio-Level)* |

*(Vollständige Tabellen & Formelherleitung siehe `REVENUE-FORECAST.md`.)*
