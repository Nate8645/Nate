# RESEARCH-EVALUATION-v22.md — Open-Source- & 2026-Plattform-Evaluation

> **Stand:** **2026-12-05** (live abgefragt via `api.github.com` & offizielle Roblox Creator Docs / DevForum)  
> **Policy:** **CHF 0 Free-First**, strenge Lizenz-Compliance (MIT / Apache-2.0 / MPL-2.0 / CC-BY-4.0), keine blinden Integrationen, keine archivierten oder riskanten Abhängigkeiten.

---

## 1. Bewertete GitHub-Repositories (`26` real verifiziert + `3` 404 dokumentiert)

| # | Repository | Sterne | Lizenz | Letzter Push | Archiviert? | Zweck | Sicherheits-/Risiko-Notiz | Integrations-Entscheidung |
|---:|---|---:|---|---|---|---|---|---|
| 1 | `luau-lang/luau` | `6.194` | MIT | 2026-12-04 | Nein | Offizielle Luau-VM, Compiler & Typechecker | Offiziell, extrem gepflegt | **AKTIV GENUTZT** (`0.748` CLI) |
| 2 | `JohnnyMorganz/StyLua` | `2.365` | MPL-2.0 | 2026-12-01 | Nein | Luau-Code-Formatter | Reines Dev-Tool (`Vendor/` ausschließen!) | **Konfiguriert** (`stylua.toml`; in Linux-Sandbox nicht installiert) |
| 3 | `rojo-rbx/rojo` | `1.936` | MPL-2.0 | 2026-10-31 | Nein | Filesystem ↔ Studio Sync (`v7.7.1`, `syncback`) | Reines Build-Tool | **Konfiguriert** (`default.project.json`, `rokit.toml`) |
| 4 | `lune-org/lune` | `1.007` | MPL-2.0 | 2026-11-30 | Nein | Standalone Luau-Runtime | Optionales CLI-Tool | **Später optional** (Luau `0.748` VM deckt alle 737 Tests ab) |
| 5 | `Roblox/creator-docs` | `935` | CC-BY-4.0 | 2026-12-05 | Nein | Offizielle Roblox-Doku | Referenzquelle | **REFERENZIERT** (Quotas & MCP) |
| 6 | `Kampfkarren/selene` | `857` | MPL-2.0 | 2026-11-30 | Nein | Luau-Linter | Reines Dev-Tool | **Konfiguriert** (`selene.toml`; Sandbox fehlt Binary) |
| 7 | `JohnnyMorganz/luau-lsp` | `581` | MIT | 2026-12-05 | Nein | IDE Language Server | Entwickler-PC | **Empfohlen** für VS Code / Studio |
| 8 | `evaera/Cmdr` | `556` | MIT | 2026-11-26 | Nein | In-Game-Admin-Konsole | Erhöhte Angriffsfläche bei Fehlkonfig | **NICHT integriert** (`ServerHealthService` + `F8` ist schlanker & sicherer!) |
| 9 | `rojo-rbx/rokit` | `534` | MIT | 2026-09-27 | Nein | Moderner Toolchain-Manager (Nachfolger von Aftman) | Reines CLI-Tool | **Konfiguriert** (`rokit.toml`) |
| 10 | `UpliftGames/wally` | `524` | MPL-2.0 | 2026-10-12 | Nein | Roblox-Paketmanager | Supply-Chain: Versionen pinnen | **Konfiguriert** (`wally.toml`) |
| 11 | `Roblox/studio-rust-mcp-server` | `505` | MIT | 2026-04-03 | **JA** | Älterer Studio-MCP-Server | Abgelöst durch eingebauten Studio-MCP! | **AUSGESCHLOSSEN** (archiviert) |
| 12 | `Sleitnick/RbxUtil` | `481` | MIT | 2026-11-21 | Nein | `Signal`, `Trove`, `Spring`, `Shake` | Vollständig im Security-Scan (`0` Findings) | **AKTIV VENDORED** (`src/shared/Vendor/`) |
| 13 | `MadStudioRoblox/ProfileStore` | `373` | Apache-2.0 | 2025-07-31 | Nein | Session-locked DataStore-Engine | Vollständig im Security-Scan (`0` Findings) | **AKTIV VENDORED** (`src/server/Vendor/ProfileStore.luau`) |
| 14 | `Roblox/testez` | `210` | Apache-2.0 | 2024-03-05 | **JA** | Altes BDD-Testframework | Archiviert (Nachfolger: `jest-lua`) | **AUSGESCHLOSSEN** (archiviert) |
| 15 | `1Axen/blink` | `207` | MIT | 2026-11-19 | Nein | Buffer-basiertes Remote-IDL | Zusätzlicher Codegen-Buildschritt | **Beobachten** (55 Remotes laufen bereits weit unter Limit) |
| 16 | `LPGhatguy/aftman` | `195` | MIT | 2025-07-09 | **JA** | Alter Toolchain-Manager | Archiviert (ersetzt durch `rokit`) | **AUSGESCHLOSSEN** (archiviert) |
| 17 | `red-blox/zap` | `192` | MIT | 2026-06-23 | Nein | Event-IDL / Buffer-Networking | Build-Abhängigkeit | **Beobachten** (für >100 Hz Action-Spiele relevant) |
| 18 | `ffrostfall/ByteNet` | `188` | MIT | 2025-08-01 | Nein | Leichtes Buffer-Networking | Kein Bedarf bei 4-Hz-Tick + kompakten Remotes | **NICHT integriert** |
| 19 | `paradoxum-games/lyra` | `160` | MIT | 2026-03-25 | Nein | Alternative DataStore-Bibliothek | Migration von `ProfileStore` riskant & unnötig | **NICHT integriert** (`ProfileStore` bewährt!) |
| 20 | `howmanysmall/Janitor` | `157` | MIT | 2026-07-28 | Nein | Cleanup-Manager | Redundant zu bereits vendored `Trove` | **NICHT integriert** |
| 21 | `fraktality/spr` | `151` | MIT | 2024-07-31 | Nein | Spring-Interpolation | Redundant zu bereits vendored `Spring` | **NICHT integriert** |
| 22 | `nezuo/lapis` | `83` | MIT | 2025-02-12 | Nein | DataStore-Session-Wrapper | Redundant zu `ProfileStore` | **NICHT integriert** |
| 23 | `rojo-rbx/run-in-roblox` | `78` | MIT | 2024-03-06 | Nein | Altes lokales Studio-CI-Tool | Abgelöst durch Open Cloud Luau Execution | **NICHT integriert** |
| 24 | `jsdotlua/jest-lua` | `58` | MIT | 2024-12-23 | Nein | Jest-Port für Roblox | Große Paketabhängigkeit; native VM-Suites schneller | **NICHT integriert** |
| 25 | `data-oriented-house/LemonSignal` | `51` | MIT | 2026-07-13 | Nein | Schnelles Signal | Redundant zu `RbxUtil/Signal` | **NICHT integriert** |
| 26 | `Roblox/place-ci-cd-demo` | `45` | MIT | 2024-09-17 | **JA** | Demo-Workflow | Archiviert | **AUSGESCHLOSSEN** (archiviert) |

