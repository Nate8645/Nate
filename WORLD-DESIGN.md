# WORLD DESIGN — STEAL & SURVIVE 2027 (`v2.3.0-rc1`)

**Master Builder Modules:**
- `src/server/Services/WorldBuilder.luau` (core 420×420 island, Nexus rings, 8 radial plot speedways, 8 plot foundations, 4 core biome pads, 4 world portal arches, PvP duel ring, Astral Secret Sky Island, invisible safety catch floor at `topY = -25`).
- `src/server/Services/WorldLandmarkBuilder.luau` (**NEW in `v2.3.0-rc1`**, `598` lines — procedural AAA hub districts, 4 biome complexes, PvP stadium grandstands, 8 elevated outer cliffs/ramps/sky-bridges & 4 secret exploration coves).

---

## 1. Spatial Architecture & Radial Sightline Map

The playable world is centered at `(0, 0, 0)` on a **single visible base floor slab** (`MainIslandSlab`, `420 × 12 × 420`, `topY = 0.00`). Eight `45°` plot speedways (`0°, 45°, 90°, 135°, 180°, 225°, 270°, 315°`) connect the Central Nexus (`r <= 56`) directly to the 8 player base foundations (`PlotPad_1..8`, `r = 138`).

All **8 mid-sector corridors** (`22.5° + k × 45°`) bisect the speedways with full horizontal clearance:

| Angle | Inner Zone (`r = 88–90`) | Outer Zone (`r = 134–138`) | Perimeter Ridge (`r = 178`) |
|---|---|---|---|
| **22.5°** | Verdant Dome Pad | **Verdant Dome Complex** (Waterfall + Giant Trees + Ruins) | **VerdantBluff** + Sky-Bridge + *Secret Relic* |
| **67.5°** | **Grand Market District & Creature Exhibition Gallery** *(NEW)* | Open scenic meadow | **MarketOverlook** + Sky-Bridge |
| **112.5°** | **Upgrade Lab, Evolution Lab, Leaderboard Tower & Event Stage** *(NEW)* | Open scenic meadow | **LabOverlook** + Sky-Bridge |
| **157.5°** | Void Caldera Pad | **Void Caldera Complex** (Volcano + Floating Basalt + Obelisks) | **VoidCrag** + Sky-Bridge + *Secret Relic* |
| **202.5°** | Cryo Vault Pad | **Cryo Vault Complex** (Research Lab + 4 Glacier Spires + Arch) | **CryoRidge** + Sky-Bridge + *Secret Relic* |
| **247.5°** | **Interactive 3-Tier Fountain Garden & Social Amphitheater** *(NEW)* | Open scenic meadow | **GardenHill** + Sky-Bridge |
| **292.5°** | Opt-In PvP Duel Ring | **PvP Arena Stadium** (2 Grandstands + Prep Zones + Scoreboard) *(NEW)* | **ArenaWatchHill** + Sky-Bridge |
| **337.5°** | Solar Spire Pad | **Solar Spire Complex** (5-Tier Pyramid + Solar Array + Palms) | **SolarMesa** + Sky-Bridge + *Secret Relic* |

---

## 2. Central Nexus & Social Districts

1. **Grand Central Plaza (`r = 0..56`):** Tiered circular marble plaza (`NexusRing_1..3`), sky landmark column, astrolabe rings, 8 obelisk pylons, 8 speedway portal arches, tutorial welcome kiosk, 4 sleek seating benches, and safe `SpawnLocation` facing directly toward the central rift monument.
2. **Grand Market District & Creature Exhibition (`67.5°, r = 88`):** `Marble` raised deck (`topY = 0.56`), two dual-pillar merchant stalls (`MARKET STALL` & `TRADE BOOTH`) with `SurfaceGui` awning signage, 3 stepped granite showcase plinths displaying stylized companion/mythical/guardian exhibition busts, and flanking botanical planters.
3. **Upgrade & Evolution Laboratory Complex (`112.5°, r = 88`):** `Marble` raised deck (`topY = 0.62`), **Upgrade Tech Lab** (`Vault • Speed • Shield`) with rooftop dish, **Evolution Lab** (`Stage I -> II -> III`) with marble crown & spire, **Global Leaderboard Monument Tower** (`GLOBAL RANKINGS`), and 2-tier **Live Event Announcement Stage**.
4. **Tiered Fountain Garden & Social Amphitheater (`247.5°, r = 88`):** `Cobblestone` deck (`topY = 0.58`), 3-tier kinetic stylized water fountain (`Marble` + `Ice` water planes, crowned with metallic star crest), 2-row `WoodPlanks` social amphitheater seating, and 4 multi-canopy park trees.

