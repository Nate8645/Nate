# ROAD TO ONE MILLION PLAYERS — STEAL & SURVIVE 2027 (`v3.0.0-rc1`)

**Stand:** `2026-12-05` · **Budget:** `CHF 0` *(100 % organisches Wachstum)* · **Ergänzung:** `BUSINESS-DASHBOARD.md` (First Revenue Strategy & DevEx 2026)  
**Operativer Aufwand (Richtwerte):** `10–100` Spieler = *~2–3 h/Woche (Solo)* · `1K–10K` = *~5–10 h/Woche (Solo)* · `100K` = *~15–25 h/Woche + freiwillige Moderation* · `1M` = *Vollzeit-Mini-Team / Co-Creator empfohlen (Burnout-Schutz!)*.

> ⚠️ **Keine Wachstumsgarantie!** Die meisten neuen Roblox-Spiele bleiben klein, wenn Retention oder Discovery nicht greifen. **Wichtige Begriffs-Trennung** *(niemals verwechseln!)*:
> - **Total Visits:** Kumulative Anzahl aller Spielbeitritte seit Start *(1 Spieler mit 20 Sessions = 20 Visits!)*. **`1,000,000 Visits ≠ 1,000,000 CCU!`**
> - **Unique Players:** Eindeutige Roblox-Konten, die jemals beigetreten sind.
> - **MAU / DAU:** Eindeutige aktive Spieler pro Monat / pro Tag.
> - **CCU (Concurrent Users):** Spieler, die **in derselben Sekunde gleichzeitig online** sind.

---

## Realistische Meilenstein-Matrix (`10` → `1,000,000` Unique Players)

| Meilenstein *(Unique Players)* | Typ. Total Visits | Typ. DAU-Band* | Typ. CCU-Band* | Akquise-Hebel (`CHF 0`) | Retention-Ziel *(Hypothese)* | Content & Infra | Community & Security | Mögliches Monats-Szenario *(Basis-Sim IAP, **KEINE Garantie!**)* | Hauptrisiko |
|---|---|---|---|---|---|---|---|---|---|
| **10** *(Private Beta)* | 25–80 | 3–10 | 1–6 | Freunde, Familie, manuelle Beta-Tester | Bugs finden, `<60s` Bounce prüfen | 1 Server (`8p`), alle 100 Kreaturen bereit | Direktes 1:1-Feedback, Studio-Logs | `0 CHF` *(IDs optional aus)* | Unentdeckte Bugs beim Spawn / Save |
| **100** | 300–1,000 | 15–50 | 2–10 | Erste 3–6 TikTok/Shorts Clips, Roblox Search, Freunde-Invites | Tutorial-Abschluss messen, erste Wiederkehrer | 1–2 Server, `ProfileStore` stabil | Roblox Community eröffnet, FAQ gepinnt | `~5–15 CHF` *(unter DevEx-Min.)* | Zu wenig Spieler für volle 8p-Lobbys |
| **1,000** | 3K–10K | 100–350 | 5–25 | Konsistente 3×/Woche Shorts, erste Micro-Creator-Previews | Erste echte `D1`/`D7`-Kurve + Co-Play-Tage | `5–10` Server, 1. Live-Event (`48 h`) | Erste Community-Votings, Bug-Triage | `~30–100 CHF` *(DevEx nach ~3 Mo. bei 100 DAU)* | Hoher `<60s` Bounce stoppt Home-Empfehlungen |
| **10,000** | 35K–120K | 800–2,500 | 40–150 | **Home „Recommended for You“ Retrieval**, 2–5 Thumbnails (`Thumbnail Personalization` ab ~1k DAU!) | `D1`, `D2–7`, `D8–28` optimieren; 1. UX-Experiment | `20–40` Server, monatliche Roadmap-Updates | Aktive freiwillige Moderatoren-Richtlinien | `~250–750 CHF` *(ab ~1k DAU DevEx-Schwelle realistisch)* | Fehlende Update-Kontinuität nach Start-Hype |
| **100,000** | 400K–1.5M | 6K–18K | 300–1,200 | Stabile Home-Empfehlungen + wiederkehrende Live-Events + organische Creator-Videos | Starke `D8–28`-Kohorten (28-Tage-Update 2026!), 13 Sprachen Native-QA | `150+` Server, `CrossServerService` / Shards (`BudgetTracker`) | Klare Moderations-Eskalation, Creator-Kit, halbjährliches Security-Audit | `~1,800–5,400 CHF` *(z. B. 10k DAU = `2,996 CHF` Basis-Sim)* | Exploit-Wellen, DataStore-Spikes, Copycats |
| **1,000,000** | 5M–20M+ | 40K–150K | 2K–12K | Globaler Multi-Sprach-Momentum-Loop (Home + Co-Play + Saison-Events + internationale Creator) | Hohe 28-Tage-Bindung, neue Biome/Kreaturen (`CONTENT-ROADMAP-2027.md`) | `1,000+` Server (`simulate-scale.py` 1M-architektur-geprüft) | Geschultes Community-/Safety-Team, lokalisierte Events, strikte Policy-Compliance | `~12,000–45,000+ CHF` *(100k DAU = `29,961 CHF` Basis-Sim, vor Steuern!)* | Burnout (Solo-Team!), Content-Dürre, Algorithmen-Wechsel |

*\*Typische Bänder hängen stark von Spiel-Dauer & Rückkehrrate ab (grobe Faustformel: `CCU ≈ DAU × (Ø Min./Tag ÷ 1,440)` — z. B. `10,000 DAU × 20 Min. ÷ 1,440 ≈ 139 CCU`!). Alle CHF-Werte stammen direkt aus `scripts/simulate-revenue.py` (`$0.0038/R$`, `1 USD = 0.8533 CHF`, **vor Steuern/AHV/Bankgebühren, ohne Einkommensgarantie**).*
