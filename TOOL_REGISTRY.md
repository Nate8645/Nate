# TOOL_REGISTRY — **105+ Tools & 70-Repo OSS-Audit** (`v2.0.0-rc1`)

> **Zero-Cost & Security Guard:** Jedes Tool wurde auf Kompatibilität, Lizenz, Sicherheit, Wartungsstand und echten Nutzen geprüft. Keine GPL-3.0-Bibliotheken im Spielcode, keine bezahlten Plugins! Status-Labels: `INTEGRATED` (im Code), `INSTALLED` (Sandbox-Binary), `CONFIGURED` (Windows `rokit.toml`/`.ps1`), `RESEARCHED` (evaluiert), `EXCLUDED` (abgelehnt).

---

## 1. Vendored Luau-Bibliotheken (**8 Module**, SHA-256-verifiziert — `INTEGRATED`)

| Paket | Upstream / Commit | Lizenz | Zielpfad | SHA-256 | Test-Status |
|---|---|---|---|---|---|
| **ProfileStore** | `MadStudioRoblox/ProfileStore@45c9847` | Apache-2.0 | `src/server/Vendor/ProfileStore.luau` | `ad43737203688b8e88cab34ebe8c483000c157e53bfb41e35f1b49ee89d0c95f` | `luau-compile` OK |
| **RbxUtil Signal** (`2.0.3`) | `Sleitnick/RbxUtil@5437776` | MIT | `src/shared/Vendor/Signal.luau` | `a2c3a044ad291f1b8ea7d9ab38147d0ca8807c22532a45f31f33c79b89b74124` | Compile + VM PASS |
| **RbxUtil Trove** (`1.8.0`) | `Sleitnick/RbxUtil@5437776` | MIT | `src/shared/Vendor/Trove.luau` | `6037d12780509f4d7b6119c437b29918f230c2b90344247d591c58179ecef4b1` | Compile + VM PASS |
| **RbxUtil Spring** (`1.0.0`) | `Sleitnick/RbxUtil@5437776` | MIT | `src/shared/Vendor/Spring.luau` | `9ed98ecff13288f8a196f9c3d6879752f6beac0bcb0b75eee2fce588d7417660` | Compile + VM PASS |
| **RbxUtil Shake** (`1.1.0`) | `Sleitnick/RbxUtil@5437776` | MIT | `src/shared/Vendor/Shake.luau` | `20a395f69fab19b27f0eda9297685470d78b30167e916f371173d931a5cf508c` | Compile + VM PASS |
| **RbxUtil TableUtil** (`1.2.1`) | `Sleitnick/RbxUtil@5437776` | MIT | `src/shared/Vendor/TableUtil.luau` | `25783a5e9f20615af1eeb323b12ca39b17cdee876126d7b0ddb1efdf82624e06` | Compile + VM PASS |
| **RbxUtil TaskQueue** (`1.0.0`) | `Sleitnick/RbxUtil@5437776` | MIT | `src/shared/Vendor/TaskQueue.luau` | `be06ac2d424d9577e1eb55daa6efc2fd069db46fb97ce0829e2001aa1204c18f` | Compile + VM PASS |
| **RbxUtil Option** (`1.0.5`) | `Sleitnick/RbxUtil@5437776` | MIT | `src/shared/Vendor/Option.luau` | `dd294adba17e7622e496d0dcd613f37bf455e031b0ceb6f56a94f9deab55a2a5` | Compile + VM PASS |

Lizenzdateien liegen vollständig bei: `src/server/Vendor/ProfileStore.LICENSE` und `src/shared/Vendor/RbxUtil.LICENSE`.

---

## 2. 14-Repo Open-Source Audit (Phase 2)

