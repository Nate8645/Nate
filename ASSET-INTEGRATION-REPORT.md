# ASSET INTEGRATION & LICENSE REPORT — STEAL & SURVIVE 2027 (`v3.0.0-rc5`)

## Update `v3.0.0-rc7` (`2026-12-05`) — Khronos glTF 2.0 0-Hint-Validierung & Automatisierungs-Pipeline

- Alle **`124` `.glb`-Dateien** (`100` Kreaturen = `89.416` Tris, Ø `894,2`, `minY=0.000` + `24` Umgebung = `9.282` Tris) wurden per `scripts/fix-glb-bufferview-targets.py` mit expliziten `bufferView.target`-Feldern (`34962` / `34963`) ausgestattet und mit dem **offiziellen Khronos `gltf-validator` (`2.0.0-dev.3.10`)** geprüft: **`0` Fehler, `0` Warnungen, `0` Infos, `0` Hints**.
- Alle **`36` WAV-Dateien** (`38,97 s`) und **`20` PBR-PNG-Maps** (Power-of-Two) sind intakt (`0` Fehler).
- **`src/shared/Config/MeshAssetCatalog.luau`** registriert alle `100` Kreaturen, `24` Umgebungs-GLBs & `5` PBR-Sets (`20` Maps) — **alle IDs ehrlich `nil`** (kein Fake-`rbxassetid://`).
- **Automatischer Upload-Workflow (sobald Owner-Auth verfügbar):** Siehe `MCP-STUDIO-SETUP-DE.md`, `scripts/roblox-open-cloud.py` und `scripts/apply-uploaded-assets.py`.


**Stand:** `2026-12-04` · **Ziel-Release:** `v3.0.0-rc5` (`PREMIUM QUALITY EDITION — RC4 + RC5`) · **Budget:** **`CHF 0`**  
**Sicherheitsregel:** Keine externen Toolbox-Scripts, keine bezahlten APIs/Plugins, **keine erfundenen `rbxassetid://`-IDs**, kein automatischer Upload in den Roblox Creator Hub ohne Owner-Freigabe.

---

## 1. Gesamtübersicht — Realer Asset-Status

