# ASSET MANIFEST — STEAL & SURVIVE 2027 (`v3.0.0-rc3`)

**Budget:** CHF 0 · **Lizenz:** 100 % originale prozedurale 3D-Meshes (`CC0-1.0` / first-party via `trimesh`), nahtlose PBR-Texturen (`_ALB/_NOR/_RGH/_MTL`), Audio-Dateien, Luau-3D-Geometrie & originale Konzept-/Promo-Artworks (keine kopierten/urheberrechtlich geschützten Inhalte).  
**Korrektur aus Phase 6:** `thumbnail_6_crafting.png` Byte-Größe korrigiert (`2,834,236` Bytes exakt, zuvor Tippfehler `2,834,609`).

---

## 1. Ehrliche Status-Übersicht

| Kategorie | Anzahl | Format | Upload-Status auf Roblox |
|---|---:|---|---|
| **3D-Welt, Terrain, Biome, Basen & 100 Kreaturen** | `2,649` World-Parts + `92` `Terrain`-Ops + `100` Arten + `8` Basen | Natives Roblox Luau (`Terrain`, `Clouds`, `WedgePart`, `Ball`, `SpecialMesh`, `Cylinder`, `Block`) | **Eingebettet in `.rbxlx`** (baut bei `F5` sofort automatisch auf!) |
| **Modulares 3D-Asset-Kit (`assets/3d_kit/meshes/`)** | **24** Modelle (`9,282` Tris, `5,125` Verts) | **`.glb` (glTF 2.0) + `.obj` + `.mtl`** (`trimesh 5.2.2`, `CC0-1.0`) | **IMPORT PENDING** — `.glb` direkt via *Roblox Studio → Import 3D* importierbar; optionales `.blend`/`.fbx` per `scripts/blender_export_fbx.py` |
| **Nahtlose PBR-Texturen (`assets/3d_kit/textures/`)** | **20** Maps (**5** Sets × 4 Kanäle) | `256×256` PNG (`_ALB`, `_NOR`, `_RGH`, `_MTL`) | **UPLOAD PENDING** — bereit für `SurfaceAppearance` / `MaterialVariant` (keine erfundenen `rbxassetid://`!) |
| **Keyframe-Animationen (`assets/3d_kit/animations/`)** | **7** Clips (`idle`, `walking`, `running`, `flying`, `following`, `celebration`, `sleeping`) | JSON (`creature_keyframe_clips.json`) | Importierbar in Blender via `scripts/blender_export_fbx.py` |
| **Offline-Software-Vorschauen (`assets/3d_kit/previews/`)** | **3** PNGs (`modular_kit_overview`, `pbr_materials_sheet`, `world_map_topdown_render`) | PNG *(Offline-Rasterizer — KEINE Roblox-Studio-Screenshots!)* | Lokale QA-Inspektionsbilder |
| **Originale Audio-Dateien (`assets/audio/`)** | **36** (`24` bestehend + `12` neu) | WAV (PCM, 16-bit, `3,450,718 B` Ordner) | **UPLOAD PENDING** (`AssetId = nil` in `AudioConfig.luau` — keine erfundenen IDs!) |
| **Full-Res Konzept-/Branding-PNGs (`assets/marketing/`)** | **18** (`14` bestehend + `4` neu) | PNG (`1024×1024` / `1376×768`) | **UPLOAD PENDING** — *originale Konzept-Artworks, KEINE In-Game-Screenshots!* |
| **Roblox-Ready 2026 Exporte (`assets/marketing/roblox_ready/`)** | **9** *(NEU)* | `512×512` PNG & `1920×1080` JPG (`< 3 MB`) | **UPLOAD PENDING** — exakt passend zu offiziellen 2026 Roblox-Creator-Hub-Maßen! |

---

## 2. Upload-fertiges 2026-Roblox-Branding-Kit (`assets/marketing/roblox_ready/`)

*Alle `1920×1080`-Thumbnails/Banner liegen bei `277 KB – 523 KB` (~6× unter dem offiziellen `3 MB`-Limit). Hinweis: Originale Promo-/Konzept-Artworks, keine In-Game-Studio-Screenshots.*

