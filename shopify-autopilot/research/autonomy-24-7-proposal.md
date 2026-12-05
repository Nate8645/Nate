# 24/7-Betrieb — konkreter Vorschlag (wartet auf Zustimmung)

> Erstellt NICHTS automatisch. Ein Scheduled Task verbraucht Abo-Nutzung (Token) ->
> daher erst nach ausdruecklicher Zustimmung ("keine zusaetzlichen Kosten ohne Zustimmung").

## Vorschlag A (empfohlen, nutzt bestehendes Abo, kostenlose Infra)
- Ein **Claude Code Scheduled Task**, der periodisch `/autopilot` aufruft:
  - Fahrplan z. B. 1x taeglich (nicht zu haeufig; sehr kurze Crons werden abgelehnt).
  - Laeuft in Anthropics Cloud -> unabhaengig von Handy/PC.
  - Jeder Lauf: offene Queue (orchestration/queue.json) abarbeiten, Checkpoint, Ergebnisse committen.
- Automatische Wiederaufnahme: `autopilot.py recover` + Checkpoints; fehlgeschlagene Aufgaben -> BLOCKED mit Grund.
- Kosten: innerhalb deines Abos (Token-Nutzung), keine zusaetzlichen Dienste.

## Was ich dafuer von dir brauche
- Dein "Ja" zum Anlegen des Scheduled Task (Frequenz bestaetigen, Default: 1x/Tag).

## Grenzen (ehrlich)
- Vollautonome Shop-Writes bleiben gesperrt: der Task bereitet Freigabe-Pakete vor, schaltet aber
  Ads/Preise/Produkte nicht selbst live.
- Pro-Plan-Limits fuer Scheduled Tasks sind offiziell nicht dokumentiert.
