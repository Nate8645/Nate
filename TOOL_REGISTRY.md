# TOOL_REGISTRY.md — Geprüfte Capability & Tool Registry

**Stand:** 2026-12-04 (alle Versionen live gegen GitHub Releases API / npm verifiziert)  
**Regel:** Ein Tool gilt **nur dann** als `OPERATIONAL`, wenn es in dieser Umgebung installiert **und** durch einen echten Funktionstest bestätigt wurde.

## 1. Operational in dieser Arena.ai-Sandbox (getestet)

| Name | Version | Quelle / GitHub-Repo | Lizenz | Install-Status | Integrations-Status | Funktionstest (echt) | Tatsächliche Fähigkeiten | Einschränkungen |
|---|---|---|---|---|---|---|---|---|
| **Luau CLI (`luau`)** | `0.748` | `luau-lang/luau` | MIT | **INSTALLIERT** (aus Source kompiliert nach `/home/user/.local/bin/luau`) | Voll integriert (`scripts/run-luau-tests.py`) | **PASS** — 35/35 Spieltests + 1000-Tick-Benchmark (`96.64 ms`) | Echte Luau-VM mit nativem Codegen & `--!strict`-Syntax | Ohne Roblox-Engine-C++-API (über `tests/MockRoblox.luau` gemockt); `_G` readonly |
| **Luau Compiler (`luau-compile`)** | `0.748` | `luau-lang/luau` | MIT | **INSTALLIERT** (`/home/user/.local/bin/luau-compile`) | Voll integriert (`scripts/run-tests.sh`) | **PASS** — 39/39 `.luau`-Dateien kompiliert (0 Syntaxfehler) | Echte Luau-Bytecode-Erzeugung & Syntaxprüfung | Keine semantische Roblox-API-Auflösung |
| **Luau Analyzer (`luau-analyze`)** | `0.748` | `luau-lang/luau` | MIT | **INSTALLIERT** (`/home/user/.local/bin/luau-analyze`) | Voll integriert (`scripts/run-tests.sh`) | **PASS** — 7/7 standalone `--!strict`-Module + Negativtest (Typfehler erkannt) | Strikter Luau-New-Solver-Typechecker | Kennt ohne Roblox-`.d.luau` kein globales `game`/`script` (dafür `luau-lsp` lokal/CI) |
| **StyLua** | `2.6.0` | `JohnnyMorganz/StyLua` (via npm `@johnnymorganz/stylua-bin`) | MPL-2.0 | **INSTALLIERT** (`/home/user/.local/bin/stylua`) | Voll integriert (`stylua.toml`, `scripts/run-tests.sh`, CI) | **PASS** — `stylua --check` auf allen 1st-Party-Dateien | Deterministische Luau-Codeformatierung | Keine Linting-/Logikprüfung |
| **ProfileStore** | Commit `45c9847` (2025-07-31) | `MadStudioRoblox/ProfileStore` | Apache-2.0 | **VENDORED** (`src/server/Vendor/ProfileStore.luau`) | Voll integriert in `DataService.luau` | **PASS** — SHA-256 verifiziert & `luau-compile` (`35.680 B` Bytecode) | Session Locking, Auto-Save (300s), `MessagingService`-Konfliktlösung, GDPR | Echter DataStore-Write erst in Roblox Studio (API-Access AN) / Live-Server |
| **RBXLX Place Builder** | `1.0.0` (custom) | `scripts/build-rbxlx.py` | MIT | **AKTIV** (Python 3.11 stdlib) | Voll integriert (`default.project.json`) | **PASS** — `releases/StealAndSurvive2027.rbxlx` erzeugt & XML-roundtrip-validiert (56 Instances, 35 Scripts) | Baut direkt öffenbare Roblox Studio `.rbxlx`-Dateien + `.zip`-Archiv | Kein binäres `.rbxl` (dafür `rojo build` auf Windows/CI) |
| **Static Security Auditor** | `1.0.0` (custom) | `scripts/static-security-audit.py` | MIT | **AKTIV** (Python 3.11 stdlib) | Voll integriert (`scripts/run-tests.sh`, CI) | **PASS** — 34/34 Dateien, 0 Errors, 0 Warnings | Prüft `--!strict`, `loadstring`, `getfenv`, deprecated APIs, Secrets, Fake-IDs | Regex-basiert; ergänzt `selene` statt es zu ersetzen |
| **Procedural WAV Synth** | `1.0.0` (custom) | `scripts/generate-audio.py` | MIT | **AKTIV** (Python 3.11 stdlib) | Voll integriert (`assets/audio/`) | **PASS** — 13 `.wav`-Dateien (44.1 kHz, 16-bit PCM) + `MANIFEST.json` | 100 % lizenzfreie originale SFX + nahtloser Ambient-Loop | Upload ins Roblox Creator Dashboard erfolgt manuell in Studio |
| **Git & GitHub CLI** | `git 2.39.5` / `gh 2.23.0` | `git/git`, `cli/cli` | GPL-2.0 / MIT | **VORINSTALLIERT** | Authentifiziert als `Nate8645` | **PASS** — `gh auth status` & `gh api` erfolgreich | Versionskontrolle, PRs, Releases, GitHub API | `gh release download` durch Allowlist blockiert (`release-assets.githubusercontent.com`) |
| **Python 3 / Node.js / g++** | `3.11.2` / `22.22.3` / `12.2.0` | System | PSF / MIT / GPL | **VORINSTALLIERT** | Build-, Test- & Audio-Pipelines | **PASS** | Skripte, npm-Pakete, C++-Kompilierung | Sandbox-Netzwerk-Allowlist |

