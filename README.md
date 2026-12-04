# STEAL & SURVIVE 2027 (`v1.0.0-rc2`)

Ein **echtes, server-autoritäres, faires und virales Roblox-Spiel** (Luau `--!strict`, Rojo, `ProfileStore`, `Sleitnick/RbxUtil`) — vollständig unabhängig von Arena.ai für Windows PC & Roblox Studio entwickelt.

> **Wichtiger Status-Hinweis (`v1.0.0-rc2` Pre-Release):**
> - **Statische & lokale Prüfungen:** **6/6 Gates PASS** — **55/55 echte Luau 0.748 VM-Tests bestanden** (`0.094 ms/tick` bei 8 Spielern), **46/46** Luau-Dateien kompiliert, **0 Security-Fehler/Warnungen**.
> - **Echte Roblox Studio Playtests (`S1–S12`):** **0/12 (OFFEN)** — Roblox Studio läuft nicht in der Linux-Sandbox. Vollständiges Playbook: [`docs/STUDIO_QA_PLAYBOOK.md`](docs/STUDIO_QA_PLAYBOOK.md).
> - **Roblox Live-Publishing:** Noch **nicht** veröffentlicht (alle 14 Monetarisierungs-IDs stehen bewusst auf `0`).

---

## Direkte Downloads

| Datei | Beschreibung | Pfad im Repo |
|---|---|---|
| **Roblox Studio Place (`.rbxlx`)** | Direkt per Doppelklick in Roblox Studio öffnen (64 Instanzen, 42 Scripts inkl. `ProfileStore` & `RbxUtil`) | [`releases/StealAndSurvive2027.rbxlx`](releases/StealAndSurvive2027.rbxlx) |
| **Komplettes Source-Kit (`.zip`)** | Gesamter Quellcode, 13 WAV-Audios, 6 PNG-Assets, Windows-Bridge-Skripte, Tests & 17 Memory-Docs | [`releases/StealAndSurvive2027-SourceKit.zip`](releases/StealAndSurvive2027-SourceKit.zip) |

---

## Highlights in `v1.0.0-rc2` (Phase 2 — Premium Production & Release)

### 1. Premium Graphics Overhaul (2027 Stylized Neon Sci-Fi)
- **Zentraler Nexus-Hub:** 3 gegenläufig rotierende Astrolab-Ringe (`SS27_SpinRing`), Beacon-Partikelplume, 8 leuchtende Speedway-Portalbögen, schwebende Kristall-Straßenlaternen (`SS27_FloatingCrystal`).
- **4 unverwechselbare Biome mit Hero-Landmarks:** *Solar Spire*, *Cryo Vault* (Aurora-Kathedrale), *Verdant Bio-Dome*, *Void Caldera* — plus dynamische **1-Hz-Beleuchtungs-Tweens** pro Biom, Event & Jahreszeit!
- **Hochwertige 3D-Kreaturen & 8 Animationsstile:** `hover`, `bounce`, `orbit`, `flap`, `pulse`, `slither`, `glide`, `phase`, Augen-Catchlights, `glimmer_stag`-Kristallgeweih, `Prismatic` HSV-Farbwechsel (`SS27_PrismaticPart`), `Voidtouched`-Aura, `astral_ink`-Skin.
- **Game Feel & Mobile Performance:** Vendored **`Sleitnick/RbxUtil`** (`Shake` für Kamera-Erschütterungen, `Signal`, `Trove`, `Spring`), holografisches **Celebration-Overlay + Konfetti** bei Käufen/Fusion/Prestige/Server-Missionen, **Mobile Low-GFX Mode** & Touch-Buttons ≥ 48 px.
- **Look-Dev-Konzeptbilder *(AI-Vorschauen, KEINE echten Studio-Screenshots!)*:** `assets/marketing/preview_nexus_lobby.png` & `assets/marketing/preview_biomes_bases.png`.

