# GLOBAL GROWTH STRATEGY — STEAL & SURVIVE 2027 (`v2.5.0-rc1`)

**Codename:** `GLOBAL GROWTH EDITION` · **Stand:** `2026-12-05` · **Branch:** `arena/b75b80b7-nate`  
**Autorisiertes Budget:** **`CHF 0` (Free-First Operating Policy)** · **Langfristziel:** `1,000,000+` Spieler *(kein garantiertes Ergebnis!)*

---

## 1. Unabhängige Bestandsprüfung (Phasen 1–8 verifiziert)

| Phase | Bereich | Verifizierter Code-Status | Offene Real-World-Blocker |
|---|---|---|---|
| **1–5** | Core Gameplay, 100 Kreaturen, 6 Tutorial-Kapitel (`[H]`), Security, Anti-Cheat, RC4 Zero-Z-Fighting | **BESTÄTIGT** (`97` `.luau`, `83` `.rbxlx`-Scripts, `RC4-01..10` PASS) | — |
| **6** | Multiplayer-Infrastruktur (`DataService` + `ProfileStore`, `CrossServerService`, `MatchmakingService`, `SocialService`, `ServerHealthService`) | **BESTÄTIGT** (`v2.2` `115/115` PASS) | **Gate 12:** Echter `2/4/8`-Spieler Local Server Test in Roblox Studio (`PENDING`) |
| **7** | Premium Visuals (`ArtPalette`, `WorldLandmarkBuilder`, 4 Biome, PvP-Stadion, 15-State-Animation, `CameraController`, `LOW/MEDIUM/HIGH`, 36 WAVs `AssetId=nil`) | **BESTÄTIGT** (`v2.3` `115/115` PASS) | **Gate 11:** Visuelle `F5`-Prüfung in Roblox Studio & Audio-Uploads (`PENDING`) |
| **8** | Monetarisierung (`21` faire Produkte alle `ID=0`, atomarer `HandleReceipt`-Rollback, Regional Pricing, VIP Social Lounge, 24 Kosmetiken, 15 Themes, DevEx-Simulator) | **BESTÄTIGT** (`v2.4` `120/120` PASS) | **Gate 13:** Echte Creator-Hub-Produkt-IDs & kostenlose Studio-Testkäufe (`PENDING`) |
| **9** | Viral Growth, Highlights, Invite-Anti-Abuse, 2P/4P-Koop, 10 Global-Event-Kampagnen, 13 Sprachen (+Polnisch & CSV), 7 ethische A/B-Experimente, Marketing-OS & 6 Konzept-Thumbnails | **IMPLEMENTIERT** (`v2.5` **`125/125` PASS**, gesamt **`1,106/1,106` PASS**) | **Gate 14:** Private Beta, echtes Gameplay-Footage (`OBS`/`FFmpeg`), Native-QA (`11` Sprachen) |

---

## 2. 50-Rollen Autonomous Growth Studio (ehrlich koordiniert)

Alle 50 geforderten Rollen (C-Suite 1–5, Produktion/Design 6–9, Growth/Discovery/Market/Intel 10–14, Social/Video/Creative/Copy 15–24, Community/Safety/Creators 25–28, Retention/Acquisition/CRO/Product/Economy/LiveOps 29–35, Engineering/Data/L10n/Mobile/Perf/Sec/Compliance 36–46, QA/Testing/Release/QC 47–50) wurden **direkt als koordinierte Fachverantwortungen** ausgeführt — ohne Erfindung fiktiver autonomer Subagenten oder nicht existenter 24/7-Background-Daemonen (`marketing/ops-state.json` setzt explizit `"autonomous_24_7_daemon": false`).

---

## 3. Tiefenanalyse: `23` relevante Roblox-Erlebnisse (beobachtet Sept–Dez 2026)

*Quellen: `roblox.com/charts/top-playing-now`, `statroblox.com` (04.12.2026), `rovitals.com`, `rblxdb.com` (19.11.2026), `earnaldo.com` (14.09.2026). **Hinweis:** `Visits` sind kumulative Lebenszeit-Beitritte — **keine** Unique Players und **keine** CCU!*

