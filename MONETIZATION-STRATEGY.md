# MONETIZATION STRATEGY & RESEARCH — STEAL & SURVIVE 2027 (`v2.4.0-rc1`)

**Phase:** 8 (`ROBUX MONETIZATION & BUSINESS EMPIRE`) · **Stand:** `2026-12-05` · **Budget:** `CHF 0`  
**Leitprinzip:** **100 % Free-to-Play, 0 % Pay-to-Win, 0 % bezahlte Zufalls-Belohnungen (Lootboxes/Gacha), 0 erfundene Produkt-IDs.**

---

## 1. Strategische Säulen (30 koordinierte Business-Rollen)

Alle 30 geforderten Fachverantwortungen (CEO, CTO, CFO, CMO, Game Director, Monetization/Marketplace/Pricing/Economy/Analytics/Retention/Conversion Specialists, Product Manager, Shop & UI/UX Designers, Luau/Backend/DataStore/Security/Anti-Fraud/Mobile Engineers, CX, Community, Compliance, Market Research, QA, Release Manager, Quality Director) wurden direkt als koordinierte Arbeitsbereiche im selben Repository ohne Erfindung fiktiver Einzelagenten umgesetzt.

### Kernversprechen an Spieler & Roblox-Compliance
1. **Kein Pay-to-Win:** Kein Produkt erhöht Kampfkraft, Einkommens-Multiplikatoren (`IncomeMultiplier = 1.0`), PvP-Schaden (`PvpDamageMultiplier = 1.0`), Schilddauer (`ShieldBonusSeconds = 0`) oder Raid-Immunität.
2. **Keine bezahlten Zufalls-Items:** `HAS_PAID_RANDOM_ITEMS = false`. Jedes Developer Product liefert deterministische, exakt benannte Inhalte — vollständig konform mit der **Roblox Paid Random Items Richtlinie (Update 26. Mai 2026)** inklusive strenger Märkte (**AU, BE, NL, UK, BR**).
3. **Echte Währungstrennung:** `Shards` (Progression & Fusion) sind **ausschließlich erspielbar** (`HAS_PAID_PROGRESSION_CURRENCY = false`). Optionale Robux-Pakete liefern ausschließlich **`CosmeticPrisms`** für visuelle Themes, Skins & Dekor.
4. **Ethischer Shop (`ALLOW_FAKE_DISCOUNTS = false`, `ALLOW_FAKE_COUNTDOWNS = false`):** Keine falschen Streichpreise, keine manipulativen Countdown-Timer, keine Gameplay-unterbrechenden Kauf-Popups, klare Bestätigungsdialoge (`CreatePurchaseConfirmModal`).
5. **Keine erfundenen IDs:** **Alle `21` Produkte (`8` Game Passes + `13` Developer Products) besitzen `ID = 0` (`TODO_CREATOR_HUB`)**; reale Käufe bleiben deaktiviert, bis der Creator echte IDs im Roblox Creator Hub anlegt und verifiziert.

---

## 2. Verifizierte offizielle Roblox-2026-Wirtschaftsregeln (Stand `2026-12-04/05`)