| Datei | Maße | Bytes | SHA-256 | Verwendung |
|---|---|---:|---|---|
| `game_icon_512x512.png` | `512×512` | `491,880` | `6b7ac1ca34ee2403180ffe18b821598ed8bdaafd759840dc6a12a192077800a5` | Experience Icon (1:1) |
| `badge_logo_512x512.png` | `512×512` | `486,869` | `8a7e9e3ed81181ad6f1cea86f18d9c763c76e290e878e8b8997030c153cb2d6b` | Badge / GamePass Icon (1:1) |
| `thumbnail_1_heist_1920x1080.jpg` | `1920×1080` | `277,264` | `53c30ac4ed7943c84b083e510170c7e523a54748e42082e2a8c993d7f31ef531` | Thumbnail #1 (Heist) |
| `thumbnail_2_creatures_1920x1080.jpg` | `1920×1080` | `447,813` | `1fae258cedf5419b43c9f7442c7a408e9a41ae6ba6089a602e154731b50ff9e4` | Thumbnail #2 (Creatures) |
| `thumbnail_3_boss_meteor_1920x1080.jpg` | `1920×1080` | `523,206` | `292a99cd45962f4062cf4f6b76e7853d057c311c9e8b952eb9d8708a59201985` | Thumbnail #3 (Co-op Boss) |
| `loading_screen_1920x1080.jpg` | `1920×1080` | `505,239` | `1f82c2b3e789056a7777558438b94f100c93ba2847f274928d9df1163e4d4f1c` | Loading Screen / Thumbnail #4 |
| `creature_lineup_1920x1080.jpg` | `1920×1080` | `371,732` | `e37ef92a0adf8e799714c47dfbf9fb42ed413da3d200d04498dff40f721df000` | Creature Collection Poster |
| `event_banner_1920x1080.jpg` | `1920×1080` | `435,886` | `35a6d8a4ad38ecf6d5591923cd03f792234c3b73793b3038f656b28356187a79` | Event Banner Template |
| `social_banner_1920x1080.jpg` | `1920×1080` | `390,041` | `42fef65b031841bce4c51e2305640cb4fe6f7843fbc43942beea12c03351f489` | Social / Group Header Banner |

---

## 3. Master Konzept-Artworks (`assets/marketing/`, 18 PNGs)

