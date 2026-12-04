# MONETIZATION 3.0 — Fair, Zero-P2W, Roblox-Konform & Creator-Hub-Ready

> **Version:** `v2.0.0-rc1` (`src/shared/Config/Monetization.luau`)  
> **Fair-Play-Audit (Phase 3):** **`SHARD_PACK_*` vollständig entfernt** und durch rein kosmetische **`PRISM_PACK_*`** (`CosmeticPrisms` — **niemals** für Fusion oder Progression nutzbar!) ersetzt. `simulate-economy.py` verifiziert **`0,0 %` Gameplay-Abstand** an Tag 30/90/365!  
> **0 Pay-to-Win · 0 bezahlte Zufallsbelohnungen (keine Lootboxen/Gacha) · `600s` & `2/h` Event-Caps · Pass Free Trial Trennung (Dez 2026) · 0 erfundene IDs (`ID = 0`).**

---

## 1. Marktdaten & Preis-Benchmark (Stand November/Dezember 2026)

Basierend auf der November-2026-Auswertung von **21.300 Game Passes über 2.905 Chart-Spiele** (`bloxfa.st/guides/roblox-gamepass-prices`):

| Kennzahl / Wettbewerber | VIP / Haupt-Pass | Typische Pass-Anzahl | Preis-Spanne |
|---|---:|---:|---|
| **Markt-Median (2.905 Chart-Spiele)** | **299 R$** | **6 – 6,5 Passes** | **79 R$** (günstigster) – **499 R$** (höchster) |
| Top-Earner-Spiele (Median) | 299 – 480 R$ | 6 – 8 Passes | Top-Pass ~800 R$, ~98 Dev Products |
| *Toilet Tower Defense* | 229 R$ | — | — |
| *Sol's RNG* | 249 R$ | — | — |
| *Anime Adventures / TSB* | 299 R$ | — | — |
| *Steal a Brainrot* | 375 – 499 R$ | — | — |
| *Pet Simulator 99* | 400 R$ | — | — |
| *Adopt Me!* | 480 R$ | — | — |
| **STEAL & SURVIVE 2027 (unser Setup)** | **299 R$** | **7 Passes** | **79 R$ – 499 R$** (alle enden auf `9`!) |

### 2026 Roblox-Plattform-Vorteile (bereits im Code berücksichtigt!)
- **Dynamic Live Pricing (`MarketplaceService:GetProductInfo`):** `PanelsController.luau` liest echte Live-Preise clientseitig aus, sobald `ID > 0` gesetzt ist — **keine hartcodierten Shop-Preise im Live-Betrieb!**
- **Regional / Managed Pricing (30–100 %):** Im Creator Dashboard für jeden Pass/Produkt aktivieren (erhöht globale Conversion massiv).
- **Roblox Plus (10–20 % Rabatt) & Shop Discounts (seit 9. Sep. 2026):** Roblox trägt den Rabatt — Creator erhalten weiterhin **volle 70 %** vom Basispreis!
- **DevEx-Auszahlung (Stand Dez. 2026):**
  - Standard-Rate: **$0.0038 / R$** ($114 pro 30.000 Earned Robux)
  - **U.S. 18+ Rate (seit 8. Juni 2026):** **$0.0054 / R$** ($162 pro 30.000 Earned Robux) — **erfordert 100 % R15-Avatare** (im Projekt fest eingeplant!).
- **Cross-Game Pass Sales:** Seit 30. Mai 2026 von Roblox deaktiviert — alle Käufe erfolgen direkt In-Experience über unsere server-verifizierten Prompts.

---

## 2. Creator-Dashboard-Tabelle: 7 Game Passes (Kosmetik & VIP)

> **Alle `GamePassId` stehen aktuell bewusst auf `0`.** Nach dem privaten Erst-Upload auf Roblox im Creator Dashboard anlegen und die echten IDs in `src/shared/Config/Monetization.luau` eintragen.