| Programm / Regel | Verifizierter Stand 2026 | Primärquelle |
|---|---|---|
| **Marketplace-Anteil (Game Passes & Dev Products)** | **70 % Creator-Anteil / 30 % Roblox-Gebühr** *(Cross-Game-Verkäufe seit **30.05.2026** deaktiviert!)* | `create.roblox.com/docs/production/monetization/developer-products` |
| **Managed Regional Pricing** | Standardmäßig **aktiv** (bis zu 70 % günstiger in kaufkraftschwächeren Regionen, nie teurer). **Immer** Live-Preis via `MarketplaceService:GetProductInfo(id, InfoType).PriceInRobux` abrufen (`MonetizationService.GetRegionalPriceInfo`, 300 s TTL-Cache). | Roblox Creator Docs 2026 |
| **Standard DevEx-Kurs** | **`$0.0038 USD` / Earned Robux** (`$114 USD` pro `30.000` R$, gültig seit **05.09.2025**; vorher `$0.0035`). Minimum: `30.000` Earned R$, Alter 13+, verifizierte E-Mail, W-8/W-9, regelkonformes öffentliches Spiel. | `create.roblox.com/docs/production/monetization/developer-exchange` |
| **U.S. 18+ DevEx-Kurs** | **`$0.0054 USD` / Earned Robux** (`$162 USD` pro `30.000` R$, **`+42 %`**, gültig seit **08.06.2026**) für altersgeprüfte 18+-US-Spieler (ohne VPN) in **`R15 Only`**-Erlebnissen. | `create.roblox.com/docs/production/monetization/18-plus-devex-rate` |
| **Creator Rewards** *(ersetzt EBP seit 24.07.2025)* | **Daily Engagement:** `5 R$/Tag` pro Active Spender (`>= $9.99` in 60 Tagen) mit **`10+ Min.` Spielzeit** in einem seiner ersten 3 Spiele des Tages (60 Tage Haltefrist). **Audience Expansion:** `35 %` Anteil auf erste `$100` in 60 Tagen (`100+` Ø-DAU + ID-Verifikation). | `create.roblox.com/docs/creator-rewards` |
| **Experience Subscriptions** | Monatliche Verlängerung: ab `49+ R$` (`70 %`/Monat) oder Landeswährung `$2.99–$14.99` (`70 %` Monat 1, **`100 %`** ab Monat 2 in R$ nach Plattformgebühren; erfordert ID/Telefon-Verifikation). | Roblox Creator Docs (`monetization.md`) |
| **Roblox Plus** *(seit 30.04.2026, `$4.99/Mo.`)* | Ersetzt Premium für Neukunden; `250 R$/Mo. × 3 Mo.` bei In-Experience-Abschluss; bis zu `100 R$` pro Plus-Abo (`60+ Min./30d` in bezahlten Private Servers); `10–20 %` Roblox-finanzierte Rabatte ohne Creator-Abzug. | Roblox Monetization 2026 |
| **Paid Random Items Policy** | Update **26.05.2026**: exakte `%`-Wahrscheinlichkeiten (Summe `100 %`), dynamische Anzeige bei Luck/Pity, kein Nieten-Verlust, separate Prüfung von `ArePaidRandomItemsRestricted` & `IsPaidItemTradingAllowed`. **SS27 umgeht jedes Risiko durch 0 bezahlte Zufalls-Items.** | `devforum.roblox.com/t/4654622` |
| **Roblox Commerce / AMP / Price Optimization** | Optionale Expansionshebel nach Launch: Shopify-Merch (Creator 18+, US-Käufer 13+), automatische A/B-Preistests über Roblox Price Optimization sobald Traffic vorhanden ist. | Roblox Creator Docs 2026 |

---

## 3. Vollständiger Produktkatalog (`8` Game Passes + `13` Developer Products = `21` Items)

Alle 14 bestehenden Phase-7-Produkte wurden **rückwärtskompatibel erhalten** und durch 7 neue kosmetische/Supporter-Produkte erweitert (`src/shared/Config/Monetization.luau`). **Alle IDs = `0` (`TODO_CREATOR_HUB`).**

### A. Game Passes (`8` Stück — Einmalkauf, dauerhaft, 100 % kosmetisch)

