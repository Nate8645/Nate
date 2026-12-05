# FIRST SEVEN DAYS LAUNCH PLAN — STEAL & SURVIVE 2027 (`v2.5.0-rc1`)

**Stand:** `2026-12-05` · **Freigabebedingung:** **KEIN Public-Launch**, bevor **Gates 11 (Studio Visuell), 12 (Studio Multiplayer 2/4/8), 13 (Testkäufe falls Produkt-IDs aktiv) & 14 (Private Beta)** bestanden sind!

---

## Tag 1 — Kontrollierter Release & Stabilitäts-Monitoring
- Place nach bestandener Private Beta auf **Public** schalten *(nur mit deiner ausdrücklichen Freigabe!)*.
- **2–5 custom `1920×1080` Thumbnails** aktiv im Home-Tab (`< 3 MB`, Pflicht seit 19.10.2026!).
- **Erste 2 Stunden aktiv beobachten:** Server-Logs, `F8`-DevDiagnostics, `TechnicalErrors`, DataStore-Speicherrate, `<60s`-Bounce-Rate.
- **Notfallplan:** Bei kritischem DataStore-/Exploit-Bug sofort `LiveOpsService` / Place-Wartung aktivieren statt fehlerhafte Daten anzuhäufen.

## Tag 2 — Spieler-Feedback & kritische Fixes
- Alle ersten Kommentare, Bug-Reports und Verwirrungspunkte im Tutorial sammeln.
- **Nur** gezielte, sichere Hotfixes veröffentlichen (`bash scripts/run-tests.sh` vor jedem Publish!).
- Transparente kurze Patch-Notes im Roblox Community-Tab veröffentlichen *(auf Deutsch & Englisch)*.

## Tag 3 — Organischer Content & Onboarding-Optimierung
- Erstes kurzes echtes Gameplay-Video (`#1` *Erste 10 Sekunden* + `#21` *Neulings-Schild*) manuell veröffentlichen.
- Prüfen: Wie viele neue Spieler erreichen *First Creature* (`< 60s`) und *First Base Upgrade* (`< 5m`)?
- Optional erstes harmloses UX-Experiment (`exp_spawn_layout_v1`) **nur bei ausreichendem Traffic & deiner Freigabe** planen.

## Tag 4 — Kooperatives Gameplay hervorheben
- Fokus auf **Intentional Co-Play Days** (wichtiges Roblox-Discovery-Signal!):
  - 2P-/4P-Koop-Missionen & kostenlosen Freunde-Bonus (`+10 %` bis `+40 %`) im Community-Post erklären.
  - Video `#38` (*+40 % Freunde-Bonus*) teilen.
  - Erinnern: **Kein** automatischer Invite-Spam — nur freiwilliges Einladen via Roblox-Menü!

## Tag 5 — Erste Community-Challenge
- Erste ruhige, faire Kampagne planen (`LiveEventCampaignService`: **`golden_creature_festival`**, `48 h`, echte UTC-Start-/Endzeit, **kein** Fake-Countdown!).
- Kurze Vorankündigung (Text + `update_announcement_banner_1920x1080.jpg`).

## Tag 6 — Kreaturen- & Basis-Progression-Showcase
- Community-Aktion: Spieler kommentieren ihre Lieblingskreatur (1–100) & ihr Wunsch-Theme.
- Gameplay-Clip `#37` (*Void Titan Co-op Boss*) veröffentlichen; sicherstellen, dass Server-FPS bei vollen 8-Spieler-Servern stabil bleiben.

## Tag 7 — Performance-, Retention- & Community-Review
- **Wochenbericht #1 erstellen** (ausschließlich `REAL_RUNTIME` / Roblox Creator Hub Daten):
  - Unique Players, DAU, Ø Session-Dauer, `<60s` / `61–180s` Bounce, Tutorial-%, D1-Retention, Top-Bugs, Server-Frame-Zeit.
  - **Noch KEIN voreiliger Thumbnail-Wechsel** bei `< 1.000` täglichen Spielern (Stichprobe sonst zu klein!).
- Top-3-Ziele für Woche 2 in `marketing/ops-state.json` festlegen.