| Datei | Bytes | SHA-256 | Neu in `v2.3`? |
|---|---:|---|---|
| `creature_lineup_v23.png` | `2,789,609` | `68978d42964a4a68ef81e2f33c24c7a5e63780c58956c806c47b69d96bf6225b` | **NEU** |
| `event_banner_template_v23.png` | `2,938,954` | `bd6cbf6fa0b763c679eb13f4b418760cbb0e142efdb325d36c9d4b8387048797` | **NEU** |
| `loading_screen_v23.png` | `2,863,583` | `273133c46dfa5ededf946ad31005d5ba8925333796135200c01dd2eec2b7cd19` | **NEU** |
| `social_banner_v23.png` | `2,737,512` | `e91c8b3a2f58ac1e0d48e315ecdac31be0952e95c1f7121b1e8e016a400f2fc8` | **NEU** |
| `game_icon.png` | `2,801,322` | `93ec833758660dd179ed44a0e557dcf95e6186989ceeb4069e235ace6b4422f0` | Bestand |
| `game_logo.png` | `2,655,755` | `edd900f8181cd62786f102352f220eefca27367ecc0af056f6f0e4ef0a2e41a8` | Bestand |
| `preview_biomes_bases.png` | `2,887,016` | `16d40132e34c400f951df85eedbf60838a90bdfa5b597bba83e93384345b316b` | Bestand |
| `preview_nexus_lobby.png` | `2,946,321` | `68511db2eaf348e4ea715d68333e30e799c5f199c30487844bccab9ad1f7c449` | Bestand |
| `thumbnail_1_heist.png` | `2,494,883` | `fdf8a243c4f648777836a34dc43a10a76a61ec9ac872432b330e1c02d9b4a94a` | Bestand |
| `thumbnail_2_creatures.png` | `2,950,732` | `d78af6a20dc64cda4a521d9efc0e52e39ef421edd1e3f8970577d0b393ada74d` | Bestand |
| `thumbnail_3_boss_meteor.png` | `2,903,533` | `e190de7f757c6ef785cce171378fe96eaa64a494839e4b992a8206f7b398e031` | Bestand |
| `thumbnail_4_worlds.png` | `3,066,279` | `9eb2433d602f30974d5583b0354b3e89db2fce7fcf8fa958807125ee765bd401` | Bestand *(> 3 MB raw!)* |
| `thumbnail_5_boss.png` | `2,784,609` | `e6136def88894f3a231694580ecf2af3cc2f5416eace92e3b13481e7b12ae8db` | Bestand |
| `thumbnail_6_crafting.png` | **`2,834,236`** | `9f7df72464d64aed1e7f93f4f49f61770dcf35611f2b52f7ba365488617d6e04` | Bestand *(Typo korrigiert)* |
| `thumbnail_7_clans.png` | `2,755,971` | `f8d6f44b89e966463197e37bbaae130c46caf1557a2fa5feedcbf328b13a3912` | Bestand |
| `thumbnail_8_ocean_sky.png` | `2,942,149` | `bde7136c14947f28af6af87034b93a5fa8d4070a8e4af960eea93819f317bcb3` | Bestand |
| `thumbnail_9_cyber_lunar.png` | `2,994,550` | `02a1ca4466bc1cdf46df7beacb6688ef76c023d6f39762ff6bfb41a30194f6a7` | Bestand |
| `thumbnail_10_pvp_arena.png` | `2,759,109` | `452d92a5e5c211069d08f7e5eeb2fe4d3aa7bf15698a5d069d4de822bd6a88a8` | Bestand |

---

## 4. 36 Originale WAV-Audio-Dateien (`assets/audio/`, alle `AssetId = nil`)

*Erzeugt mit `python3 scripts/generate-audio.py` (vollständige JSON-Metadaten in `assets/audio/MANIFEST.json`). Alle 24 bestehenden Dateien bleiben erhalten + **12 neue `v2.3.0-rc1` Dateien**:*

- **24 bestehende WAVs:** `ui_click`, `ui_error`, `ui_tab`, `pickup_creature`, `deposit_creature`, `collect_energy`, `rare_spawn`, `upgrade_success`, `fusion_evolve`, `shield_activate`, `raid_alarm`, `meteor_impact`, `prestige_ascend`, `ambient_nexus`, `craft_success`, `clan_fanfare`, `portal_whoosh`, `weather_shift`, `boss_phase`, `pvp_duel`, `tutorial_open`, `tutorial_step`, `tutorial_complete`, `milestone_claim`.
- **12 NEUE `v2.3.0-rc1` WAVs:**
  - *Biome Ambience (`Environment`-Kanal):* `ambient_solar_spire.wav`, `ambient_cryo_vault.wav`, `ambient_verdant_dome.wav`, `ambient_void_caldera.wav`
  - *Creature Feedback (`SFX`-Kanal):* `creature_happy.wav`, `creature_eat.wav`, `creature_sleep.wav`, `creature_surprise.wav`
  - *Cinematic Fanfares (`SFX`/`UI`-Kanal):* `rare_discovery_fanfare.wav`, `evolution_cinematic.wav`, `base_tier_upgrade.wav`, `event_victory_fanfare.wav`

---

## 5. Wiederverwendbare Asset-Produktions-Pipeline

