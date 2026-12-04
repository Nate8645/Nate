# PROJECT_MEMORY.md — Zentrale Wissensdatenbank (`v2.0.0-rc1`)

> **Zuletzt synchronisiert:** 2026-12-04 · **Branch:** `arena/b75b80b7-nate` (fest!) · **Vorherige Releases:** `v0.9.0-rc1` (`59b5360`), `v1.0.0-rc2` (`befc0ac`) · **Aktuell:** `v2.0.0-rc1` (*Million Player Edition*).

## 1. Projekt-Steckbrief
- **Titel:** **STEAL & SURVIVE 2027**
- **Genre:** Faires Multiplayer Creature-Collector, Vault-Heist, Base-Builder & Co-op Survival
- **Repository:** `https://github.com/Nate8645/Nate` (öffentlich)
- **Arbeitsbranch (FIX):** `arena/b75b80b7-nate` (niemals wechseln, umbenennen oder auf andere Branches pushen!)
- **Skalierungsziel:** `1.000.000 CCU` als **Architektur- & Wachstumsziel** (kein nachgewiesener Live-Betrieb)
- **Budget / Lizenz:** 100 % Zero-Cost; alle vendored Bibliotheken sind **Apache-2.0** (`ProfileStore@45c9847`) oder **MIT** (`RbxUtil@5437776` × 7 Module)

## 2. Kanonische Kennzahlen (`v2.0.0-rc1`)
- **Luau-Quellcode (`src/`):** `60` `.luau`-Dateien (`1` Server Init, `18` Server Services, `1` `ProfileStore`, `12` Configs inkl. 2 Packs, `10` Shared Core/Util/Procedural, `7` `RbxUtil` Vendor, `10` Client/UI)
- **Gesamt Luau kompiliert:** `65` Dateien (`60` `src/` + `4` `tests/` + `1` `scripts/studio-setup.luau`)
- **Automatisierte VM-Tests:** **`314 / 314` PASS** (`55` Baseline + `259` v2 in `15` Kategorien, Luau `0.748`)
- **Static Security Audit:** `52` First-Party-Dateien, **`0` Fehler, `0` Warnungen**
- **Content-Katalog:** `50` einzigartige Kreaturen (`150` Evolutionsnamen, `19` `BodyShape`-Silhouetten), `10` Raritäten (`100,0%`), `12` kostenlose Mutationen (`1×→10×`), `12` Welten (`PlaceId=0`, Start Place = `8` Plots), `36` Server-Events (`5` Co-op Bosse), `6` Easter Eggs (`160` Shards), `7` Welt-Ressourcen, `12` Zero-RNG-Crafting-Rezepte, `12` Sprachen (`ar` RTL, je `24` Keys)
- **Monetarisierung 3.0:** `7` Game Passes + `7` Developer Products (alle `ID = 0`, `0` Lootboxen, `0,0 %` P2W-Abstand, `PRISM_PACK_*` rein kosmetisch, `600s` & `2/h` Event-Caps, Pass Free Trial Trennung)
- **Windows Studio Bridge:** **`13`** Root-PowerShell-Skripte (`START-ROBLOX.ps1` + 12 Spezial-Skripte)
- **Root-Memory-Dokumente:** **`32`** `.md`-Dateien (`17` aktualisiert + `15` neue Enterprise-/Scale-Docs) + `docs/`
- **Assets:** `13` PCM-`.wav`-Dateien (`assets/audio/`), `7` PNG-Konzeptbilder (`assets/marketing/`, inkl. neuem `game_logo.png` — alle AI Concept Art!)

## 3. Wichtige Architekturentscheidungen (ADR-Kurzliste)
1. **ADR-001 (Zero P2W):** `SHARD_PACK_*` in `v2.0.0-rc1` entfernt → ersetzt durch `PRISM_PACK_*` (`CosmeticPrisms`), strikt getrennt von `Shards` & Fusion.
2. **ADR-002 (Moderne 2026 Teleport-API):** Ausschließlich `TeleportAsync()` + GUID `ReservedServerId` (keine `ReserveServer*`-Legacy-APIs).
3. **ADR-003 (Start Place = 8 Plots):** Kein ungetestetes Aufblähen auf 16–30 Basen; Multi-Place-Split in `Worlds.luau` für horizontale Skalierung.
4. **ADR-004 (Trading gesperrt):** `LiveOpsService` Flag `TradingEnabled = false` (`0%`) bis Anti-Scam- & Policy-Review.
5. **ADR-005 (64-Shard MemoryStore):** Schützt vor dem offiziellen `~5K W/min`-Hot-Key-Limit bis `~100K CCU`; ab `~150K CCU` adaptive `90–300s` Flushes & `4` HashMaps (`SCALING_PLAN.md`).
6. **ADR-006 (Keine GPL-3.0-Runtime-Deps):** `TopbarPlus`, `F3X`, `ui-labs` bewusst ausgeschlossen (`OPEN_SOURCE_INVENTORY.md`).
7. **ADR-007 (Pass Free Trial Trennung):** `GetPassOwnershipAsync` trennt `IsOwned` vs. `IsTrial` (Dez-2026-API).

## 4. Aktueller offener Arbeitsstand
- **Echte Roblox Studio QA (`S1–S20`):** `0 / 20` (erfordert Windows/macOS Studio — `.\RUN-STUDIO-QA.ps1`).
- **Optionaler Client-UI-Sprint:** `WeatherChanged`-Client-Listener + dedizierte HUD-Dialoge für Crafting, Clans, Welten, Accessibility & PvP-Opt-In.
- **Wave 2–4 Content:** `11` Platzhalter-IDs in `Worlds.luau` `NativeCreatures` mit `Pack04–Pack06` auffüllen.
- **Live-IDs & Store-Screenshots:** `14` Monetarisierungs-IDs, `13` Audio-Asset-IDs, echte Studio-Screenshots (inkl. Ersatz für `thumbnail_1_heist.png`).

## 5. Fremde Verzeichnisse (unverändert belassen!)
- `.claude-plugin/`, `ultra-enterprise-os/`, vorbestehende Skills unter `.claude/` wurden nicht verändert.