| Key | Name | Vorgeschl. Preis | Netto Creator (70 %) | Kategorie | Tab | ID |
|---|---|---:|---:|---|---|---:|
| `VIP` | VIP Cosmetic Membership | `299 R$` | `209 R$` | `VIP` | `PASSES` | `0` |
| `SUPPORTER_BUNDLE` | Founder's Prism Pack | `499 R$` | `349 R$` | `VIP` | `PASSES` | `0` |
| `BASE_DECOR_PACK` *(NEU)* | Premium Base Decoration Pack | `199 R$` | `139 R$` | `Cosmetic` | `BASE` | `0` |
| `CREATURE_SKINS` | Exclusive Creature Appearance Pack | `249 R$` | `174 R$` | `Cosmetic` | `CREATURES` | `0` |
| `BASE_AUDIO_RADIO` | Neon Synth Base Moods | `249 R$` | `174 R$` | `Cosmetic` | `BASE` | `0` |
| `THEME_PACK` | Cosmic Themes Pack (2 Themes) | `149 R$` | `104 R$` | `Cosmetic` | `BASE` | `0` |
| `EMOTES_TRAILS` | Ultimate Animation Pack | `149 R$` | `104 R$` | `Cosmetic` | `ANIMATIONS` | `0` |
| `NAMETAGS` | Premium Nametag Collection | `99 R$` | `69 R$` | `Social` | `NAMETAGS` | `0` |

### B. Developer Products (`13` Stück — wiederholbar, deterministisch, 0 % Zufall)

| Key | Name | Vorgeschl. Preis | Netto Creator (70 %) | RewardType | Wert | ID |
|---|---|---:|---:|---|---|---:|
| `PRISM_PACK_SMALL` | Small Cosmetic Token Pack | `49 R$` | `34 R$` | `GrantPrisms` | `60 Prisms` (`1.22/R$`) | `0` |
| `PRISM_PACK_MEDIUM` | Medium Cosmetic Token Pack | `149 R$` | `104 R$` | `GrantPrisms` | `200 Prisms` (`1.34/R$`) | `0` |
| `PRISM_PACK_LARGE` *(NEU)* | Large Cosmetic Token Pack | `399 R$` | `279 R$` | `GrantPrisms` | `600 Prisms` (`1.50/R$`) | `0` |
| `BASE_THEME_UNLOCK` *(NEU)* | Premium Base Theme Token | `199 R$` | `139 R$` | `UnlockBaseTheme` | `cyberpunk_hq` *(Duplikat → `260 Prisms`)* | `0` |
| `CREATURE_APPEARANCE_BUNDLE` *(NEU)* | Creature Appearance Bundle | `299 R$` | `209 R$` | `UnlockCreatureBundle` | 4-teiliges Celestial-Set | `0` |
| `CELEBRATION_EFFECTS_PACK` *(NEU)* | Celebration Effects Pack | `99 R$` | `69 R$` | `UnlockCelebrationPack` | 3 Victory-VFX | `0` |
| `SEASONAL_COSMETIC_BUNDLE` *(NEU)* | Seasonal Cosmetic Bundle | `399 R$` | `279 R$` | `UnlockSeasonalBundle` | `frozen_citadel` + Krone + Trail + `120 Prisms` | `0` |
| `SHIELD_SKIN_AURORA` | Aurora Prism Shield Skin | `69 R$` | `48 R$` | `UnlockShieldSkin` | `aurora_prism` | `0` |
| `SERVER_PARTY_SURGE` | Host Server Golden Surge | `99 R$` | `69 R$` | `TriggerEvent` | `GoldenSurge` *(alle Spieler profitieren)* | `0` |
| `SERVER_BOSS_SUMMON` | Summon Co-op Void Titan | `149 R$` | `104 R$` | `TriggerEvent` | `VoidBossRaid` *(alle Spieler profitieren)* | `0` |
| `SERVER_PORTAL_KEY` | Open Astral Sky Portal | `199 R$` | `139 R$` | `TriggerEvent` | `SecretPortal` *(alle Spieler profitieren)* | `0` |
| `CREATOR_TIP_JAR` | Supporter Donation | `49 R$` | `34 R$` | `TipOnly` | `0` *(freiwillig)* | `0` |
| `ULTIMATE_SUPPORTER_TIP` *(NEU)* | Ultimate Supporter Donation | `999 R$` | `699 R$` | `TipOnly` | `0` *(freiwillig)* | `0` |

### C. Preis-Audit der 14 vorgeschlagenen Phase-8-Konzepte

