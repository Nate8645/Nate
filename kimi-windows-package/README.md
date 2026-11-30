# KIMI K3.1 PRO als Claude-Code-Backend (Windows-Paket)

Nutzt **NVIDIA Build** (OpenAI-kompatible API) mit dem verifizierten Modell
**`moonshotai/kimi-k3.1-pro`** als alternatives Backend für Claude Code —
**ohne** die bestehende Anthropic/Claude-Konfiguration zu verändern.

> **Verifiziert [V]:** Dein NVIDIA-Key kann `moonshotai/kimi-k3.1-pro` aufrufen
> (live gegen `GET https://integrate.api.nvidia.com/v1/models` geprüft, read-only).
> Dein Key wird **nirgendwo** in diesen Dateien gespeichert und **nie** angezeigt.

## Warum ein Paket für den PC statt im Cloud-Container?

Der Cloud-Container ist flüchtig und org-verwaltet — eine dauerhafte Backend-Umstellung
überlebt dort den Neustart nicht. Auf deinem Windows-PC ist sie dauerhaft und steht
offline bereit.

## Voraussetzungen

- **Node.js LTS** → https://nodejs.org
- Dein **NVIDIA Build API Key** (hast du)

## Installation (3 Schritte)

1. Diesen Ordner `kimi-windows-package` auf den PC kopieren.
2. PowerShell im Ordner öffnen und ausführen:
   ```powershell
   powershell -ExecutionPolicy Bypass -File setup.ps1
   ```
   Der Key wird **verborgen** abgefragt (`Read-Host -AsSecureString`) und nur lokal
   nach `%USERPROFILE%\.claude-code-router\config.json` geschrieben.
3. Claude Code mit Kimi starten:
   ```powershell
   ccr code
   ```

## Nur verifizieren (ohne Installation, kostenlos, read-only)

```powershell
powershell -ExecutionPolicy Bypass -File setup.ps1 -VerifyOnly
```

Listet die aufrufbaren Kimi-Modelle deines Keys (keine Textgenerierung, keine Kosten).

## Wie es funktioniert

Claude Code spricht das **Anthropic-Messages-Protokoll**. NVIDIA/Kimi spricht das
**OpenAI-Protokoll**. `claude-code-router` (`@musistudio/claude-code-router`) übersetzt
dazwischen (`transformer: openai`) und leitet Anfragen an
`https://integrate.api.nvidia.com/v1/chat/completions`.

- **Tool Calling:** Kimi K2/K3-Familie unterstützt OpenAI-Function-Calling → Claude Codes
  Werkzeuge/MCP funktionieren über den Router grundsätzlich. **Zuverlässigkeit/Verhalten
  weichen modellbedingt ab** und sollten mit einem kleinen echten Testlauf geprüft werden.
- **Original bleibt erhalten:** `ccr code` nutzt Kimi; `claude` nutzt weiterhin Anthropic
  unverändert. Rückwechsel = ein Wort.

## Freie Limits (zu prüfen)

NVIDIA Developer Program bietet kostenlose Entwickler-Credits nach Registrierung. Die
genauen Rate-/Credit-Limits stehen in deinem NVIDIA-Build-Konto (sie ändern sich und
sind kontoabhängig) — bitte dort einsehen, bevor Dauerlast gefahren wird.

## Sicherheit

- Kein echter Key in `config.example.json` (Platzhalter `PASTE_YOUR_KEY_LOCALLY`).
- `setup.ps1` fragt den Key sicher ab, schreibt ihn nur in deine lokale Router-Config.
- **Nichts committen**, was den echten Key enthält (`config.json` niemals ins Repo).
