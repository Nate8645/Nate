# CLAUDE.md — Project-Level Instructions (`STEAL & SURVIVE 2027`)

> **Scope:** Root-Level Projektkonventionen ausschließlich für **`STEAL & SURVIVE 2027`** (`Nate8645/Nate`, Branch `arena/b75b80b7-nate`).  
> Bestehende Konfigurationen unter **`.claude/`**, **`.claude-plugin/`** und **`ultra-enterprise-os/`** bleiben vollständig unberührt und dürfen nicht verändert oder überschrieben werden.

## 1. Projektstatus & Schnellstart
- **Aktueller Release Candidate:** **`v3.0.0-rc1` (`GLOBAL LAUNCH 2027`)** — Pre-Release (`RELEASE_CHANNEL = "PRE_RELEASE_RC"`).
- **Pflicht-Kommando vor jedem Commit/Release:**
  ```bash
  bash scripts/run-tests.sh
  ```
  Prüft `luau-compile` (`98` Dateien), `luau-analyze --mode=strict` (`14` Module), `static-security-audit.py` (Source + `.rbxlx` XML), **11 Luau-`0.748`-VM-Suiten (`1,166` Tests)**, `.rbxlx` + `SourceKit.zip` Build, 3 Offline-Simulatoren, 13-Sprachen-CSV (`--check`), `marketing-ops.py --validate` und `studio-ops.py --validate`.
- **Projektgedächtnis & Aufgaben-Queue laden:**
  1. Lies `PROJECT_MEMORY.md` und `BLOCKERS.md`.
  2. Führe `python3 scripts/studio-ops.py --status` und `--next-task` aus.

## 2. Verbindliche Leitplanken
- **Budget `CHF 0`:** Keine bezahlten APIs, Ads, Plugins, Hosting oder automatischen Robux-Käufe ohne ausdrückliche Owner-Genehmigung.
- **Branch-Treue:** Immer ausschließlich auf `arena/b75b80b7-nate` arbeiten. **Niemals force-pushen.**
- **Keine unautorisierten externen Aktionen:** Niemals live auf Roblox veröffentlichen, Social-Media-Posts absetzen, Creator kontaktieren, Fake-Produkt-/Asset-IDs eintragen oder A/B-Experimente in Produktion aktivieren ohne ausdrückliche Freigabe.
- **Ehrlichkeit:** Keine erfundenen Spielerzahlen, Umsätze, Subagenten, 24/7-Daemons oder Studio-FPS. Offline-VM-Tests ersetzen niemals echtes Roblox Studio (Gates 16–23). Nicht aus Studio stammende Bilder immer als **Promotional Concept Art** kennzeichnen.
- **Unveränderliche Code-Regeln:** `--!strict` wo möglich · `0` sichtbares `Neon`/`ForceField`/`Glass` · `0` Z-Fighting (`>= 0.14` Studs) · `12` Modal-Panels in `PanelsController` · `55` Keys in `Remotes.Names` · `100` Kreaturen bewahren · `HAS_PAID_RANDOM_ITEMS = false` · `0` In-Game-Social-URLs.
- **Nach-Launch-Arbeit (`v3.1.0 RIFT INVASION`):** Strikt getrennt in `DEVELOPMENT-BACKLOG.md` & `studio/task-queue.json` halten — niemals den `v3.0.0`-Launch verzögern!
