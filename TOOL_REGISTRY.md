# TOOL_REGISTRY — Auditierte OSS-Bibliotheken, CLI-Tools & Studio-Plugins (`v1.0.0-rc2`)

> **Zero-Cost & Security Guard:** Jedes Tool wurde vor Integration auf Kompatibilität, Lizenz, Sicherheit, Wartungsstand und echten Nutzen geprüft. Keine unbestätigten Install-Skripte, keine bezahlten Plugins.

---

## 1. Vendored Luau-Bibliotheken (im Repository & SHA-256-verifiziert)

| Paket | Upstream / Commit | Lizenz | Zielpfad | SHA-256 | Test-Status |
|---|---|---|---|---|---|
| **ProfileStore** | `MadStudioRoblox/ProfileStore@45c9847` | Apache-2.0 | `src/server/Vendor/ProfileStore.luau` | `ad43737203688b8e88cab34ebe8c483000c157e53bfb41e35f1b49ee89d0c95f` | `luau-compile` OK |
| **RbxUtil Signal** (`2.0.3`) | `Sleitnick/RbxUtil@5437776` | MIT | `src/shared/Vendor/Signal.luau` | `a2c3a044ad291f1b8ea7d9ab38147d0ca8807c22532a45f31f33c79b89b74124` | `luau-compile` + VM-Test PASS |
| **RbxUtil Trove** (`1.8.0`) | `Sleitnick/RbxUtil@5437776` | MIT | `src/shared/Vendor/Trove.luau` | `6037d12780509f4d7b6119c437b29918f230c2b90344247d591c58179ecef4b1` | `luau-compile` + VM-Test PASS |
| **RbxUtil Spring** (`1.0.0`) | `Sleitnick/RbxUtil@5437776` | MIT | `src/shared/Vendor/Spring.luau` | `9ed98ecff13288f8a196f9c3d6879752f6beac0bcb0b75eee2fce588d7417660` | `luau-compile` + VM-Test PASS |
| **RbxUtil Shake** (`1.1.0`) | `Sleitnick/RbxUtil@5437776` | MIT | `src/shared/Vendor/Shake.luau` | `20a395f69fab19b27f0eda9297685470d78b30167e916f371173d931a5cf508c` | `luau-compile` + VM-Test PASS *(aktiv in `VisualEffectsController`!)* |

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
- **Building Tools by F3X** — schnelles Finetuning von Biom-Prop-Details
- **Stravant GapFill & Extrude** (MIT) & **ResizeAlign** — saubere Übergänge & Kanten
- **Archimedes** — präzise Bögen, Portal-Ringe & geschwungene Wege
- **Brushtool 2.1** — schnelles Streuen von Kristallen & Pflanzen
- **AutoScale Lite** — Mobile-/Tablet-UI-Skalierung prüfen
- **Camera Light** (`sleitnick`) — Studio-Arbeitslicht beim Bauen
- **Elttob Reclass** — schnelles Umwandeln von Instanz-Klassen

*Ausgeschlossen (kostenpflichtig / Zero-Cost Guard):* *Moon Animator 2* ($19.99), *VFX Forge* ($24.99).

---

## 5. Windows Studio Bridge & Official MCP Skripte (Root)

- `START-ROBLOX.ps1` — 1-Klick-Startmenü mit Live-Statuscheck
- `INSTALL-TOOLS.ps1` — Idempotenter Installer (**überspringt bereits installierte Programme!**)
- `BUILD-GAME.ps1` — Baut `.rbxlx`, `.rbxl` (wenn Rojo vorhanden) & `SourceKit.zip` + SHA-256
- `CONNECT-STUDIO.ps1` — Prüft **Official Roblox Studio MCP (`%LOCALAPPDATA%\Roblox\mcp.bat`)**, legt lokales `.mcp.json` (gitignored, 0 Secrets) an & startet `rojo serve`
- `RUN-TESTS.ps1` — Führt alle lokal installierten Checks & Security-Audit aus
- `RELEASE-CHECK.ps1` — Pre-Release-Gate (XML, IDs, Policy, Lizenzen, Secrets) — **veröffentlicht niemals automatisch!**
