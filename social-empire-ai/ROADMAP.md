# ROADMAP
## M0 Fundament (läuft)
- [x] Projekt-Scaffold + Governance-Files + claude-mem-Anbindung
- [x] MVP-Core: Auth, Content-Generierung (free), Posts/Scheduling-Datenmodell, Emergency-Stop — **getestet 5/5**
- [x] Wettbewerbs-/API-Recherche (Postiz AGPL, Plattform-API-Realität)
- [x] Premium-Landingpage (statisch, DE/EN)
## M1 MVP-Web (nächste Tasks)
- [ ] Web-Layer (FastAPI) über core.py + echte Integrationstests
- [ ] Auth-UI + Onboarding-Flow
- [ ] Content-Kalender-UI + Media-Library (lokal)
- [ ] Owner-Control-Center (echte Datenquellen statt Platzhalter)
## M2 Integrationen (approval-/review-abhängig)
- [ ] OAuth je Plattform (Bluesky/Mastodon zuerst: offenste APIs) — siehe PLATFORM-API-MATRIX
- [ ] Scheduler-Worker (Posten erst nach App-Review der Plattform)
## M3 Monetarisierung
- [ ] Stripe-Checkout + Abo-Verwaltung (Keys nötig → Approval)
- [ ] Pläne: Free-Trial / Starter / Pro / Business
## M4 Autonome Ops
- [ ] Scheduled-Workflow (Trigger) — **ein Approval** (laufende Token-Kosten)
