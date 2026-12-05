# DAILY OPERATIONS CHECKLIST — STEAL & SURVIVE 2027

**Zeitaufwand (Solo-Entwickler):** ~**15–20 Minuten / Tag** *(nach Public Launch)*

- [ ] **1. Stabilität (3 Min.):** Roblox Creator Hub → *Error Report* & Server-Abstürze auf neue Spitzen prüfen.
- [ ] **2. DataStore & Käufe (3 Min.):** Falls Monetarisierung aktiv: fehlgeschlagene `ProcessReceipt`-Meldungen prüfen (`0` hängen gebliebene Fehler?).
- [ ] **3. Spieler-Feedback & Moderation (5 Min.):** Neue Kommentare im Roblox Community-Board & In-Game-`FeedbackService` lesen; freundliche Antworten geben; Regelverstöße gemäß `COMMUNITY-PLAYBOOK.md` moderieren.
- [ ] **4. Blocker-Check (2 Min.):** Neue `P0`/`P1`-Bugs sofort in `studio/blockers.json` erfassen (`python3 scripts/studio-ops.py --status`).
- [ ] **5. Content (optional, Mo/Mi/Sa — 5–10 Min.):** Geplanten echten Gameplay-Clip aus `CONTENT-CALENDAR-30-DAYS.md` manuell prüfen & veröffentlichen *(kein Auto-Publish!)*.
