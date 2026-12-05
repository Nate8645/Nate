# GRAPHICS OPTIMIZATION — STEAL & SURVIVE 2027 (`v2.3.0-rc1`)

**Target Minimum Hardware:** AMD Athlon 3000G · NVIDIA GT 1030 · 8 GB RAM · Low-end Android / older phones & tablets.  
**Core Rule:** Smooth, crisp, flicker-free visuals on *every* tier without sacrificing game fairness or readability.

---

## 1. Three Graphics Profiles (`LOW` / `MEDIUM` / `HIGH`)

Defined centrally in `src/shared/Config/ArtPalette.luau` and applied across `AtmosphereController`, `AnimationController`, and `VisualEffectsController`:

| Setting | `LOW` (Performance / Mobile) | `MEDIUM` (Balanced Default) | `HIGH` (Premium PC) |
|---|---|---|---|
| `GlobalShadows` | `false` | `true` | `true` |
| Creature Animation Cull Distance | `105` studs | `165` studs | `235` studs |
| Near Full-Rate Anim Band | `<= 35–42%` | `<= 42%` | `<= 42–50%` |
| Particle Burst Max (`Rate = 0` one-shot) | **`12`** particles | **`28`** particles | **`48`** particles |
| Particle Rate Scale | `0.35×` | `0.75×` | `1.00×` |
| Detail Visibility Target | `120` studs | `210` studs | `360` studs |
| Default Bloom / SunRays / ColorCorrection | **OFF** | **OFF** | **OFF** *(stability default)* |
| Target Hardware | Athlon 3000G / GT 1030 / Low-End Android | Integrated GPU / Modern Mobile | Dedicated Gaming PC / Flagship |

### Adaptive Auto-Tuning + Manual Override
- `AtmosphereController.EvaluateAdaptiveProfile(avgFps)` samples real frame `dt` every 60 frames:
  - `avgFps < PERF_LOW_FPS_THRESHOLD` → drops automatically to `LOW`
  - `avgFps < PERF_HIGH_FPS_THRESHOLD` → settles on `MEDIUM`
  - `avgFps >= PERF_HIGH_FPS_THRESHOLD` → scales up to `HIGH`
- Players can set a **Manual Override** via `SetGraphicsProfile(profile, true)` (locks auto-switching until cleared with `ClearManualOverride()`).

---

## 2. Roblox Unified Lighting (2025–2026) Guidance

Official Roblox Unified Lighting replaces the deprecated `Lighting.Technology` property inside Roblox Studio with two non-scriptable properties:
- `LightingStyle`: `Soft` (ideal for bright stylized games like *STEAL & SURVIVE 2027*) vs. `Realistic`.
- `PrioritizeLightingQuality`: `Enabled` (equivalent to legacy `ShadowMap`) or `Disabled` (lowest GPU load, equivalent to legacy `Voxel`).

**Recommended Studio setting before publishing:** `LightingStyle = Soft`, `PrioritizeLightingQuality = Enabled` (with our `LOW` profile automatically setting `GlobalShadows = false` at runtime for weak GPUs!).

> *Note:* Our `.rbxlx` continues to declare `ClockTime = 14.0`, `Brightness = 2.0`, `ShadowMap`-compatible attributes so older and current Studio builds open cleanly with zero warnings.

---

## 3. Geometry, Shadow & Material Budgets

- **Zero Z-Fighting (`RC4-01..RC4-03`):** Every deck (`topY = 0.56..0.70`) sits cleanly above `MainIslandSlab` (`topY = 0.00`). Stacked trims sit on exact `bottomY = lower.topY` with `>= 0.25` stud heights (`>> 0.14` minimum).
- **Selective `CastShadow`:** Small trims, water planes, road markers, shrubs, floating debris, and creature `PointLight`s (`AuraLight.Shadows = false`) disable dynamic shadows to minimize shadow-map draw calls on GT 1030 & mobile GPUs.
- **No Unbounded Particle Loops:** All 11 named gameplay bursts in `VisualEffectsController.TriggerNamedEffect()` strictly use **`Rate = 0`** one-shot `:Emit(burst)` capped by the active profile budget, short lifetimes (`0.45–1.10 s`), and automatic holder cleanup (`task.delay`).
- **`CanTouch = false` / `CanQuery = CanCollide`:** Every static decorative part disables unnecessary physics touch callbacks.
- **`StreamingEnabled = false`:** Intentional for our compact `420 × 420` island so players always enjoy full horizon sightlines (Nexus → 4 Biomes → Elevated Cliffs) and instant zero-pop-in plot assignment.

---

## 4. Real Hardware Measurement Disclaimer

The Lua/Luau VM tests in this Linux environment verify **logic, culling math, OBB geometry, memory/tick latency, and particle budget clamping**, **NOT** actual GPU frame times (ms/frame), draw calls, or VRAM on an Athlon 3000G / GT 1030 / Android phone. Follow **`STUDIO-VISUAL-TEST-GUIDE-DE.md`** (Gate 10) using Roblox Studio's `MicroProfiler (Ctrl+F6)` and `Shift+F3` / `F9` Developer Console on real hardware before public launch.
