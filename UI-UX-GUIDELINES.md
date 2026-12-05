# UI / UX GUIDELINES — STEAL & SURVIVE 2027 (`v2.3.0-rc1`)

**Design System Modules:** `src/ui/Theme.luau` · `src/ui/Components.luau`  
**Core Controllers:** `HudController.luau` · `PanelsController.luau` (12 registered panels) · `TutorialController.luau` · `CameraController.luau` · `SoundController.luau` · `DevDiagnosticsController.luau` (`F8` standalone, creator/Studio-gated).

---

## 1. Visual Hierarchy & Layout Rules

1. **Zero Clutter:** During active exploration, the center of the screen remains completely clear. Compact status chips sit along the screen edges; modal panels are capped at **`MaxModalCoverage = 0.84`** so players never feel trapped on small screens.
2. **Cohesive Design Tokens (`Theme.luau`):**
   - **Spacing Scale:** `XS = 4`, `SM = 8`, `MD = 12`, `LG = 18`, `XL = 24` px.
   - **Typography Scale:** `Caption = 12`, `Body = 14`, `Subtitle = 16`, `Title = 22`, `Hero = 30` px.
   - **Corner Radii:** `Small = 8`, `Medium = 14`, `Large = 20`, `Pill = full`.
   - **Biome Accent Swatches:** Dedicated `Theme.BiomeColors` matching `ArtPalette.luau`.
3. **Mobile-First Touch Targets:** Every interactive button respects **`MinTouchSize = 48` px** (`Components.luau` also applies automatic viewport `UIScale`: `0.78×` on `<= 420` px phones, `0.88×` on `<= 640` px, `1.0×` standard, `1.15×` on `>= 2200` px wide monitors).
4. **12-Panel Architecture Preserved:** `PanelsController.GetRegisteredPanels()` retains its exact **12** core panels (`Base`, `Inventory`, `Codex`, `Fusion`, `Crafting`, `Clans`, `Worlds`, `PvP`, `Quests`, `Shop`, `Accessibility`, `Settings`).

---

## 2. New `v2.3.0-rc1` UI Components & Comfort Controls

- **Evolution Before-and-After Card (`Components.CreateEvolutionCompareCard`):** Shows `EVOLUTION: <Species>`, `Stage Mk.X >>> Stage Mk.Y`, and exact income jump (`+before/s -> +after/s`) with a crisp rarity-colored border — fully readable with zero flashing when `ReducedMotion` is enabled.
- **3-Tier Graphics Profile Selector (`Components.CreateGraphicsProfileStrip`):** Instant one-tap `LOW` / `MEDIUM` / `HIGH` pill strip meeting the `48 px` minimum touch height.
- **4-Channel Audio Mixer (`SoundController.SetChannelVolumes`):** Independent `0–100%` control over **Music**, **Effects (`SFX`)**, **Interface (`UI`)**, and **Environment (Biome Ambience)**.
- **Comfort-First Optional Camera (`CameraController.luau`):**
  - Supports `InspectCreature`, `PlayEvolutionShowcase`, `ShowcaseBase`, `PlayOptionalIntro`, and `PlayVictoryPresentation`.
  - **NEVER permanently steals player control** — always restores `Enum.CameraType.Custom` on completion, user cancellation (`CancelTransition()`), or safety timeout (`<= 4.0 s`).
  - **Disabled cleanly when `ReducedMotion = true`**.
- **Accessibility & Localization:** 12 locales (incl. German & Arabic RTL), text subtitles toggle, colorblind/high-contrast modes, manual UI scale slider, and zero continuous flashing/screen shake by default.

---

## 3. First-5-Minutes Player Experience Blueprint (`TutorialData.FirstFiveMinutes`)

| Time Window | Player Sees & Does | Retention / Delight Goal |
|---|---|---|
| **0–10 sec** | Spawns safely on Grand Nexus Plaza facing the Rift monument & clear horizon landmarks; sees non-blocking goal banner | Immediate orientation — zero text walls |
| **10–30 sec** | Follows glowing 3D guide arrow straight to first wild creature; presses **`[E]` / tap** to pick up | First tactile reward inside 30 seconds |
| **30–60 sec** | Walks/dashes into assigned HQ base, deposits creature, sees first passive Energy tick & floating gain | Core loop understood *by playing* |
| **Min 2–3** | Purchases first upgrade (`Vault` / `Speed` / `Shield`) & catches 2nd–3rd creature (first fusion teaser) | Sense of escalating power & base identity |
| **Min 4–5** | Explores all 4 visually distinct biomes, Market District, Evolution Lab, secret sky-bridge relics & optional party bonus | World wonder & long-term motivation |

- **6 Tutorial Chapters preserved** (`OnboardingStep 1..6`, sequential anti-duplicate reward validation).
- **Permanent Tutorial Button + `[H]` Hotkey preserved** — always accessible, skippable, and replayable **without duplicate reward exploits**.

---

## 4. Ethical Retention & Monetization UX Rules

- Zero fake timers, zero aggressive full-screen popups on spawn, zero paid random crates/lootboxes, zero pay-to-win PvP advantages, zero automatic social-media posting, and explicit purchase confirmation dialogs for every optional Shop item.
