# BLOCKERS — Offene Abhängigkeiten & Transparente Grenzen (`v1.0.0-rc2`)

| # | Blocker / Grenze | Schwere | Ursache | Workaround / Lösung |
|---|---|---|---|---|
| **B1** | **Roblox Studio Playtests (`S1–S12`) nicht ausführbar** | Mittel (Pflicht vor Live-Launch) | Linux Debian 12 Sandbox hat kein natives Roblox Studio | Vollständiges 12-Schritte-Playbook in `docs/STUDIO_QA_PLAYBOOK.md` + `START-ROBLOX.ps1` für Windows PC. |
| **B2** | **14 Monetarisierungs-IDs stehen auf `0`** | Erwartet (Policy) | Keine Fake-IDs erlaubt; IDs entstehen erst nach Roblox-Publish im Creator Dashboard | App läuft mit `ID = 0` absturzfrei (`SETUP ID (~R$ ...)`). Copy-Paste-Tabelle in `MONETIZATION.md`. |
| **B3** | **13 Audio-WAVs noch nicht im Creator Hub hochgeladen (`AssetId = nil`)** | Niedrig | Kein Creator-Hub-Upload ohne Roblox-Account & Freigabe | `SoundController.luau` überspringt `nil`-IDs geräuschlos ohne Errors; alle 13 WAVs liegen in `assets/audio/`. |
| **B4** | **`uploads.github.com` durch Sandbox-Egress blockiert** | Niedrig (gelöst) | Arena-Sandbox erlaubt nur `github.com`, `api.github.com`, `codeload.github.com`, `registry.npmjs.org`, `pypi.org` | Release-Artefakte liegen im Tag unter `releases/` mit direkten Raw-Download-Links (byte-verifiziert via `codeload.github.com`). Optional auf Windows: `gh release upload v1.0.0-rc2 releases/*`. |
| **B5** | **`.github/workflows/` Push abgelehnt** | Niedrig (gelöst) | GitHub-App-Token hat keinen `workflows`-Scope | Fertige CI-Pipeline liegt unter `docs/ci-workflow-template.yml` (lokal nach `.github/workflows/ci.yml` kopierbar). |
| **B6** | **`preview_*.png` sind AI-Look-Dev-Konzepte; `thumbnail_1_heist.png` hat Münz-Motiv** | Niedrig | Keine Studio-Kamera in Linux-Sandbox | Klar als AI-Konzeptvorschauen beschriftet; nach Studio-Test `S2` durch echte Studio-Screenshots ersetzen. |
| **B7** | **`luau-analyze 0.748` CLI ohne `--defs`** | Niedrig | Standalone-Binary kennt keine Roblox-Engine-Globals | 9/9 reine Module per `luau-analyze --mode=strict` geprüft; alle 46 Dateien kompiliert; 55/55 VM-Tests grün. Auf Windows: `luau-lsp 1.70.1` + `selene 0.33.0`. |
