# Roblox Studio MCP & Open Cloud Automatisierungs-Anleitung (DE — Stand 2026)

> **Budget:** **`CHF 0`** · **Kein automatisches Live-Publish** · **Niemals API-Keys in Git oder im Chat speichern!**

---

## Option A — Offizieller integrierter Roblox Studio MCP Server *(Empfohlen, Update Nov. 2026)*

Roblox hat den älteren Standalone-Server `studio-rust-mcp-server` am **3. April 2026 archiviert**. Seit **4. November 2026** enthält **Roblox Studio** einen **offiziellen integrierten MCP-Server** inkl. **`open_cloud_invoke`** (scoped pro Spiel & Person — **ohne** manuelle API-Keys!).

1. Neueste Version von **Roblox Studio** starten und dein **privat veröffentlichtes** Test-Place öffnen.
2. **Assistant** öffnen → **`…`** → **Manage MCP Servers** → **Enable Studio as MCP server** einschalten.
3. Über **Quick Connect** deinen lokalen MCP-Client verbinden (siehe `.mcp.json.example`).
4. Unten rechts in Studio auf **MCP** → **MCP Permissions** klicken:
   - Preset **`Balanced`** wählen (**`Full access` / `universe-places:write` Live-Publish AUS lassen!**).
   - Als erlaubte **Upload-Ordner** freigeben:
     - `assets/audio` (`36` WAVs)
     - `assets/3d_kit/creatures` (`100` optimierte `.glb`s)
     - `assets/3d_kit/meshes` (`24` Umgebungs-`.glb`s)
     - `assets/3d_kit/textures` (`20` PBR-PNGs)
5. Eingebaute offizielle Skills (`rbx-open-cloud-usage`, `rbx-permissions`, `rbx-import-asset`) stehen automatisch bereit.

---

## Option B — Offizielle Open Cloud CLI (`scripts/roblox-open-cloud.py`, Python 3 Stdlib)

Ideal für Batch-Uploads aller **180 lokalen Assets** (`36` WAV + `20` PNG + `100` Kreaturen-GLB + `24` Env-GLB) und **Headless Engine QA** auf echten Roblox-Servern:

### 1. Scoped API-Key erstellen (kostenlos)
Im **Roblox Creator Hub** → **Open Cloud → API Keys** einen Key nur für dein **Test-Universe** mit minimalen Rechten anlegen:
- `asset:read` + `asset:write` (für Audio/Texture/Model-Upload)
- `universe-places:write` *(optional, nur auf dediziertes Test-Place!)*
- `universe.place.luau-execution-session:read` + `write` (für `run-qa`)

Key lokal als Umgebungsvariable setzen (**niemals committen!**):
- **PowerShell (Windows):** `$env:ROBLOX_API_KEY = "<DEIN_KEY>"`
- **macOS / Linux:** `export ROBLOX_API_KEY="<DEIN_KEY>"`

### 2. Dry-Run prüfen (0 Netzwerkanfragen)
```bash
python3 scripts/roblox-open-cloud.py upload-assets --dry-run
```

### 3. Assets hochladen (mit Resume-Checkpoint `uploaded-asset-ids.json`)
*(Hinweis: Kostenloses Roblox-Audio-Kontingent = 100 Uploads / 30 Tage — unsere 36 WAVs passen problemlos in einen Durchlauf!)*
```bash
python3 scripts/roblox-open-cloud.py upload-assets --creator-user-id <DEINE_USER_ID> --only audio,pbr
python3 scripts/roblox-open-cloud.py upload-assets --creator-user-id <DEINE_USER_ID> --only creatures
python3 scripts/roblox-open-cloud.py upload-assets --creator-user-id <DEINE_USER_ID> --only environment
```

### 4. Echte `rbxassetid://`-IDs automatisch in Luau eintragen & `.rbxlx` neu bauen
```bash
python3 scripts/apply-uploaded-assets.py uploaded-asset-ids.json
python3 scripts/build-rbxlx.py
```
*(Prüft streng `^rbxassetid://[1-9]\d*$` und aktualisiert `AudioConfig.luau` + `MeshAssetCatalog.luau` vollautomatisch.)*

### 5. Headless Echt-Server-QA über Open Cloud Luau Execution API v2 ausführen
```bash
python3 scripts/roblox-open-cloud.py publish-place --universe <UNIVERSE_ID> --place <TEST_PLACE_ID>
python3 scripts/roblox-open-cloud.py run-qa --universe <UNIVERSE_ID> --place <TEST_PLACE_ID>
```
*(Standard `publish-place` speichert nur als `versionType=Saved` — **niemals** live publiziert ohne explizites `--confirm-publish`!)*
