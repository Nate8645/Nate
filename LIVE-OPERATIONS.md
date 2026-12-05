# LIVE OPERATIONS ENGINE & FIRST 72 HOURS PLAN — STEAL & SURVIVE 2027 (`v3.0.0-rc1`)

**Module:** `LiveOpsService.luau` · `LiveEventCampaignService.luau` · `EventService.luau` · `RetentionGoals.luau` · `GrowthExperiments.luau`

---

## 1. Feature-Flags & Notfall-Kill-Switches (`LiveOpsService.luau`)

*Alle Änderungen sind versioniert, auf die explizite Admin-Allowlist beschränkt (`0` öffentliche Admin-Remotes!) und bieten **`10`-stufiges `Rollback()`**.*

| Flag | Default (`v3.0.0-rc1`) | Rollout | Zweck / Notfall-Einsatz |
|---|:---:|---:|---|
| `PurchasesEnabled` | `true` *(IDs alle `0`)* | 100 % | Sofort-Kill-Switch bei Roblox-Kaufstörung |
| `RaidsEnabled` | `true` | 100 % | Fair-Heist-Deaktivierung bei Exploit-Verdacht |
| `PvpArenaEnabled` | `true` *(Opt-in/Spieler)* | 100 % | Abschaltung der optionalen PvP-Arena |
| `ClansEnabled` | `true` | 100 % | Abschaltung der Clan-Erstellung |
| `CraftingEnabled` | `true` | 100 % | Abschaltung der Crafting-Station |
| `SeasonalEventsEnabled` | `true` | 100 % | Saison-Atmosphäre & Kalender-Boni |
| `GlobalCampaignsEnabled` | **`true`** *(NEU v3.0)* | 100 % | Steuerung der 10 UTC-Global-Event-Kampagnen |
| `SocialInvitesEnabled` | **`true`** *(NEU v3.0)* | 100 % | Abschaltung der Invite-Belohnungs-Prüfung |
| `HighlightCapturesEnabled` | **`true`** *(NEU v3.0)* | 100 % | Abschaltung der Highlight-Capture-Hinweise |
| `CrossServerBroadcasts` | `true` | 100 % | `MessagingService`-Ankündigungen |
| `AdaptiveMobileLod` | `true` | 100 % | Low-FPS-Partikel-/Animations-Skalierung |
| `DynamicWeather` | `true` *(Client-Default AUS)* | 100 % | Server-Wetter-Flag |
| **`TradingEnabled`** | **`false`** | **0 %** | **Gesperrt** bis unabhängiges Scam-Review |
| **`GrowthExperimentsEnabled`** | **`false`** *(NEU v3.0)* | **0 %** | **Gesperrt** bis explizite Owner-Freigabe & Stichprobe |

---

## 2. Live-Ops-Taktung (ohne ungetesteten Auto-Rollout!)

- **Täglich:** 7-Tage-Login-Serie *(+48h Schonfrist)*, Daily Quests, `10`-Minuten-Entdecker-Meilenstein.
- **Wöchentlich:** Weekly Goals (`RetentionGoals.luau`), Wochenend-Kampagne aus den 10 `LiveEventCampaignService`-Templates (echte UTC-Start-/Endzeit, **`FakeScarcity = false`**, max. `3` parallel).
- **Monatlich:** 1 geplanter Content-Patch (`CONTENT-ROADMAP-2027.md`), Economy-/Balance-Check, Backup-Export.
- **Regel:** **Niemals** ungetesteten Content automatisch auf Live-Servern aktivieren! Jedes Update durchläuft zuerst `bash scripts/run-tests.sh` + Studio-Check.

---

## 3. Detaillierter **First 72 Hours After Launch** Plan

*(Startet **erst** nach bestandenen Gates 16–23 und expliziter Public-Freigabe! Keine erfundenen Live-Zahlen.)*

### Stunden `0–6` — Stabilität & Sofort-Sicherheit
- Server-Konsole (`F9`) / Creator Hub Error Report & `[F8]` DevDiagnostics überwachen.
- Prüfen: Spawnen alle Spieler sicher auf der Grand-Nexus-Plattform (kein Durchfallen)?
- Prüfen: Werden Profile ohne `Load attempt failed`-Spikes gespeichert & neu geladen?
- Falls Monetarisierung aktiv (`ID > 0`): `ProcessReceipt`-Fehlerquote beobachten; bei Anomalie sofort `PurchasesEnabled = false`.
- **Bei kritischem P0-Bug:** `MaintenanceMode = true` setzen, Patch lokal testen, Rollback auf bekannt-gute `.rbxlx` (`INCIDENT-RESPONSE.md`).

### Stunden `6–24` — Echtes Feedback & erste gezielte Fixes
- Alle echten Spieler-Kommentare, In-Game-Feedbacks (`FeedbackService`) & Bug-Reports triagieren (`P0–P3`).
- Nur sichere, gezielte Hotfixes ausrollen (kein Feature-Creep in den ersten 24h!).
- Onboarding prüfen: Erreichen neue Spieler *First Creature* (`< 60s`) und *First Base Upgrade* (`< 5m`)?
- Ersten echten Gameplay-Clip (`#1` *Erste 10 Sekunden*) für manuelle Veröffentlichung vorbereiten.

### Stunden `24–48` — Retention, Klarheit & Community
- Erste echte `D1`-Rückkehr-Tendenz & `<60s` / `61–180s` Bounce Rate im Creator Hub sichten *(noch keine übereilten Schlüsse bei kleiner Spielerzahl!)*.
- Unklare UI-Texte oder Tutorial-Stolpersteine verbessern.
- Erste freundliche Community-Aktivität starten (z. B. *„Zeig deine Lieblingskreatur!“*) & ruhiges Wochenend-Event (`golden_creature_festival`, echte UTC-Zeit) ankündigen.
- Economy-Integrität prüfen (keine ungewöhnlichen Energy-/Shard-Sprünge in Logs).

### Stunden `48–72` — Analytics-Review & erstes Update planen
- Konsolidiertes 72h-Protokoll erstellen (ausschließlich `REAL_RUNTIME` / Creator Hub Daten).
- Top-3-Verbesserungen für den ersten Stabilitätspatch `v3.0.1` priorisieren.
- Echten Startpunkt für `v3.1.0 — RIFT INVASION` (`DEVELOPMENT-BACKLOG.md`) erst festlegen, wenn `v3.0.x` ruhig läuft.
