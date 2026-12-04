# MONETIZATION.md — Faire & Roblox-konforme Monetarisierungsstrategie

> **Wichtiger Hinweis:** Einnahmen sind ein unternehmerisches Ziel, **keine Garantie**. Diese Strategie kombiniert aktuelle 2026-Marktdaten mit strikter Roblox-Compliance, Jugendschutz und Fair-Play-Design.

## 1. Grundsätze (Zero Dark Patterns)
1. **Kein Pay-to-Win:** Kein Item erhöht Raid-Stärke, umgeht gegnerische Schutzschilde oder erzwingt Verluste bei F2P-Spielern.
2. **Keine Paid Random Items in v1.0:** Keine bezahlten Lootboxen, Glücksräder, Mystery-Eier oder Luck-Potions (direkt **oder** indirekt via gekaufter Währung). `Monetization.HAS_PAID_RANDOM_ITEMS = false`. *Starlight Shards* können ausschließlich für **direkte, deterministische** Cosmetics & 100 %-garantierte Fusionen genutzt werden.
3. **Keine manipulativem Timer / FOMO-Popups** für Minderjährige.
4. **Keine erfundenen IDs:** Alle `GamePassId`- und `ProductId`-Felder in `src/shared/Config/Monetization.luau` stehen auf **`0`** bis zur Erstellung im Roblox Creator Dashboard.
5. **Regional Pricing aktivieren:** Im Creator Hub *Dynamic/Regional Price Optimization* einschalten, um internationale Spieler (Europa, LATAM, SEA) fair abzuholen.

## 2. Produkt- & Preisstrategie (1. Release)

### Game Passes (Einmalkauf — 70 % Creator-Anteil nach Roblox-Gebühr)

| Key | Name | Empf. Preis (R$) | ID-Status | Typ | Inhalt |
|---|---|---:|---|---|---|
| `VIP` | VIP Architect Pass | **299 R$** | `0` (`TODO_CREATOR_HUB`) | VIP / Cosmetic | *Solar Sovereign* Gold-Theme, *Sovereign Obelisk* Dekor, `[VIP]`-Kronen-Nametag & Gold-Trail |
| `CREATURE_SKINS` | Holo-Prism Creature Skins | **199 R$** | `0` (`TODO_CREATOR_HUB`) | Cosmetic | 3 rein optische Kreaturen-Finishes (*Crystal Frost, Neon Wireframe, Starlight Gold*) |
| `THEME_PACK` | Cosmic Themes Pack | **149 R$** | `0` (`TODO_CREATOR_HUB`) | Cosmetic | *Void Singularity* Basis-Theme & passender Schild-Glanz |
| `EMOTES_TRAILS` | Neon Trails & Emotes | **119 R$** | `0` (`TODO_CREATOR_HUB`) | Cosmetic | 3 Sprint-Trails + 2 Hologramm-Emotes |
| `NAMETAGS` | Designer Nametags | **79 R$** | `0` (`TODO_CREATOR_HUB`) | Social | *Rift Runner, Vault Legend & Star Keeper* Titel-Badges |

### Developer Products (Wiederholbar — direkt & deterministisch, 70 % Creator-Anteil)

| Key | Name | Empf. Preis (R$) | ID-Status | Typ | Garantierte Leistung |
|---|---|---:|---|---|---|
| `SERVER_BOSS_SUMMON` | Summon Co-op Void Titan | **149 R$** | `0` (`TODO_CREATOR_HUB`) | Shared Social Event | Startet für **alle** Server-Spieler einen Co-op-Bosskampf mit Käufernamen im Banner! |
| `SERVER_PARTY_SURGE` | Host Server Golden Surge | **99 R$** | `0` (`TODO_CREATOR_HUB`) | Shared Social Event | Startet für **alle** Server-Spieler ein *Golden Rift Surge*-Event! *(Hoher viraler & sozialer Effekt!)* |
| `SHIELD_SKIN_AURORA` | Aurora Prism Shield Skin | **69 R$** | `0` (`TODO_CREATOR_HUB`) | Cosmetic | Schaltet irisierenden Aurora-Schild-Look frei |
| `SHARD_PACK_SMALL` | 60 Cosmetic Shards | **49 R$** | `0` (`TODO_CREATOR_HUB`) | Direct Currency | Exakt **60** Starlight Shards für Themes, Dekor & deterministische Fusion |
| `CREATOR_TIP_JAR` | Support the Creator (Tip) | **25 R$** | `0` (`TODO_CREATOR_HUB`) | Voluntary Tip | Klare Deklaration: **keine Gegenleistung im Spiel** (gemäß Roblox Community Standards erlaubt!) |

