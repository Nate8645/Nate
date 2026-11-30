# ROADMAP (inkrementell, ressourcenbewusst)
## Stufe 1 — OMNI CORE (machbar, naechster Bau)
- [ ] SQLite-Schema: employees, departments, tasks, tech_registry, settings
- [ ] Seed: 100 Mitarbeiter-Datensaetze (IDs/Namen/Rollen/Dept) + 60 Abteilungen + 9.900 archiviert (nur Daten)
- [ ] Task-Queue (Prioritaet/Deps/Status) + deterministischer Scheduler
- [ ] 18 Modi als echte Funktionen (mit Permission-Grenzen) + Emergency-Stop
- [ ] Mobiles Dashboard, liest NUR echten DB-State (sonst "NOT CONNECTED")
- [ ] Tests (unittest/E2E, stdlib)
## Stufe 2 — Intelligenz-Layer (bounded)
- [ ] Kimi fuer Routine-Tasks (free), Claude fuer Koordination/QA; Task->Ergebnis messbar
- [ ] Tech-Discovery (rate-limit-bewusst) befuellt Registry schrittweise
## Stufe 3 — 3D (nur falls Ressourcen)
- [ ] Low-Poly Three.js Rapperswil-Skizze (OSM-Daten, Lizenz beachten) — KEIN Blender/GPU
