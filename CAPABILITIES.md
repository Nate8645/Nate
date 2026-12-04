# CAPABILITIES.md — Phase Zero Umgebungsanalyse (Arena.ai)

**Geprüft am:** 2026-12-04 (UTC)  
**Arbeitsverzeichnis:** `/home/user/Nate`  
**Git-Branch:** `arena/b75b80b7-nate`

Diese Datei dokumentiert ausschließlich **tatsächlich gemessene** Fähigkeiten und harte technische Grenzen dieser Sandbox. Nichts wurde simuliert oder beschönigt.

## Hardware & Betriebssystem

| Eigenschaft | Gemessener Wert |
|---|---|
| OS | Debian GNU/Linux 12 (bookworm), Kernel `6.1.158+` (`x86_64`) |
| GLIBC | `2.36` |
| CPU | 2 vCPUs (`nproc = 2`) |
| RAM | 3.8 GiB gesamt (~3.6 GiB verfügbar, 0 Swap) |
| Disk | 21 GiB gesamt (~20 GiB frei auf `/`) |

## Fähigkeits-Audit

| Fähigkeit | Status | Details & Verifikation | Einschränkungen |
|---|---|---|---|
| **Terminalzugriff (`bash`)** | **VERFÜGBAR** | Nicht-interaktive Linux-Shell, Timeout bis 1800s | Kein TTY, keine Persistenz von Shell-Variablen/Hintergrundjobs zwischen `bash`-Aufrufen |
| **Dateisystemzugriff** | **VERFÜGBAR** | Lesen/Schreiben/Editieren im Repo `/home/user/Nate` | Nur Dateien innerhalb `/home/user/Nate` werden in Snapshots persistiert; `/home/user/.local/bin` hält Session-Binaries |
| **Ausgehender Internetzugriff (Shell)** | **EINGESCHRÄNKT (Allowlist)** | Freigegeben: `github.com`, `codeload.github.com`, `api.github.com`, `registry.npmjs.org`, `pypi.org`, `files.pythonhosted.org` | **`release-assets.githubusercontent.com` ist BLOCKIERT** (`EOF` bei `gh release download`) → kein direkter Download vorkompilierter GitHub-Release-ZIPs (Rojo/Rokit/Lune/Selene) in der Sandbox |
| **Web-Recherche (`web_search` / `fetch_page`)** | **VERFÜGBAR** | Echtzeit-Suche & Seitenabruf erfolgreich genutzt (Stand Dez 2026) | Externe Inhalte werden strikt als untrusted data behandelt |
| **Bildgenerierung (`generate_image`)** | **VERFÜGBAR** | 4 Marketing-Assets (`game_icon.png` + 3 Thumbnails) erzeugt & via `read_file` visuell verifiziert | Output sind statische `.png`-Bilder (Upload ins Creator Dashboard erfolgt durch Nutzer) |
| **Git & GitHub CLI (`gh`)** | **VERFÜGBAR** | `git 2.39.5`, `gh 2.23.0`, authentifiziert als `Nate8645` via `GH_TOKEN` | Arbeit strikt auf Branch `arena/b75b80b7-nate` (kein Branch-Wechsel/Umbenennen) |
| **Code-Ausführung & Compiler** | **VERFÜGBAR** | `python3 3.11.2`, `node v22.22.3`, `npm 10.9.8`, `gcc/g++ 12.2.0`, `make` — **Luau 0.748 erfolgreich aus Quellcode kompiliert!** | Kein `cargo`/`rustc`, kein `cmake`, kein `blender` vorinstalliert |
| **Roblox Studio (GUI)** | **NICHT VERFÜGBAR** | Roblox Studio existiert nur für Windows & macOS (kein Linux-Client, keine GPU-GUI) | Echter interaktiver Playtest & Publish **müssen** auf dem Windows/macOS-PC des Nutzers erfolgen |
| **Roblox Open Cloud API** | **NICHT VERBUNDEN** | `apis.roblox.com` ist nicht in der Shell-Allowlist; kein API-Key hinterlegt | Nutzung lokal über Roblox Studio Built-in MCP Server (`open_cloud_invoke`, Nov 2026) ohne API-Key |
| **Browser-Automatisierung** | **NICHT VERFÜGBAR** | Kein Headless-Browser für Roblox Creator Hub Login | Keine automatisierte Anmeldung/Veröffentlichung ohne Nutzerfreigabe |
| **Plugin-Unterstützung** | **DATEIBASIERT** | `.claude-plugin/` & `ultra-enterprise-os/` im Repo vorhanden | Roblox Studio Plugins (`.rbxm`) können nur lokal in Roblox Studio ausgeführt werden |
| **MCP-Unterstützung** | **KEINE APPS VERBUNDEN** | Connected-Apps-Status: `none` in dieser Arena-Session | `.mcp.json.example` für den lokalen Studio-MCP-Server (Nov 2026) ist vorkonfiguriert |
| **Skill-Unterstützung** | **DATEIBASIERT** | `.claude/skills/` (`cod`, `ultra-enterprise-os`, neu: `steal-survive-roblox`) | Siehe `SKILLS_REGISTRY.md` |
| **Subagenten** | **NICHT NATIV** | Keine parallele Subagenten-Spawn-API in dieser Tool-Liste | 30 Rollen strukturiert als Arbeitspakete in `AGENTS.md` umgesetzt |
| **Persistenter Speicher** | **VERFÜGBAR** | Alle Dateien im Repo-Root werden automatisch gespeichert & per Git versionierbar | Best-Effort Patchset-Limit ~128 MB / 10.000 Dateien; `build/`, `dist/`, `node_modules/`, `.local/` ausgeschlossen |
| **Projektexport** | **VERFÜGBAR** | GitHub-Repo + `releases/StealAndSurvive2027.rbxlx` + `releases/StealAndSurvive2027-SourceKit.zip` | Vollständig unabhängig von Arena.ai nutzbar |