1. **Audio:** Neue Töne in `scripts/generate-audio.py` ergänzen → `python3 scripts/generate-audio.py` → Eintrag mit `AssetId = nil` in `AudioConfig.luau` → später Bulk-Import in Roblox Studio.
2. **Prozedurale 3D-Landmarks:** Neue Strukturen in `WorldLandmarkBuilder.luau` über `stackBox()` (exaktes `bottomY`, `>= 0.25` Studs Stufenhöhe, kein `Neon`/`ForceField`/`Glass`) hinzufügen → `bash scripts/run-tests.sh` prüft automatisch per 3D-SAT-OBB-Solver auf `0` Überlappungen!
3. **Optionale künftige Blender-`MeshPart`s (auf Desktop des Creators):** Modellieren in Blender (kostenlos, GPL) → Export `.fbx`/`.glb` (OpenGL tangent-space Normal Maps, max. `1024×1024` PBR-Karten von Poly Haven/ambientCG CC0) → Import über Roblox Studio *3D Importer*.
4. **Roblox-Ready Branding:** `convert src.png -resize 1920x1080^ -gravity center -extent 1920x1080 -quality 88 out.jpg` (und `512x512` PNG für Icons/Badges).

---

## 6. Phase-9-Marketing- & Marken-Assets (`v2.5.0-rc1`, `2026-12-05` — Promotional Concept Art!)

> ⚠️ **Ehrliches Label:** Alle Dateien unter `assets/marketing/concepts_v25/` (7 JPGs, `1.4 MB`) und `assets/marketing/roblox_ready_v25/` (11 Exporte, `3.0 MB`) sind **generierte originale Promotional Concept Artworks — KEINE In-Game-Screenshots aus Roblox Studio**. Alle Roblox/Social-Exporte liegen weit unter dem `3 MB` Home-Testing-Limit (`< 435 KB`).

| Datei (`assets/marketing/roblox_ready_v25/`) | Auflösung | Bytes | SHA-256 |
|---|---|---:|---|
| `game_icon_v25_512x512.png` | `512x512` | `434809` | `4dd3d65bf6129af7f739852fa84fcd166ad44b1b22165d01d58b8b5d356680f4` |
| `icon_readability_150x150.png` | `150x150` | `48158` | `d03df4da672f17ba839a818170fcdd2ee9edd9363ae91f78dead418fe876e3c8` |
| `social_avatar_1080x1080.jpg` | `1080x1080` | `255370` | `307aaea769f6b5a4e325083d6ce3bec06494d84f050892eceb1947f402000990` |
| `thumb_1_legendary_discovery_1920x1080.jpg` | `1920x1080` | `297172` | `d19dccfc98a34ea1b6c49e95441cf162ef80ef74587c1625858a65d90211a2f9` |
| `thumb_2_epic_base_defense_1920x1080.jpg` | `1920x1080` | `326299` | `53f5005da968ab08b62f6f377ecab295ec4aca36713df0b3d5cb73ee76850c7f` |
| `thumb_3_rare_evolution_1920x1080.jpg` | `1920x1080` | `286709` | `8ebd21a63c64b9cf91be60aecabd17c7f413eb04a362638bd2cb2fbba37bba89` |
| `thumb_4_multiplayer_collection_1920x1080.jpg` | `1920x1080` | `373524` | `d8e89bde0454940764ceffbb8e8a07aa45d0d70cba6f5461fec8dc08527a5074` |
| `thumb_5_massive_rift_event_1920x1080.jpg` | `1920x1080` | `329635` | `372dcc57b0956aeddb7f68e4898f762be543389c74ebb4109dcbffca8a96385c` |
| `thumb_6_ultimate_base_progression_1920x1080.jpg` | `1920x1080` | `221337` | `c4b7a10b670c9644dbab3eb2ea7794dc184fa1e0958eaa6e9ad52119a89bfbc5` |
| `update_announcement_banner_1920x1080.jpg` | `1920x1080` | `309034` | `702f0dd8fa01a29d3cfd5cfa523f7cf0d94ff8278e32a4e61b626b0fe08fc856` |
| `vertical_9x16_template_1080x1920.jpg` | `1080x1920` | `215056` | `95a443d5c286f9534bbc8b24ccb0f2ac0357efecd977427e4617bd6fa15b2602` |

---

