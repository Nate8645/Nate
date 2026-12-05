# PROJECT_MEMORY.md — STEAL & SURVIVE 2027 (`v3.0.0-rc5`)

## Latest Snapshot — `v3.0.0-rc6` (`2026-12-05` — FINAL AUTONOMOUS COMPLETION CANDIDATE)
- **Tests:** `1.246 / 1.246 PASS (0 FAILED)` · `StyLua 2.6.0 PASS (0 SKIP)` · `101` compiled · `15` strict analyzed · `75+10` security audit `0/0` · `85` `.rbxlx` scripts `0` XML errors · `124/124` `.glb` Khronos `gltf-validator` **`0/0/0/0`**.
- **Studio Status:** `studio_verified: false`, `public_launch_allowed: false`, `budget: CHF 0`.
- **New deliverables:** `src/shared/Config/MeshAssetCatalog.luau`, `scripts/fix-glb-bufferview-targets.py`, `scripts/studio-auto-qa.luau`, `scripts/roblox-open-cloud.py`, `scripts/apply-uploaded-assets.py`, `FINAL-ACCEPTANCE-REPORT.md` (`G01–G23`), `FINAL-MULTIPLAYER-REPORT.md`, `MCP-STUDIO-SETUP-DE.md`, 1-click `[F8] -> ▶ RUN AUTO-QA`.


> **Persistentes technisches Projektgedächtnis** für `Nate8645/Nate` · Branch: **`arena/b75b80b7-nate`** · Stand: **`2026-12-04`**  
> **Aktuelles Ziel:** **`v3.0.0-rc3.1` (`COMPLETE VISUAL PROTOTYPE`)** — Schließt die 3 offenen Prototyp-Säulen (`BaseService` Villa-Architektur, erste 10 Flaggschiff-Kreaturen + `.glb`/`.obj`-Exporte, Pill-Chip-HUD + Floating-Text-Entrümpelung) plus Komfort-Kamera-Framing (`FOV=62`, Zoom `7..38`, unverzerrter R6/R15-Avatar) ab. **Volle 5-Welten-/100-Kreaturen-Expansion (`v3.0.0-rc4`) bewusst pausiert bis zur echten Roblox-Studio-Freigabe (Section-2-Gate). Budget `CHF 0`, `auto_publish = false`, `persistent_24_7_daemon = false`.**

---

## 1. Vollständige Release-Historie (Phasen 1–10)

| Phase | Tag | Commit | VM-Tests | Echter Studio-Test? | Kerninhalt |
|---:|---|---|---:|:---:|---|
| 1 | `v0.9.0-rc1` | `59b5360` | Basis | — | Core-Spielbasis, Spawning, Carry-Home, Vault |
| 2 | `v1.0.0-rc2` | `befc0ac` | Basis | — | Core-Loop-Erweiterung, Upgrades, Shields |
| 3 | `v2.0.0-rc1` | `ba140e7` | 314 | — | 100 Kreaturen, Adaptive Cross-Server-Shards, Crafting, Clans, 12 Locales |
| 4 | **`v2.0.0-rc4`** | `232ee0dd` | 604 | **JA (verifiziert!)** | Zero-Z-Fighting, Client/Server-Boot OK, externes Plugin `5654704133` aus |
| 5 | `v2.1.0-rc1` | `735d7d43` | 622 | `PENDING` | 6-Kapitel-Tutorial (`[H]`, HUD-Button, Anti-Replay), 24 WAVs |
| 6 | `v2.2.0-rc1` | `5ea2a030` | 737 | `PENDING` | Multiplayer-Infra, Studio-isolierter DataStore, `ServerHealthService` (`[F8]`) |
| 7 | `v2.3.0-rc1` | `f5912208` | 852 | `PENDING` | AAA-Landmarks, 4 Biome, PvP-Stadion, 15-State-Anim, Camera, **36 WAVs** |
| 8 | `v2.4.0-rc1` | `84e61e09` | 979 | `PENDING` | **21** faire Produkte (`ID=0`), atomarer `HandleReceipt`-Rollback, VIP Lounge |
| 9 | `v2.5.0-rc1` | `675ad9ea` | 1,106 | `PENDING` | Highlights, Anti-Abuse-Invites, 2P/4P-Koop, 10 Live-Events, **13 Locales** (`+pl`) + CSV, 6 Konzept-Thumbnails |
| **10** | `v3.0.0-rc1` | `2402bde4` | 1,166 | `PENDING` | `LiveOps.MinClientVersion`-Fix, saubere Live-Shop-UI, 60-Rollen Studio-OS, 23 Gates |
| **Final** | `v3.0.0-final-rc` | `4f5fd208` | 1,171 | `8/8 PASS (Anim choppy)` | Kill-Switches, Highlight/Analytics Live-Wiring; Studio-Bugreport: Kreaturen-Bewegung ruckelig |
| **Hotfix** | `v3.0.0-rc2` | `3c1322b1` | 1,186 | `PENDING` | Creature Performance Hotfix: `RenderStepped`, `BulkMoveTo`, Zero 4-Hz-`PivotTo`, Artikulation, Frustum/GPU-LOD, `PERF [F8]` |
| **Visual** | **`v3.0.0-rc3`** | *HEAD* | **1,201** | **`PENDING RE-TEST`** | **Ultimate Visual Rebuild: Sunlit Rift-Fantasy 2027, `92` Terrain-Ops + `Clouds`, `+1,856` Parts (`2,649` gesamt), `24` `.glb`/`.obj` Meshes + `20` PBR-PNGs + Blender-Script** |

