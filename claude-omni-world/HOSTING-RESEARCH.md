# P2 — Kostenloses unabhaengiges Hosting: ehrliche Recherche (2026-11-30)

Ziel: Kimi-Worker laeuft OHNE PC, iPhone-steuerbar, CHF 0, NVIDIA-Build-kompatibel.
Quellen: offizielle/validierte Web-Recherche (siehe unten). Keine Zahl ohne Quelle als gesichert ausgegeben.

## Vergleich

| Option                                | Echtes 24/7?                                                                                           | Sleep             | Persistenz                          | Background-Worker | iPhone                     | NVIDIA-API | Owner-Setup                                              | Kosten                                                                         |
| ------------------------------------- | ------------------------------------------------------------------------------------------------------ | ----------------- | ----------------------------------- | ----------------- | -------------------------- | ---------- | -------------------------------------------------------- | ------------------------------------------------------------------------------ |
| **GitHub Actions (scheduled)**        | **Nein** (Takt ~5-15 Min, kein Dauerlauf; Delays moegl.; nach 60 Tagen Inaktivitaet still deaktiviert) | n/a               | Repo-Commit (state.json/Checkpoint) | Ja (Job pro Lauf) | Ja (HTTPS; Key als Secret) | Ja         | Secret NVIDIA_API_KEY + Merge auf Default                | **CHF 0** (Free-Minuten; kurze Laeufe)                                         |
| **Oracle Cloud Always Free (ARM A1)** | **Ja** (echter Dauer-VM)                                                                               | Nein              | Voll (VM-Disk)                      | Ja (systemd/cron) | via SSH-App                | Ja         | Konto + Kreditkarten-Verifikation + VM-Setup -> Freigabe | CHF 0 (2026 auf ~2 OCPU/12 GB halbiert; Out-of-capacity/Idle-Reclaim moeglich) |
| Render / Fly.io / Replit Free         | Teilw.                                                                                                 | **Ja** (schlafen) | gering/ephemer                      | eingeschraenkt    | Ja                         | Ja         | Konto                                                    | CHF 0, aber schlafend                                                          |
| Windows-Paket (lokal)                 | nur wenn PC an                                                                                         | -                 | lokal                               | Ja                | Nein (PC noetig)           | Ja         | vorhanden                                                | CHF 0                                                                          |

## Entscheidung (ohne unautorisierte Ausgaben/Deploys)

- **Sofort umsetzbar, kein PC, iPhone:** GitHub Actions Scheduled Worker -> `.github/workflows/kimi-worker.yml`
  (vorbereitet, **laeuft noch nicht**: Schedule greift nur auf dem Default-Branch, Secret fehlt).
  Beste **unterstuetzte Alternative** - ehrlich **kein garantiertes 24/7**, sondern nahe-kontinuierlich.
- **Einziges echtes 24/7 kostenlos:** Oracle Always Free VM - erfordert **Owner-Konto-Setup + Freigabe**
  (Kreditkarten-Verifikation; Kapazitaet nicht garantiert). Nicht ohne deine Zustimmung einrichtbar.

## Benoetigte EINE gebuendelte Owner-Freigabe (fuer echten Dauerbetrieb)

Waehle A oder B (beide CHF 0):

- **A) GitHub Actions aktivieren:** (1) Branch auf Default mergen, (2) Repo-Secret NVIDIA_API_KEY setzen
  (Settings -> Secrets and variables -> Actions). Dann laeuft der Worker alle ~15 Min automatisch, vom iPhone steuerbar.
- **B) Oracle Always Free VM:** Konto anlegen; dann richte ich den persistenten Worker (systemd + Heartbeat) ein.

Bis zur Freigabe laeuft Kimi weiter manuell/als Handover in dieser Session; nichts wird als 24/7 behauptet.

## Quellen

- GitHub Actions Schedule (5-Min-Minimum, 60-Tage-Inaktivitaet, Delays): https://oneuptime.com/blog/post/2025-12-20-scheduled-workflows-cron-github-actions/markdown , https://hackernoon.com/your-github-actions-cron-job-can-disappear-without-failing
- Oracle Always Free (ARM A1, 2026-Halbierung, Reclaim/Capacity): https://docs.oracle.com/iaas/Content/FreeTier/resourceref.htm , https://www.servethehome.com/oracle-cloud-giving-away-ampere-arm-a1-instances-always-free/
