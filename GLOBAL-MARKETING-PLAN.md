# GLOBAL MARKETING ACTIVATION PLAN — STEAL & SURVIVE 2027 (`v3.0.0-rc1`)

**Konsolidierte Übersicht für Phase 10** · **Budget:** **`CHF 0`** *(strikte Zero-Cost-Policy!)*  
**Status:** Infrastruktur, Skripte & Concept Art **fertig** · Externe Veröffentlichungen & echte Videos **`PENDING`** *(erfordern echtes OBS-Gameplay-Footage & deine ausdrückliche Freigabe!)*

---

## 1. Striktes Zero-Cost- & Integritäts-Versprechen
- **0 CHF bezahlte Werbung / Ads** · **0 gekaufte Follower / Views** · **0 Fake-Roblox-Traffic / Bots** · **0 automatisierter Spam** · **0 Auto-Publish** (`"auto_publish_enabled": false` in `marketing/ops-state.json`).

---

## 2. Konsolidierte Bausteine (alle im Repository einsatzbereit)

| Baustein | Detail-Dokument / Datei | Umfang | Produktionsstatus |
|---|---|---|---|
| **50 TikTok-Video-Konzepte** | `TIKTOK-CONTENT-FACTORY.md` | 50 komplette Konzepte (Hook, Footage, Text, Schnitt, Dauer, Hashtags, CTA) | **Skripte fertig** · Clips `PENDING` |
| **30-Tage-Content-Kalender** | `CONTENT-CALENDAR-30-DAYS.md` | Tag 1–30 **+ Solo-Prioritätsspur (`3×/Woche`, Mo/Mi/Sa)** | **Fertig geplant** |
| **YouTube Shorts & Reels Strategie** | `TIKTOK-CONTENT-FACTORY.md` §1 | `1080×1920` (9:16), Safe-Zones (`240px` oben / `360px` unten), kein Fremd-Wasserzeichen | **Vorlage fertig** (`vertical_9x16_template_1080x1920.jpg`) |
| **Trailer (`15s / 30s / 60s`)** | `TIKTOK-CONTENT-FACTORY.md` §3 | Komplette Shot-List + OBS-Settings für GT 1030 / 8 GB RAM | **`PENDING` (echtes Footage nötig)** |
| **Echte Video-Pipeline (`FFmpeg`)** | `scripts/marketing-ops.py --video-cmd` | Fertiger 9:16-Crop/Blur/Subtitle-Befehl (`OBS` + `FFmpeg` + `whisper.cpp`, 0 CHF) | **CLI bereit** *(FFmpeg auf Creator-PC)* |
| **Roblox Discovery & SEO** | `ROBLOX-DISCOVERY-PLAN.md` | 28-Tage-Discovery-Update *(Juni 2026)*, 5 Titel-Varianten, Custom-Thumbnails | **Fertig** |
| **Branding & 6 Thumbnails** | `BRAND-GUIDELINES.md` + `roblox_ready_v25/` | 6× `1920×1080` (`< 375 KB`), Icon `512×512` + `150×150`, Avatar, Banner | **Concept Art fertig** *(ehrlich gelabelt!)* |
| **Erste Launch-Woche** | `LAUNCH-WEEK-PLAN.md` | Tag-1-bis-7 organischer Startplan | **Fertig** |
| **Community-Ankündigungen & Safety** | `COMMUNITY-PLAYBOOK.md` | Nov.-2026-Standards (`0` In-Game-Fremdlinks, 16+ Social Links), FAQ, Moderation | **Fertig** |
| **Creator Outreach (organisch)** | `CREATOR-OUTREACH-TEMPLATES.md` + `marketing/creator-partnerships.csv` | EN/DE-Vorlagen für Micro-Creator (`1K–25K`), Zero-PII (`0` private E-Mails) | **Entwurf** (`NOT_CONTACTED`) |
| **Marktbeobachtung (`23` Spiele)** | `marketing/competitor-tracker.json` | 23 relevante Roblox-Spiele 2026 (Visits, CCU, Like-%, Differenzierung) | **Verifiziert (`2026-12-05`)** |

---

## 3. Schnellbefehl auf dem Creator-PC (echtes Gameplay → 9:16 Short)
```bash
# 1. Validierung der gesamten Marketing-Infrastruktur:
python3 scripts/marketing-ops.py --validate

# 2. Kopierfertigen FFmpeg-Befehl für 1080x1920 Vertical Clip erzeugen:
python3 scripts/marketing-ops.py --video-cmd --input raw_obs.mp4 --output short_01.mp4 --subs short_01.srt
```
*(Keine Fake-Gameplay-Videos und keine Fake-Spielerreaktionen generieren — ausschließlich echtes aufgenommenes Gameplay nach bestandenem Studio-F5-Test verwenden!)*