| Repository | Kategorie | Lizenz | Entscheidung | Begründung |
|---|---|---|---|---|
| `Sleitnick/RbxUtil` | Utility (`Signal`, `Trove`, `Spring`, `Shake`) | MIT | ✅ **VENDORED (4 Module)** | Zero Runtime-Dependencies, aktiv gepflegt, direkt für Kamera-Shake/Cleanup/UI-Feel nutzbar |
| `MadStudioRoblox/ProfileStore` | DataStore Session-Locking | Apache-2.0 | ✅ **VENDORED (Phase 1)** | Goldstandard 2026 für sichere Persistenz & Idempotenz |
| `dphfox/Fusion` | Reaktive UI | MIT | 🟡 Evaluiert (v1.1+) | Top-Qualität (818★), aber eigenes leichtgewichtiges `Components.luau` läuft bereits mit 0 Overhead |
| `centau/vide` | Reaktive UI | MIT | 🟡 Evaluiert (v1.1+) | Sehr schnell (353★), später bei noch komplexeren Inventaren interessant |
| `Ukendio/jecs` | ECS Framework | MIT | 🟡 Evaluiert (v1.2+) | Relevant ab 500+ gleichzeitigen AI-Entities (aktuell ≤ 40) |
| `howmanysmall/Janitor` | Cleanup | MIT | 🟡 Evaluiert | Durch `RbxUtil/Trove` abgedeckt |
| `osyrisrblx/t` | Runtime Typechecking | MIT | 🟡 Evaluiert | Durch unser eigenes zero-dep `Sanitizer.luau` abgedeckt |
| `ffrostfall/ByteNet` | Binary Networking | MIT | 🟡 Evaluiert (v1.2+) | Buffer-Kompression sinnvoll bei Action-Combat; aktuelle Remote-Frequenz sehr niedrig |
| `seaofvoices/darklua` | Bundler/Optimizer | MIT | 🟡 Evaluiert | Optional für spätere Release-Builds |
| `SirMallard/Iris` | ImGui Debug UI | MIT | 🟡 Evaluiert | Praktisch für optionale Studio-Debug-Overlays |
| `Sleitnick/rbxcloud` | Open Cloud CLI | MIT | 🟡 Evaluiert | Durch offizielles Studio-MCP `open_cloud_invoke` (Nov 2026) weitgehend ersetzt |
| `blake-mealey/mantle` | Infrastructure-as-Code | MIT | 🟡 Evaluiert | Optional für Multi-Environment-Staging (`dev`/`prod`) |
| `1ForeverHD/ZonePlus` | Zonen-Erkennung | MIT | 🟡 Evaluiert | Biom-Erkennung läuft bereits extrem sparsam per 1 Hz Distanz-Check |
| `1ForeverHD/TopbarPlus` | Topbar-UI | `NOASSERTION` | ❌ **ABGELEHNT** | Unklare Lizenzmetadaten im Audit |
| `PepeElToro41/ui-labs` | UI Storybook | **GPL-3.0** | ❌ **ABGELEHNT** | Copyleft-Lizenz inkompatibel mit proprietärer/freier Game-Distribution |

---

## 3. Gepinnte CLI-Toolchain (`rokit.toml` / `wally.toml`)

| Tool | Gepinnte Version | Zweck | Sandbox | Windows (`INSTALL-TOOLS.ps1`) |
|---|---:|---|---|---|
| `rokit` | `1.2.0` | Toolchain-Manager | — | Prüft & überspringt falls vorhanden |
| `rojo` | `7.7.1` | Live-Sync & `.rbxl`-Build | — | via `rokit install` |
| `stylua` | `2.6.0` | Code-Formatter | ✅ aktiv (`/home/user/.local/bin`) | via `rokit install` |
| `luau` / `luau-compile` / `luau-analyze` | `0.748` | Compiler, Strict Check, VM | ✅ aktiv (`/home/user/.local/bin`) | optional |
| `selene` | `0.33.0` | Luau Static Linter | — | via `rokit install` |
| `lune` | `0.11.2` | Standalone Luau Runtime | — | via `rokit install` |
| `luau-lsp` | `1.70.1` | IDE Language Server | — | via `rokit install` |
| `wally` | `0.3.2` | Luau Package Manager | — | via `rokit install` |
| `pesde` | `0.7.6` | Moderner Luau Registry Client | — | optional |
| `blink` | `0.18.9` | IDL Network Compiler | — | optional |

---

## 4. Kuratierte KOSTENLOSE Roblox Studio Plugins (2026, optional)

- **Arc** (OSS VFX Timeline Animator, Sep 2026) — für noch spektakulärere Boss-/Event-Partikel
- **Building Tools by F3X** *(nur optionales separates Studio-Plugin — GPL-3.0, **nicht** in `src/` eingebunden!)*
- **Stravant GapFill & Extrude** (MIT) & **ResizeAlign** — saubere Übergänge & Kanten
- **Archimedes** — präzise Bögen, Portal-Ringe & geschwungene Wege
- **Brushtool 2.1** — schnelles Streuen von Kristallen & Pflanzen
- **AutoScale Lite** — Mobile-/Tablet-UI-Skalierung prüfen
- **Camera Light** (`sleitnick`) — Studio-Arbeitslicht beim Bauen
- **Elttob Reclass** — schnelles Umwandeln von Instanz-Klassen

*Ausgeschlossen (kostenpflichtig / Zero-Cost Guard):* *Moon Animator 2* ($19.99), *VFX Forge* ($24.99).

---

## 5. Windows Studio Bridge & Official MCP Skripte (**13 Root-`.ps1`-Skripte!**)

