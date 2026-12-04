# memory/ — Gemeinsames persistentes Gedaechtnis

Diese Dateien sind der geteilte Zustand des Teams (versioniert in Git):
- `shared-context.md` — langlebige Fakten ueber Shop, Marke, Ziele, Regeln.
- `task-board.md` — aktuelle Aufgabenverteilung und Status.
- `decisions-log.md` — Entscheidungen, Freigaben, Fehler/Recovery (mit Datum).

Agenten lesen zuerst hier und schreiben Ergebnisse zurueck. So ueberdauert Wissen
einzelne Sessions (persistent ueber Commits).
