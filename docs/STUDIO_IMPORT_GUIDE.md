# Roblox Studio Import-, Sync- & MCP-Anleitung (Windows & macOS)

Dieses Projekt ist **100 % unabhängig von Arena.ai**. Du kannst es auf zwei Wegen in Roblox Studio öffnen.

---

## Weg 1: Sofort-Start in 60 Sekunden (empfohlen für den allerersten Playtest)

1. Repository von GitHub herunterladen (`Code → Download ZIP` oder `git clone`) **oder** `releases/StealAndSurvive2027-SourceKit.zip` entpacken.
2. **Roblox Studio** installieren / öffnen (kostenlos unter `create.roblox.com`).
3. **`releases/StealAndSurvive2027.rbxlx`** per Doppelklick oder *File → Open from File…* öffnen.
4. *(Empfohlen)* Studio **Command Bar** einblenden (*View → Command Bar*), Inhalt von `scripts/studio-setup.luau` einfügen und **Enter** drücken (prüft Baumstruktur, Lighting & Security-Flags).
5. **Play (F5)** drücken! Die gesamte 3D-Welt, 8 Basen, 15 Kreaturen, HUD, Events & Sound-Controller bauen sich automatisch auf.
6. **Multiplayer-Test (2 Spieler):** Tab **Test → Clients and Servers → 2 Players → Start** — damit testest du Tor-Knacken, Raid-Alarme, Vault-Heist, Intercept & Holo-Echos!

---

## Weg 2: Professioneller Rojo 7.7.1 + Rokit Live-Sync (für Weiterentwicklung in VS Code)

### Voraussetzungen (Windows 10/11)
- [Roblox Studio](https://create.roblox.com/)
- [VS Code](https://code.visualstudio.com/) (empfohlen mit Erweiterung *Luau Language Server* von JohnnyMorganz)
- [Python 3.10+](https://www.python.org/) (für Security-Audit & Test-Runner)

### Ein-Klick-Installation (PowerShell)
```powershell
cd C:\Pfad\zu\Nate
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\install-windows.ps1 -ConfigureMcp -BuildPlace
```
Das Skript installiert über **Rokit 1.2.0** automatisch alle exakt gepinnten Tools aus `rokit.toml`:
- `rojo 7.7.1` (inkl. optionalem Studio-Plugin via `rojo plugin install`)
- `luau 0.748`
- `stylua 2.6.0`
- `selene 0.33.0`
- `lune 0.11.2`
- `luau-lsp 1.70.1`
- `wally 0.3.2`
- `pesde 0.7.6`

### Live-Sync starten
```powershell
rojo serve
```
In Roblox Studio: **Plugins → Rojo → Connect** (`localhost:34872`). Jede Änderung in VS Code erscheint sofort live in Studio!

### Vollständigen Build + Tests auf Windows ausführen
```powershell
.\scripts\build-windows.ps1
```
Erzeugt sowohl `releases/StealAndSurvive2027.rbxl` (binär via Rojo) als auch `releases/StealAndSurvive2027.rbxlx` und prüft Formatierung, Selene, Luau-Tests & Lune-Place-Struktur.

---

## Audio-Dateien importieren (13 originale `.wav`-Dateien)

Alle 13 Sounds in `assets/audio/` sind **100 % eigenständig, lizenzfrei, 44.1 kHz, 16-bit PCM** (weit unter Roblox’ 20-MB-/7-Min-Limit; ID-verifizierte Accounts haben 2.000 kostenlose Uploads/30 Tage, unverifizierte 100/30 Tage):

1. Place erst einmal in Roblox speichern (*File → Publish to Roblox…*, Access = **Private**).
2. In Studio **View → Asset Manager → Audio → Bulk Import** öffnen.
3. Alle 13 `.wav`-Dateien aus `assets/audio/` auswählen & hochladen.
4. Rechtsklick auf jede hochgeladene Datei → **Copy ID to Clipboard**.
5. IDs in `src/shared/Config/AudioConfig.luau` statt `nil` als `"rbxassetid://DEINE_ID"` eintragen.
   - *(Hinweis: Solange ein Sound `nil` ist, überspringt `SoundController.luau` ihn lautlos **ohne** Fehlermeldung im Output!)*

---

## Optional: Offiziellen Roblox Studio MCP Server aktivieren (Update Nov 2026)

1. `.mcp.json.example` nach `.mcp.json` kopieren (`.mcp.json` wird von `.gitignore` ignoriert!).
   - Windows-Standardbefehl: `cmd.exe /c %LOCALAPPDATA%\Roblox\mcp.bat`
   - macOS-Standardbefehl: `/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP`
2. In Roblox Studio: **Assistant → `…` → Manage MCP Servers → Enable Studio as MCP server**.
3. Unter **MCP Permissions** `Balanced` wählen.
4. Vorteil seit 4. Nov. 2026: Built-in `open_cloud_invoke` erlaubt scoped Open-Cloud-Zugriffe **ohne manuellen API-Key**!
