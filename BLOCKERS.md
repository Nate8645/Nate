# BLOCKERS.md — Offene Blocker & erforderliche Nutzer-Aktionen

Aktuell gibt es **keine Code-Blocker** mehr für v0.9.0-rc1. Die folgenden Punkte sind **echte Umgebungs- oder Freigabe-Grenzen**, die lokal durch dich auf Windows/macOS abgeschlossen werden müssen:

| # | Blocker | Kategorie | Ursache | Konkrete Lösung (durch Nutzer) |
|---:|---|---|---|---|
| B1 | **Kein Live-Playtest in Roblox Studio** | Umgebung | Arena.ai läuft auf Headless-Linux; Roblox Studio unterstützt nur Windows & macOS. | `releases/StealAndSurvive2027.rbxlx` in Roblox Studio öffnen (oder `.\scripts\install-windows.ps1` + `rojo serve`) und Checkliste S1–S11 in `TEST_REPORT.md` testen. |
| B2 | **Audio-Asset-IDs sind `nil`** | Roblox-Account | Hochladen von Audio-Assets erfordert deinen eingeloggten Roblox-Account (keine fremden/gefälschten IDs verwendet). | 13 `.wav`-Dateien aus `assets/audio/` im Studio *Asset Manager* hochladen → `rbxassetid://...` in `src/shared/Config/AudioConfig.luau` eintragen. |
| B3 | **Monetarisierungs-IDs sind `0`** | Roblox-Account | Game Passes & Developer Products existieren erst nach Erstellung im Creator Dashboard. | 5 Game Passes + 5 Dev Products im Creator Hub anlegen (Regional Pricing aktivieren!) → echte IDs in `src/shared/Config/Monetization.luau` eintragen. |
| B4 | **Rojo/Rokit/Lune/Selene-Binaries in Sandbox blockiert** | Sandbox-Netzwerk | `gh release download` leitet auf `release-assets.githubusercontent.com` weiter (nicht in Allowlist). | Bereits gelöst durch `luau 0.748` Source-Build + `stylua 2.6.0` + `scripts/build-rbxlx.py`. Auf Windows installiert `.\scripts\install-windows.ps1` alle 8 offiziellen Binaries automatisch; GitHub Actions CI führt zusätzlich `selene`, `rojo build` (`.rbxl`) & `lune` aus. |
| B5 | **Veröffentlichung & Freigabe** | Policy / Irreversibel | Keine automatische Live-Veröffentlichung ohne deine explizite Freigabe. | Nach bestandenem Studio-Test gemäß `docs/PUBLISHING_GUIDE.md` & `RELEASE_CHECKLIST.md` publizieren. |
| B6 | **Optionaler Thumbnail-1-Check** | Moderation | Die stilisierten goldenen Münzen oben links in `thumbnail_1_heist.png` haben ein eckiges Innenmotiv. | Bei Upload im Creator Hub prüfen, dass die automatische Roblox-Moderation sie nicht als Robux-Symbol fehlinterpretiert (notfalls kurz croppen oder Thumbnail 2 als Hauptbild nutzen). |
