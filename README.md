# STEAL & SURVIVE 2027

**Ein schnelles, faires, server-autoritäres Multiplayer-Roblox-Spiel** (Creature-Collecting + Fair Base Heist + Co-op Survival Events), entwickelt nach modernen Roblox-Standards Ende 2026 / 2027.

> **Status:** `v0.9.0-rc1` (lokal vollständig gebaut, formatiert, statisch geprüft, kompiliert & mit 35/35 Luau-0.748-VM-Tests verifiziert — **echter interaktiver Playtest in Roblox Studio auf Windows/macOS steht vor Veröffentlichung noch aus**).

---

## Schnellstart (Windows / Roblox Studio — in unter 60 Sekunden)

### Option A: Sofort öffnen (ohne Zusatztools)
1. Dieses Repository herunterladen (oder `releases/StealAndSurvive2027-SourceKit.zip` entpacken).
2. **`releases/StealAndSurvive2027.rbxlx`** in **Roblox Studio** öffnen (Doppelklick).
3. In *Game Settings → Avatar* **`R15`** erzwingen (Pflicht für die U.S.-18+-DevEx-Rate von $0.0054/Robux).
4. Optional für echte DataStore-Saves: *Game Settings → Security → Enable Studio Access to API Services* aktivieren (ohne diese Option nutzt `DataService` automatisch einen sicheren Session-Lock-Mock).
5. **F5 (Play)** drücken — die komplette prozedurale 3D-Welt, alle 15 Kreaturen, 8 Spielerbasen, Schilde, Laser-Tore, Fusion Lab, HUD & Events starten sofort!

### Option B: Professioneller Rojo 7.7.1 Live-Sync Workflow
```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\install-windows.ps1 -ConfigureMcp -BuildPlace
rojo serve
```
Danach in Roblox Studio **Plugins → Rojo → Connect** klicken. Details in [`docs/STUDIO_IMPORT_GUIDE.md`](docs/STUDIO_IMPORT_GUIDE.md).

---

## Kernfeatures (v0.9.0)

- **Sofortiger 30-Sekunden-Einstieg:** Starter-Voltpup generiert ab Sekunde 1 Energie, beleuchtete Neon-Speedways führen direkt in die zentrale **Nexus Rift Zone**, ein dynamischer **3D-Heimkehr-Lichtstrahl** leitet getragene Kreaturen zurück zum Drop-Pad, und ein 4-Schritte-Onboarding-Banner blendet sich danach automatisch aus.
- **15 originelle Kreaturen über alle 8 Seltenheitsstufen** (*Common, Uncommon, Rare, Epic, Legendary, Mythic, Divine, Secret*) — 100 % eigenständige IP, prozedurale 3D-Silhouetten, 6 Animationsstile, 4 Varianten (*Normal, Giant, Golden, Radiant*), 3 Evolutionsstufen (*Mk.I → Mk.II → Mk.III*) und erweiterbare `RegisterCreature()`-Registry (getestet auf 100+ Kreaturen).
- **Dynamische Spielerbasen (8 Plots):** Sichtbar wachsende Etagen (1–3) mit Holo-Lift, 4–12 Kreaturen-Sockeln, Energie-Vault mit Füllstandsanzeige, durchsichtigem **Kuppel-Schutzschild**, **Laser-Sicherheitstor**, Fusion-Altar, **5 Basis-Themes**, Dekorationen, Trophäen-Regal, Prestige-Krone & Besucher-Klingel.
- **Faires Heist- & Anti-Griefing-System:** 120s Newcomer-Schutzschild, manuelles Schutzschild, Vault-Lock für geschützte Kreaturen, max. 22 % ungesammelte Vault-Energie (gespeicherte Energie ist 100 % sicher), **Holo-Echo-Kopien** (Originale werden NIE dauerhaft gelöscht!), Abfang-Bounty (+50 %), 90s Post-Raid-Immunität & 120s Anti-Harassment-Cooldown.
- **Virale Server-Events & Survival-Katastrophen:** *Meteor Shower*, *Ion Overcharge Storm (2X)*, *Golden Rift Surge (4X)*, *Giant Titan Parade*, *Astral Secret Portal* (fliegende geheime Himmelsinsel!), **Co-op Void Titan Bosskampf** + 3 versteckte Biome-Easter-Eggs.
- **Faire, Roblox-konforme Monetarisierung:** 5 kosmetische/VIP Game Passes + 5 optionale Developer Products. **Zero Pay-to-Win, Zero Paid Random Items** in v1.0, idempotentes `ProcessReceipt`, `PolicyService`-Compliance, **keine erfundenen IDs** (alle IDs sind mit `0` / `TODO_CREATOR_HUB` markiert).
- **Enterprise-Persistenz & Sicherheit:** Vendored `ProfileStore` (Apache-2.0, Session Locking, `UpdateAsync`, GDPR `AddUserId`, `BindToClose`), Schema-Migration, Token-Bucket-Rate-Limiter, globale Anti-Duplication-UID-Ledger, Speed-/Distanz-Checks & Payload-Sanitizer.
- **Originelle Assets inklusive:** 1 Spiel-Icon (`assets/marketing/game_icon.png`), 3 16:9-Thumbnails (`assets/marketing/thumbnail_*.png`) und **13 lizenzfreie prozedurale `.wav`-Audiodateien** (`assets/audio/*.wav`).