| # | Spiel | Genre | Jahr | Visits | Beob. CCU | Like-% | Kernerkenntnis für SS27 *(ohne IP-Kopie!)* |
|---:|---|---|---:|---:|---:|---:|---|
| 1 | **Brookhaven 🏡RP** | Roleplay | 2020 | 90.0B | ~241K–455K | 86 % | Reibungsloser Sofort-Einstieg, massive Co-Play-Tage |
| 2 | **Steal a Brainrot** | Sim / Steal | 2025 | 74.6B | ~48K–124K *(Peak ~25.4M Okt 2025)* | 85 % | Hohe Clip-Spannung beim Stehlen; langfristige Retention braucht echte Tiefe jenseits kurzer Memes |
| 3 | **Blox Fruits** | Action RPG | 2019 | 65.8B | ~133K–430K | 92 % | Starke Inseln/Progression halten D28 über Jahre hoch |
| 4 | **Adopt Me!** | Pet / RP | 2017 | 45.6B | ~194K–867K | 86 % | Planbare `[DAY X]`-Advents-/Saison-Updates & liebenswerte Silhouetten |
| 5 | **Grow a Garden** | Sim / Tycoon | 2025 | 36.0B | ~17K–25K *(Peak ~22.4M 2025)* | 90 % | Wetter-Mutationen erzeugen virale Momente; Langzeit-Tiefe ist entscheidend |
| 6 | **Murder Mystery 2** | Social Survival | 2014 | 31.4B | ~415K | 91 % | Klare kurze Runden & saisonale Kosmetik-Drops |
| 7 | **99 Nights in the Forest** | Co-op Survival | 2025 | 30.8B | ~138K–145K | 91 % | Koop-Spannung mit Freunden treibt „Intentional Co-Play Days“ & Shorts |
| 8 | **The Strongest Battlegrounds** | Action Arena | 2022 | 19.7B | ~40.5K | 90 % | Präzise Animationen liefern organische TikTok-Highlights |
| 9 | **Steal An Egg** | Sim / Steal | **2026** | **12.5B** | **~547K–941K** | 91 % | Start 25.07.2026 → 12.5B Visits in <5 Mon.! Belegt enorme 2026-Nachfrage nach Steal+Pet-Loops |
| 10 | **BedWars** | Team Defense | 2021 | 11.9B | ~12.4K | 88 % | Basis-Verteidigung + klare `[EVENT]`-Titel-Tags |
| 11 | **Dress To Impress** | Social Creative | 2023 | 11.4B | ~29K–52K | 91 % | 100 % kosmetischer Selbstausdruck ohne P2W geht organisch viral |
| 12 | **Pet Simulator X!** | Pet Collection | 2021 | 9.0B | ~0.5K | 91 % | Lesbare helle Pet-Farben & direktes Belohnungs-Feedback |
| 13 | **Dandy's World** | Co-op Survival | 2024 | 8.1B | ~25K–98K | 89 % | Originale Maskottchen schaffen Fan-Art & treue Communities |
| 14 | **DOORS** | Co-op Adventure | 2021 | 8.1B | ~8K–18K | 93 % | Sound-Design + Überraschungsmomente → 93 % Bewertung |
| 15 | **Jailbreak** | Open-World | 2017 | 8.0B | ~12K | 88 % | Geplante Live-Server-Events & faires Risiko/Belohnung |
| 16 | **Dead Rails** | Co-op Adventure | 2025 | 6.7B | ~14K–18K | 93 % | Unskriptete Freundes-Geschichten in kompakten Teams |
| 17 | **Forsaken** | Asym. Survival | 2024 | 6.0B | ~31K–64K | 84 % | Kompakte 9-Spieler-Server halten FPS stabil & sozial lesbar (SS27: 8-Spieler!) |
| 18 | **Escape Tsunami For Brainrots!** | Disaster / Collect | 2025 | 5.8B | ~2.5K | 82 % | Hohe Thumbnail-Klickrate durch Katastrophen; SS27 ergänzt echte Evolution |
| 19 | **Fisch** | Exploration Sim | 2024 | 5.2B | ~53K–96K | 91 % | Bestiary-Codex + Mutationen + `[ADVENT]`-Tags glänzen bei D28-Retention |
| 20 | **Bee Swarm Simulator** | Collection Sim | 2018 | 4.7B | ~50.9K | **94 %** | Goldstandard fairer Solo+Koop-Progression seit 8 Jahren! |
| 21 | **Natural Disaster Survival** | Survival Classic | 2008 | 4.6B | ~7.8K | 90 % | In 5 Sekunden verständlich auf jedem Low-End-Handy |
| 22 | **Pet Simulator 99!** | Pet Collection | 2023 | 2.7B | ~43K–173K | **95 %** | 95 % Rating; SS27 grenzt sich klar durch **0 Lootboxes & 0 P2W** ab |
| 23 | **Sol's RNG** | Aura Showcase | 2024 | 2.2B | ~15K | 86 % | Seltene Reveal-Fanfaren → SS27 kombiniert das mit aktivem Gameplay |

