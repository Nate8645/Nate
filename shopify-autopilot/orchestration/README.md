# orchestration/ — Persistente Autonomie-Infrastruktur

Reines Python-Stdlib (kostenlos). Alle Zustaende sind Dateien, versioniert in Git.

- `autopilot.py` — CLI fuer Queue, Agentenkommunikation, Checkpoints, Recovery.
- `queue.json` — persistente Aufgabenwarteschlange (atomar geschrieben).
- `seed_tasks.json` — Start-Aufgaben aus der CEO-Verteilung.
- `messages.log` — append-only Agentenkommunikation + Event-Log.
- `checkpoints/` — Snapshots inkl. `LATEST.json` fuer Recovery.