---

## 3. Four Visually Distinct Biomes (Unique Geometry + Unique Materials)

- **Solar Spire (`337.5°`):** `Sandstone` terrace, **5-tier stepped golden pyramid** with metallic capstone and 4-step walkable front ramp, twin **solar mirror collector panels**, and desert **oasis palm trees**.
- **Cryo Vault (`202.5°`):** `Snow` glacier deck, **Cryo Research Lab** outpost with dome roof, radar mast & `SurfaceGui` stripe, **4 staggered glacier crystal spires** (`Ice` + `Snow` caps), and front **crystal cave archway**.
- **Verdant Dome (`22.5°`):** `Grass` meadow deck, **stepped waterfall cliff** with clean forward water curtain and `Pebble` plunge basin, **twin giant 3-tier fantasy canopy trees**, and **moss-covered ancient stone ruin arch** (`Cobblestone`).
- **Void Caldera (`157.5°`):** `Basalt` volcanic deck, **3-tier obsidian volcano peak** with `CrackedLava` caldera core, twin surface magma/violet fissure ribbons, **2 tall shattered rift obelisks**, and **3 floating dimensional basalt rock islands** hovering at `Y = 17.5..23.3`.

---

## 4. Elevated Terrain, Sky-Bridges, Reachability & Secret Exploration

Eight elevated outer-ring cliff overlooks sit at `r = 178` (well inside `[-210, +210]`, max coordinate `|X|,|Z| <= 205`):
- Each ridge features **twin `4.8`-stud cliff plateaus** (`+0.52` top cap = `5.32` studs elevation).
- A **5-step walkable access ramp** (`stepDelta = 1.064` studs, safely `<= 1.2` stud Humanoid climb comfort limit) ascends the left plateau.
- A **walkable `WoodPlanks` sky-bridge** (`6.4 × 0.52 × 4.6`, collared by metal side safety rails) spans cleanly to the right plateau.
- Four biome ridges (**SolarMesa**, **CryoRidge**, **VerdantBluff**, **VoidCrag**) house **Secret Exploration Relic Pedestals** exposed via `WorldLandmarkBuilder.GetSecretExplorationSpots()` with bilingual DE/EN hints.

---

## 5. Player Base Architectural Progression (`BaseService.luau`)

Every one of the 8 player bases visibly evolves as the player upgrades floors (`FloorLevel 1 → 2 → 3`):
- **Tier 1 (Starter HQ — Floor 1):** Ground deck, lockable security dome & gate, collector pad, pedestals, cornice cap, and **twin metallic corner parapet fins** (`BaseTierFin_1_L/R`).
- **Tier 2 (Advanced HQ — Floor 2):** Second gallery deck, taller corner fins (`BaseTierFin_2_L/R`), plus **central metallic Energy Crest Arch** (`BaseAdvancedCrest_2`).
- **Tier 3 (Citadel HQ — Floor 3):** Third sky-gallery deck, tallest parapet fins (`BaseTierFin_3_L/R`), Energy Crest Arch, **gilded Citadel Crown** (`BaseCitadelCrown_3`), and **soaring Sky-Beacon Spire** (`BaseCitadelSpire_3`).

---

## 6. Opt-In PvP Arena Stadium (`292.5°`)

Preserves the fair, opt-in, **zero pay-to-win** duel ring (`r = 90`) and adds the adjoining **Rift Duel Arena Stadium** (`r = 134`):
- 2 tiered **3-row Spectator Grandstands** (Team A Cyan / Team B Coral)
- 2 clearly labeled **Safe Preparation Zones** (`SAFE PREP A` / `SAFE PREP B`)
- Symmetrical **Tactical Cover Pillars** for balanced skill-based movement
- Elevated **Match Scoreboard Tower** (`RIFT DUEL ARENA — OPT-IN • FAIR • NO P2W`)

---

## 7. Automated Geometry & Collision Verification

All world + base geometry passed the automated `run_v2_rc4_visual_suite.luau` + `run_v23_visual_suite.luau` checks:
- **0** 3D OBB volume overlaps across the full world + all 8 Floor-3 claimed bases
- **0** coplanar horizontal top faces (`< 0.14` stud gap)
- **0** visible `Neon`, `ForceField`, or `Glass` parts in default world or claimed bases
- **100%** of `WorldLandmarks_v23` parts `Anchored = true` and strictly within island bounds
- **1** invisible safety catch floor (`topY = -25`) protecting against fall-through
- *Note:* Live visual walkability and lighting inspection in Roblox Studio (Gate 10) remain **pending**.