Maschinenprüfbar hinterlegt in `Monetization.ProposedPricingAudit` (14/14 geprüft in Test `V24-012`):
- **13 Konzepte direkt übernommen**, **1 angepasst** (`Supporter Donation`: bestehendes `CREATOR_TIP_JAR` von `25 → 49 R$` gehoben für sauberen Netto-Betrag von `34 R$`).
- **Stärkung von Value-Anchors:** `CREATURE_SKINS` (`199 → 249 R$`), `EMOTES_TRAILS` (`119 → 149 R$`), `NAMETAGS` (`79 → 99 R$`), `PRISM_PACK_MEDIUM` (`129 → 149 R$`, `180 → 200 Prisms`) — exakt abgestimmt auf die 2026-Roblox-Medianpreise und regionale Kaufkraftskalierung.

---

## 4. VIP-System, Kreaturen-Kosmetik & 15 Basis-Themes

- **Rein kosmetisches VIP (`MonetizationService.GetVipCosmeticBenefits`):** `[VIP]`-Nametag, `gold_sovereign`-Profilrahmen, `trl_vip_gold_halo`-Trail, 2 VIP-Emotes & Zugang zum **neuen 3D VIP Social Lounge Pavilion** (`WorldLandmarkBuilder.luau`, `67.5°, r = 138`, Marmor/Gold/Metall/Fabric, **0 `Neon`/`ForceField`/`Glass`**, Schild `VIP SOCIAL LOUNGE • 100% COSMETIC • NO P2W`). Garantiert `IncomeMultiplier = 1.0`, `PvpDamageMultiplier = 1.0`, `ShieldBonusSeconds = 0`, `RaidBypassAllowed = false`.
- **Kreaturen-Kosmetik (`src/shared/Config/CosmeticsCatalog.luau`, `--!strict`):** Alle **8** Kategorien (`Color`, `Accessory`, `Armor`, `Wings`, `Crown`, `Trail`, `IdleAnim`, `Celebration`), **`24` Items** (mindestens **1 kostenloses F2P-Item pro Slot**, inkl. Day-7-Streak-Schal `acc_explorer_scarf`). `ValidateNoGameplayStats()` erzwingt `StatModifier == 0` und `PurelyCosmetic == true`.
- **Basis-Themes (`src/shared/Config/Upgrades.luau`):** **`15` visuelle Themes** (`7` bestehende + **`8` neue ikonische Themes**: `cyberpunk_hq`, `golden_palace`, `crystal_fortress`, `ancient_temple`, `space_station`, `tropical_paradise`, `frozen_citadel`, `void_sanctuary`). Identische Kollisionen, **0** Verteidigungs- oder Einkommensbonus.

---

## 5. Live-verifizierte GitHub- & Ökosystem-Recherche (`26` Repos, `api.github.com`, `2026-12-05`)

*(Ergänzend zu den `45` bereits in `docs/RESEARCH-EVALUATION-v22.md` & `ART-DIRECTION.md` dokumentierten Repos; `9` getestete 404-Slugs ausgeschlossen.)*