**Strategische Differenzierung von SS27:** Verbindet den 2026-Top-Loop (*Steal & Base Defense + Creature Collection*) mit **echter Langzeit-Tiefe** (*100 originale Arten, `Mk.I→Mk.III` Evolution, 4 eigenständige Biome, 2P/4P-Koop*) und **100 % Vertrauen** (*0 % Pay-to-Win, 0 bezahlte Lootboxes, GT-1030/Mobile-optimiert*).

---

## 4. Live-verifizierte Open-Source-Repositories & kostenlose Tools (`38` Repos via `api.github.com`, `2026-12-05`)

*(Ergänzend zu `26` Repos in Phase 8 & `45` in Phase 6/7; alle URLs `https://github.com/<slug>`. `4` getestete 404-Slugs verworfen.)*

| Kategorie | Repository | Stars | Lizenz | Letztes Update | Status in Sandbox / Integration |
|---|---|---:|---|---|---|
| Video / Encoding | `FFmpeg/FFmpeg` | 68,931 | LGPL/GPL | 2026-12-05 | **Nicht installiert** (Sandbox); Pipeline-Kommando in `scripts/marketing-ops.py --video-cmd` |
| Capture / Recording | `obsproject/obs-studio` | 80,536 | GPL-2.0 | 2026-12-04 | Für Creator-PC (Windows/macOS, 0 CHF) empfohlen |
| Auto-Untertitel | `openai/whisper` | 114,216 | MIT | 2026-08-31 | Optional auf Creator-PC für `.srt`-Untertitel |
| Auto-Untertitel (schnell) | `SYSTRAN/faster-whisper` | 27,242 | MIT | 2026-11-25 | Empfohlen für Low-End-PC (CPU-INT8) |
| Auto-Untertitel (C++) | `ggml-org/whisper.cpp` | 55,911 | MIT | 2026-12-01 | Sehr leichtgewichtig für Athlon 3000G / 8 GB RAM |
| Video-Skripting | `Zulko/moviepy` | 15,267 | MIT | 2026-08-26 | Optional (FFmpeg-CLI ist schneller) |
| Code-Videos | `remotion-dev/remotion` | 77,741 | Custom/Source | 2026-12-05 | Lizenz bei kommerzieller Nutzung >3 Personen beachten |
| Video-Editor | `mltframework/shotcut` | 15,867 | GPL-3.0 | 2026-12-05 | Kostenlos, ideal für 8 GB RAM |
| Video-Editor | `KDE/kdenlive` | 6,259 | GPL-3.0 | 2026-12-05 | Kostenlos, Multi-Track-Schnitt |
| Media-CLI | `yt-dlp/yt-dlp` | 213,040 | Unlicense | 2026-12-05 | Nur für eigene hochgeladene Clips/Archive |
| 3D / Renders | `blender/blender` | 23,072 | GPL | 2026-12-05 | Nicht installiert; optional auf Creator-PC für 3D-Thumbnails |
| Bild-CLI | `ImageMagick/ImageMagick` | 18,009 | Apache-2.0-like | 2026-12-05 | **INSTALLIERT & AKTIV GENUTZT (`convert`/`identify`)!** |
| Grafik / Paint | `KDE/krita` | 10,872 | GPL-3.0 | 2026-12-05 | Kostenlose Photoshop-Alternative für Overlays |
| Audio | `audacity/audacity` | 19,252 | GPL | 2026-12-04 | Kostenlose WAV-Nachbearbeitung |
| Python Imaging | `python-pillow/Pillow` | 14,039 | HPND/MIT-CMU | 2026-12-05 | Nicht installiert (durch `ImageMagick` ersetzt) |
| Lokalisierung | `WeblateOrg/weblate` | 6,203 | GPL-3.0 | 2026-12-05 | Optional für Community-Native-QA der CSV |
| Lokalisierung | `mozilla/pontoon` | 1,682 | BSD-3-Clause | 2026-12-04 | Referenz für Crowdsourcing-Workflows |
| i18n | `i18next/i18next` | 8,675 | MIT | 2026-12-04 | Referenz-Key-Struktur (nativ in `Localization.luau`) |
| i18n | `projectfluent/fluent` | 1,700 | Apache-2.0 | 2026-03-21 | Referenz für Plural/RTL-Muster |
| Analytics (Web) | `PostHog/posthog` | 41,378 | MIT/EE | 2026-12-05 | Nicht für In-Game nötig (natives Roblox Analytics!) |
| Analytics (Web) | `plausible/analytics` | 30,008 | AGPL-3.0 | 2026-12-04 | Datenschutzfreundliche Referenz |
| Analytics (Web) | `umami-software/umami` | 40,601 | MIT | 2026-12-05 | Referenz für Zero-PII-Web-Landingpages |
| Automation | `n8n-io/n8n` | 213,166 | Sustainable Use | 2026-12-05 | Optional lokal; **kein** Auto-Publish ohne Freigabe |
| Social Planner | `gitroomhq/postiz-app` | 43,098 | AGPL-3.0 | 2026-12-04 | Optional für manuelle Freigabe-Queues |
| Roblox Open Cloud | `Sleitnick/rbxcloud` | 142 | MIT | 2025-03-23 | Sicherer CLI-Kandidat für spätere CI-Uploads |
| Roblox Tooling | `roblox-ts/roblox-ts` | 1,349 | MIT | 2026-12-01 | Nicht nötig (reines `--!strict` Luau) |
| MCP | `modelcontextprotocol/servers` | 92,550 | MIT/Mixed | 2026-12-05 | Referenz für `.mcp.json.example` |
| MCP | `modelcontextprotocol/python-sdk` | 25,064 | MIT | 2026-12-01 | Offizielles Python-MCP-SDK |
| MCP | `modelcontextprotocol/typescript-sdk` | 13,869 | MIT | 2026-11-30 | Offizielles TS-MCP-SDK |
| Roblox Studio MCP | `boshyxd/robloxstudio-mcp` | 504 | MIT | 2026-06-06 | **ARCHIVIERT — nicht installieren!** |
| Agent-Orchestrierung | `langchain-ai/langgraph` | 45,865 | MIT | 2026-12-04 | Nicht installiert (0-CHF-Policy) |
| Agent-Orchestrierung | `crewAIInc/crewAI` | 61,533 | MIT | 2026-12-04 | Nicht installiert (0-CHF-Policy) |
| Offizielle Docs | `Roblox/creator-docs` | 935 | CC-BY-4.0 | 2026-12-05 | Primärquelle für APIs & Compliance |
| Luau Runtime | `lune-org/lune` | 1,007 | MPL-2.0 | 2026-11-30 | Nicht installiert (lokales `luau 0.748` aktiv) |
| Roblox Sync | `rojo-rbx/rojo` | 1,936 | MPL-2.0 | 2026-10-31 | Konfiguriert (`default.project.json`) |
| Community Bot | `Rapptz/discord.py` | 16,219 | MIT | 2026-09-07 | Nur für 16+-Community außerhalb von Roblox |
| Community Bot | `discordjs/discord.js` | 26,843 | Apache-2.0 | 2026-12-04 | Nur für 16+-Community außerhalb von Roblox |
| IaC / Deploy | `blake-mealey/mantle` | 117 | MIT | 2026-05-28 | Optionale Asset-Deploy-Referenz |