---

## 2. Unveränderliche Architektur- & Sicherheits-Invarianten

1. **Zero-Z-Fighting (RC4):** `StarterSafeZone` atomar entfernen; `>= 0.14` Studs vertikaler Abstand; `0` 3D-OBB-Overlaps; `ClockTime = 14.0`; `0` sichtbares `Neon`/`ForceField`/`Glass`; Default-OFF-Flags (`Bloom`, `DynamicWeather`, `CameraShake`, `PulsingNeon`, `LightingAnimations`).
2. **UI- & Remote-Verträge:** Exakt **`12`** registrierte Modal-Panels in `PanelsController` (`TutorialController` & `DevDiagnosticsController` standalone); **`55`** Keys in `Remotes.Names`; Server `Remotes.GetServerEvent(name)`, Client `Remotes.WaitForClientEvent(name, timeout)`.
3. **Daten-Sicherheit:** Studio schreibt **niemals** in Produktion (`StealAndSurvive2027_StudioDev_v1` ≠ `StealAndSurvive2027_PlayerData_v1`). Fehlgeschlagener Live-Load gibt `nil` zurück (**überschreibt niemals** bestehende Spielerdaten!). `DATA_SCHEMA_VERSION = 4`.
4. **Monetarisierung & Ethik:** `HAS_PAID_RANDOM_ITEMS == false` · alle **`21/21`** Produkt-IDs **`== 0`** (`TODO_CREATOR_HUB`) · alle **`24/24`** Kosmetiken `StatModifier == 0` · alle **`36/36`** WAVs `AssetId == nil` · `GrowthExperiments` (`7/7`) `EnabledInProduction == false` · `0` In-Game-Fremdlinks (Nov.-2026-Roblox-Regel!).
5. **Repo- & Budget-Grenzen:** Nur Branch `arena/b75b80b7-nate` (nie Force-Push); `.claude/`, `.claude-plugin/`, `ultra-enterprise-os/` **unberührt**; Budget **`CHF 0`**; **keine** unautorisierten Live-Releases, Social-Posts oder Zahlungen.

---

## 3. Verifizierte 2026-Roblox-Schlüsselregeln (Stand `2026-12-05`)

- **Free Tier (`16+` & Trusted Friends):** **0 Robux / CHF 0** (Account `>= 2d`, Age-Check, Frage 1 Content Ratings Questionnaire = *„No“* → `Content May Vary`).
- **All-Ages (`Roblox Kids` 5–8 & `Roblox Select` 9–15) — KOSTEN-ENTSCHEIDUNG:** Erfordert ID-Check/Facial-Est., 2FA, vollen Fragebogen, `100` Unique Plays (60d) **UND** entweder **2-Monats-Abo (Roblox Plus/Premium)** **oder** **erstattbare `1,000 Robux`-Gebühr** *(zurück nach 60d mit 25 engagierten Spielern ohne perm. Moderation)*. → **Stoppt bei `CHF 0` bis explizite Owner-Freigabe!**
- **Audio-Uploads:** **KOSTENLOS** (`100`/30 Tage unverified, `2,000`/30 Tage ID-verified — unsere `36` WAVs passen gratis hinein! Private by default → Universe-ID berechtigen!).
- **DevEx:** Min. `30,000` Earned Robux · Standard **`$0.0038/R$`** (`$114 USD`) · US 18+ **`$0.0054/R$`** (`$162 USD`, R15 Pflicht!) · W-8 für Schweiz · Spiel muss während DevEx-Review **public** bleiben.
- **Custom 16:9 Thumbnail:** Pflicht seit **19.10.2026** für Home-Empfehlungen (`1920×1080`, `< 3 MB`, `2–5` aktive Thumbnails für Personalization).

---

## 4. Wiederaufnahme in der nächsten Session

```bash
python3 scripts/studio-ops.py --status
python3 scripts/studio-ops.py --next-task
bash scripts/run-tests.sh
```
State-Dateien: `studio/task-queue.json`, `studio/checkpoints.json`, `studio/blockers.json`, `marketing/ops-state.json`.

### Phase 11–12 (`v3.0.0-rc3` → `v3.0.0-rc3.1` → `v3.0.0-rc5`)
- `v3.0.0-rc3` (`30045b7`, `1,201` PASS, `studio_verified: false`): Sunlit Rift-Fantasy Terrain, 2,649 Parts, 24 GLB/OBJ + 20 PBR PNGs.
- `v3.0.0-rc3.1` (`483896f`, `1,211` PASS, `studio_verified: false` — owner waived separate Studio test): Villa base, 10 flagship creatures + GLB, HUD pill-chips, comfort camera (`FOV=62`, zoom `7..38`).
- **`v3.0.0-rc5`** (`1,226` PASS, `studio_verified: false` — `PENDING OWNER VERIFICATION`): Combined RC4+RC5 — 5 hero world landmarks, 5 hidden nooks, 5 animated `SS27_AnimatedEnvProp` props (`2,795` world parts), ALL `100/100` unique creature identities + `100` optimized `.glb`s (`StealAndSurvive2027-Creatures100-GLB.zip` `1.03 MB`), `VillaPremium_rc5` (8 heraldic house colors), 12 polished modal panels, fast branded loading splash & cinematic discovery cards.
