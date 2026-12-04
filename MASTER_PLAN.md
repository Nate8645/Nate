# MASTER_PLAN.md — 7-Tage-Ausführungsplan

> **Phase-2-Update (`v1.0.0-rc2`, 2026-12-04):** Alle 8 Phase-2-Workstreams (GitHub-Sicherung `v0.9.0-rc1` → `v1.0.0-rc2`, 14-Repo OSS-Audit + `RbxUtil`, Premium Graphics Overhaul + 2 AI-Look-Dev-Previews, Viral Gameplay 2.0, Monetization 2.0, 6 Windows Studio Bridge `.ps1`-Skripte + Studio MCP, 55/55 VM-Tests + `S1–S12` Playbook, finale Release-Artefakte) sind lokal abgeschlossen & verifiziert. **Nur Studio-QA (`S1–S12`) & Live-Publish stehen noch aus (erfordern Windows/macOS + Nutzer-Freigabe).**

> **Strategie:** Lieber eine hochpolierte, vollständig spielbare, fehlerfreie v1.0-Core-Loop pünktlich in Studio bringen als ein unfertiges Riesenprojekt. Alle Code-, Asset-, Test- und Doku-Fundamente für **Tag 1–6** wurden bereits in dieser autonomen Build-Session vollständig erstellt und lokal verifiziert; **Tag 7** umfasst den echten Roblox-Studio-Live-Test & die Veröffentlichung nach Nutzerfreigabe.

| Tag | Ziel / Meilenstein | Geplante Aufgaben | Aktueller Status |
|---|---|---|---|
| **Tag 1** | **Phase Zero, Research & Architektur** | Arena.ai-Umgebung prüfen, Tools recherchieren & installieren, GitHub-OSS prüfen, 2026/2027 Marktforschung, 30-Rollen-Studio, Rojo-Projektstruktur, Grundgerüst | **ABGESCHLOSSEN** (Luau 0.748 kompiliert, StyLua 2.6.0 installiert, ProfileStore vendored, Marktforschung dokumentiert) |
| **Tag 2** | **Spielwelt, Basen, Kreaturen & Multiplayer** | Prozedurale 3D-Welt (Nexus + 4 Biome + Secret Sky Island), 8 Spielerbasen, 15 originelle Kreaturen (8 Rarities), Carry-Home, Leaderstats | **ABGESCHLOSSEN** (`WorldBuilder`, `BaseService`, `CreatureService`, `CreatureModelBuilder`, `LeaderstatsService`) |
| **Tag 3** | **Progression, Survival-Events, Defense & Save** | 6 Upgrade-Tracks, 3 Etagen, Prestige, 3-zu-1 Fusion, 6 virale Events + Co-op Boss, Fair-Raid & Schilde, `ProfileStore` Session Locking | **ABGESCHLOSSEN** (`RaidService`, `EventService`, `DataService`, `EconomyCalc`) |
| **Tag 4** | **Premium UI, Animationen, Audio & Mobile** | Neon-Cyber Design System, 30s-Onboarding HUD, 5 Modale, 60-FPS Animations-Controller mit Culling, 13 originale `.wav`-SFX, Touch & Gamepad | **ABGESCHLOSSEN** (`src/ui/`, `src/client/`, `assets/audio/*.wav`) |
| **Tag 5** | **Monetarisierung, Security, Tests & Performance** | Fair-Play Shop, idempotentes `ProcessReceipt`, `PolicyService`, Rate Limiter, Anti-Dupe UID-Ledger, Security Audit, 35 VM-Tests, Benchmark | **ABGESCHLOSSEN (lokal)** — Live-Studio-Multiplayer-Test ausstehend |
| **Tag 6** | **Marketing, Store-Assets & Export** | Spiel-Icon, 3 16:9-Thumbnails, SEO-Texte (EN/DE), 10 TikToks, 10 Shorts, Trailer-Konzept, `.rbxlx`-Build, Windows-Installer, Import- & Publish-Guide | **ABGESCHLOSSEN** (`assets/marketing/`, `docs/MARKETING_KIT.md`, `releases/`) |
| **Tag 7** | **Studio-QA, ID-Verknüpfung & Release** | Interaktiver Roblox-Studio-Playtest (Solo + 2-Client + Mobile-Emulator), Audio-Upload, Game-Pass/DevProduct-IDs eintragen, Bugfixing, **Veröffentlichung nach Nutzerfreigabe**, Analytics-Tag-1-Check | **OFFEN (erfordert Windows/macOS Roblox Studio & Nutzerfreigabe)** |

## Zero-Cost Guard Bilanz
- **Ausgegebene Kosten bisher:** **$0.00 / 0 Robux**
- **Laufende Abonnements:** **Keine**
- **Geplante Launch-Kosten:** **$0.00** (organisches Wachstum über TikTok/Shorts, Roblox-Discovery & wöchentliche Samstags-Updates; optionale Sponsored Ads nur nach expliziter Nutzerfreigabe).