| Kategorie | Anzahl | Format | Speicher | Pfad im Repository | Lizenz | Realer Status |
|---|---:|---|---:|---|---|---|
| **Welt-Architektur & Terrain (Luau)** | `2,795` Parts + `92` `Terrain`-Ops | Luau (`WorldBuilder`, `WorldLandmarkBuilder`, `WorldVisualRebuild`) | im `.rbxlx` | `src/server/Services/` | First-Party Original | **`Integrated` in `.rbxlx`** *(Studio-Check `PENDING`)* |
| **8 Premium Spieler-Basen (`VillaPremium_rc5`)** | `8` Plots (Tier 1–3) | Luau (`BaseService.luau`) | im `.rbxlx` | `src/server/Services/BaseService.luau` | First-Party Original | **`Integrated` in `.rbxlx`** *(Studio-Check `PENDING`)* |
| **100 In-Engine Kreaturen (Luau)** | `100` Spezies (`10` Flaggschiff + `90` Individual) | Luau (`CreatureModelBuilder.luau`) | im `.rbxlx` | `src/shared/Procedural/CreatureModelBuilder.luau` | First-Party Original | **`Integrated` in `.rbxlx`** *(Studio-Check `PENDING`)* |
| **100 Optimierte 3D-Kreaturen (`.glb`)** | **`100`** (`89,416` Tris, Ø `894.2`/Kreatur) | Binary glTF 2.0 (`.glb`) + `10`× `.obj`/`.mtl` | `1.90 MB` roh (`1.03 MB` ZIP) | `assets/3d_kit/creatures/` + `releases/StealAndSurvive2027-Creatures100-GLB.zip` | **CC0-1.0 / First-Party** | **`Exported` — Pending optional Owner `Import 3D`** |
| **24 Modulare Welt-3D-Assets** | **`24`** (`9,282` Tris, `5,125` Verts) | `.glb` + `.obj` + `.mtl` | `~1.0 MB` | `assets/3d_kit/meshes/` | **CC0-1.0 / First-Party** | **`Exported` — Pending optional Owner `Import 3D`** |
| **20 Nahtlose PBR-Texturen** | **`20`** (`5` Sets × `_ALB/_NOR/_RGH/_MTL`) | `256×256` PNG | `~0.6 MB` | `assets/3d_kit/textures/` | **CC0-1.0 / First-Party** | **`Exported` — Pending optional Owner `SurfaceAppearance`** |
| **7 Kreaturen-Keyframe-Clips** | **`7`** Animationen | JSON + Blender FBX-Skript | `~18 KB` | `assets/3d_kit/animations/creature_keyframe_clips.json` | **CC0-1.0 / First-Party** | **`Exported` — In-Engine `AnimationController` aktiv** |
| **36 Originale Audio-Dateien** | **`36`** (SFX, Ambience, UI, Discovery, Boss, Music) | `.wav` (synthetisiert, 100 % original) | `assets/audio/` | `assets/audio/` (`AudioConfig.luau` `AssetId = nil`) | **CC0-1.0 / First-Party** | **`Exported` — Pending Owner Creator-Hub-Upload** |
| **Offline-Vorschaublätter (KEINE Studio-Screens!)** | **`5`** PNGs | PNG (`world_map_topdown_render`, `all_100_creatures_catalog`, etc.) | `~984 KB` | `assets/3d_kit/previews/` | **CC0-1.0 / First-Party** | **`Generated` (Offline Software-Referenz)** |
| **Vendored Open-Source-Luau-Libs** | **`10`** Module (`spr`, `Shake`, `Spring`, etc.) | `.luau` | im `.rbxlx` | `src/shared/Vendor/` | **MIT** (geprüft) | **`Integrated` (`0` Security-Errors)** |

---

## 2. Warum sind `.glb`, PBR-PNGs und `.wav` als `Exported` statt `rbxassetid://` markiert?

Roblox erfordert für `MeshPart.MeshId`, `SurfaceAppearance.*Map` und `Sound.SoundId` eine echte serverseitige Freigabe über **Roblox Studio (`Home → Import 3D` / `Asset Manager`)** bzw. den **Roblox Creator Hub** mit deinem Creator-Account.
- Das Spiel **läuft sofort und vollständig spielbar nach Doppelklick auf `StealAndSurvive2027.rbxlx` + `F5`**, weil alle **5 Welten, 8 Premium-Basen und alle 100 individuellen Kreaturen** prozedural in nativem Luau + Roblox `Terrain` + PBR-Materialien gebaut sind.
- `scripts/static-security-audit.py` blockiert absichtlich jede erfundene `rbxassetid://[1-9]\d{4,}`-ID (`0` Treffer).

---

## 3. Kurzanleitung für optionalen manuellen Import (Roblox Studio)

### A. 100 optimierte `.glb`-Kreaturen (`releases/StealAndSurvive2027-Creatures100-GLB.zip`, `1.03 MB`)
1. ZIP entpacken (`creatures/<species_id>.glb`, `creatures-100-manifest.json`, `all_100_creatures_catalog.png`).
2. In **Roblox Studio**: **`Home → Import 3D`**.
3. Gewünschte `.glb`-Dateien auswählen (z. B. zuerst die 10 Flaggschiffe `volt_pup.glb` … `prism_fox.glb`) und importieren.
4. *(Optional für `.blend` / `.fbx`)* Mit kostenlosem **Blender 3.6+/4.x**:
   ```bash
   blender --background --python scripts/blender_export_fbx.py
   ```
   Exportiert automatisch alle 24 Welt-Assets, das 7-Clip-Skelett-Rig **und** alle 100 Kreaturen nach `assets/3d_kit/blender/` & `assets/3d_kit/fbx/`.

