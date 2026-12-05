# ART DIRECTION — STEAL & SURVIVE 2027 (`v2.3.0-rc1`)

**Codename:** `NEXT GENERATION VISUAL EXPERIENCE`  
**Visual Theme:** *Luminous Rift-Futurism 2027*  
**Date:** 2026-12-04 · **Budget:** CHF 0 (100% original / Free-First procedural & open tooling)

---

## 1. Visual Identity & Core Pillars

*STEAL & SURVIVE 2027* is a bright, welcoming, readable futuristic dimensional-rift creature-collecting game. Rather than harsh dark scenes or blinding walls of unshaded neon, the game follows **five strict visual pillars**:

1. **Crisp Daylight Readability:** Default `ClockTime = 14.0`, balanced `Brightness = 2.0`, controlled atmospheric depth (`FogEnd = 1600`), zero default Bloom glare or flickering post-processing.
2. **Vibrant, Controlled Palettes:** Saturated hero accents (`Cyan`, `Gold`, `Emerald`, `Violet`, `Coral`) sit against calm architectural neutrals (`Marble`, `Slate`, `Sandstone`, `Snow`, `Basalt`, `Concrete`).
3. **Strong Figure-Ground Separation:** Interactive creatures, rarity rings, player avatars, vault pickups, and tutorial arrows always pop cleanly against lower-contrast floor slabs and scenic props.
4. **Unique Material Silhouettes (Zero Color Swaps):** Every biome has distinct architectural geometry AND a unique primary PBR ground material (`Sandstone`, `Snow`, `Grass`, `Basalt`).
5. **Zero Z-Fighting & Zero Flicker (`RC4-01..RC4-10`):** Zero `Neon`, `ForceField`, or `Glass` materials in default world & base geometry; minimum horizontal vertical step separation `>= 0.14` studs (`0.25–0.70` studs on all v2.3.0 landmarks); zero 3D OBB volume intersections.

Single source of truth in code: **`src/shared/Config/ArtPalette.luau`** (`--!strict`).

---

## 2. Official Zone Color & Material Palettes

| Zone | Ground RGB | Ground Material | Trim / Accent RGB | Mood | Ambient Audio Key (`AssetId=nil`) |
|---|---|---|---|---|---|
| **Grand Nexus Plaza** | `(218, 226, 238)` | `Marble` / `Cobblestone` | `(54, 188, 224)` / `(244, 198, 72)` | Bright futuristic social hub | `ambient_nexus` |
| **Solar Spire** | `(226, 188, 118)` | `Sandstone` | `(184, 132, 58)` / `(248, 196, 56)` | Warm golden desert ruins & solar tech | `ambient_solar_spire` |
| **Cryo Vault** | `(214, 236, 248)` | `Snow` / `Ice` | `(104, 192, 228)` / `(78, 216, 242)` | Crisp frozen glacier & research station | `ambient_cryo_vault` |
| **Verdant Dome** | `(78, 168, 102)` | `Grass` / `LeafyGrass` | `(126, 104, 78)` / `(82, 224, 154)` | Lush fantasy forest, waterfall & ruins | `ambient_verdant_dome` |
| **Void Caldera** | `(46, 38, 66)` | `Basalt` / `CrackedLava` | `(148, 68, 206)` / `(228, 72, 118)` | Dramatic volcanic obsidian & floating rocks | `ambient_void_caldera` |
| **Rift Duel Arena** | `(52, 60, 88)` | `Concrete` / `Metal` | `(56, 208, 240)` / `(236, 92, 118)` | Balanced competitive fair-play stadium | `ambient_nexus` |

---

## 3. Competitive Market Visual Research (2025–2026)

Insights extracted from top Roblox experiences (without copying any IP, characters, maps, or logos):

| Reference Game | Key Visual & Retention Principle Observed | Original Application in `v2.3.0-rc1` |
|---|---|---|
| *Steal a Brainrot* | Immediate readable base-vs-raid tension; bold silhouettes from afar | Clean 8-plot radial ring facing shared Nexus; distinct Tier 1–3 base spires |
| *Grow a Garden* | Circular plots facing a shared plaza foster lively social foot traffic & calm readability | Open Nexus social loop with Market District, Fountain Garden & Amphitheater |
| *Adopt Me!* | Clear visual merge/evolution excitement & friendly expressive faces | Expressive cheek/eye traits + dramatic `Stage I → II → III` armor, horns & wings |
| *Pet Simulator 99* | Crisp rarity readability, punchy short VFX bursts, fast FTUE loop | Short one-shot budgeted particle bursts (`Rate = 0`) + color-coded rarity tags |
| *Blox Fruits* | Escalating landmark islands with unforgettable horizon silhouettes | Stepped pyramid, glacier lab, waterfall cliff, obsidian volcano + 8 outer overlooks |
| *Fisch* | Distinct per-biome atmosphere, palette, and ambient audio signatures | 4 dedicated biome palettes + 4 original looping biome ambience WAVs |
| *Bee Swarm Simulator* | Readable personal progression structures & rewarding exploration nooks | Visible Floor 1/2/3 base architectural unlocks + 4 secret sky-bridge relics |
| *Brookhaven* | Approachable town-square gathering places & easy navigation | Clear SurfaceGui signage, benches, amphitheater & clean sightlines from spawn |