---

## Projektstruktur

```text
.
├── default.project.json          # Rojo 7.7.1 Projektdefinition
├── rokit.toml                    # Gepinnte 2026 Toolchain-Versionen
├── stylua.toml / selene.toml     # Formatter & Linter Regeln
├── .luaurc / wally.toml          # Luau strict & Manifest
├── .mcp.json.example             # Roblox Studio Built-in MCP Server (Nov 2026)
├── .github/workflows/ci.yml      # Automatische GitHub Actions CI-Pipeline
├── src/
│   ├── shared/                   # Constants, Types, Config/, Net/, Util/, Procedural/
│   ├── server/                   # init.server.luau, Services/ (11 Module), Vendor/ProfileStore
│   ├── client/                   # init.client.luau, Controllers/ (6 Module)
│   └── ui/                       # Theme.luau, Components.luau
├── assets/
│   ├── audio/                    # 13 originale .wav SFX/Ambient + MANIFEST.json
│   └── marketing/                # game_icon.png + 3 Thumbnails
├── releases/
│   ├── StealAndSurvive2027.rbxlx # Direkt in Roblox Studio öffnungsfähige Place-Datei
│   └── StealAndSurvive2027-SourceKit.zip # Portables Gesamtarchiv
├── tests/                        # MockRoblox.luau, run_all.luau (35 Tests), lune_check.luau
├── scripts/                      # Windows PowerShell, rbxlx-Builder, Audio-Synth, CI-Test-Runner
└── docs/                         # Marktforschung, Marketing-Kit, Studio-Import & Publish-Guide
```

---

## Persistentes KI-Gedächtnis & Dokumentation

| Datei | Inhalt |
|---|---|
| [`AGENTS.md`](AGENTS.md) | Alle 30 Studio-Agentenrollen, Arbeitspakete & Quality Gates |
| [`PROJECT_MEMORY.md`](PROJECT_MEMORY.md) | Zentrale Entscheidungen, Session-Übergabe & Architektur-Fakten |
| [`MASTER_PLAN.md`](MASTER_PLAN.md) | 7-Tage-Ausführungsplan & aktueller Fortschritt |
| [`CAPABILITIES.md`](CAPABILITIES.md) | Ehrliches Audit der Arena.ai-Umgebung (Phase Zero) |
| [`TOOL_REGISTRY.md`](TOOL_REGISTRY.md) | Capability Registry aller geprüften/installierten Roblox-Tools |
| [`SKILLS_REGISTRY.md`](SKILLS_REGISTRY.md) | Integrierte lokale Skills & offizielle Roblox-MCP-Skills |
| [`ARCHITECTURE.md`](ARCHITECTURE.md) | Technische Systemarchitektur, Datenflüsse & Service-Diagramm |
| [`GAME_DESIGN.md`](GAME_DESIGN.md) | Spielkonzept, Core Loop, 15 Kreaturen, Basen & virale Events |
| [`ECONOMY.md`](ECONOMY.md) | Ökonomie-Formeln, Balancing, Pacing & Anti-Inflations-Sinks |
| [`MONETIZATION.md`](MONETIZATION.md) | Faire Preisstrategie, DevEx 2026 Raten & Creator-Hub-Setup |
| [`SECURITY.md`](SECURITY.md) | Bedrohungsmodell, Anti-Cheat, Anti-Duplication & Audit |
| [`TEST_REPORT.md`](TEST_REPORT.md) | Statische, lokale VM- & offene Roblox-Studio-Tests |
| [`ROADMAP.md`](ROADMAP.md) | Wöchentliche Samstags-Updates & Skalierung auf 100+ Kreaturen |
| [`CHANGELOG.md`](CHANGELOG.md) | Versionshistorie |
| [`BLOCKERS.md`](BLOCKERS.md) | Offene Blocker & manuelle Freigaben |
| [`RELEASE_CHECKLIST.md`](RELEASE_CHECKLIST.md) | Checkliste vor der Live-Veröffentlichung |
| [`docs/MARKET_RESEARCH.md`](docs/MARKET_RESEARCH.md) | Detaillierte 2026/2027 Marktanalyse mit echten Quellen |
| [`docs/MARKETING_KIT.md`](docs/MARKETING_KIT.md) | SEO-Texte, 10 TikTok- & 10 Shorts-Konzepte, Trailer & Launch |
| [`docs/STUDIO_IMPORT_GUIDE.md`](docs/STUDIO_IMPORT_GUIDE.md) | Schritt-für-Schritt Import in Roblox Studio + MCP + Audio |
| [`docs/PUBLISHING_GUIDE.md`](docs/PUBLISHING_GUIDE.md) | Veröffentlichung, Policy, Content Maturity & DevEx |

> Hinweis: Das bestehende `ultra-enterprise-os/`-Plugin sowie `.claude/` und `.claude-plugin/` wurden unverändert erhalten.

## Lokale Verifikation ausführen (Linux / macOS / CI)
```bash
bash scripts/run-tests.sh
```
Windows PowerShell:
```powershell
.\scripts\build-windows.ps1
```
