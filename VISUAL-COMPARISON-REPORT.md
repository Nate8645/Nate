# VISUAL COMPARISON REPORT — `RC2` vs `RC3` vs `RC3.1` vs `RC5`

**Stand:** `2026-12-04` · **Projekt:** *STEAL & SURVIVE 2027* (`Nate8645/Nate`)

> ⚠️ **Ehrlichkeitshinweis (Section 15 / 10):** Echte In-Engine-Roblox-Studio-Screenshots liegen in dieser Linux-Sandbox **nicht** vor (Roblox Studio ist hier nicht ausführbar). Alle AI-/Marketing-Konzeptbilder unter `assets/marketing/` werden ausdrücklich **NICHT** als Beweis für implementierte Spielgrafik verwendet. Die folgende Tabelle vergleicht **ausschliesslich real im Code, in der Luau-`0.748`-VM und in exportierten 3D-Dateien gemessene Fakten**. Die reale visuelle Beurteilung steht auf **`PENDING OWNER VERIFICATION`**.

---

## 1. Direkter Vergleich der Generationen

| Bereich | `v3.0.0-rc2` *(Ausgangsbasis)* | `v3.0.0-rc3` *(Welt-Umbau)* | `v3.0.0-rc3.1` *(Prototyp)* | **`v3.0.0-rc5` *(RC4 + RC5 Final Polish)*** |
|---|---|---|---|---|
| **Insel-Boden & Palette** | Dunkelblaues `SmoothPlastic` (`28,36,56`) | Sonniges `Grass` (`92,178,92`) + `Cobblestone`/`Marble`/`Limestone` + 4 Biome-PBR-Böden | Erhalten | **Erhalten & harmonisiert über alle 5 Welten** |
| **Umgebendes Terrain & Himmel** | Keine `Terrain`-Inselumgebung | `92` native `Terrain`-Ops (Türkis-Ozean, Strände, 4 Gebirge) + `Clouds` | Erhalten | **Erhalten (`92` Ops + `SS27_SkyClouds`)** |
| **Sichtbare World-Parts** | `793` | `2,649` (`+1,856`) | `2,649` | **`2,795` (`+2,002` in `WorldVisualRebuild_v3`, +252 % vs. RC2!)** |
| **Gebäude & 5-Welten-Landmarks** | Basis-Landmarks (`WorldLandmarks_v23`) | `+3` Satteldach-Gebäude (*Nursery, Guild Hall, Café*), `69` Bäume/Pilze, `6` Teiche, `5` Brücken | Erhalten | **`+5` Hero-Landmarks** (*Nexus Windmill, Solar Sun-Pyramid, Cryo Alpine Lodge + Snowman, Verdant Druid Treehouse, Void Astral Observatory*), **`+5` Hidden Nooks** (*Wishing Well, Bazaar, Frost Shrine, Fairy Ring, Runic Circle*), **`75` Bäume/Pilze** |
| **Animierte Umwelt-Objekte** | Nur statisch (`DEFAULT_PULSING_NEON=false`) | Statisch | Statisch | **`5` nicht-Neon `SS27_AnimatedEnvProp`** (*Windmühlen-Flügel, Sonnen-Scheibe, Eis-Prisma, Astrolabium*), distance-culled & `LOW`-throttled |
| **8 Spieler-Basen** | Dunkle `SmoothPlastic`/halbtransparente Wände, `OwnerSign` mit `Glass` | Helle *Sunlit Sanctuary*-Farben & `Limestone`-Pad | `VillaPrototype_rc3.1`: `Marble`, solide `Plaster`-Wände, `WedgePart`-Torhaus, Laternen, Bänke, Pflanzkübel; `Glass`-Bug behoben | **`VillaPremium_rc5`: `+8` eigene heraldische Plot-Banner-Farben, `VaultPediment` + `VaultCrownOrb`, `VillaSideTable`/`TableLamp`, `TrophyGalleryShelf`** |
| **100 Kreaturen (In-Engine Luau)** | Basis-Rigs + einfache `Neon`-Punktaugen | Unverändert | Mehrschichtige Tageslicht-Cartoon-Augen + **10** Flaggschiff-Redesigns | **ALL `100 / 100` einzigartige morphologische Identitäten** (`10` Flaggschiff + `90` Individual, `10` Eye-Moods, `8×8×8` Headgear/Collar/Back-Familien, `Divine+` Star-Gems, **0 Duplikat-Rezepte**) |
| **Exportierte 3D-Meshes (`.glb`)** | `0` | `24` Welt-Assets (`9,282` Tris) + `20` PBR-PNGs | `+10` Flaggschiff-Kreaturen | **`124` originale `.glb`-Meshes** (`24` Welt + **`100` optimierte Kreaturen**, `89,416` Tris, Ø `894.2`/Kreatur, **`1.03 MB` Split-ZIP**) |
| **Kamera & Avatar-Präsenz** | Roblox-Default (`FOV 70`, Zoom bis `128–400` Studs → Avatar winzig) | Unverändert | `FOV = 62`, Zoom `7..38`, `CameraOffset Y = 0.75`, R6/R15 unverzerrt | **Erhalten (freie Spieler-Steuerung `CameraType.Custom`)** |
| **HUD, 12 Menüs & Floating-Text** | Standard-Glass-Bar, `BillboardGui` bis `175` Studs, grosser Tutorial-Pfeil | Neues `Theme.luau` | Pill-Chip-Topbar, `TopSheen`/`BtnGloss`, `BillboardGui <= 68` Studs, ~40 % schlankerer Pfeil | **Alle 12 Modal-Menüs poliert** (`ModalBackdrop` Scrim, Gradient-Header, `HeaderAccentBar`, `UIScale` Spring-Pop-In, `320×280..800×590` responsive) |
| **Loading & Cinematic Discovery** | Kein branded Splash, schlichte Toasts | Unverändert | Unverändert | **Fast Branded Loading Splash** (`NoArtificialDelay=true`), **Discovery/Evolution/Fusion/Milestone-Cards**, **floating `+⚡`-Reward-Popups** |
| **Flüssige Bewegung (`RC2`)** | `RenderStepped` + `BulkMoveTo` | Erhalten | Erhalten (`3.028 ms/f` VM) | **Erhalten (`~2.87 ms/f` offline Luau-VM für 40 Kreaturen × 60 Frames)** |
| **3D-Overlaps / Z-Fight / Banned Mats** | `0` Overlaps *(OwnerSign noch `Glass`)* | `0` Overlaps | `0` Overlaps, `0` `Neon`/`ForceField`/`Glass` | **`0` Overlaps, `0` Coplanar Faces, `0` `Neon`/`ForceField`/`Glass`** |
| **Echte Studio-Verifikation** | `PENDING` *(last verified: `final-rc`)* | `PENDING` | `PENDING` *(Owner waived für RC5)* | **`PENDING OWNER VERIFICATION`** |

---

## 2. Offline-Referenz-Renderings *(KEINE Roblox-Studio-Screenshots!)*

- `assets/3d_kit/previews/world_map_topdown_render.png` — True-Color Top-Down-Projektion aller **`2,795` realen World-Parts** + `Terrain`-Regionen (`v3.0.0-rc5`).
- `assets/3d_kit/previews/all_100_creatures_catalog.png` — `10 × 10` Z-sortierter Software-Kontaktbogen aller **`100` optimierten `.glb`-Kreaturen** (`89,416` Tris).
- `assets/3d_kit/previews/flagship_10_creatures_overview.png` — Nahansicht-Kontaktbogen der ersten 10 Flaggschiff-Spezies.
- `assets/3d_kit/previews/modular_kit_overview.png` & `pbr_materials_sheet.png` — 24 Welt-Kit-Meshes & 20 nahtlose `256×256` PBR-Maps.
