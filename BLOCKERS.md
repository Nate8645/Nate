# BLOCKERS.md — Offene Punkte & Umgebungs-Grenzen (`v2.2.0-rc1`)

> **Stand:** 2026-12-05 · Alle Grenzen sind **transparent, ehrlich und ohne Beschönigung** dokumentiert.

| # | Blocker / Einschränkung | Auswirkung | Workaround / Nächster Schritt |
|---:|---|---|---|
| **1** | **Kein Roblox Studio Binary in Linux-Sandbox** *(Gate 10)* | Echte Engine-Multi-Client-Tests (Solo `F5`, 2/4/8 Spieler, GPU-FPS, Z-Fighting-Sichtprüfung, echtes `DataStoreService`) können hier nicht ausgeführt werden. | Release ausschließlich als **Pre-Release (`v2.2.0-rc1`)**. Nutzer testet anhand **`STUDIO-TEST-GUIDE-DE.md`** + **`scripts/studio-multiplayer-qa.luau`**. |
| **2** | **GitHub-Token ohne `workflows`-Scope** | Dateien unter `.github/workflows/` können aus dieser Sandbox nicht gepusht werden. | Lokale 7-Gate-CI-Pipeline **`scripts/run-tests.sh`** + `RELEASE-CHECK.ps1` sind vollständig einsatzbereit; GitHub-Actions-Workflow kann lokal mit einem `workflow`-Token angelegt werden. |
| **3** | **Sandbox blockiert `uploads.github.com` / `release-assets.githubusercontent.com`** | `gh release upload` schlägt mit `SSL_ERROR_SYSCALL` fehl. | Artefakte liegen versioniert unter `releases/` mit direkten Raw-Tag-Downloadlinks (`github.com/Nate8645/Nate/raw/v2.2.0-rc1/releases/...`) und werden per `codeload.github.com` Byte- & SHA-256-verifiziert! |
| **4** | **Fehlende optionale CLI-Binaries in Sandbox** | `stylua`, `selene`, `rojo`, `wally`, `rokit`, `lune`, `cargo` nicht vorinstalliert (`luau`, `luau-compile`, `luau-analyze` **`0.748`** sind vorhanden!). | `stylua.toml`, `selene.toml`, `rokit.toml`, `wally.toml`, `default.project.json` sind fertig gepflegt; Windows-Nutzer können `INSTALL-TOOLS.ps1` / `rokit install` nutzen. |
| **5** | **24 WAV-Audiodateien noch ohne Creator-Hub-`AssetId`** | Alle 24 Sounds stehen ehrlich auf `AssetId = nil` (Spiel läuft stumm ohne Fehler). | Siehe **`ASSET-MANIFEST.md`** für den kostenlosen Upload im Roblox Creator Hub (CHF 0). Keine erfundenen IDs im Code! |
| **6** | **14 Monetarisierungs-Produkt-IDs stehen auf `0`** | Optionale kosmetische Pässe/Produkte lösen im lokalen `.rbxlx` keine echten Robux-Käufe aus. | Bewusst so belassen (keine Fake-IDs, `HAS_PAID_RANDOM_ITEMS == false`, 100 % F2P). Erst bei ausdrücklich gewünschter Veröffentlichung anlegen. |
| **7** | **Keine Veröffentlichung auf Roblox** | Experience ist noch nicht öffentlich auf Roblox live. | Ausdrückliche Vorgabe des Nutzers: *„Keine Veröffentlichung auf Roblox ohne meine Zustimmung.“* |
| **8** | **Baseline-Diskrepanz (informativ)** | Der Phase-6-Auftrag erwähnte „20 creatures“; der tatsächliche Codebestand enthält **`100` Kreaturen-Spezies** (Packs 01–06). | Alle `100` Spezies vollständig erhalten und getestet (`V22-015`). |