| # | Repository | Stars | Lizenz | Letztes Update | Bewertung & Status |
|---:|---|---:|---|---|---|
| 1 | `Roblox/creator-docs` | 935 | CC-BY-4.0 | 2026-12-05 | Offizielle Referenz für DevEx, Regional Pricing, ProcessReceipt |
| 2 | `Roblox/luau` | 6194 | MIT | 2026-12-04 | Aktiv genutzt (`luau 0.748` CLI VM, Compiler & Strict Analyzer) |
| 3 | `Roblox/rojo` | 1936 | MPL-2.0 | 2026-10-31 | Standard-Projektstruktur (`default.project.json`) |
| 4 | `Roblox/rbx-dom` | 205 | MIT | 2026-11-18 | XML/Binary DOM-Spezifikation (Referenz für `build-rbxlx.py`) |
| 5 | `MadStudioRoblox/ProfileStore` | 373 | Apache-2.0 | 2025-07-31 | **Bereits integriert** — Session-Locking für sichere DataStore-Receipts |
| 6 | `MadStudioRoblox/ProfileService` | 332 | Apache-2.0 | 2024-10-13 | Vorgänger von ProfileStore (Referenz für MetaTags/Receipt-Patterns) |
| 7 | `MadStudioRoblox/ReplicaService` | 71 | Apache-2.0 | 2024-10-16 | Optionale State-Replikation (eigene Remote-Struktur bleibt schlanker) |
| 8 | `Kampfkarren/selene` | 857 | MPL-2.0 | 2026-11-30 | Luau-Linter (`selene.toml` vorkonfiguriert) |
| 9 | `JohnnyMorganz/StyLua` | 2365 | MPL-2.0 | 2026-12-01 | Code-Formatter (`stylua.toml` vorkonfiguriert) |
| 10 | `Sleitnick/RbxUtil` | 481 | MIT | 2026-11-21 | **Bereits vendored** (`Signal`, `Trove`, `Spring`, `Shake`) |
| 11 | `paradoxum-games/lyra` | 160 | MIT | 2026-03-25 | Transaktionale DataStore-Alternative (Beobachtung für v3.x) |
| 12 | `nezuo/lapis` | 83 | MIT | 2025-02-12 | Leichtgewichtiger DataStore-Wrapper (ProfileStore bevorzugt) |
| 13 | `ffrostfall/ByteNet` | 188 | MIT | 2025-08-01 | Buffer-Networking (für >100 Spieler/Server interessant) |
| 14 | `1Axen/blink` | 207 | MIT | 2026-11-19 | IDL-basierter Luau-Netzwerkcompiler |
| 15 | `red-blox/zap` | 192 | MIT | 2026-06-23 | High-Throughput-Event-Serializer |
| 16 | `UpliftGames/wally` | 524 | MPL-2.0 | 2026-10-12 | Package-Manager (`wally.toml` vorhanden) |
| 17 | `rojo-rbx/rokit` | 534 | MIT | 2026-09-27 | Toolchain-Manager (`rokit.toml` vorhanden) |
| 18 | `lune-org/lune` | 1007 | MPL-2.0 | 2026-11-30 | Standalone-Luau-Runtime für lokale CI-Pipelines |
| 19 | `GameAnalytics/GA-SDK-ROBLOX` | 74 | MIT | 2026-10-07 | Optionales Drittanbieter-SDK (offizielles Roblox Analytics bevorzugt für 0 HTTP-Risiko!) |
| 20 | `PlayFab/LuaSdk` | 42 | Apache-2.0 | 2022-05-18 | **ARCHIVIERT** — **nicht verwenden!** |
| 21 | `evaera/Cmdr` | 556 | MIT | 2026-11-26 | Admin-/Moderation-Konsole (optional für LiveOps) |
| 22 | `Data-Oriented-House/Squash` | 67 | MIT | 2026-01-04 | Binäre Serialisierung (DataStore-Kompression bei Bedarf) |
| 23 | `osyrisrblx/t` | 337 | MIT | 2025-03-11 | Runtime-Typechecker (ergänzt `Sanitizer.luau`) |
| 24 | `dphfox/Fusion` | 832 | MIT | 2026-02-02 | Reaktives UI-Framework (native `Components.luau` hat 0 Overhead) |
| 25 | `centau/vide` | 375 | MIT | 2026-10-26 | Reaktive UI-Library (Referenz) |
| 26 | `Quenty/NevermoreEngine` | 645 | MIT | 2026-12-02 | Bewährte Modul-Architekturmuster |

*Entscheidung (Budget CHF 0 & maximale Sicherheit):* Keine unnötigen neuen Drittanbieter-Dependencies oder externe HTTP-SDKs hinzugefügt; `ProfileStore`, `RbxUtil` und native Roblox-APIs (`MarketplaceService`, `PolicyService`, `AnalyticsService`) decken 100 % aller Anforderungen mit **0 Sicherheitsrisiko** ab.
