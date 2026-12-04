# CONTENT_PIPELINE.md — Modulare Pipeline für 250+ Kreaturen, 12 Welten & 36+ Events

## 1. Datengetriebene Kreaturen-Packs (Kein Core-Engine-Umbau nötig!)

`src/shared/Config/Creatures.luau` lädt beim Start automatisch alle `ModuleScript`-Dateien unter `src/shared/Config/CreaturePacks/` in alphabetischer Reihenfolge (`table.sort`) und prüft jede Kreatur strikt via `Creatures.ValidateDefinition()`.

| Pack | Datei | Status | Kreaturen |
|---|---|---|---:|
| Pack 01 (Core) | `src/shared/Config/Creatures.luau` | **INTEGRATED & TESTED** | 20 |
| Pack 02 (Realms) | `src/shared/Config/CreaturePacks/Pack02_Realms.luau` | **INTEGRATED & TESTED** | 15 |
| Pack 03 (Cosmos) | `src/shared/Config/CreaturePacks/Pack03_Cosmos.luau` | **INTEGRATED & TESTED** | 15 |
| **Aktiv verifiziert** | — | **50 einzigartige Spezies (150 Evo-Namen!)** | **50** |
| Pack 04 – Pack 16 | `Pack04_*.luau` .. `Pack16_*.luau` | **PLANNED** (je 15–16 Kreaturen → **250+**) | +200 |

### Qualitätsregeln (Anti-Recolor-Garantie)
1. **Keine reinen Farb-Klone:** Jede neue Kreatur braucht eindeutigen Namen, 3 eigene `EvolutionNames`, eigene `CodexLore` (`>= 25` Zeichen), stimmige Fähigkeit (`Ability`/`AbilityValue <= 0.50`) und erkennbare Silhouette (`BodyShape`).
2. **Aktive Silhouetten in `CreatureModelBuilder.luau` (19 Typen/Gruppen):** `fox`, `lion`, `stag`, `dragon`, `phoenix`, `moth`, `owl`, `tortoise`, `beetle`, `crab`, `serpent`, `koi`, `jelly`, `geode`, `singularity` **+ 4 neue v2.0-Silhouetten:** `mammoth`, `mech`, `griffin`, `whale`.
3. **100 % Original-IP:** Keine urheberrechtlich geschützten Charaktere, Marken oder Fremd-Memes.
4. **Automatische Prüfung:** Jeder neue Eintrag in `CreaturePacks/` wird automatisch von `tests/run_v2_suite.luau` validiert (Duplikat-ID, Duplikat-Name, Duplikat-Evolutionsname, Lore-Länge, RGB-Tupel, Rarity-Verfügbarkeit, 3D-Build-Test).

## 2. Wie man in 3 Minuten ein neues Creature Pack hinzufügt

1. Neue Datei anlegen: `src/shared/Config/CreaturePacks/Pack04_Atlantis.luau` (Vorlage: `Pack02_Realms.luau`).
2. Optional neue `BodyShape` in `src/shared/Procedural/CreatureModelBuilder.luau` ergänzen (`<= 28` Parts!).
3. Lokal prüfen:
   ```bash
   stylua --glob '*.luau' --glob '!**/Vendor/**' src tests
   bash scripts/run-tests.sh
   ```
4. Commit & Push — `.rbxlx` wird automatisch mit dem neuen Pack gebaut!

## 3. Welt-, Event- & Crafting-Erweiterung

- **Neue Welt / Sub-Place:** In Roblox Creator Hub neuen Sub-Place anlegen, echte numerische `PlaceId` in `src/shared/Config/Worlds.luau` eintragen (`Status = "SubPlaceReady"`), `default.project.json` Streaming-Radien prüfen. `MatchmakingService` übernimmt `TeleportAsync` + GUID-Reserved-Server automatisch.
- **Neues Server-Event:** Eintrag in `src/shared/Config/Events.luau` (`ById` + `Order`). Bei `Category = "CoopBoss"` spawnt `EventService` automatisch einen skalierten Koop-Boss!
- **Neues Crafting-Rezept:** Eintrag in `src/shared/Config/Crafting.luau` (`100%` deterministisch, `0` RNG).
- **Neue Sprache:** 2-Buchstaben-Code + alle 24 UI-Keys in `src/shared/Config/Localization.luau` ergänzen (`IsRTL = true` für Rechts-nach-Links-Schriften).

## 4. Optionale externe 3D-/Audio-Assets (Zero-Cost OSS)

- **3D (lokal auf Windows):** Blender (GPL-3.0, kostenlos) → `.fbx`/`.glb` (mit Draco/meshoptimizer) → Import via **Roblox Studio Asset Manager** (oder eingebautes Studio MCP Nov 2026). **Hinweis:** Blender ist in dieser Linux-Sandbox nicht installiert (`RESEARCHED / EXTERNAL`).
- **Audio:** `scripts/generate-audio.py` erzeugt 13 lizenzfreie PCM-`.wav`-Dateien (`assets/audio/`). Optional Audacity (GPL) für Feinschliff auf Windows.
