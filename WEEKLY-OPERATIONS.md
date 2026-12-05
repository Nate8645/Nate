# WEEKLY OPERATIONS CHECKLIST — STEAL & SURVIVE 2027

**Zeitaufwand (Solo-Entwickler):** ~**2–3 Stunden / Woche** *(am besten Samstag/Sonntag)*

- [ ] **1. Analytics-Review (20 Min.):** Roblox Creator Hub 28-Tage-Metriken sichten (`DAU`, `D1`, `D2–7`, `D8–28`, `<60s` & `61–180s` Bounce Rate, Ø Session-Dauer, *Intentional Co-Play Days*, Tutorial-Abschluss). Nur echte `REAL_RUNTIME`-Daten eintragen!
- [ ] **2. Bugfix-Sprint & Tests (45 Min.):** Top-3-Bugs aus dem Backlog beheben → `bash scripts/run-tests.sh` (`0` Errors / `0` Warnings) → in Studio kurz prüfen → Patch-Notes schreiben.
- [ ] **3. Live-Event planen (15 Min.):** 1 faires Wochenend-Event aus den 10 `LiveEventCampaignService`-Templates mit echter UTC-Start-/Endzeit planen & im Community-Tab ankündigen.
- [ ] **4. Content-Batch aufnehmen (60 Min.):** 3 echte OBS-Gameplay-Clips aufnehmen → mit `python3 scripts/marketing-ops.py --video-cmd` (FFmpeg) auf `1080×1920` (9:16) bringen + `whisper.cpp` Untertitel für Mo/Mi/Sa vorbereiten.
- [ ] **5. Backup & Queue (10 Min.):** `BACKUP-PROJECT.ps1` / Git-Commit + `studio/task-queue.json` & `marketing/ops-state.json` aktualisieren (`python3 scripts/studio-ops.py --validate`).
