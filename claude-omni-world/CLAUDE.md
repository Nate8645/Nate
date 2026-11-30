# CLAUDE OMNI WORLD — Arbeitsregeln (schlank)

- Berichte: Deutsch. Guardrails: CHF 0 · kein Paid-Fallback · kein Publish/Deploy · keine Secrets · keine erfundenen Ergebnisse.
- Routing (verifiziert): **Kimi k3.1-pro (free)** = Routine-Code/Content/Recherche · **Claude** = Koordination/Architektur/Security/QA · deterministische Skripte = Rechnen/DB/Validierung.
- Recovery: bei Start zuerst PROJECT-STATE.json + ROADMAP.md + SESSION-HANDOFF.md lesen; claude-mem nutzen.
- Kontext schlank halten: nur nötige Skills/Tools; keine Mega-Bundles; keine Wiederhol-Recherche (siehe KIMI-STATUS, BLOCKERS).

## PRIORITY OVERRIDE 2027 (SUPREME AUTONOMY FIRST)

Reihenfolge: (1) Auto-Handover Claude→Kimi via `omni/supervisor.py` [gebaut+getestet] · (2) 24/7 nur mit
real verifiziertem Hosting, sonst ehrlich als Grenze melden · (3) sichere iPhone-PWA, Owner-Befehle→echte Tasks ·
(4) Token-Optimierung (claude-mem/serena/context7/mcp-search) · (5) NVIDIA Supreme erst nach Autonomie-Infra
(nur real verifizierte freie Modelle, NVIDIA-MODELS.json) · (6) Original-Mission fortsetzen.
Harte Grenzen: CHF 0 · kein Paid-Fallback · kein bezahlter Trigger · kein unautorisiertes Deploy · keine Secrets ·
keine erfundenen Ergebnisse · alle Projekte/Checkpoints erhalten · Owner-Freigaben respektieren.
Supervisor-CLI: `python3 kimi_continue.py --set-claude-status unavailable|available` · `--supervise [--live]` ·
`--handover` · `--handback-prepare` · `--handback-confirm` · `--status`.