| # | Interner Key | Name (Copy-Paste) | Vorgeschlagener Preis | Badge | Kategorie | Exakte Funktion & In-Game-Vorteile | `GamePassId` |
|---:|---|---|---:|---|---|---|---:|
| 1 | `NAMETAGS` | `Holographic Nametags` | **79 R$** | `STARTER` | Cosmetic | Schaltet 3 animierte Chat-/Base-Titel frei (`[NEON]`, `[CYBER]`, `[PHANTOM]`). 0 Gameplay-Werte. | `0` *(offen)* |
| 2 | `EMOTES_TRAILS` | `Emotes & Neon Trails` | **119 R$** | `FUN` | Social | Schaltet stylische Sprint-Trails (`cyan_ribbon`, `plasma_spark`) & Emote-Partikel frei. | `0` *(offen)* |
| 3 | `THEME_PACK` | `Mythic Base Themes` | **149 R$** | `STYLE` | Cosmetic | Schaltet die Premium-Architektur-Themes `void_mythic` & `aurora_citadel` frei. | `0` *(offen)* |
| 4 | `CREATURE_SKINS` | `Creature Skin Vault` | **199 R$** | `COLLECTOR` | Cosmetic | Schaltet direkte kosmetische Skins (`crystal_frost`, `solar_ember`, `holo_wire`) für jede gefangene Kreatur frei. | `0` *(offen)* |
| 5 | `BASE_AUDIO_RADIO` | `Neon Synth Base Moods` | **249 R$** | `CHILL` | Social | Schaltet 4 eigene Synth-Ambient-Moods (`cyber_chill`, `solar_dusk`, `cryo_aurora`, `void_pulse`) im Settings-Menü frei. | `0` *(offen)* |
| 6 | `VIP` | `VIP Sovereign` | **299 R$** | `POPULAR` | VIP | Goldene `[VIP]`-Krone, exklusives `solar_gold` Base-Theme, goldener Trail, VIP-Courtyard-Dekor & Hologramm-Celebration. **Kein P2W-Kampf-/Raid-Vorteil!** | `0` *(offen)* |
| 7 | `SUPPORTER_BUNDLE` | `Founder Supporter Pack` | **499 R$** | `BEST VALUE` | VIP | Unterstützer-Bundle: exklusives `prism_palace` Theme, `[FOUNDER]`-Krone, `astral_ink` Kreaturen-Skin & `prismatic_star` Trail. | `0` *(offen)* |

---

## 3. Creator-Dashboard-Tabelle: 7 Developer Products (Direkt & Co-op)

> Verarbeitet über **`MarketplaceService.ProcessReceipt`** mit strikter **Idempotenz** (`ProcessedReceipts[PurchaseId]` gespeichert *vor* `PurchaseGranted`) — verhindert Doppelbuchungen bei Disconnects oder Retries!

| # | Interner Key | Name (Copy-Paste) | Preis | Badge | `RewardType` | Exakte Funktion (100 % deterministisch!) | `ProductId` |
|---:|---|---|---:|---|---|---|---:|
| 1 | `CREATOR_TIP_JAR` | `Support the Creator (Tip)` | **25 R$** | `THANK YOU` | `TipOnly` | Freiwilliges Trinkgeld ohne Spielvorteil (transparent ausgewiesen!). | `0` *(offen)* |
| 2 | `PRISM_PACK_SMALL` | `60 Cosmetic Prisms` | **49 R$** | `COSMETIC ONLY` | `GrantPrisms (60)` | Garantiert exakt **60 reine Cosmetic Prisms** — **NUR** für visuelle Themes, Trails & Dekor (niemals Fusion/Progression!). *(Ersetzt v1 `SHARD_PACK_SMALL`.)* | `0` *(offen)* |
| 3 | `SHIELD_SKIN_AURORA` | `Aurora Prism Shield Skin` | **69 R$** | `PERMANENT` | `UnlockShieldSkin` | Schaltet die regenbogenfarbene Aurora-Kuppel-Optik für das Base-Schild frei (identische Dauer/Cooldown!). | `0` *(offen)* |
| 4 | `SERVER_PARTY_SURGE` | `Host Server Golden Surge` | **99 R$** | `SHARED FUN` | `TriggerEvent (GoldenSurge)` | Startet `GoldenSurge` für **ALLE Spieler** auf dem Server (`600s` Server-Cooldown, max. `2/h` pro Spieler!). | `0` *(offen)* |
| 5 | `PRISM_PACK_MEDIUM` | `180 Cosmetic Prisms` | **129 R$** | `BEST VALUE` | `GrantPrisms (180)` | Garantiert exakt **180 reine Cosmetic Prisms** (+14 % Bonus ggü. 3× Small Pack) — **NUR** für Kosmetik! *(Ersetzt v1 `SHARD_PACK_MEDIUM`.)* | `0` *(offen)* |
| 6 | `SERVER_BOSS_SUMMON` | `Summon Co-op Void Titan` | **149 R$** | `CO-OP` | `TriggerEvent (VoidBossRaid)` | Beschwört den **Co-op Void Boss für den gesamten Server** (`600s` Server-Cooldown, max. `2/h` pro Spieler!). | `0` *(offen)* |
| 7 | `SERVER_PORTAL_KEY` | `Open Astral Sky Portal` | **199 R$** | `EVENT` | `TriggerEvent (SecretPortal)` | Öffnet das **Astral Secret Sky Portal für den gesamten Server** (`600s` Server-Cooldown, max. `2/h` pro Spieler!). | `0` *(offen)* |

