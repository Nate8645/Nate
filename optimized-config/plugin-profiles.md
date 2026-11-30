# Plugin-Profile (reversibel) — Phase 3 / Mission 1

> **Blocker [V]:** Der Plugin-Satz ist **org-synchronisiert** (`penguinModeOrgEnabled: true`),
> `installed_plugins.json` ist `{}` → die Aktivierung/Deaktivierung wird **zentral/remote**
> verwaltet, nicht in einer im Container sicher schreibbaren Datei. Ich habe daher **nichts
> live deaktiviert** (Risiko Desync des verwalteten Satzes). Diese Profile sind **anwendungsfertig**
> und voll reversibel: in den persönlichen/Org-Settings bzw. per `/plugin` anwenden.
> **Backups [V]:** `~/.claude/backups/.claude.json.backup.*` (automatisch, mehrere Stände).

## Profil A — LIGHTWEIGHT (max. Token-Ersparnis)
Aktiv lassen: `ultra-enterprise-os`, `mem`(claude-mem), `context7`, `serena`, `project-starter`.
Alles andere deaktiviert. Zweck: schnelle, günstige Routine-/Dev-Arbeit.

## Profil B — BALANCED (Standard-Empfehlung)
Zusätzlich zu A: `mcp-search`, `the-blueprint`, `superpowers`, `firecrawl`,
ein Browser-Tool (`browser-use` ODER `playwright`), `nate-os`.
Deaktiviert: die Mega-Bundles `ecc`, `nate-suite`, `everything-code`, `agents-collection`,
`omniroute`, `design-skillstack`, `code-official-plugins`, `awesome-claude-plugins`, `mem0`(defekt).

## Profil C — MAX CAPABILITY (alles, wie heute)
Nichts deaktiviert. Höchster Token-/Latenz-Overhead. Nur für Sonderfälle.

## Anwenden / Zurücksetzen
- Anwenden: gewünschtes Profil in den Claude-Code-Plugin-Einstellungen aktivieren.
- Zurücksetzen: Profil C = Ausgangszustand (1-Klick), keine Fähigkeit geht verloren
  (nur deaktiviert, nicht gelöscht). On-demand-Reaktivierung jederzeit möglich.

## Gemessener Proxy (Before) [V]
Agenten 767 Dateien / 369 eindeutig · Skills 2 072 / 1 036 · Commands 868 / 323.
Mega-Bundles `ecc` (1 624) + `nate-suite` (919) = Hauptlast.
**After-Messung** erst nach Anwendung möglich (keine erfundenen %).
