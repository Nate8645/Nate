# KIMI-STATUS (2026-11-30) — VERIFIZIERT (free-tier, read/gen)
Modell: moonshotai/kimi-k3.1-pro @ integrate.api.nvidia.com/v1 (Key proxy-injiziert, nie angezeigt).
- Auth: OK · Reasoning-Modell (Budget muss groesser sein, sonst leerer Content).
- Coding + strukturiertes JSON: **OK** (valide JSON-Ausgabe, finish=stop, 182 Tokens).
- Tool Calling: **OK** (finish=tool_calls, get_weather{"city":"Zurich"}).
- Streaming: SSE-Verbindung steht (OK).
- MCP/Agent-Ausfuehrung: via claude-code-router (Windows-Paket in ../kimi-windows-package) moeglich; im Cloud-Container nicht persistent.
- Kein Paid-Fallback. Bei erschoepftem Free-Kontingent: betroffene Tasks pausieren.