### Neu in Monetization 3.0 (`v2.0.0-rc1`)
- **Pass Free Trial Trennung (Dez 2026):** `MonetizationService.luau` nutzt `GetPassOwnershipAsync` (mit Fallback auf `UserOwnsGamePassAsync`) und trennt strikt zwischen `IsOwned` (permanent) und `IsTrial` (`data.ActivePassTrials`).
- **VIP-Server-Spam-Schutz:** Alle 3 `TriggerEvent`-Produkte prüfen serverseitig **`600 s` Server-Cooldown** und **`max. 2 / Stunde` pro Spieler** (`NotProcessedYet` bei Sperre — kein Robux-Verlust!).
- **Purchase-Throttle + Nonce:** `SecurityService` begrenzt Kaufanfragen auf 1× alle `6 s` inkl. Nonce-Tracking.
- **Creator Rewards (seit 24. Juli 2025):** **5 R$/Tag** pro Active Spender (`>= 10 min`) + **35 % Audience Expansion** (2 Monate) — Details & hypothetische Szenarien in [`GLOBAL_ECONOMY.md`](GLOBAL_ECONOMY.md).
- **Automatische Prüfung:** `.\VALIDATE-MONETIZATION.ps1` + `tests/run_v2_suite.luau` (`14_MonetizationSec`: 23/23 PASS).

---

## 4. Preis-Psychologie & Kauf-Celebration

- **Preisstufen:** Reflex-Käufe (`25–79 R$`), überlegte Käufe (`99–249 R$`), Supporter-Anker (`299–499 R$`).
- **Kauf-Celebration:** Jeder abgeschlossene Pass- oder Produktkauf löst serverseitig `Remotes.Celebration` → `VisualEffectsController.ShowCelebration()` aus (holografisches Vollbild-Banner + animiertes Konfetti + Fanfare `prestige_ascend`).
- **Minderjährigen- & Policy-Schutz:**
  - `PolicyService:GetPolicyInfoForPlayerAsync()` wird pro Spieler beim Join geprüft (`MonetizationService.IsPaidRandomRestricted`).
  - Keine bezahlten Zufallspakete → weltweit compliant (inkl. Belgien, Niederlande, UK, Australien).
  - Kein Kaufzwang bei Quests, Tutorial, Events oder dem kostenlosen Freundesbonus (`+10 %/Freund`, max. `+40 %`).
  - Bei `ID = 0` erfolgt **kein** kaputter Prompt, sondern ein sauberer Hinweis im Toast.

---

## 5. Nach dem Publish: IDs in 2 Minuten eintragen

1. Spiel privat auf Roblox veröffentlichen (erst nach deiner ausdrücklichen Freigabe!).
2. Im **Creator Hub → Monetization → Passes / Developer Products** die 7 Passes & 7 Products anlegen und **Regional Pricing** aktivieren.
3. IDs in `src/shared/Config/Monetization.luau` eintragen.
4. `.\BUILD-GAME.ps1` und `.\RELEASE-CHECK.ps1 -AllowConfiguredIds` ausführen.
5. Studio-Test **S11** (`docs/STUDIO_QA_PLAYBOOK.md`) durchführen.