## 2. Gepinnt für Windows & GitHub Actions CI (in Sandbox wegen Allowlist nicht binär installierbar)

> **Transparenz:** `gh release download` scheiterte in dieser Sandbox mit `EOF`, weil GitHub Release-Assets auf `release-assets.githubusercontent.com` weiterleiten (nicht in der Egress-Allowlist). Alle unten stehenden Tools sind **exakt gepinnt** in `rokit.toml`, automatisiert installiert durch `scripts/install-windows.ps1` und aktiv in `.github/workflows/ci.yml`. **Keine falsche Operational-Markierung!**

| Name | Gepinnte Version | GitHub-Repo | Lizenz | Sandbox-Status | Windows/CI-Status | Zweck |
|---|---|---|---|---|---|---|
| **Rokit** | `v1.2.0` | `rojo-rbx/rokit` | MIT | BLOCKIERT (Asset-Host) | Konfiguriert (`install-windows.ps1`, CI) | Moderner Toolchain-Manager (Nachfolger von Aftman/Foreman) |
| **Rojo** | `v7.7.1` | `rojo-rbx/rojo` | MPL-2.0 | BLOCKIERT (Asset-Host) | Konfiguriert (`rokit.toml`, `default.project.json`) | Live-Sync mit Studio, `.rbxl`/`.rbxlx`-Build, `syncback`, `sourcemap` |
| **Lune** | `v0.11.2` | `lune-org/lune` | MPL-2.0 | BLOCKIERT (Asset-Host) | Konfiguriert (`tests/lune_check.luau`, CI) | Standalone Luau-Runtime mit `@lune/roblox` Place-Deserialisierung |
| **Selene** | `0.33.0` | `Kampfkarren/selene` | MPL-2.0 | BLOCKIERT (Asset-Host) | Konfiguriert (`selene.toml`, CI) | Roblox-spezifischer Luau-Linter |
| **Luau Language Server** | `1.70.1` | `JohnnyMorganz/luau-lsp` | MIT | BLOCKIERT (Asset-Host) | Konfiguriert (`rokit.toml`, `.luaurc`) | VS-Code Autocomplete & volle Roblox-API-Typprüfung |
| **Wally** | `v0.3.2` | `UpliftGames/wally` | MPL-2.0 | BLOCKIERT (Asset-Host) | Konfiguriert (`wally.toml`, `rokit.toml`) | Klassischer Roblox-Paketmanager |
| **Pesde** | `v0.7.6+registry.0.2.4` | `pesde-pkg/pesde` | MIT | BLOCKIERT (Asset-Host) | Konfiguriert (`rokit.toml`) | Moderner Multi-Runtime-Paketmanager (Luau/Roblox/Lune) |
| **Roblox Studio** | Aktuell (Windows/macOS) | Offiziell (Roblox) | Proprietär (kostenlos) | NICHT VERFÜGBAR (Linux) | Installationsanleitung in `docs/STUDIO_IMPORT_GUIDE.md` | 3D-Editor, Live-Playtest, Publishing, Asset Manager |
| **Roblox Studio MCP Server** | Built-in (Update 4. Nov 2026) | Offiziell in Studio integriert | Proprietär (kostenlos) | NICHT VERFÜGBAR (lokal stdio) | `.mcp.json.example` bereit | KI-Direktsteuerung in Studio inkl. `open_cloud_invoke` (ersetzt archiviertes `studio-rust-mcp-server`!) |

## 3. Bewusst NICHT installiert (Evaluationsergebnis)

| Tool / Framework | Grund für Ablehnung / Zurückstellung |
|---|---|
| **Aftman / Foreman** | Veraltet; von **Rokit** abgelöst (schneller, offiziell von `rojo-rbx` gepflegt). |
| **Knit Framework** | Offiziell in Wartungs-/Archiv-Status; reines modulares Service-Muster in Luau (`--!strict`) ist schneller, schlanker & zukunftssicherer. |
| **ProfileService** | Vom Autor (`loleris`) zugunsten von **ProfileStore** abgekündigt. |
| **studio-rust-mcp-server / boshyxd mcp** | Beide 2026 archiviert (April bzw. Juni 2026); ersetzt durch den **offiziellen in Roblox Studio integrierten MCP-Server**. |
| **Blender** | In dieser Headless-Linux-Sandbox ohne GUI überdimensioniert; v1.0 nutzt performante prozedurale 3D-Modelle (`CreatureModelBuilder.luau`). Optional lokal für spätere Mesh-Upgrades (v1.2+) über `rbx-import-asset`. |
| **Blink / Zap** | Sehr gut für 100-Spieler-Shooter, für 8-Spieler-Simulation mit gedrosseltem StateSync in v1.0 unnötige Build-Komplexität (kann bei Bedarf in v2.0 ergänzt werden). |
| **TestEZ** | Durch eigenes leichtgewichtiges Luau-0.748-Harness (`tests/run_all.luau`) + `lune_check.luau` ersetzt, da TestEZ Roblox-Instance-Runtime voraussetzt. |
| **Ungeprüfte npm-Wrapper (`rojo@2.0.0` etc.)** | Gemäß Zero-Cost-/Security-Guard nicht blind installiert — nur offizielle Upstream-Quellen verwendet. |