---

## 4. Verified Open-Source GitHub Ecosystem Research (`45` Live-Verified Repos)

Combined with **26** Phase-6 repositories (documented in `docs/RESEARCH-EVALUATION-v22.md`), **19** additional visual, UI, animation, ECS, camera & 3D pipeline repositories were verified live via `api.github.com` on 2026-12-05 (**`45` total verified ≥ `30` required**; all 404 slugs excluded):

| Category | Repository | Stars | License | Status | Decision & Rationale |
|---|---|---:|---|---|---|
| UI / Reactive | `dphfox/Fusion` | 832 | MIT | Active | Reference only; our pure `Theme.luau` + `Components.luau` keeps zero runtime deps |
| UI / Reactive | `centau/vide` | 375 | MIT | Active | Reference for reactive UI design patterns |
| UI / Reactive | `jsdotlua/react-lua` | 587 | MIT | Active | Too heavy for our standalone portable `.rbxlx` target |
| UI / Topbar | `1ForeverHD/TopbarPlus` | 254 | NOASSERTION | Active | Evaluated; license unclear (`NOASSERTION`), not vendored |
| Motion / State | `littensy/ripple` | 144 | MIT | Active | Spring/tween curves inform `CameraController` & UI easing |
| State | `littensy/reflex` | 109 | MIT | Active | Evaluated for future state slicing |
| State | `littensy/charm` | 278 | MIT | Active | Evaluated for atomic signals |
| UI Preview | `pepeeltoro41/ui-labs` | 204 | **GPL-3.0** | Active | **Excluded from game code** (copyleft license) |
| ECS | `Ukendio/jecs` | 489 | MIT | Active | Reference for distance-throttled animation batching |
| ECS | `matter-ecs/matter` | 121 | MIT | Active | Reference only |
| Utility | `Quenty/NevermoreEngine` | 645 | MIT | Active | Pattern reference for modular service structure |
| Type Safety | `osyrisrblx/t` | 337 | MIT | Active | Reference; our `Sanitizer.luau` handles payload validation |
| Place Format | `Roblox/rbx-dom` | 205 | MIT | Active | Reference for `.rbxlx` XML schema compliance |
| Camera | `Sleitnick/RbxCameraShaker` | 131 | MIT | Active | Note: shake stays **OFF by default** per comfort spec |
| Framework | `Sleitnick/Knit` | 631 | MIT | **Archived** | Not adopted (archived) |
| Framework | `Sleitnick/AeroGameFramework` | 224 | MIT | **Archived** | Not adopted (archived) |
| 3D Modeling | `blender/blender` | 23,071 | GPL | Active | Creator desktop tool for optional future custom `MeshPart` authoring |
| 3D Export | `KhronosGroup/glTF-Blender-IO` | 1,698 | Apache-2.0 | Active | Optional glTF/GLB export pipeline for Studio desktop import |
| 3D Assets | `KenneyNL/Starter-Kit-3D-Platformer` | 1,290 | MIT | Active | Reference CC0/MIT stylized low-poly proportions |

*Free CC0 PBR Texture Sources for future optional creator `MaterialVariant` import (OpenGL tangent-space normals required by Roblox):* Poly Haven (CC0), ambientCG (CC0 1.0), Kenney (CC0), TextureCan (CC0).

---

## 5. Honest 3D Asset & Branding Disclosure

- **In-Game 3D Assets:** Because Blender and Roblox Studio are not installed in this Linux sandbox, all in-game 3D world landmarks, biomes, player bases, and 100 creature models are authored as **pure procedural multi-part Luau geometry** (`Part`, `Cylinder`, `WedgePart`, PBR `Enum.Material`). No external `.fbx`/`.glb` binary `MeshPart` files were generated or imported here.
- **Branding Artwork:** All images inside `assets/marketing/` and `assets/marketing/roblox_ready/` are **original promotional / concept branding artwork** — **NOT** in-game Roblox Studio screenshots.

---

## 6. Official 2026 Roblox Branding Upload Standards

Verified against official Roblox Creator Hub documentation (2026-12-05):
- **Experience Icon:** `512 × 512` px (`1:1`, PNG; keep key subject away from tight corners, scales down to `150 × 150` px).
- **Experience Thumbnails:** `1920 × 1080` px (`16:9`, **`< 3 MB`** per file, up to 10 active; avoid placing text along the bottom metadata bar).
- **Badge / GamePass / DevProduct Icons:** `512 × 512` px (`1:1`, 90% safe circle).
- **Decals:** max `1024 × 1024` px.

Ready-to-upload exports meeting these exact limits live in **`assets/marketing/roblox_ready/`**.