*Ehrlich dokumentierte 404-Abfragen (nicht existierende / umbenannte Slugs):* `ffrostfall/Benchmarker`, `boatbomber/Benchmarker`, `erynlynn/roblox-lua-promise`.  
*Dauerhaft ausgeschlossene Alt-Funde:* `badalgamerz309-cyber/Luau-Library-UI`, `LPGhatguy/lemur`, `tacheometry/tarmac`, `RbxUtil/{BufferUtil,Quaternion}`.

---

## 2. Verifizierte offizielle 2026 Roblox-Quellen

1. **Unified MessagingService Quotas (11. Mai 2026):** `1.024 B` Payload, `80`-Zeichen-Topic, `600 + 240 × Spieler` gesendet/min/Server, `40 + 80 × Server` empfangen/min/Topic, `400 + 200 × Server` empfangen/min/Spiel.
2. **Unified DataStoreService Quotas (29. Juli 2026):** Vereinheitlichtes Engine + Open Cloud Budget (`300 + CCU × Multiplikator` RPM); Speicher erhöht auf **`500 MB + 1 MB × Lifetime Players`**.
3. **MemoryStoreService Per-Partition & Experience Limits (2026):** RAM `64 KB + 1,2 KB × CCU`; RU `1.000 + 120 × CCU` RU/min; HashMap ~`5.000` Write-RU/min pro Key; SortedMap/Queue einzelne Partition (~`30.000–50.000` RPM).
4. **Open Cloud v2 Luau Execution (2026, stabil):** Bis zu 5 min/Task, 10 parallele Tasks/Place — kostenloser künftiger CI-Pfad für echte Roblox-Cloud-Integrationstests!
5. **Eingebauter Roblox Studio MCP Server (`0.748+`):** Direkte `stdio`-Integration inkl. `execute_luau` (ersetzt `Roblox/studio-rust-mcp-server`).
