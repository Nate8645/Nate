# Recherche: 24/7-Betrieb (kostenlos) & zusaetzliche MCP/Plugins

> Stand 2026-12-05. Quellen am Ende. Ehrliche Kern-Erkenntnis zuerst.

## Kernwahrheit (wichtig)
Ein Team aus 15 LLM-Agenten 24/7 laufen zu lassen hat zwei Teile:
1. **Scheduling/Hosting** — dafuer gibt es echte kostenlose/bereits bezahlte Wege.
2. **LLM-Ausfuehrung (Tokens)** — das ist NICHT gratis. Jede Agenten-Aktion kostet
   Modell-Tokens (Claude-Abo-Nutzung oder API-Credits). "Kostenlos" gilt fuer Code,
   Queue und Hosting-Huelle, nicht fuer die Denkleistung des Modells.

## Dauerbetrieb (Handy/PC aus)
- **Claude Code Routines / Web Scheduled Tasks** laufen auf Anthropics Cloud, also auch
  bei ausgeschaltetem Geraet. Benoetigt bezahlten Plan (Pro/Max/Team/Enterprise), zaehlt
  gegen die Account-Nutzung; sehr haeufige Crons werden abgelehnt (z. B. */30 war im Beispiel
  abgelehnt). Genaue Pro-Plan-Limits sind offiziell nicht dokumentiert -> als unbestaetigt behandeln.
  -> Empfehlung: Dieser Weg ist der realistischste "immer an"-Pfad INNERHALB deines bestehenden
     Abos (keine zusaetzlichen Kosten). Ein Scheduled Task ruft z. B. `/autopilot` periodisch auf.
- **GitHub Actions (cron `schedule`)**: kostenlose Minuten fuer dein Konto; kann Claude headless
  (`-p`) starten. ABER: braucht einen Anthropic-API-Key (Token-Kosten) als Secret. Gut fuer
  periodische Repo-Arbeit (Checkpoints committen, Reports erzeugen).
- **Render / Fly.io / Cloudflare Workers (Free-Tiers)**: koennen einen kleinen Dauer-Worker
  hosten, der die Queue abarbeitet. Auch hier: LLM-Calls = Token-Kosten. (Konkrete Free-Tier-
  Limits der Anbieter noch separat zu verifizieren.)

## Empfohlene, kostenfreie Architektur fuer DIESES Projekt
1. Zustand lebt im Git-Repo (`orchestration/queue.json`, `checkpoints/`) — $0, persistent.
2. Steuerung ueber **Claude Code Scheduled Task** (bestehendes Abo), der `/autopilot` fahrplanmaessig
   ausfuehrt; Ergebnisse werden committet -> ueberdauert Geraete-Aus.
3. Optional GitHub Actions nur fuer billige, deterministische Schritte (Checkpoint/Report-Commit).
-> Keine neuen kostenpflichtigen Dienste noetig. Zusaetzliche LLM-Token-Nutzung bleibt im Abo.

## Zusaetzliche MCP/Plugins (Kandidaten, vor Nutzung je Anbieter pruefen)
- **Shopify (offiziell)**: bereits in dieser Umgebung konfiguriert (aktuell Re-Auth noetig).
  Storefront-MCP = lesend/Cart; fuer tiefe Admin-Automatisierung Admin-API-Scopes noetig.
- **Klaviyo MCP**: E-Mail/Lifecycle-Marketing, hat Free-Plan (fuer Rolle `sa-marketing`).
- **Community-Shopify-MCP-Server** (Produkte/Bestand/Orders/Kunden): als Ergaenzung moeglich.
- **Hinweis**: Viele Quellen sind anbieter-nah; Preise/Scopes vor Einsatz direkt beim Anbieter pruefen.
  Keine kostenpflichtige Aktivierung ohne deine Freigabe.

## Noch offen / zu verifizieren
- Genaue Free-Tier-Limits (GitHub Actions Minuten, Render/Fly/Cloudflare).
- Pro-Plan-Limits fuer Scheduled Tasks (offiziell undokumentiert).
- Admin-API-Scopes des verbundenen Shops (nach Shopify-Re-Auth).

## Quellen
- https://code.claude.com/docs/en/web-scheduled-tasks.md
- https://code.claude.com/docs/en/routines.md
- https://claude.com/blog/introducing-routines-in-claude-code
- https://betterstack.com/community/guides/ai/claude-code-routines/
- https://checkoutpage.com/blog/best-mcp-servers-for-ecommerce
- https://ecommerceguide.com/mcp/shopify/
- https://apps.shopify.com/shopmcp
- https://trueprofit.io/blog/best-mcp-servers