### Weitere offizielle kostenlose Einnahmequellen (Roblox 2026)
- **Roblox Creator Rewards:** Automatische Robux-Ausschüttung für hohe aktive Engagement-Zeit.
- **Paid Private Servers:** Optional `10–25 R$/Monat` für Freunde, die ungestört bauen & Events spielen wollen.
- **Game Pass Gifting (v1.1 Roadmap):** Erhöht Conversion in Freundesgruppen (erfolgreich bei *Steal An Egg* 2026).

## 3. Technische Kauf-Sicherheit (`MonetizationService.luau`)
- **Idempotentes `ProcessReceipt`:** Jede `receipt.PurchaseId` wird vor `Save()` in `profile.Data.ProcessedReceipts` (Ringbuffer max. 200 Einträge) gespeichert. Wiederholte Roblox-Callbacks liefern `PurchaseGranted`, **ohne** den Artikel doppelt auszuliefern (getestet!).
- **Kein Verlust bei Fehler/Absturz:** Ist das Spielerprofil noch nicht geladen, Produkt-ID unbekannt, bereits ein anderes Server-Event aktiv oder `profile:Save()` fehlgeschlagen → Rückgabe **`Enum.ProductPurchaseDecision.NotProcessedYet`**, sodass Roblox sicher erneut zustellt.
- **`PolicyService` integriert:** `GetPolicyInfoForPlayerAsync()` wird pro Spieler beim Join geladen und gecacht (vorbereitet für UK, NL, BE, AU, BR & zukünftige Regionen).

## 4. Aktuelle Roblox DevEx-Raten & Voraussetzungen (verifiziert Dez 2026)

Quellen: [Roblox Creator Hub — DevEx](https://create.roblox.com/docs/production/monetization/developer-exchange), [U.S. 18+ DevEx Rate](https://create.roblox.com/docs/production/monetization/18-plus-devex-rate)

| DevEx-Rate | USD pro Earned Robux | USD pro 30.000 Earned Robux | Gültigkeit |
|---|---:|---:|---|
| **Standard-Rate** (seit 5. Sept. 2025) | **$0.0038** | **$114.00** | Alle regulären Earned Robux |
| **U.S. 18+ Rate** (seit 8. Juni 2026) | **$0.0054** (+42 %!) | **$162.00** | Berechtigte Käufe (Passes, DevProducts, Subs, Private Servers) altersverifizierter U.S.-18+-Spieler |

**Wichtige Voraussetzung für die U.S. 18+ Rate:** Spieler-Charaktere müssen **100 % der aktiven Spielzeit im R15-Rig** (kein R6-Fallback!) laufen. Stelle in Studio zwingend *Game Settings → Avatar → Avatar Type = R15* ein!

**Mindestvoraussetzungen für DevEx-Auszahlung:**
- Mind. **13 Jahre** alt
- Mind. **30.000 Earned Robux** (keine gekauften/geschenkten Robux)
- Verifizierte E-Mail-Adresse & DevEx-Portal-Account
- Steuerformular (**W-9** für USA / **W-8** für Nicht-US, z. B. Schweiz/Deutschland)
- Vollständige Einhaltung der Roblox Terms of Use & Community Standards

## 5. IDs nach Veröffentlichung eintragen
1. Spiel im Roblox Creator Dashboard veröffentlichen (anfangs *Private*).
2. Unter *Monetization → Passes* und *Monetization → Developer Products* die obigen 10 Artikel anlegen (Regional Pricing aktivieren!).
3. Die echten numerischen IDs in `src/shared/Config/Monetization.luau` bei `GamePassId = ...` bzw. `ProductId = ...` eintragen.
4. Neu testen (Studio Test-Käufe kosten 0 echte Robux!) und `RELEASE_CHECKLIST.md` abhaken.
