# FINAL PRODUCT CATALOG — STEAL & SURVIVE 2027 (`v3.0.0-final-rc`)

**Quelle:** `src/shared/Config/Monetization.luau` · `CosmeticsCatalog.luau` · `Upgrades.luau`  
**Fair-Play-Garantie:** **`HAS_PAID_RANDOM_ITEMS = false`** · **0 % Pay-to-Win** · **0 bezahlte Lootboxen**  
**Status:** **Alle `21 / 21` Produkt-IDs stehen auf `0` (KEINE erfundenen IDs!).** Unkonfigurierte Produkte erscheinen im Live-Shop sicher als **`UNAVAILABLE`** und sind deaktiviert, bis du echte Creator-Hub-IDs einträgst!

---

## 1. Game Passes (`8` dauerhafte Konto-Käufe — `MarketplaceService:UserOwnsGamePassAsync`)

*Hinweis Roblox 2026: Cross-Game-Pass-Verkäufe wurden ab 30.05.2026 deaktiviert — alle Passes gehören direkt zu deiner Experience. Icons `<= 512×512 px` (Motiv mittig im Kreis).*

| # | Key | Produktname | Vorgeschl. Preis | Echter Nutzen *(0 % P2W!)* | Besitz-Verhalten | Creator-Hub-Setup | Aktuelle ID |
|---:|---|---|---:|---|---|---|---|
| 1 | `VIP` | **VIP Cosmetic Membership** | `299 R$` | `[VIP]` Gold-Tag, *Solar Sovereign* Theme, Obelisk-Deko, Emotes, Gold-Halo-Trail, **VIP Social Lounge** (`Income=1.0x`, `PvP=1.0x`) | Dauerhaft, konto-weit | *Monetization → Passes → Create pass* | **`0` (aus)** |
| 2 | `SUPPORTER_BUNDLE` | **Founder's Prism Pack** | `499 R$` | *Prism Palace* Theme, `[FOUNDER]` Tag, Prismatic-Aura-Trail, Astral-Ink-Finish | Dauerhaft, konto-weit | Pass + Regional Pricing | **`0` (aus)** |
| 3 | `BASE_DECOR_PACK` | **Premium Base Decoration Pack** | `199 R$` | Hof-Skulpturen, Brunnen, Banner & Flora (0 Defense-/Income-Boost) | Dauerhaft, konto-weit | Pass + Regional Pricing | **`0` (aus)** |
| 4 | `CREATURE_SKINS` | **Exclusive Creature Appearance Pack** | `249 R$` | 4 holografische Finishes + dekorative Kronen/Accessoires | Dauerhaft, konto-weit | Pass + Regional Pricing | **`0` (aus)** |
| 5 | `BASE_AUDIO_RADIO` | **Neon Synth Base Moods** | `249 R$` | 4 persönliche Basis-Ambient-Stimmungen & Akzent-Trim | Dauerhaft, konto-weit | Pass + Regional Pricing | **`0` (aus)** |
| 6 | `THEME_PACK` | **Cosmic Themes Pack** | `149 R$` | Schaltet *Void Singularity* & *Aurora Citadel* Basis-Themes frei | Dauerhaft, konto-weit | Pass + Regional Pricing | **`0` (aus)** |
| 7 | `EMOTES_TRAILS` | **Ultimate Animation Pack** | `149 R$` | Charakter-Emotes, 5 Sprint-Trails & kosmetische Idle-Flourishes | Dauerhaft, konto-weit | Pass + Regional Pricing | **`0` (aus)** |
| 8 | `NAMETAGS` | **Premium Nametag Collection** | `99 R$` | Stylische Gradient-Titel-Badges über dem Kopf | Dauerhaft, konto-weit | Pass + Regional Pricing | **`0` (aus)** |

---

## 2. Developer Products (`13` Produkte — atomares `ProcessReceipt` mit Idempotenz & Rollback!)

*Verarbeitung: `MonetizationService.HandleReceipt` validiert `UserId`, `ProductId`, `HasProcessedReceipt`, speichert Profil, rollt bei DataStore-Fehler atomar via `UnrecordProcessedReceipt` zurück (`NotProcessedYet`).*

