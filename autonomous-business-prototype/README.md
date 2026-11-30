# Autonomous Digital-Product Factory — PROTOTYP (isoliert)

Lokaler, isolierter Prototyp (Branch-only, **nichts publiziert/deployt**). Nutzt vorhandene
Infrastruktur: Claude (Engine), optional Kimi K3.1 Pro (free-first Routing), Shopify-MCP
(nur Entwürfe, **nach Freigabe**), claude-mem (Gedächtnis).

## Inhalt
- `pipeline.py` — modularer Dry-Run-Orchestrator über 13 Stufen (Market Research → Monitoring).
  Free-first Routing; **kein** automatischer Paid-Fallback; Shopify/Publish sind **approval-gated**.
  Start: `python3 pipeline.py`  (Dry-Run; `--live` nur mit Keys, Publish bleibt gesperrt).
- `pilot-products/` — 3 reale, nachfrage-orientierte Pilotprodukte (Winner-Nische):
  Freelancer-Finanz/MwSt-Tracker, Client-Onboarding-Kit, 30-Tage-Content-Kalender.
- `dashboard.html` — mobiles Management-Dashboard (Prototyp, Platzhalterdaten, Not-Aus).

## Status
Dry-Run verifiziert (siehe Phase-3-Report). Keine Live-Calls, keine Kosten, kein Store-Write.
