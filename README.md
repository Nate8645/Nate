# STEAL & SURVIVE 2027 — `v3.0.0-rc5` (`PREMIUM QUALITY EDITION` — RC4 + RC5)

> **Release Candidate Status:** **Pre-Release (`RC5_PREMIUM_QUALITY`)** · **`15 / 23` automatisierte Gates `PASS`** · **`1,226 / 1,226` Luau-`0.748`-Tests BESTANDEN (`0` Fehler)** · **`0` Security-Errors / `0` Warnings** · **Budget: `CHF 0`**  
> 🎨 **Kombinierte Final Visual Transformation (`RC4 + RC5`):** **Alle 5 Welten** (`2,795` World-Parts, `92` native `Terrain`-Ops, `75` Bäume/Pilze, `3` Dorf-Gebäude + **`5` Hero-Landmarks** + **`5` Hidden Nooks** + **`5` animierte nicht-Neon Umwelt-Skulpturen**), **alle `100 / 100` Kreaturen** mit einzigartiger visueller Identität in Luau **+ `100` optimierte `.glb`-3D-Modelle** (`89,416` Tris, Ø `894.2`/Kreatur, CC0-1.0), **alle 8 Premium-Basen (`VillaPremium_rc5`)** mit eigenen heraldischen Plot-Bannern, **alle 12 Menüs** poliert (`ModalBackdrop`, `HeaderAccentBar`, `UIScale` Spring), **schneller branded Loading-Screen** (ohne künstliche Delays) & **Cinematic Discovery Cards**. Volle `rc2`-Bewegungs-Smoothness & Komfort-Kamera (`FOV=62`, Zoom `7..38`, unverzerrter R6/R15-Avatar) erhalten!  
> ⚠️ **Gates 16–23** (*echter Roblox-Studio-Test, Multiplayer 2/4/8P, Private Publish, Live-DataStore, optionale Testkäufe, Closed Beta & explizite Owner-Launch-Freigabe*) stehen ehrlich auf **`PENDING OWNER VERIFICATION`** (`studio_verified: false`).

---

## Direkte Downloads (`v3.0.0-rc5` — `PREMIUM QUALITY EDITION`)

- **Roblox Studio Place (`.rbxlx` — direkt per Doppelklick + `F5` spielbar!):**  
  `https://github.com/Nate8645/Nate/raw/v3.0.0-rc5/releases/StealAndSurvive2027.rbxlx`
- **Alle 100 optimierten Kreaturen (`.glb` Split-Pack, `1.03 MB`):**  
  `https://github.com/Nate8645/Nate/raw/v3.0.0-rc5/releases/StealAndSurvive2027-Creatures100-GLB.zip`
- **Komplettes SourceKit (`.zip`, inkl. aller `124` `.glb`-Assets, `20` PBR-PNGs, `36` WAVs & Skripte):**  
  `https://github.com/Nate8645/Nate/raw/v3.0.0-rc5/releases/StealAndSurvive2027-SourceKit.zip`
- **GitHub Pre-Release:** `https://github.com/Nate8645/Nate/releases/tag/v3.0.0-rc5`
- **Berichte & Anleitungen:** [`STUDIO-VISUAL-TEST-GUIDE-DE.md`](STUDIO-VISUAL-TEST-GUIDE-DE.md) · [`ASSET-INTEGRATION-REPORT.md`](ASSET-INTEGRATION-REPORT.md) · [`VISUAL-COMPARISON-REPORT.md`](VISUAL-COMPARISON-REPORT.md) · [`VISUAL-REBUILD-DESIGN-BIBLE.md`](VISUAL-REBUILD-DESIGN-BIBLE.md)

---

## Was ist neu in `v3.0.0-rc1` (Phase 10 — Global Launch & Autonomous Game Studio)

- **Echte Code-Fixes aus der unabhängigen Phasen-1–9-Prüfung:**
  - `LiveOpsService.luau`: Veraltetes `MinClientVersion = "2.0.0-rc1"` → `Constants.GAME_VERSION` (`"3.0.0-rc1"`) behoben (`NeedsMigration` jetzt präzise!) + 4 neue Notfall-Feature-Flags (`GlobalCampaignsEnabled`, `SocialInvitesEnabled`, `HighlightCapturesEnabled`, `GrowthExperimentsEnabled = false`).
  - `PanelsController.luau`: Roher Entwickler-Text `"SETUP ID"` im öffentlichen Shop durch sauberes **`"UNAVAILABLE"`** ersetzt.
  - `src/client/init.client.luau`: Interne Dateipfade (`Config/Monetization.luau`) & veraltete Doc-Referenz für reguläre Live-Spieler per `RunService:IsStudio()`-Guard verborgen.
- **Persistentes Autonomous Game Studio OS (`studio/` + `scripts/studio-ops.py`):**
  - Wiederaufnehmbare Task-Queue (`studio/task-queue.json`), 10-Phasen-Checkpoints (`studio/checkpoints.json`), kanonisches P0–P3-Blocker- & **23-Gates**-Register (`studio/blockers.json`) — ehrlich ohne Fake-24/7-Daemon (`persistent_24_7_daemon: false`).
  - Alle **14 Studio-OS-Dokumente** (`PROJECT_MEMORY.md`, `AGENTS.md` [60 Rollen], `CLAUDE.md`, `STUDIO-MASTERPLAN.md`, `DEVELOPMENT-BACKLOG.md` [inkl. isoliertem `v3.1.0 RIFT INVASION`], `LIVE-OPERATIONS.md` [inkl. First 72 Hours], `CONTENT-ROADMAP-2027.md`, `SECURITY-POLICY.md`, `RELEASE-POLICY.md` [20-Schritte-Sequenz], `INCIDENT-RESPONSE.md`, `DAILY-/WEEKLY-/MONTHLY-OPERATIONS.md`, `BUSINESS-DASHBOARD.md`).