- `START-ROBLOX.ps1` — 1-Klick-Startmenü für alle 13 Werkzeuge (`[1–13/Q]`)
- `INSTALL-TOOLS.ps1` — Idempotenter Installer (**überspringt bereits installierte Programme!**)
- `BUILD-GAME.ps1` — Baut `.rbxlx`, `.rbxl` (Rojo) & `SourceKit.zip` + SHA-256
- `CONNECT-STUDIO.ps1` — Prüft **Official Roblox Studio MCP (`%LOCALAPPDATA%\Roblox\mcp.bat`)** & startet `rojo serve`
- `RUN-TESTS.ps1` — Führt lokale Checks, 314 Luau VM Tests & Security-Audit aus
- `RELEASE-CHECK.ps1` — Pre-Release-Gate `v2.0.0-rc1` — **veröffentlicht niemals automatisch!**
- `RUN-STUDIO-QA.ps1` *(NEU)* — Interaktiver Studio-QA-Runner (`S1–S20`) + Markdown-Report in `reports/`
- `VERIFY-ASSETS.ps1` *(NEU)* — Prüft 7 PNGs, 13 WAVs, `.rbxlx`, `.zip` & SHA-256 Checksummen
- `BENCHMARK-GAME.ps1` *(NEU)* — Startet 30/90/365d Economy- & `100→5M CCU` Scale-Simulationen
- `VALIDATE-MONETIZATION.ps1` *(NEU)* — Prüft Zero-P2W, Zero-Lootbox, `PRISM_PACK_*`, `600s`/`2/h` Cooldowns
- `CHECK-SERVER-HEALTH.ps1` *(NEU)* — Prüft Architektur, Quotas, Streaming, Remotes & Deprecated-APIs
- `BACKUP-PROJECT.ps1` *(NEU)* — Sicheres lokales `.zip` + `git bundle` + `SHA256.txt` in `backups/`
- `ROLLBACK-RELEASE.ps1` *(NEU)* — Sicherer Tag-Export nach `backups/rollback/` (**kein** `git reset --hard`!)

---

## 6. Erweiterter **105+-Tool- & 70-Repo-Pool** (Phase-3 Live-Research, 2026-12-04)

| Kategorie | Anzahl | Geprüfte Top-Vertreter (Auswahl, Sterne Stand 2026-12-04) | Status |
|---|---:|---|---|
| **Vendored Luau Runtime** | 8 | `ProfileStore` (374★), `RbxUtil` ×7 (483★: `Signal`, `Trove`, `Spring`, `Shake`, `TableUtil`, `TaskQueue`, `Option`) | `INTEGRATED` |
| **Interne First-Party Engine/Scripts** | 23 | `run-tests.sh`, `build-rbxlx.py`, `static-security-audit.py`, `run-luau-tests.py`, `simulate-economy.py`, `simulate-scale.py`, `generate-audio.py`, `MockRoblox.luau`, `studio-setup.luau`, 13× `.ps1`, `ci-workflow-template.yml` | `INTEGRATED` |
| **Core Compiler / Formatter / CLI** | 12 | `luau` (6.193★), `StyLua` (2.364★), `rojo` (1.936★), `lune` (1.006★), `selene` (856★), `rokit`, `aftman`, `wally`, `pesde`, `luau-lsp`, `darklua`, `argon` | `INSTALLED` / `CONFIGURED` / `RESEARCHED` |
| **TypeScript / Ecosystem / Bindings** | 6 | `roblox-ts` (1.350★), `rbx-dom`, `rbxmk`, `asphalt`, `tarmac`, `mantle` | `RESEARCHED` |
| **UI & Animation Libraries** | 10 | `Fusion` (833★), `vide`, `react-lua`, `ripple`, `flipper`, `spr`, `Iris`, `charm`, `reflex`, `onyx-ui` | `RESEARCHED` |
| **Networking & Serialization** | 8 | `Blink`, `Zap`, `ByteNet`, `BridgeNet2`, `Packet`, `Squash`, `Sera`, `Warp` | `RESEARCHED` |
| **Data, ECS & State** | 10 | `Lapis`, `DocumentService`, `Replica`, `Lyra`, `jecs`, `matter`, `ecr`, `Promise`, `Cmdr`, `Conch` | `RESEARCHED` |
| **Physics, World, Combat & AI** | 10 | `FastCast`, `ClientCast`, `ZonePlus`, `SimplePath`, `Chickynoid`, `BoatTween`, `WindShake`, `Nature2D`, `RayCastHitbox`, `BezierTween` | `RESEARCHED` |
| **3D / Audio / Open-Cloud / QA Tools** | 12 | `Blender` (GPL external), `Audacity`, `meshoptimizer`, `Draco`, `Krita`, `GIMP`, `rbxcloud`, `open-cloud-rs`, Official Studio MCP, `pytest`/Python3, Node 22, `gh` CLI | `INSTALLED` / `EXTERNAL` |
| **Bewusst ausgeschlossene Repos** | 8 | `TopbarPlus` (GPL/unclear), `F3X` (GPL-3.0), `ui-labs` (GPL-3.0), `Knit` (Legacy), `roact` (Archiviert), `testez` (Archiviert), `Red` (Legacy), `AeroGameFramework` (Archiviert) | `EXCLUDED` |
| **Gesamt dokumentierte Werkzeuge** | **107** | Vollständige Lizenz-Audit-Matrix siehe [`OPEN_SOURCE_INVENTORY.md`](OPEN_SOURCE_INVENTORY.md) | — |
