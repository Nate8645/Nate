# DEVELOPMENT BACKLOG — STEAL & SURVIVE 2027 (`v3.0.0-rc1` → `v3.1.0`)

**Maschinenlesbare Quelle:** `studio/task-queue.json` · Prüfen mit `python3 scripts/studio-ops.py --status`  
**Grundsatz:** *Launch-kritische Arbeit (`v3.0.0`) ist **strikt** von optionalem Nach-Launch-Content (`v3.1.0`) getrennt!*

---

## Track A — `v3.0.0` Global Launch *(P0 / P1 / P2 — vor Public Release)*

| ID | Prio | Aufgabe | Gate | Kosten | Status |
|---|:---:|---|---:|---:|---|
| `LAUNCH-01` | **P0** | Echter Roblox Studio `F5` Solo-Akzeptanztest (`STUDIO-FINAL-TEST-GUIDE-DE.md`) | 16 | `0 CHF` | `PENDING_OWNER_VERIFICATION` |
| `LAUNCH-02` | **P1** | Echter Roblox Studio Local Server Test (`2 / 4 / 8` Spieler) + QA-Script | 17 | `0 CHF` | `PENDING_OWNER_VERIFICATION` |
| `LAUNCH-03` | **P1** | Privater Roblox-Publish + Content Ratings Q1 (*16+ FREE Tier*) | 18 | `0 CHF` | `PENDING_OWNER_APPROVAL` |
| `LAUNCH-04` | **P1** | Echte DataStore Save/Reload-Prüfung (Private Published Server) | 19 | `0 CHF` | `PENDING_OWNER_VERIFICATION` |
| `LAUNCH-07` | **P1** | Kontrollierte Closed Beta (~10 vertrauenswürdige Tester, `PRIVATE-BETA-GUIDE.md`) | 21 | `0 CHF` | `PENDING_OWNER_APPROVAL` |
| `LAUNCH-05` | **P2** | 36 originale WAVs hochladen *(gratis: 100/30d Quote)* & `AssetId`s setzen | 16 | `0 CHF` | `PENDING_OWNER_ACTION` |
| `LAUNCH-06` | **P2** | Optional: bis zu `21` Passes/DevProducts anlegen + Studio-Testkäufe | 20 | `0 CHF` | `PENDING_OWNER_APPROVAL` |
| `LAUNCH-08` | **P2** | `2–5` Custom-Thumbnails (`<3 MB`) hochladen & echtes OBS-Footage/Trailer aufnehmen | 14 | `0 CHF` | `PENDING_OWNER_ACTION` |
| `LAUNCH-09` | **P2** | **Entscheidung:** Erweiterung auf *Roblox Kids & Select* (5–15 J.) | 18 | *opt. `1,000 R$` erstattbar / Abo* | `HOLD_REQUIRES_COST_DECISION` |
| `LAUNCH-10` | **P0** | Ausdrückliche finale Owner-Freigabe für Public Launch | 23 | `0 CHF` | `PENDING_OWNER_APPROVAL` |

---

## Track B — Erstes großes Nach-Launch-Update: **`v3.1.0 — RIFT INVASION`** *(STARK GETRENNT — verzögert Launch NICHT!)*

**Startbedingung:** Erst nach stabilem `v3.0.0`-Launch, ausgewertetem 72h-/7d-Feedback und `0` offenen P0/P1-Bugs.

| ID | Prio | Geplanter Inhalt (Entwurf — alle kostenlos / 0 % P2W!) | Verantwortliche Rolle |
|---|:---:|---|---|
| `V31-01` | P3 | **+6 neue originale Rift-Invasion-Kreaturen** (`100 → 106` Arten, je `Mk.I→Mk.III`) | Creature Designer (#27) |
| `V31-02` | P3 | **Neues kooperatives Multi-Wellen-Event `Rift Surge`** (geteilte Server-Belohnung + Gratis-Trophäe) | Event Manager (#51) |
| `V31-03` | P3 | **Native-Speaker-Review** für die `11` markierten Sprachen (`localization/*.csv`) | Localization Specialist (#54) |
| `V31-04` | P3 | **3 neue Erkundungs-Herausforderungen** (Skybridge-Time-Trial, 4-Biom-Sprint, Relikt-Kette) | Level Designer (#26) |
| `V31-05` | P3 | **+2 Basis-Kosmetiken** (1 komplett kostenlos erspielbar, 1 optionales Cosmetic-Prism-Item) | 3D Artist (#28) |
| `V31-06` | P3 | **+5 neue Achievements & Gratis-Belohnungen** (Codex-Meilenstein, Koop-Held, Defense-Pro) | Retention Specialist (#41) |
| `V31-07` | P3 | **Performance- & Community-Wunsch-Feinschliff** auf Basis echter GT-1030-/Mobile-Telemetrie | Performance Engineer (#18) |

---

## Standard-Engineering-Workflow (Bug → Release)
1. **Erkennen:** Feedback/Analytics/Logs prüfen → in `studio/blockers.json` mit `P0–P3` erfassen.
2. **Priorisieren:** `P0` sofort, `P1` vor nächstem Release, `P2/P3` in Backlog.
3. **Umsetzen:** Minimaler, isolierter `--!strict` Fix auf `arena/b75b80b7-nate`.
4. **Testen & Auditieren:** `bash scripts/run-tests.sh` (`0` Errors, `0` Warnings) + gezielter Regressionstest.
5. **Release Candidate bauen:** Version in `Constants.luau` erhöhen → `.rbxlx` + `SourceKit.zip` → Studio-Prüfung → Owner-Freigabe.