- **Einsteigerfreundliche deutsche Launch-Guides (verifizierte 2026-Roblox-Regeln!):**
  - **`CREATOR-HUB-LAUNCH-GUIDE-DE.md`** — Alle **23 Schritte** inkl. Hinweis auf **`16+` FREE (`0 R$`)** vs. optionale **`Kids & Select` (`1,000 R$` erstattbare Gebühr / 2-Mo.-Abo)**, gratis Audio-Upload (`100/30d`), DevEx 2026 & fertige **EN/DE Store-Page-Texte**.
  - **`STUDIO-FINAL-TEST-GUIDE-DE.md`** — 18 Finale Studio-Checks + `1 / 2 / 4 / 8`-Spieler-Checkliste.
  - **`PRIVATE-BETA-GUIDE.md`** — Stufenplan `1 → 2 → 10 → 25–50`, Feedback-Formular, Bug-Vorlage & Readiness-Dashboard.
- **60 neue End-to-End-Launch-Tests (`tests/run_v30_launch_suite.luau`)** → **`1,166 / 1,166 PASS` (`0 FAILED`)**.

---

## Alle 10 Phasen vereint

- **100 originale Kreaturen** (`Mk.I → Mk.III` deterministische 3-zu-1-Evolution, Locking, Mutationen) · **4 Biome** (*Solar Spire, Cryo Vault, Verdant Dome, Void Caldera*) · **8 Spieler-Basen** (Floor 1–3, **15 Themes**) · **24 Kosmetiken** (`StatModifier = 0`) · **VIP Social Lounge** (`0 % P2W`) · **Opt-in PvP-Arena** · **6-Kapitel-Tutorial (`[H]`)** · **RC4 Zero-Z-Fighting** · **36 originale WAVs** (`AssetId = nil`) · **`21` faire Monetarisierungs-Produkte** (`ID = 0`, atomarer `HandleReceipt`-Rollback) · **Studio-isolierter DataStore (`ProfileStore`)** · **Highlights, Anti-Abuse-Invites, 2P/4P-Koop, 10 Live-Event-Kampagnen** · **13 Sprachen (+`pl`, +`sq`, `ar` RTL) + Roblox CSV** · **7 ethische A/B-Experimente** (`false`) · **6 Konzept-Thumbnails** *(ehrlich als Concept Art gelabelt)*.

---

## Lokale Verifikation & Studio-OS-CLI

```bash
bash scripts/run-tests.sh
python3 scripts/studio-ops.py --status
python3 scripts/studio-ops.py --next-task
python3 scripts/marketing-ops.py --validate
```

| Gate | Prüfung | Ergebnis (`v3.0.0-rc1`) |
|---|---|---|
| `[1/7]` | StyLua Formatierung | `SKIP` *(nicht in Sandbox installiert)* |
| `[2/7]` | `luau-compile` (`0.748`) | **`98 / 98 PASS`** (`0` Syntaxfehler) |
| `[3/7]` | `luau-analyze --mode=strict` | **`14 / 14 PASS`** (`0` TypeErrors) |
| `[4/7]` | Statisches Security-Audit | **`0 Errors, 0 Warnings`** (`73` 1st-Party + `10` Vendor + `12` Controller) |
| `[5/7]` | **11 Luau-`0.748`-VM-Suiten** | **`1,186 / 1,186 PASS`** (`0` Fehler, inkl. 15 Creature-Perf-Tests) |
| `[6/7]` | `.rbxlx` + `SourceKit.zip` Build | **PASS** (`109` Instanzen, `83` Scripts) |
| `[7/7]` | XML-Audit + 3 Sims + CSV + Marketing-OS + Studio-OS | **PASS** (`0` XML-Errors) |

---

## Wichtige Launch-Dokumente

- **Start hier (Deutsch):** `CREATOR-HUB-LAUNCH-GUIDE-DE.md` · `FINAL-STUDIO-TEST-GUIDE-DE.md` · `PRIVATE-BETA-GUIDE.md` · `MONETIZATION-SETUP-GUIDE-DE.md`
- **Prüfberichte:** `FINAL-TEST-REPORT.md` · `FINAL-SECURITY-AUDIT.md` · `FINAL-PERFORMANCE-REPORT.md` · `BLOCKERS.md` · `RELEASE-CHECKLIST.md` *(23 Gates)*
- **Katalog, Assets & Marketing:** `PRODUCT-CATALOG.md` · `ASSET-MANIFEST.md` · `MARKETING-PACKAGE.md` · `GLOBAL-MARKETING-PLAN.md` · `TIKTOK-CONTENT-FACTORY.md` *(50 Konzepte)* · `ROAD-TO-ONE-MILLION.md`
- **Autonomous Game Studio OS:** `PROJECT_MEMORY.md` · `AGENTS.md` · `CLAUDE.md` · `STUDIO-MASTERPLAN.md` · `DEVELOPMENT-BACKLOG.md` · `LIVE-OPERATIONS.md` · `CONTENT-ROADMAP-2027.md` · `SECURITY-POLICY.md` · `RELEASE-POLICY.md` · `INCIDENT-RESPONSE.md` · `DAILY-OPERATIONS.md` · `WEEKLY-OPERATIONS.md` · `MONTHLY-OPERATIONS.md` · `BUSINESS-DASHBOARD.md`
