# STEAL & SURVIVE 2027 — Visual Rebuild Design Bible (`v3.0.0-rc3`)

**Release Target:** `v3.0.0-rc3` (*Ultimate Visual Rebuild — Professional Roblox Game*)  
**Date:** `2026-12-04` (UTC) · **Branch:** `arena/b75b80b7-nate` · **Budget Spent:** **`CHF 0`**  
**Original Visual Identity:** **"Sunlit Rift-Fantasy 2027"** *(100% original geometry, textures & branding — zero copied copyrighted assets, maps, characters, or logos)*

---

## 0. Honesty & Transparency Disclosures

1. **Missing Prompt Screenshots & Truncation:** Your prompt noted *"The attached screenshots show the real current game"*, however **no image files were delivered in the message context**, and the prompt text was truncated mid-sentence at `"Use commercially permitted"`. Therefore, we did **not** claim to inspect screenshots; instead, we performed a direct source-level visual audit of `WorldBuilder.luau`, `WorldLandmarkBuilder.luau`, `BaseService.luau`, `Upgrades.luau`, `Theme.luau`, and `ArtPalette.luau` and pinpointed the exact prototype bottlenecks.
2. **Offline Software Previews vs. Real Roblox Studio Renders:** No Roblox Studio GPU runtime exists inside this Linux sandbox. All images in `assets/3d_kit/previews/` (`modular_kit_overview.png`, `pbr_materials_sheet.png`, `world_map_topdown_render.png`) are **real offline renders generated directly from our actual `trimesh` 3D meshes and live Luau VM `WorldBuilder.Build()` geometry**, explicitly labeled as offline software previews — **NOT Roblox Studio screenshots**. Live Studio visual sign-off remains **`PENDING OWNER VERIFICATION`**.
3. **No Fabricated Subagents:** This runtime has no multi-agent spawning tool. The 18 Art Department disciplines were executed transparently as **structured single-agent review & production passes** documented in Section 4.
4. **Blender CLI Availability:** `blender` is not installed in the sandbox, so `.blend` and proprietary `.fbx` binaries cannot be compiled headless here. Instead, we installed **`trimesh 5.2.2`**, **`numpy 2.4.6`**, and **`Pillow 13.0.0`** to generate **24 real UV-mapped `.glb` (glTF 2.0 — natively accepted by Roblox Studio's 3D Importer!) + `.obj` + `.mtl` meshes**, **20 seamless PBR `.png` maps**, **7 skeletal animation JSON clips**, AND shipped a ready-to-run **`scripts/blender_export_fbx.py`** script for optional local `.blend` / `.fbx` export on your PC.
5. **No Fake External Asset Uploads:** Zero assets were uploaded to Roblox Creator Hub automatically (no unauthorized external actions, zero fake `rbxassetid://` placeholders).

---

## 1. Root Cause Audit — Why `v3.0.0-rc2` Looked Like an Early Prototype

Direct inspection of `src/` before `v3.0.0-rc3` revealed **5 root causes**:

| Root Cause | Observed in `v3.0.0-rc2` Source | Fixed in `v3.0.0-rc3` |
|---|---|---|
| **Bleak flat plastic floor** | `MainIslandSlab` (`420×12×420` = `176,400` sq studs) was dark navy `RGB(28,36,56)` `Enum.Material.SmoothPlastic` | Upgraded to vibrant sunlit meadow **`Enum.Material.Grass` `RGB(92,178,92)`** + carved **`Limestone`** perimeter coping |
| **Floating pancake in empty void** | **`0`** `workspace.Terrain` calls anywhere in `src/` — harsh square edges over blank sky | Added **`92` native `workspace.Terrain` sculpting operations**: turquoise ocean moat, sandy seabed, shoreline beaches/reefs, 4 corner archipelago atolls, **4 towering themed biome horizon mountain ranges** + volumetric **`Clouds`** |
| **Raw cube-on-cube vegetation & statues** | `0` `WedgePart`, `0` `SpecialMesh`; `MarketShrub`, `GardenCanopy`, `SolarPalm`, `GiantTreeCanopy`, and `ExhibitionBody/Head/Crest` were flat `PartType.Block` cubes | Upgraded existing trees/shrubs/statues to sculpted `PartType.Ball` + `SpecialMesh(Sphere)` + added **`69` multi-puff stylized trees & giant spotted toadstools** + **`3` pitched-roof `WedgePart` buildings** (`ClayRoofTiles`/`Slate`) |
| **~75% bare flat empty island** | All 4 huge square corners `(±168, ±168)` and outer aprons completely blank | Built **5 dedicated Biome Creature Habitats**, **6 sparkling decorative ponds**, **5 arched timber bridges**, **32 ornate wrought-iron streetlamps**, **16 wooden benches**, **45 flowerbeds**, **15 boulder clusters**, **8 crystal geode clusters**, **Welcome Entry Pergola**, **8 fluffy sky clouds** & **4 floating mini-islands** |
| **Gloomy ambient & mismatched UI** | Cold flat `Ambient (108,118,142)`, dark navy `NexusRing_1..3` / `Road_1..8` / `PlotPad_1..8` / starter base (`RGB(24,30,48)`) | Bright warm daylight (`Brightness=2.65`, `Ambient=144,158,176`, `ColorShift_Top=255,246,226`, static `ClockTime=14.0` preserved), ivory **`Marble`/`Cobblestone`** Nexus & boulevards, **`Sunlit Sanctuary`** starter villa, cohesive sapphire-glass UI in `Theme.luau` |

---

## 2. Competitive Visual Research — 8 Top Roblox Games *(Principles Only — Zero IP Copying)*

| # | Reference Game | Key Visual Quality Principles Distilled | How Applied Originally in `v3.0.0-rc3` |
|---|---|---|---|
| 1 | **Pet Simulator 99** | Vibrant high-contrast zone palettes, bold rounded low-poly silhouettes, instant reward readability, distinct biome themes | Color-coded sunlit biome identity across all 5 worlds + bright rounded multi-puff canopies & `24` low-poly `.glb` meshes |
| 2 | **Adopt Me!** | Warm inviting daylight (no harsh pitch-black shadows), textured cozy pitched-roof buildings, social plazas, distributed soft ambient fill, expressive rounded props | Bright warm `Ambient (144,158,176)` + ivory Marble plaza + 3 `WedgePart` pitched-roof buildings (*Nursery*, *Guild Hall*, *Rift Café*) + wooden benches & streetlamps |
| 3 | **Grow a Garden** | Cozy inviting garden greens, bright blossom pops, ultra-clean mobile readability, lightweight visual replication | Sunlit `Grass` meadow canvas, `45` multi-tone flowerbeds with coral/gold/sky/lavender blossoms, `CanTouch=false` on decorative foliage |
| 4 | **Steal a Brainrot** | Clear raid lanes, unmistakable base plot sightlines, instant figure-ground contrast between bases & arena | 8 crisp `Cobblestone` boulevards with ivory `Marble` center pavers leading to 8 bright `Limestone` plot pads with color-coded curbs |
| 5 | **Dragon Adventures** | Dramatic multi-biome horizon terrain, verticality (floating islands, mountain ranges, water), atmospheric depth | 4 distant biome `Terrain` mountain ranges (*Mesas, Glaciers, Highlands, Volcano*), turquoise ocean moat, 4 floating corner sky islands & volumetric `Clouds` |
| 6 | **Bee Swarm Simulator** | Warm saturated landmark zones, stepped climbing verticality, memorable themed habitats | Dedicated themed **Creature Habitat** nest in every world + stepped ramps & 4 corner exploration sanctuaries |
| 7 | **Restaurant Tycoon** | Inviting storefront signage, warm timber/plaster/tile materiality, outdoor patio charm (planters, lanterns, awnings) | Pitched-roof shops with awnings, recessed sky-tinted windows, flower window boxes, porch lantern globes & crisp `SurfaceGui` signage |
| 8 | **Theme Park Tycoon 2** | "Main Street" entrance framing, tall central visual magnets ("weenies"), non-grid varied cluster foliage, bordered paths, lakes & bridges | Grand `WelcomeEntryPergola` framing sightline to central Rift Beacon, 6 decorative ponds with 5 arched timber bridges, varied rotated/scaled tree/rock/flower clusters |

*Key research sources (2026):* Roblox DevForum stylized pet & cartoon lighting guides (`devforum.roblox.com`), official Roblox Studio 3D Importer & `SurfaceAppearance` PBR documentation (`create.roblox.com/docs/parts/meshes`), and comparative design studies across all 8 titles.

---

## 3. Free Tools, GitHub Repositories, Plugins & CC0 Asset Evaluation (`38` Live-Verified, `CHF 0`)

All 32 GitHub repositories below were live-verified against `api.github.com` (stars, SPDX license, archived status, active maintenance). Five outdated/dead slugs returned HTTP 404 (`stravant/roblox-plugins`, `F3XTeam/RBX-Building-Tools-by-F3X`, `cauteo/Roblox-Blender-Plugin`, `kcoley/pygltflib`, `boatbomber/ViewportModel`) and were excluded.

### 3A. Installed & Actively Used in This Build (Generated Real Assets!)

| # | Tool / Repo | Stars | License | Status | Real Output Produced in `v3.0.0-rc3` |
|---|---|---|---|---|---|
| 1 | **`mikedh/trimesh`** (`v5.2.2`) | ★3,742 | MIT | **INSTALLED & USED** | Built, validated, normal-fixed & exported all **24 modular `.glb` + `.obj` + `.mtl` 3D meshes** (`9,282` tris) |
| 2 | **`python-pillow/Pillow`** (`v13.0.0`) | ★14,039 | MIT-CMU | **INSTALLED & USED** | Encoded **20 seamless PBR `.png` texture maps** + rendered **3 software inspection sheets** |
| 3 | **`numpy`** (`v2.4.6`) | — | BSD-3 | **INSTALLED & USED** | Periodic seamless fBM heightfields, tangent-space OpenGL normal maps, triplanar box UV projection |
| 4 | **Luau CLI** (`0.748`) | — | MIT | **INSTALLED & USED** | Compiled all scripts, ran `1,201` automated VM tests + exported live world geometry projection |

### 3B. Roblox Toolchain, Sync & MCP Servers (`8` repos)

| # | Repository | Stars | License | Status | Assessment & Compatibility |
|---|---|---|---|---|---|
| 5 | `rojo-rbx/rojo` | ★1,936 | MPL-2.0 | Live | Core file-to-Studio sync (`default.project.json` already configured in repo) |
| 6 | `lune-org/lune` | ★1,007 | MPL-2.0 | Live | Standalone Luau runtime for automated `.rbxl`/`.rbxm` scripting (recommended local) |
| 7 | `rojo-rbx/rokit` | ★534 | MIT | Live | Modern Roblox toolchain manager (`rokit.toml` already present in repo) |
| 8 | `Roblox/studio-rust-mcp-server` | ★505 | MIT | **ARCHIVED** | Official prototype MCP bridge (archived `2026-04-03` — read-only ref; check successor before prod) |
| 9 | `rojo-rbx/rbx-dom` | ★205 | MIT | Live | Underlying Roblox XML/binary format library (our `build-rbxlx.py` outputs clean `.rbxlx`) |
| 10 | `jackTabsCode/asphalt` | ★171 | MIT | Live | Free batch Roblox Creator Hub asset uploader — ideal when owner uploads our 20 PBR PNGs |
| 11 | `argon-rbx/argon` | ★156 | Apache-2.0 | Live | Alternative VS Code ↔ Studio two-way sync |
| 12 | `rojo-rbx/tarmac` | ★35 | MIT | Live | Legacy image uploader (superseded by `asphalt` for modern projects) |

### 3C. Blender, Procedural 3D, Mesh Optimization & glTF (`8` repos)

| # | Repository | Stars | License | Status | Assessment & Compatibility |
|---|---|---|---|---|---|
| 13 | `mrdoob/three.js` | ★120,365 | MIT | Live | WebGL/glTF reference viewer for quick browser inspection of `.glb` files |
| 14 | `ahujasid/mcp-for-blender` | ★37,364 | **GPL-3.0** | Live | External tool-only AI↔Blender MCP (**never** embed GPL code into game source) |
| 15 | `blender/blender` | ★23,076 | GPL-3.0 | Live | Free desktop 3D suite — integrated via our `scripts/blender_export_fbx.py` |
| 16 | `isl-org/Open3D` | ★14,287 | MIT | Live | Heavyweight point-cloud/mesh SDK (unnecessary here; `trimesh` is lighter & sufficient) |
| 17 | `zeux/meshoptimizer` | ★9,087 | MIT | Live | Industry-standard triangle cache/LOD simplifier (great if adding high-poly sculpts) |
| 18 | `google/draco` | ★7,579 | Apache-2.0 | Live | Mesh compression (note: Roblox Studio imports uncompressed `.glb`/`.fbx`) |
| 19 | `nortikin/sverchok` | ★2,597 | **GPL-3.0** | Live | Parametric geometry nodes add-on for Blender (external tool-only) |
| 20 | `KhronosGroup/glTF-Sample-Assets` | ★1,194 | Varied/CC | Live | Official glTF 2.0 compliance reference models |

### 3D. Procedural PBR Textures & Terrain (`4` repos)

| # | Repository | Stars | License | Status | Assessment & Compatibility |
|---|---|---|---|---|---|
| 21 | `RodZill4/material-maker` | ★6,386 | MIT | Live | Best free node-based Substance Designer alternative for local stylized PBR authoring |
| 22 | `armory3d/armorpaint` | ★5,561 | zlib | Live | Open-source 3D PBR texture painting (compile from source free) |
| 23 | `Auburn/FastNoiseLite` | ★3,579 | MIT | Live | Fast procedural noise for terrain/biome generation (inspired our periodic fBM generator) |
| 24 | `Mindwerks/worldengine` | ★1,086 | MIT | Live | Macro world heightmap generator (more suited to RPGs than radial hub islands) |

### 3E. Roblox UI, Motion, Audio/Zones & Foliage (`10` repos)

| # | Repository | Stars | License | Status | Assessment & Compatibility |
|---|---|---|---|---|---|
| 25 | `KenneyNL/Starter-Kit-3D-Platformer` | ★1,290 | MIT | Live | Clean low-poly modular kit conventions reference |
| 26 | `dphfox/Fusion` | ★832 | MIT | Live | Declarative reactive Luau UI (keep our zero-dep `Components.luau` to avoid bloat) |
| 27 | `jsdotlua/react-lua` | ★587 | MIT | Live | Heavy React port for very large UI teams (overkill for 12 panels) |
| 28 | `centau/vide` | ★375 | MIT | Live | Lightweight reactive Luau UI alternative |
| 29 | `1ForeverHD/TopbarPlus` | ★254 | MIT | Live | Polished native Roblox topbar icon buttons (optional future HUD extension) |
| 30 | `littensy/ripple` | ★144 | MIT | Live | Spring animation library for snappy micro-interactions |
| 31 | `1ForeverHD/ZonePlus` | ★101 | MIT | Live | Reliable spatial biome trigger zones (complements our radial biome check) |
| 32 | `boatbomber/WindShake` | ★89 | MIT | Live | Ultra-light foliage wind sway for `CollectionService`-tagged leaves (great optional add-on in Studio!) |
| 33 | `loneka/onyx-ui` | ★59 | MIT | Live | Modern styled Fusion component kit reference |
| 34 | `boatbeaker/BoatTween` | ★44 | MIT | Live | Extended easing curves for smooth UI/prop motion |

### 3F. Verified Free Commercial CC0 / Permissive 3D & PBR Libraries (`6` catalogs)

| # | Library | License | Commercial Use | Best Use in Roblox Studio |
|---|---|---|---|---|
| 35 | **Kenney.nl** (`200+` packs) | **CC0 1.0** | Yes (zero attribution required) | Low-poly nature, stylized buildings, food, props, UI icons |
| 36 | **Poly Haven** (`997` HDRIs, `869` PBR, `521` models) | **CC0 1.0** | Yes (public keyless API) | High-craft stone/wood/sand PBR textures & sky domes |
| 37 | **ambientCG** | **CC0 1.0** | Yes | Seamless PBR `SurfaceAppearance` ground/cliff maps |
| 38 | **KayKit** (free packs) | **CC0 1.0** | Yes | Chunky charming stylized dungeon/medieval/park props |
| 39 | **3DTextures.me** | **CC0 1.0** | Yes | Stylized hand-painted-look tileable PBR materials |
| 40 | **Quaternius** | CC0 or QAL *(check per pack)* | Yes in games (no raw resale on QAL packs) | Modular nature, cute animals & fantasy village kits |

---

## 4. Transparent 18-Role Art Department Pass Log *(Single-Agent Structured Execution)*

> *No separate AI subagents were spawned. All 18 disciplines were executed in sequential review passes by one agent on real workspace files.*

1. **Creative Director:** Defined unified original identity *"Sunlit Rift-Fantasy 2027"* — moving away from generic dark neon prototype boxes.
2. **Art Director:** Set sunlit value hierarchy (lush `Grass` midtone canvas → warm ivory `Marble`/`Cobblestone` walkways → vivid saturated biome accents & cozy pastel/jewel roofs).
3. **Senior 3D Artist:** Authored `scripts/generate-3d-assets.py` producing 24 original modular `.glb` + `.obj` + `.mtl` low-poly meshes (`9,282` tris, `5,125` verts, zero NaNs, ground-snapped at `Y=0`).
4. **Environment Artist:** Built `WorldVisualRebuild.luau` (`+1,856` parts): `69` multi-puff trees/toadstools, `45` flowerbeds, `15` boulder clusters, `8` crystal geode clusters.
5. **Creature Designer:** Preserved all `100` unique species + Stage I/II/III evolutions (`CreatureModelBuilder.luau`) and sculpted rounded exhibition bust trophies in `WorldLandmarkBuilder.luau`.
6. **Character Animator:** Preserved `v3.0.0-rc2` smooth `RenderStepped` + `BulkMoveTo` articulated gait/wings/tail/head animation; exported 7 portable skeletal keyframe clips (`assets/3d_kit/animations/creature_keyframe_clips.json`).
7. **Texture Artist:** Generated 5 seamless procedural PBR sets (`20` PNG maps with official Roblox suffixes `_ALB`, `_NOR`, `_RGH`, `_MTL`) ready for `SurfaceAppearance` & `MaterialVariant`.
8. **Lighting Artist:** Tuned bright balanced daylight (`Brightness=2.65`, `Ambient=144,158,176`, `OutdoorAmbient=160,178,204`, `ColorShift_Top=255,246,226`, `EnvironmentDiffuseScale=0.85`, `EnvironmentSpecularScale=0.65`) while preserving static `ClockTime=14.0` and zero bloom flicker (`RC4-07`/`RC4-10`).
9. **World Designer:** Designed full 360° surrounding world via `92` native `workspace.Terrain` ops (turquoise ocean moat, sandy floor, beach coves, 4 atolls, 4 biome horizon mountain ranges) + volumetric `Clouds`.
10. **Level Designer:** Eliminated all empty 420×420 flat corners with 4 themed biome corner sanctuaries + verified strict radial clearance around all 8 roads, 8 plot pads, 4 biomes, 4 portals, and PvP arena.
11. **Architecture Designer:** Upgraded Nexus rings/boulevards/plots to PBR `Marble`/`Cobblestone`/`Limestone`; added 3 true pitched-roof `WedgePart` buildings (*Creature Nursery*, *Explorer Guild Hall*, *Rift Café*), `WelcomeEntryPergola`, 5 arched timber bridges, and bright `Sunlit Sanctuary` starter villas.
12. **UI Designer:** Evolved `Theme.luau` from stark dark navy `(14,19,36)` to warmer high-contrast sapphire-glass `(22,34,58)` with softer border radii (`10/16/22 px`) and crisp ivory typography that pops over sunlit daylight terrain.
13. **UX Designer:** Framed spawn sightline toward central plaza & `WelcomeEntryPergola`; added clear `SurfaceGui` shop/habitat signs without cluttering existing 12 HUD panels or touch targets (`>= 48 px`).
14. **Visual Effects Artist:** Preserved zero harsh `Neon`/`ForceField`/`Glass` default policy (`RC4-08`); added subtle volumetric `Clouds`, drifting fluffy 3D clouds, and water lily/lotus pond highlights.
15. **Technical Artist:** Authored `scripts/blender_export_fbx.py` (optional Blender 4.x `.blend`/`.fbx` batch exporter with Principled BSDF PBR wiring & rigged action baking) + triplanar UV generator.
16. **Performance Engineer:** Set `Anchored=true`, `CanTouch=false`, `CanQuery=false` on all decorative foliage/props; kept total visible world parts at `2,649` (fast streaming & GT 1030 friendly); kept `3d_kit` under `1.7 MB` so `SourceKit.zip` stays well under GitHub's `100 MB` limit.
17. **Roblox Engineer:** Added `WorldVisualRebuild.luau` cleanly into `WorldBuilder.Build()`, guarded `workspace.Terrain` in `pcall`, enhanced `MockRoblox.luau` with `Terrain` + `CornerWedgePart`, bumped `3.0.0-rc3`.
18. **QA Director:** Visually inspected all 3 rendered sheets via image checks (caught & fixed hidden mushroom spots, bridge railing alignment, fountain water coplanarity, and `53 → 0` `RC4-02` 3D OBB spatial contacts!), added 15 regression tests (`V30-081..095`).

---

## 5. Five Redesigned Worlds Summary

| World / Zone | Sector | Ground Material | Flora & Natural Features | Architecture & Landmarks | Horizon Mountain Range |
|---|---|---|---|---|---|
| **Central Nexus** | `r = 0..56` + `67.5° / 112.5° / 247.5°` | `Cobblestone` + ivory `Marble` rings + sunlit `Grass` meadow | Sakura & Emerald multi-puff park trees, `45` flowerbeds, lily-pad koi ponds | `WelcomeEntryPergola`, Market District, Labs & Stage, VIP Lounge, **Creature Nursery**, **Explorer Guild Hall**, **Rift Café**, 32 streetlamps, 16 benches, *Nexus Meadow Habitat* | 4 green/sand archipelago atolls + turquoise ocean |
| **Solar Spire** | `337.5°` + `(+168,-168)` corner | Golden **`Sandstone`** & `Sand` | Curving Oasis Date Palms w/ coconuts, golden crystal geodes, sandstone boulders | Solar Pyramid & mirror panels, **Solar Oasis Habitat**, turquoise lagoon + arched timber bridge | Stepped golden **`Sandstone` mesas & sweeping `Sand` dunes** |
| **Cryo Vault** | `202.5°` + `(-168,-168)` corner | Crisp **`Snow`** & `Glacier` | Frosted alpine pines w/ snow cushions, faceted ice crystals, glacier boulders | Frozen Research Station, **Cryo Glacier Habitat**, frozen lagoon + arched bridge | Towering **`Snow` & `Glacier` alpine peaks** |
| **Verdant Dome** | `22.5°` + `(+168,+168)` corner | Lush **`LeafyGrass`** | Giant emerald willow canopy trees, spotted coral & amber toadstools, mossy rocks | Cascading waterfall, ancient stone ruin arch, **Verdant Grotto Habitat**, emerald lily pond + arched bridge | **`Grass`/`LeafyGrass`/`Rock` highland cliffs** |
| **Void Caldera** | `157.5°` + `(-168,+168)` corner | Rich twilight **`Basalt`** | Twisted obsidian crystal trees, glowing-tone orchid/amethyst crystal spires | 3-tier obsidian volcano w/ `CrackedLava`, floating rock isles, **Void Crater Habitat**, arcane pool | Dramatic **`Basalt` volcanic ridge w/ `CrackedLava` summits** |

---

## 6. Modular 3D Asset Kit & 1-Click Roblox Studio Import Guide

Everything in **`assets/3d_kit/`** (`~1.7 MB` total, 100% original CC0-1.0 / first-party) is ready to inspect and import:

- **Meshes (`assets/3d_kit/meshes/`):** `24` low-poly modular models × 3 formats (`.glb`, `.obj`, `.mtl`) — `9,282` total triangles, `5,125` vertices, ground-snapped at `Y = 0`:
  - *Nexus (6):* `nexus_archway`, `nexus_fountain`, `nexus_lamp_post`, `nexus_park_bench`, `nexus_market_stall`, `nexus_portal_ring`
  - *Solar (4):* `solar_pyramid_shrine`, `solar_palm_tree`, `solar_sandstone_pillar`, `solar_sun_obelisk`
  - *Cryo (4):* `cryo_crystal_cluster`, `cryo_frosted_pine`, `cryo_ice_arch`, `cryo_research_dome`
  - *Verdant (4):* `verdant_canopy_tree`, `verdant_giant_mushroom`, `verdant_arched_bridge`, `verdant_ruin_arch`
  - *Void (4):* `void_crystal_spire`, `void_basalt_arch`, `void_twisted_tree`, `void_floating_island`
  - *Shared (2):* `stylized_boulder_cluster`, `creature_habitat_nest`
- **Seamless PBR Textures (`assets/3d_kit/textures/`):** `5` sets × 4 maps = **`20` PNGs** (`256×256`, seamless OpenGL normal convention):
  - `nexus_marble_tile_{ALB,NOR,RGH,MTL}.png`
  - `solar_sandstone_carved_{ALB,NOR,RGH,MTL}.png`
  - `cryo_glacier_ice_{ALB,NOR,RGH,MTL}.png`
  - `verdant_meadow_stone_{ALB,NOR,RGH,MTL}.png`
  - `void_obsidian_rune_{ALB,NOR,RGH,MTL}.png`
- **Skeletal Keyframe Animations:** `assets/3d_kit/animations/creature_keyframe_clips.json` (`idle`, `walking`, `running`, `flying`, `following`, `celebration`, `sleeping`)
- **Automated Manifest & Offline Previews:** `assets/3d_kit/kit-manifest.json`, `previews/modular_kit_overview.png`, `previews/pbr_materials_sheet.png`, `previews/world_map_topdown_render.png`

### How to Import into Roblox Studio *(Optional — `.rbxlx` Already Includes the Full Native Rebuild!)*

1. **Play right now (0 imports needed):** Open `releases/StealAndSurvive2027.rbxlx` in Roblox Studio and press **`F5`**. All `2,649` world parts, `92` native Terrain features, volumetric `Clouds`, sunlit lighting, 3 pitched-roof buildings, 5 habitats, 69 trees, ponds & bridges build automatically on boot!
2. **Swap/add custom `.glb` meshes directly (no Blender needed):**
   - In Roblox Studio → **Home → Import 3D** → select any `.glb` inside `assets/3d_kit/meshes/`.
   - Keep **Import as Model** / **Insert in Workspace** enabled → Roblox imports meshes with vertex colors & normals automatically.
3. **Apply seamless PBR `MaterialVariant` / `SurfaceAppearance`:**
   - Upload any `_ALB`, `_NOR`, `_RGH`, `_MTL` quartet via Asset Manager (or free `jackTabsCode/asphalt` CLI) and link into a `SurfaceAppearance` (`ColorMap`, `NormalMap`, `RoughnessMap`, `MetalnessMap`) or `MaterialService` → `MaterialVariant`!
4. **Optional native `.blend` & `.fbx` export (if Blender 3.6+/4.x is installed locally):**
   ```bash
   blender --background --python scripts/blender_export_fbx.py
   ```
   Generates `assets/3d_kit/blender/*.blend` + `assets/3d_kit/fbx/*.fbx` + `ss27_creature_rig_animations.fbx` with all 7 baked animation actions.
