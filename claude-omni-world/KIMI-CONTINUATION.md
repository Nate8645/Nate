# KIMI CONTINUATION — unabhängige Weiterführung ohne Claude

Wenn **Claude (Opus 4.8)** sein Nutzungslimit erreicht, übernimmt **Kimi K3.1 Pro**
(NVIDIA Build, verifiziert free) die **autorisierte Routine-Entwicklung** eigenständig
weiter — **ohne** aktive Claude-Session. Teil der Master Mission, kein Neustart.

## Komponenten (neu, stdlib-only, CHF 0)

| Datei                        | Zweck                                                                                                                                                                 |
| ---------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `omni/kimi_client.py`        | Minimaler NVIDIA-Build-Client (nur `integrate.api.nvidia.com`). Key aus env/Proxy, nie geloggt. **Guard: blockt jede Nicht-NVIDIA-URL → kein Paid-Fallback möglich.** |
| `omni/continuation.py`       | Handover-Snapshot, Recovery, autorisierter Kimi-Worker + Guardrails. Kein `import anthropic`, kein Claude-Endpoint.                                                   |
| `kimi_continue.py`           | Eigenständiger Entrypoint. Läuft im Container, per Trigger **oder auf dem Windows-Paket**.                                                                            |
| `tests/test_continuation.py` | 20 Dry-Tests + Guards + **Live-Smoke** gegen echtes Kimi.                                                                                                             |

## Was Kimi allein darf / nicht darf (hart im Code)

- **Erlaubt:** `research`, `document`, `content`, `learn` — Tasks, die schon in der DB-Queue stehen; Ergebnis wird in die DB geschrieben, keine externen Seiteneffekte.
- **Verboten:** `build`/`design`/`decision`/`deploy`/`security`, Publish, Spend, Self-Grant von Rechten, Betrieb bei aktivem Emergency-Stop. Diese bleiben für Claude/Mensch reserviert.

## Erhaltener Zustand über den Handover (preserve, nicht neu bauen)

SQLite-DB (employees, tasks, tech_registry, inventions, messages, decisions, settings) ·
`HANDOVER.json`-Checkpoint (inkl. **git HEAD**) · `COOPERATION-LOG.md` · Git-Stand ·
Projektgedächtnis (`PROJECT-STATE.json`, `MASTER-MISSION.md`, `ROADMAP.md`).

## Ablauf

```bash
# 1) Claude übergibt (schreibt Checkpoint, setzt operator=kimi)
python3 kimi_continue.py --handover --reason claude_usage_limit
# 2) Später, frischer Prozess OHNE Claude: wiederherstellen + arbeiten
python3 kimi_continue.py --live --max 3      # echte Kimi-Calls (free)
python3 kimi_continue.py                      # dry (deterministisch, ohne Netz)
# 3) Status
python3 kimi_continue.py --status
```

## Verifiziert (2026-11-30)

- Dry-Suite: **20 passed, 1 skipped**; Gesamt inkl. Core/Orchestration: **31 Tests grün**.
- **Live-Smoke bestanden**: echtes Kimi (`moonshotai/kimi-k3.1-pro`) hat eine Research-Task
  über NVIDIA Build abgeschlossen, Ergebnis in DB, `operator=kimi`, `cost_chf=0`,
  kein Claude im Pfad. Kimi deklarierte Offline-Grenzen selbst (keine erfundenen Live-Daten).

## Ehrliche Grenze (nicht als „fertig" behauptet)

Echter **24/7-Dauerbetrieb** braucht einen Prozess, der `kimi_continue.py` wiederholt
startet. Optionen: (a) das **Windows-Paket** (`../kimi-windows-package`, dauerhaft, free),
(b) ein geplanter Trigger — der im Cloud-Container **kostenpflichtig** wäre und daher
**Freigabe** braucht (CHF-0-Regel). Ohne Trigger läuft Kimi pro manuellem/getriggertem
Start bis `idle`/Budget. Das System selbst ist unabhängig von Claude; nur der _Takt_
eines Dauerlaufs ist das verbleibende, offen deklarierte Gate.