### 2. Viral Gameplay 2.0 (Spaß statt Manipulation)
- **10-Sekunden-Start-Hook:** Neulinge erhalten sofort *Voltpup* + einen glitzernden **Golden Glowfin** direkt vor dem eigenen Base-Tor.
- **Interaktives 5-Schritt-Tutorial** mit freiwilligem **SKIP**-Button (0 Exploit-Währung beim Überspringen).
- **20 originale Kreaturen across 8 Raritäten** (inkl. **3 Secret-Kreaturen**: `rift_paradox`, `astral_leviathan`, `chrono_seraph`) — per `RegisterCreature()` auf 100+ erweiterbar!
- **6 Mutationen (`1x–6x`):** `Normal`, `Giant` (2×), `Golden` (2.5×), `Radiant` (4×), `Prismatic` (5×, **+30 💎** Erstfund), `Voidtouched` (6×, **+45 💎** Erstfund) inkl. `CodexMutations`-Tracking.
- **Faires Raiding & Anti-Griefing:** 120 s Neulings-Schild, max. 22 % Vault-Diebstahl, **Holo-Echo (kein permanenter Kreaturen-Verlust!)**, 90 s Immunität, 120 s Cooldown, automatische Loot-Rückgabe bei Disconnect.
- **Voluntary Daily Challenges** (3 UTC-Quests, 0 Streak-Strafen), **Gratis Playtime-Geschenke** (2m / 5m / 10m / 20m / 35m), **Co-op Shared Server Missions** (belohnen ALLE Online-Spieler + **30 s `2×` Hype Surge**!).
- **Kostenloser Freundesbonus:** `+10 %` Einkommen & `+5 %` Boss-Schaden pro Freund auf dem Server (max. 4 = **`+40 %` / `+20 %`**, **ohne Kauf- oder Share-Zwang**).
- **4 automatische Jahreszeiten:** *Winter Frost Rift* (Dez–Feb, `+20 %` Shards), *Spring Bloom Surge*, *Solar Solstice Festival*, *Astral Eclipse Gala*.
- **Ausbalanciertes Prestige 2.0:** 7 aufsteigende Titel (*Rift Rookie* → High-Tier), skalierende Shard-Belohnung (`40 + (p-1)×15 💎`), behält Codex, Mutationen, Trophies, Kosmetik & gelockte Kreaturen.

### 3. Monetization 2.0 (100 % Fair & Roblox-Konform)
- **7 Game Passes (`79–499 R$`)** + **7 Developer Products (`25–199 R$`)** — alle IDs stehen auf **`0`** bis zur Einrichtung im Creator Dashboard!
- **Live Dynamic Pricing** via `MarketplaceService:GetProductInfo()` (bereit für Managed/Regional Pricing, Roblox Plus & Shop Discounts).
- **Idempotente `ProcessReceipt`-Verarbeitung** (keine Doppelbuchungen), `PolicyService`-Check, **R15** für U.S. 18+ DevEx (`$0.0054/R$`).
- Vollständige Copy-Paste-Tabelle: [`MONETIZATION.md`](MONETIZATION.md).

---

## Schnellstart auf Windows PC (6 Root-PowerShell-Skripte)

```powershell
# 1-Klick Hauptmenü (empfohlen!)
.\START-ROBLOX.ps1

# Oder einzelne Skripte direkt ausführen:
.\INSTALL-TOOLS.ps1     # Installiert NUR fehlende Tools (überspringt bereits vorhandene!)
.\BUILD-GAME.ps1        # Baut .rbxlx, .rbxl (mit Rojo) & SourceKit.zip + SHA-256
.\CONNECT-STUDIO.ps1    # Prüft Official Roblox Studio MCP (%LOCALAPPDATA%\Roblox\mcp.bat) & startet Rojo
.\RUN-TESTS.ps1         # Führt lokale Checks & Security-Audit aus
.\RELEASE-CHECK.ps1     # Pre-Release-Prüfung (veröffentlicht NICHT automatisch!)
```

Oder einfach **`releases/StealAndSurvive2027.rbxlx`** direkt in **Roblox Studio** doppelklicken und **F5 (Play)** drücken!

---

## Wichtigste Dokumentation

- [`TEST_REPORT.md`](TEST_REPORT.md) — Alle 55 lokalen VM-Tests & statischen Gates
- [`docs/STUDIO_QA_PLAYBOOK.md`](docs/STUDIO_QA_PLAYBOOK.md) — 12 offene Studio-Playtests (`S1–S12`)
- [`MONETIZATION.md`](MONETIZATION.md) — Kompletter Monetarisierungsplan & Creator-Dashboard-Tabelle
- [`TOOL_REGISTRY.md`](TOOL_REGISTRY.md) — 14-Repo OSS-Audit, SHA-256-Hashes & kostenlose Studio-Plugins
- [`CAPABILITIES.md`](CAPABILITIES.md) — Geprüfte aktive vs. vorbereitete Fähigkeiten
- [`ARCHITECTURE.md`](ARCHITECTURE.md) · [`GAME_DESIGN.md`](GAME_DESIGN.md) · [`ECONOMY.md`](ECONOMY.md) · [`SECURITY.md`](SECURITY.md)
- [`docs/MARKETING_KIT.md`](docs/MARKETING_KIT.md) · [`docs/STUDIO_IMPORT_GUIDE.md`](docs/STUDIO_IMPORT_GUIDE.md) · [`docs/PUBLISHING_GUIDE.md`](docs/PUBLISHING_GUIDE.md)
- [`CHANGELOG.md`](CHANGELOG.md) · [`ROADMAP.md`](ROADMAP.md) · [`BLOCKERS.md`](BLOCKERS.md) · [`RELEASE_CHECKLIST.md`](RELEASE_CHECKLIST.md)
