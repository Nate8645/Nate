# STEAL & SURVIVE 2027 — `v3.0.0-rc2` (`CREATURE PERFORMANCE HOTFIX`)

> **Release Candidate Status:** **Pre-Release Hotfix (`RC2_HOTFIX`)** · **`15 / 23` automatisierte Gates `PASS`** · **`1,186 / 1,186` Luau-`0.748`-Tests BESTANDEN (`0` Fehler)** · **`0` Security-Errors / `0` Warnings** · **Budget: `CHF 0`**  
> ✅ `v3.0.0-final-rc` bestand **8/8 Basis-Gameplay-Checks** im echten Roblox Studio; `v3.0.0-rc2` behebt die dort gemeldete ruckelige/unnatürliche Kreaturen-Bewegung (`RenderStepped` + `BulkMoveTo` + Client-Interpolation + artikulierte Animation + Frustum-Culling + GPU-LOD + Studio-Perf-Overlay `PERF [F8]`).  
> ⚠️ **Gates 16–23** (*Studio Re-Test, Multiplayer, Private Publish, Live-DataStore, optionale Testkäufe, Closed Beta & explizite Owner-Freigabe*) stehen auf **`PENDING OWNER VERIFICATION`**.

---

## Direkter Download (`v3.0.0-rc2` — `CREATURE PERFORMANCE HOTFIX`)

- **Roblox Studio Place (`.rbxlx`):** `https://github.com/Nate8645/Nate/raw/v3.0.0-rc2/releases/StealAndSurvive2027.rbxlx`
- **Komplettes SourceKit (`.zip`):** `https://github.com/Nate8645/Nate/raw/v3.0.0-rc2/releases/StealAndSurvive2027-SourceKit.zip`
- **GitHub Pre-Release:** `https://github.com/Nate8645/Nate/releases/tag/v3.0.0-rc2`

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
