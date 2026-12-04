# SKILLS_REGISTRY.md — Integrierte Skills & MCP-Workflows

| Skill-Name | Speicherort / Herkunft | Status | Zweck |
|---|---|---|---|
| **`steal-survive-roblox`** | `.claude/skills/steal-survive-roblox/SKILL.md` | **NEU & AKTIV (lokal)** | Projektspezifischer Skill für STEAL & SURVIVE 2027: Architektur-Invarianten, Fair-Heist-Regeln, Hinzufügen neuer Kreaturen (bis 100+), Monetarisierungs-Guardrails & lokaler 6-Gate-Testbefehl. |
| **`ultra-enterprise-os`** | `.claude/skills/ultra-enterprise-os/` & `ultra-enterprise-os/` | **BESTEHEND (erhalten)** | 5-Phasen-Betriebsprotokoll & generativer Rollenkatalog (unverändert beibehalten). |
| **`cod`** | `.claude/skills/cod/SKILL.md` | **BESTEHEND (erhalten)** | Code-on-Demand Projekt-Skill (unverändert beibehalten). |
| **`rbx-open-cloud-usage`** | Offizieller Roblox Studio Built-in MCP Server (Nov 2026) | **BEREIT FÜR LOKALES STUDIO** | Automatisch aktiv sobald dein lokaler MCP-Client mit Studio verbunden ist: ruft Open Cloud APIs sicher via `open_cloud_invoke` ohne API-Key auf. |
| **`rbx-permissions`** | Offizieller Roblox Studio Built-in MCP Server (Nov 2026) | **BEREIT FÜR LOKALES STUDIO** | Ermittelt minimale benötigte Open-Cloud-Scopes & fragt gezielt nur fehlende Rechte an. |
| **`rbx-import-asset`** | Offizieller Roblox Studio Built-in MCP Server (Nov 2026) | **BEREIT FÜR LOKALES STUDIO** | Importiert, prüft & repariert optionale externe 3D-Modelle (GLB/FBX aus Blender) für spätere Updates (v1.2+). |

### Hinweis zur lokalen Aktivierung der Roblox-MCP-Skills
1. Kopiere `.mcp.json.example` nach `.mcp.json` (auf deinem Windows- oder macOS-PC).
2. Öffne Roblox Studio → **Assistant → `…` → Manage MCP Servers → Enable Studio as MCP server**.
3. Konfiguriere unter **MCP Permissions** das Sicherheitslevel (`Balanced` empfohlen; `Full access` nur temporär bei Publish).
4. Quelle: [Roblox Creator Hub — Connect to Studio MCP Server](https://create.roblox.com/docs/studio/mcp) & [Open Cloud with Studio MCP](https://create.roblox.com/docs/studio/mcp-open-cloud).