**Aktuell installierte & aktiv verifizierte Umgebung:** `luau / luau-compile / luau-analyze (0.748)`, `python3`, `ImageMagick (convert/identify)`, `git`, `gh`. Connected Apps: `keine`. Keine unnötige Software installiert.

---

## 5. Free-First Operating Policy (`CHF 0`) & Marketing Operating System

- **Strikt verboten:** Bezahlte Werbung/Ads, gekaufte Follower/Views, Fake-Spieler/Bots, Spam-DMs, ungefragte Massen-E-Mails, unautorisierte Live-Veröffentlichungen, kostenpflichtige APIs/Hosting/Plugins.
- **Persistentes Marketing-OS im Repository:**
  - `marketing/ops-state.json` — Backlog, Experimente, **Freigabe-Queue (`PENDING_HUMAN_APPROVAL` / `DRAFT` / `HOLD`)**, wöchentliche Review-Checkliste.
  - `marketing/competitor-tracker.json` — Strukturierte öffentliche Marktbeobachtung (`23` Spiele, regelmäßig manuell aktualisierbar unter Einhaltung der Plattform-Regeln & Rate-Limits).
  - `marketing/creator-partnerships.csv` — Zero-PII Outreach-Tracker (**automatisch geprüft: 0 private E-Mail-Adressen erlaubt!**).
  - `scripts/marketing-ops.py` — Validiert alle Dateien & Bildgrößen (`< 3 MB`) in Gate `[7/7]` von `run-tests.sh` und generiert kopierfertige 9:16-FFmpeg-Befehle (`--video-cmd`).
