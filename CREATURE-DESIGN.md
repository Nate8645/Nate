# CREATURE DESIGN & ANIMATION — STEAL & SURVIVE 2027 (`v2.3.0-rc1`)

**Modules:** `src/shared/Config/Creatures.luau` (100 species) · `src/shared/Config/ArtPalette.luau` (10 archetypes) · `src/shared/Procedural/CreatureModelBuilder.luau` (3D builder + evolutions) · `src/client/Controllers/AnimationController.luau` (15-state distance-throttled animation engine).

---

## 1. 100% Original Roster & 10 Visual Archetypes

All **100 playable creature species** (Packs 01–06 across 10 rarity tiers from `Common` to `Omega`) are preserved and enhanced with **zero copied/copyrighted designs** (no Pokémon or third-party IP). Every species resolves deterministically to one of **10 Visual Archetypes**:

| # | Archetype | Accent Material | Signature Silhouette Trait | Mk.II Feature | Mk.III Feature |
|---:|---|---|---|---|---|
| 1 | **Companion** | `SmoothPlastic` | Tufted ears & expressive cheeks | Shoulder pads + tail plume | Heroic scarf crest + halo |
| 2 | **Flying** | `SmoothPlastic` | Feather crest | Twin wing fins | Regal quad wing spans |
| 3 | **Mechanical** | `Metal` | Twin antenna visor | Titanium pauldrons | Reactor gyro ring |
| 4 | **Forest** | `Grass` (`LeafyGrass`) | Leaf sprout crown | Mossy bark mantle | Blossom canopy antlers |
| 5 | **Aquatic** | `Ice` | Dorsal ribbon fin | Coral gills & side fins | Tidal pearl crest |
| 6 | **Crystal** | `Granite` | Faceted prism shard | Twin geode spikes | Orbital diamond cluster |
| 7 | **Elemental** | `Marble` | Elemental core flanks | Twin element horns | Radiant element wings |
| 8 | **Mythical** | `Metal` | Swept mane / horns | Gilded armor plates | Sovereign crest wings |
| 9 | **Dimensional** | `Slate` | Floating rift shards | Dual orbit nodes | Singularity arch crown |
| 10 | **Guardian** | `Metal` | Aegis shoulder shields | Twin aegis horns & mantle | Citadel cape & crown |

---

## 2. Per-Species Individuality Across All 100 Species

To ensure **no two species read as lazy color swaps**, `CreatureModelBuilder.luau` combines each species' base silhouette (`fox`, `beetle`, `geode`, `koi`, `owl`, `crab`, `dragon`, `jelly`, `tortoise`, `moth`, `lion`, `serpent`, `phoenix`, `singularity`, etc.) with a deterministic trait signature hashed from `def.Id`:
- **`SpeciesCheekMark_L/R`:** Expressive cheek highlights pairing with existing glowing eyes & catchlights.
- **`SpeciesTraitEar_L/R`:** Distinct height, ratio (`crestRatio ∈ [0.75, 1.23]`), material (`sigMat`), and tilt angle (`10°–40°`).
- **`SpeciesDorsalCrest_1..5`:** Varying dorsal ridge profile & length.
- **`SpeciesTailOrnament_1..4`:** Varying tail tip geometry & color polarity.
- **Model Attributes:** `VisualArchetype`, `VisualSignature` (`<id>:<archetype>:T<1..5>:H<10..40>:V<1..4>:S<1..3>`), `EvolutionStage`.
- **Verified by test `V23-072` & `V23-073`:** **100 / 100** unique `VisualSignature` strings; **100 / 100** build cleanly in 3D without errors.

---

## 3. Dramatic Multi-Stage Evolution Transformations (`Mk.I → Mk.II → Mk.III`)

| Stage | Label | Visual Transformation Parts Added | Rarity / GPU Note |
|---|---|---|---|
| **Stage 1** | Base (`Mk.I`) | Clean youthful silhouette + species individuality traits | Lightweight; `AuraLight.Shadows = false` |
| **Stage 2** | Evolved (`Mk.II`) | Larger scale + metallic **`EvolutionCrownBand`** + **2 `EvolutionSpire`** jewels + **`EvolutionArmorPlate_L/R`** shoulder pauldrons + twin swept **`EvolutionHorn_L/R`** | Strictly more parts than Stage 1 (`V23-079`) |
| **Stage 3** | Ascended (`Mk.III`) | Heroic scale + gold **`EvolutionCrownBand`** + **3 `EvolutionSpire`** jewels + armor + horns + sweeping **`EvolutionWingCrest_L/R`** + **`EvolutionOrbitalShard_L/R`** + gilded **`EvolutionChestMedallion`** | Strictly more parts than Stage 2 (`V23-079`) |

*UI Before-and-After Presentation:* `Components.CreateEvolutionCompareCard()` displays `Stage Mk.X >>> Stage Mk.Y` and `+before/s -> +after/s` cleanly alongside `CameraController.PlayEvolutionShowcase()` (suppressed gracefully when `ReducedMotion` is active) and `evolution_cinematic.wav` audio cue.

---

## 4. 15-State Creature Animation Engine (`AnimationController.luau`)

All **15 expressive animation states** are exposed via `AnimationController.GetSupportedStates()`, `SetCreatureState(model, state)`, and `ComputeStateOffset(state, t, phase)`:

`idle` · `walking` · `running` · `jumping` · `flying` · `sleeping` · `eating` · `happiness` · `surprise` · `collection` · `evolution` · `celebration` · `following` · `returning` · `rare_reveal`

### 3-Band Distance-Based Animation Throttling

| Distance Band (% of Profile Cull Radius) | Update Frequency | Purpose |
|---|---|---|
| **Near** (`0% – 42%`) | Every frame (`1×`) | Silky-smooth motion on player's active companions & nearby wild creatures |
| **Mid** (`42% – 75%`) | Every 2nd frame (`0.5×`) | Cuts background animation CPU cost in half |
| **Far** (`75% – 100%`) | Every 4th frame (`0.25×`) | Preserves distant living world silhouette cheaply |
| **Culled** (`> 100%` or invalid) | **Skipped (`0×`)** | Zero wasted CPU/CFrame updates off in the distance |

Profile cull radii: **`LOW = 105` studs · `MEDIUM = 165` studs · `HIGH = 235` studs**.