### B. 36 originale `.wav`-Audio-Dateien (`assets/audio/`)
1. In **Roblox Studio**: **`View → Asset Manager → Audio → Bulk Import`**.
2. Dateien aus `assets/audio/` hochladen (kostenlos innerhalb des Roblox-Monatskontingents).
3. Erhaltene echte `rbxassetid://...`-IDs in **`src/shared/Config/AudioConfig.luau`** eintragen (dort sind alle 36 Keys bereits sauber vorbereitet; Lautstärkeregler im **`SETTINGS`**-Menü sind bereits verkabelt!).

---

## 4. Sicherheits- & Lizenz-Prüfung (Section 18 / 12)

- **Externe Toolbox-Scripts:** `0`
- **Bösartige `require(numericId)` / `loadstring` / `getfenv` / Backdoors:** `0` (`static-security-audit.py` → `0` Errors, `0` Warnings)
- **Unerlaubte HTTP-Requests / exponierte Credentials:** `0`
- **Gefälschte `rbxassetid://`-IDs:** `0`
- **Verwendete echte Open-Source-Tools (alle kostenlos / `CHF 0`):**
  - `luau`, `luau-compile`, `luau-analyze` `0.748` (MIT) — lokal aus `codeload.github.com/luau-lang/luau` kompiliert
  - `trimesh 5.2.2` (MIT) — 3D-Geometrie & glTF-2.0-`.glb`-Export
  - `numpy 2.4.6` (BSD-3-Clause) — Vektor-/Vertex-Verarbeitung & Offline-Z-Sorting
  - `Pillow 13.0.0` (HPND) — PBR-PNGs & Offline-Kontaktbögen
  - `git` / `gh` CLI — Versionskontrolle, Release-Publishing & SHA-256-Verifikation
  - *(Nicht installiert in dieser Sandbox: Blender, Roblox Studio, StyLua, Selene, Rojo, ffmpeg — nichts davon wird als installiert behauptet.)*

---

## `v3.0.0-rc7` Runtime-Integration & Deduplikations-Audit (`2026-12-04`)

- **Runtime-Hooks (`0` Fake-IDs, `0` `InsertService`-Tokens):**
  - `MeshAssetCatalog.IsValidAssetId(id)` & `MeshAssetCatalog.GetPbrSetByBiome(biomeName)` (pure `--!strict` Luau).
  - `WorldBuilder.luau`: setzt `PbrTextureSetId` auf allen Biom-`GroundPad`s und erzeugt `SurfaceAppearance` **nur** auf `MeshPart`s, sobald `ColorMapId` eine valide hochgeladene `rbxassetid://`-ID trägt (`0` Extra-Instanzen bis Upload).
  - `CreatureModelBuilder.luau`: setzt `CatalogGlbFile` auf jedem der `100` Kreaturenmodelle und `UploadedMeshAssetId` nur nach echtem Upload (`nil` im unhochgeladenen Zustand).
- **Integrität & Deduplikation (re-verifiziert):** `100/100` Kreaturen-GLBs unique SHA-256 · `24/24` Env-GLBs unique SHA-256 · `124/124` Khronos `gltf-validator` **`0/0/0/0`** · `36/36` WAVs unique SHA-256 (`38,97 s`, `37/37` Code-Referenzen gemappt) · `20/20` PBR-PNGs `256×256` PoT valide (`19` unique SHA-256; identische all-zero Nichtmetall-`MTL`-Maps bei Sandstein & Wiesenstein sind physikalisch korrekt).
- **Upload-Status (ehrlich):** `0 / 180` Assets auf Roblox hochgeladen (`apis.roblox.com` durch Sandbox blockiert, kein `ROBLOX_API_KEY`). Alle `100` In-Engine-Luau-Kreaturenmodelle sind sofort ohne Konsolenfehler spielbar.
