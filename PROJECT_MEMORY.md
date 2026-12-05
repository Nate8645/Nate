# PROJECT_MEMORY.md — Zentrale Wissensdatenbank (`v2.0.0-rc3`)

> **Zuletzt synchronisiert:** 2026-12-04 · **Branch:** `arena/b75b80b7-nate` (fest!) · **Releases:** `v0.9.0-rc1` (`59b5360`), `v1.0.0-rc2` (`befc0ac`), `v2.0.0-rc1` (`ba140e7`), `v2.0.0-rc2` (`08242a6`), `v2.0.0-rc3` (`71be864`), `v2.0.0-rc4` (`232ee0d`), **`v2.1.0-rc1`** (*PREMIUM GAME DESIGN EDITION*).

## 1. Projekt-Steckbrief
- **Titel:** **STEAL & SURVIVE 2027**
- **Genre:** Faires Multiplayer Creature-Collector, Vault-Heist, Base-Builder & Co-op Survival
- **Repository:** `https://github.com/Nate8645/Nate` (öffentlich)
- **Arbeitsbranch (FIX):** `arena/b75b80b7-nate` (niemals wechseln, umbenennen oder auf andere Branches pushen!)
- **Skalierungsziel:** `1.000.000+ CCU` **Architektur- & mathematisches Modell** (KEIN nachgewiesener Live-Traffic ohne echten Produktionsbetrieb!)
- **Budget / Lizenz:** 100 % Zero-Cost; vendored Bibliotheken: **Apache-2.0** (`ProfileStore@45c9847`) + **MIT** (`RbxUtil@5437776` × 8 Module inkl. `PID.luau` + `fraktality/spr@665be17` `spr.luau`). **Keine GPL-3.0-Runtime-Deps!**

## 2. Kanonische Kennzahlen (`v2.1.0-rc1`)
- **Luau-Quellcode (`src/`):** **`68`** `.luau`-Dateien (`+TutorialData.luau`, `+TutorialController.luau`)
- **Gesamt Luau kompiliert:** **`77`** Dateien (`68` `src/` + `8` `tests/` + `1` `scripts/studio-setup.luau`)
- **Automatisierte Luau-0.748-VM-Tests:** **`622 / 622` PASS (`0` FAILED)** — `55` Baseline + `313` v2.0 + `209` v2.0-rc2 + `17` v2.0-rc3 + `10` v2.0-rc4 3D-Z-Fighting & Handoff + **`18` v2.1.0-rc1 Tutorial & Premium**
- **Static Security Audit:** **`58` First-Party + `10` Vendor-Dateien + `52` Remote-Keys + `9` Client-Controller**, **`0` Fehler, `0` Warnungen**
- **Strict Type Check (`luau-analyze --mode=strict`):** `10 / 10` reine Module (inkl. `TutorialData.luau`), `0` TypeErrors
- **Original Audio (`assets/audio/`):** **`24`** lizenzfreie WAV-Dateien (alle `AssetId = nil` bis Creator-Hub-Upload)
- **RBXLX Place (`releases/StealAndSurvive2027.rbxlx`):** **`94` Instanzen, `68` Scripts** (2 überlappungsfreie Edit-Mode-Teile in `SS27_StarterSafeZone`, atomare Übergabe auf `MainIslandSlab`, tiefes unsichtbares Fangnetz `topY=-25`, `Wayfinders`, `StreamingEnabled=false`, `ShadowMap`, `ClockTime=14.0`, strikte `<float>`-Tags, `0` untrusted Tokens!)
- **Content-Katalog:** **`100`** einzigartige Kreaturen (`300` Evolutionsnamen, **`24`** `BodyShape`-Silhouetten, **`10`** `AnimStyle`s inkl. `coil`/`stalk`, **`0`** fehlende `NativeCreatures`), `10` Raritäten (`100,0%`), `12` Mutationen (`1×→10×`), `12` Welten (`PlaceId=0`, Start Place = `8` Plots, `12/12` Wetter-Presets!), `36` Server-Events (**`5` 3-Phasen-Koop-Bosse**), `6` Easter Eggs, `7` Welt-Ressourcen, `12` Zero-RNG-Crafting-Rezepte, `12` Sprachen (`ar` RTL, je `24` Keys)
- **Client UI & Input:** **`12` vollständige Modal-Panels** (scrollbares Mobile-Bottom-Dock, `MinTouchSize >= 48px`, **0 tote Buttons!**) + volle **Gamepad-Controller-Steuerung** (`LB/RB`, `B`, `X`, `Y`, `L2`, `DPad`, Live-Glyphs)
- **Save Schema:** **v4** (Inv-Cap `200`, `Favorite`, `TotalPvpLosses`, `InventorySortMode`, `LastVisitedWorld`, Outage-Snapshot-Buffer, DSGVO RTBF)
- **Adaptive Cross-Server Tiers (`CrossServerService.ADAPTIVE_TIERS`):** `T1_Standard` (`1×64@25s`), `T2_FrontPage` (`2×128@90s`), `T3_MillionScale` (`2×256@240s`), `T4_HyperScale` (`4×512@300s`) + sharded `SortedMap`s (`1..16`) + regionale Topics + DLQ + idempotente Transaktionen w/ Rollback
- **Monetarisierung 3.0:** `7` Game Passes + `7` Developer Products (`ID = 0`, `0` Lootboxen, `0,0%` P2W-Gap, Confirmation Modal, `RestorePurchases`, Pass Free Trial vs Owned, `600s` & `2/h` Event-Caps) — siehe `docs/MONETIZATION_ACTIVATION_GUIDE.md`
- **Windows Studio Bridge:** **`14`** Root-PowerShell-Skripte (NEU: **`LAUNCH-GAME.ps1`** 8-Schritte One-Click Launcher!)
- **Assets:** **`20`** originale PCM-`.wav`-SFX (`assets/audio/`, `1.7 MB`), **`14`** PNGs (`assets/marketing/`, `38 MB` — Icon, Logo, 2 World Previews, **10 Thumbnails** inkl. münzfreiem `thumbnail_1_heist.png` — alle ehrlich als **AI Concept Art** markiert!)

## 3. Gelöste Phase-4-Bugs (durch reale Tests gefunden!)
1. `WorldBuilder.luau`: `buildAnimatedWorldPortalsAndPvpRing` & `GetBiomeFastTravelCFrame` auf Modul-Scope gehoben.
2. `DataService.luau`: `emergencySnapshots` vor `ResetMemoryBackendForTesting()` deklariert.
3. `EventService.luau`: `CoopBoss`-Check generalisiert (alle 5 Bosse statt nur `VoidBossRaid`!) + `SetClockForTesting(nil)` Fallback + `OnBossPhaseChanged(eventId, phase, label)` Signatur in `init.server.luau` korrigiert.
4. `ExpansionPanels.luau`: `EconomyCalc.GetCreatureSingleIncome` (statt nicht existentem `ComputeCreatureIncome`).
5. `AtmosphereController.luau`: 4 fehlende Welt-Wetter-Presets ergänzt (`BubbleCurrent`, `HighClouds`, `DigitalMist`, `GoldenDust`).