| # | Key | Produktname | Vorgeschl. Preis | Echter Nutzen *(exakt, 0 Zufall!)* | Besitz / Limit | Creator-Hub-Setup | Aktuelle ID |
|---:|---|---|---:|---|---|---|---|
| 9 | `PRISM_PACK_SMALL` | **Small Cosmetic Token Pack (60 Prisms)** | `49 R$` | Exakt `60` reine Cosmetic Prisms *(nur für Optik, nie für Fusion/Progress!)* | Wiederholbar | *Developer Products* | **`0` (aus)** |
| 10 | `PRISM_PACK_MEDIUM` | **Medium Cosmetic Token Pack (200 Prisms)** | `149 R$` | Exakt `200` reine Cosmetic Prisms | Wiederholbar | *Developer Products* | **`0` (aus)** |
| 11 | `PRISM_PACK_LARGE` | **Large Cosmetic Token Pack (600 Prisms)** | `399 R$` | Exakt `600` reine Cosmetic Prisms | Wiederholbar | *Developer Products* | **`0` (aus)** |
| 12 | `BASE_THEME_UNLOCK` | **Premium Base Theme Token** | `199 R$` | *Cyberpunk HQ* Theme (`+260` Prisms falls bereits im Besitz) | Dauerhaft / Fallback | *Developer Products* | **`0` (aus)** |
| 13 | `CREATURE_APPEARANCE_BUNDLE` | **Creature Appearance Bundle** | `299 R$` | Fix-Bundle: Halo Wings, Diadem Crown, Astral Ink & Rift Scarf | Dauerhaft, 0 Zufall | *Developer Products* | **`0` (aus)** |
| 14 | `CELEBRATION_EFFECTS_PACK` | **Celebration Effects Pack** | `99 R$` | 3 Reduced-Motion-sichere Sieges-/Evolutions-Effekte | Dauerhaft | *Developer Products* | **`0` (aus)** |
| 15 | `SEASONAL_COSMETIC_BUNDLE` | **Seasonal Cosmetic Bundle** | `399 R$` | *Frozen Citadel* Theme + Frost Crown + Aurora Trail + `120` Prisms | Dauerhaft, kein Fake-Timer | *Developer Products* | **`0` (aus)** |
| 16 | `SHIELD_SKIN_AURORA` | **Aurora Prism Shield Skin** | `69 R$` | Irisierende Schild-Farbe *(identische Dauer & Cooldown!)* | Dauerhaft | *Developer Products* | **`0` (aus)** |
| 17 | `SERVER_PARTY_SURGE` | **Host Server Golden Surge** | `99 R$` | Startet *Golden Surge* für **ALLE** im Server (max. `1/10m`, `2/h`) | Geteiltes Server-Event | *Developer Products* | **`0` (aus)** |
| 18 | `SERVER_BOSS_SUMMON` | **Summon Co-op Void Titan** | `149 R$` | Ruft *Void Titan* Co-op-Boss für **ALLE** im Server | Geteiltes Server-Event | *Developer Products* | **`0` (aus)** |
| 19 | `SERVER_PORTAL_KEY` | **Open Astral Sky Portal** | `199 R$` | Öffnet *Astral Sky Island* Portal `55 s` für **ALLE** im Server | Geteiltes Server-Event | *Developer Products* | **`0` (aus)** |
| 20 | `CREATOR_TIP_JAR` | **Supporter Donation** | `49 R$` | Freiwillige Unterstützung (**0** Spielvorteil, klar ausgewiesen) | Wiederholbar | *Developer Products* | **`0` (aus)** |
| 21 | `ULTIMATE_SUPPORTER_TIP` | **Ultimate Supporter Donation** | `999 R$` | Freiwillige Patron-Spende (**0** Spielvorteil, klar ausgewiesen) | Wiederholbar | *Developer Products* | **`0` (aus)** |

---

## 3. Weitere In-Game-Kataloge (alle kostenlos erspielbar / `StatModifier = 0`)
- **`24` Kreaturen-Kosmetiken** (`src/shared/Config/CosmeticsCatalog.luau`): Flügel, Kronen, Schals (inkl. gratis Day-7-Schal!), Trails, Farben — alle `StatModifier == 0` (`V30-042`).
- **`15` Basis-Themes** (`src/shared/Config/Upgrades.luau`): Standard, Cyberpunk HQ, Ancient Temple, Golden Palace, Crystal Fortress, Frozen Citadel, Space Station, Aurora Citadel, Void Singularity u. v. m. — rein visuell, identische Kollision & Income.
