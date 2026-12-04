# ANALYTICS_PLAN.md — Privacy-Safe Telemetry, KPIs & A/B-Test-Plan (`v2.0.0-rc1`)

> **Datenschutz & Jugendschutz:** Ausschließlich offizielles **Roblox `AnalyticsService`** (`src/server/Services/AnalyticsServiceWrapper.luau`). **Kein** externes Tracking, **kein** `HttpService`-Export, **keine** PII (Namen/Chat/E-Mail), **kein** manipulatives Profiling Minderjähriger.

## 1. Implementierte Events (`AnalyticsServiceWrapper.luau`)

| Kategorie | Roblox API | Tracking-Inhalt |
|---|---|---|
| **Onboarding Funnel (7 Steps)** | `LogOnboardingFunnelStepEvent` | 1 `Joined` → 2 `CollectedFirstCreature` → 3 `DeployedFirstCreature` → 4 `CollectedFirstVaultEnergy` → 5 `FirstBaseUpgrade` → 6 `ActivatedBaseShield` → 7 `CompletedFirstFusionOrEvent` |
| **Economy Sources & Sinks** | `LogEconomyEvent` | Währungen: `Energy`, `Shards`, `CosmeticPrisms` (streng getrennt!), inkl. `TransactionType` & `ItemSKU` |
| **Progression Milestones** | `LogProgressionStartEvent` / `Complete` | Prestige-Aufstieg, Codex-Stufen, Crafting-Meilensteine, Welt-Freischaltungen |
| **Custom Events** | `LogCustomEvent` | `CreatorTip`, Event-Überleben, Boss-Sieg, Clan-Gründung, Opt-In PvP |

## 2. Nordstern-KPIs & Zielkorridore *(Ziele, KEINE Ist-Werte — Ist-Werte vor Launch: `unbekannt`!)*

| KPI | Aktueller Ist-Wert | Ziel Private Beta | Ziel Front-Page |
|---|---|---|---|
| **Home Recommendation QPTR** | `unbekannt` (nicht live) | `>= 1,8%` | `>= 3,5%` |
| **Onboarding Step 1 → Step 4 (< 60s)** | `unbekannt` | `>= 65%` | `>= 80%` |
| **Ø Session-Länge** *(Creator Rewards Schwelle: 10 min!)* | `unbekannt` | `>= 12 min` | `>= 22–35 min` |
| **Day-1 Retention (D1)** | `unbekannt` | `>= 18%` | `>= 30%` |
| **Day-7 Retention (D7)** | `unbekannt` | `>= 6%` | `>= 14%` |
| **Day-30 Retention (D30)** | `unbekannt` | `>= 2%` | `>= 5%` |
| **Like-Ratio (Rating)** | `unbekannt` | `>= 85%` | `>= 92%` |
| **Server Crash / Error Rate** | `unbekannt` (lokal: 0) | `< 0,2%` | `< 0,05%` |
| **DataStore Save Failure Rate** | `unbekannt` (lokal: 0) | `< 0,1%` | `< 0,02%` |
| **Client-Crash-Rate (Low-End Mobile)** | `unbekannt` | `< 1,5%` | `< 0,5%` |

## 3. Privacy-Safe A/B-Test-Plan (`GetExperimentVariant`)

Deterministische Zuteilung per `Resilience.GetRolloutBucket("exp:<key>", userId)` (keine Cookies, keine PII, konsistent über alle Server & Sub-Places). **Ethik-Regel:** Niemals unterschiedliche Preise für dasselbe Produkt an Minderjährige oder unfaire Kampf-/Einkommensvorteile testen!

| Experiment-Key | Varianten | Primär-Metrik | Guardrail-Metrik | Min. Sample |
|---|---|---|---|---|
| `exp:tutorial_arrow_style` | `beam_plus_banner` vs. `beam_only` | Onboarding Step 2 % | `< 2%` Skip-Frust | 1.000 Joins/Arm |
| `exp:event_cadence` | `150s` vs. `180s` vs. `210s` | Ø Session-Länge | Server Frame-Time | 2.000 Sessions/Arm |
| `exp:codex_card_layout` | `grid_3col` vs. `grid_4col` | Mobile Codex-Interaktion | Touch-Fehlklicks | 1.500 Mobile/Arm |
| `exp:weather_cycle_sec` | `180s` vs. `240s` | Like-Ratio & Session | Low-End FPS | 2.000 Sessions/Arm |
| `exp:thumbnail_studio` | Roblox Native Thumbnail Test (3 Varianten) | QPTR | Bounce `< 30s` | Roblox-Dashboard |

## 4. Mess-Disziplin
- Jedes Experiment läuft mindestens **7 Tage** (Wochenend-/Samstags-Effekt abdecken).
- Kein „Peeking" & Abbrechen nach 2 Stunden; Stopp nur bei verletzter Guardrail-Metrik (Crash-Rate / Error-Spike).