## `v3.0.0-rc3.1` — First 10 Flagship Stylized Creature 3D Exports (`assets/3d_kit/creatures/`, CC0-1.0 / First-Party)

> **Ehrlicher Status:** Alle 10 Spezies sind **sofort als prozedurale mehrteilige Luau-Modelle in `releases/StealAndSurvive2027.rbxlx` integriert** (`Status: Integrated in .rbxlx — Studio Verification Pending`). Die zugehörigen `.glb`+`.obj`+`.mtl`-Meshes sind **exportiert und bereit für optionalen `Home -> Import 3D`-Import in Roblox Studio** (`Status: Exported — Pending Owner Studio Import`; keine gefälschten `rbxassetid://`-IDs!).
> **Offline-Kontaktbogen (KEIN Studio-Screenshot!):** `assets/3d_kit/previews/flagship_10_creatures_overview.png` · **Gesamt:** `24,700` Tris, `12,970` Verts.

| # | Spezies-ID | Name | Rarity | Biome | Tris | GLB Bytes | Status (GLB) | Status (Luau `.rbxlx`) |
|---:|---|---|---|---|---:|---:|---|---|
| 1 | `volt_pup` | Voltpup | Common | Nexus | 2,664 | `55376` | `Exported` (Pending Studio Import) | `Integrated` (Pending Studio Check) |
| 2 | `moss_hopper` | Mosshopper | Common | VerdantDome | 2,952 | `61104` | `Exported` (Pending Studio Import) | `Integrated` (Pending Studio Check) |
| 3 | `pebble_core` | Pebblecore | Common | SolarSpire | 1,596 | `33660` | `Exported` (Pending Studio Import) | `Integrated` (Pending Studio Check) |
| 4 | `glow_fin` | Glowfin | Uncommon | CryoVault | 2,160 | `44956` | `Exported` (Pending Studio Import) | `Integrated` (Pending Studio Check) |
| 5 | `spark_owl` | Sparkowl | Uncommon | Nexus | 1,950 | `40776` | `Exported` (Pending Studio Import) | `Integrated` (Pending Studio Check) |
| 6 | `frost_mite` | Frostmite | Uncommon | CryoVault | 1,860 | `39064` | `Exported` (Pending Studio Import) | `Integrated` (Pending Studio Check) |
| 7 | `amber_lynx` | Amberlynx | Rare | SolarSpire | 3,056 | `63344` | `Exported` (Pending Studio Import) | `Integrated` (Pending Studio Check) |
| 8 | `vine_drake` | Vinedrake | Rare | VerdantDome | 2,616 | `54320` | `Exported` (Pending Studio Import) | `Integrated` (Pending Studio Check) |
| 9 | `prism_jelly` | Prismjelly | Rare | CryoVault | 2,520 | `52436` | `Exported` (Pending Studio Import) | `Integrated` (Pending Studio Check) |
| 10 | `prism_fox` | Prismfox | Epic | CryoVault | 3,326 | `68952` | `Exported` (Pending Studio Import) | `Integrated` (Pending Studio Check) |

---

## `v3.0.0-rc5` — Alle 100 optimierten Kreaturen-`.glb` (`assets/3d_kit/creatures/`)

- Vollständiges per-Spezies-Manifest inkl. SHA-256, Dreieckszahl & eindeutiger Identitäts-Rezepte: **`assets/3d_kit/creatures-100-manifest.json`** (`100 / 100` einzigartig, `89,416` Tris gesamt, Ø `894.2` Tris/Kreatur, `1.90 MB` roh, Lizenz: `CC0-1.0 / First-Party Original`).
- Separates Split-Archiv für einfachen Roblox-Studio-Import: **`releases/StealAndSurvive2027-Creatures100-GLB.zip`** (`1.03 MB`).
- Offline `10×10`-Kontaktbogen *(KEIN Studio-Screenshot!)*: **`assets/3d_kit/previews/all_100_creatures_catalog.png`**.
- Detaillierter Integrations- & Lizenzbericht: **`ASSET-INTEGRATION-REPORT.md`**.
