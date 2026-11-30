# SESSION-HANDOFF — guenstig in frischer Session fortsetzen

1. Neue, schlanke Claude-Code-Session oeffnen (weniger geladener Plugin-Kontext = deutlich billiger).
2. Diese Dateien lesen: PROJECT-STATE.json, ROADMAP.md, MASTER-MISSION.md, KIMI-STATUS.md, BLOCKERS.md.
3. Mit ROADMAP Stufe 1 (OMNI CORE) starten — deterministisch bauen, Kimi(free) fuer Routine, Claude fuer QA.
4. Guardrails bleiben: CHF 0, kein Publish/Deploy, keine erfundenen Ergebnisse, Emergency-Stop.
5. OHNE Claude weiter (Limit erreicht): KIMI-CONTINUATION.md lesen, dann
   `python3 kimi_continue.py --handover` (Claude -> Kimi, Checkpoint) und spaeter
   `python3 kimi_continue.py --live` (Kimi fuehrt autorisierte Routine-Tasks aus, free).
   Hinweis: Plugin-Satz ist org-synchronisiert -> Entschlackung nur in den Settings moeglich (siehe ../optimized-config/plugin-profiles.md).
