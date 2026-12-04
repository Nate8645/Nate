# COMPLIANCE_PRIVACY.md — Jugendschutz, DSGVO/COPPA & Roblox-Policy-Matrix (`v2.0.0-rc1`)

> **Hinweis:** Diese Matrix ist eine technische Entwickler-Checkliste — **keine Rechtsberatung**. Vor dem öffentlichen Live-Launch den offiziellen Roblox-**Experience-Questionnaire** (Alterseinstufung / Content Maturity) wahrheitsgemäß im Creator Hub ausfüllen!

## 1. Paid Random Items, Gambling & Fair-Play (EU / UK / NL / BE / AU / Roblox 2026)

| Vorgabe | Status | Technischer Nachweis im Code |
|---|---|---|
| **Keine Lootboxen / keine Paid Random Items** | **ERFÜLLT** | `Monetization.luau`: `0` Zufallskäufe; alle 14 Produkte 100% direkt & deterministisch (`VALIDATE-MONETIZATION.ps1` erzwingt `0` Lootboxen!). |
| **Kein Glücksspiel / keine Casino-Mechanik** | **ERFÜLLT** | Kein Slot, kein Roulette, kein Wetten, keine simulierte Echtgeld-Auszahlung. |
| **PolicyService Compliance-Check** | **INTEGRIERT** | `MonetizationService.luau` fragt `PolicyService:GetPolicyInfoForPlayerAsync()` fail-safe ab (`ArePaidRandomItemsRestricted`, `AllowedExternalLinkReferences`). |
| **Kein Pay-to-Win (v1 Audit gefixt!)** | **ERFÜLLT** | `SHARD_PACK_*` entfernt → ersetzt durch rein kosmetische `PRISM_PACK_SMALL` / `PRISM_PACK_MEDIUM`. `simulate-economy.py` bestätigt **`0,0%` P2W-Abstand**. |
| **Keine Dark Patterns / Fake-Countdown** | **ERFÜLLT** | Keine erfundenen „Nur noch 10 Sekunden!"-Kaufpopups, keine versteckten Abos, klares `X` zum Schließen. |
| **Server-Event Spam-Schutz** | **ERFÜLLT** | Bezahlte Server-Events (`SERVER_PARTY_SURGE`, `SERVER_BOSS_SUMMON`, `SERVER_PORTAL_KEY`) gedeckelt auf **`600s` Server-Cooldown** + **`2 / Stunde` pro Spieler**. |
| **Pass Free Trial Trennung (Dez 2026)** | **ERFÜLLT** | `MonetizationService.luau` nutzt `GetPassOwnershipAsync` (Fallback `UserOwnsGamePassAsync`) und trennt `IsOwned` (permanent) vs. `IsTrial` (zeitlich begrenzt). |
| **Keine tägliche Streak-Erpressung** | **ERFÜLLT** | Playtime- & Daily-Quests setzen ohne Strafe oder Robux-„Streak-Rettung" zurück. |
| **Altersgerechte Sprache & Gewaltfreiheit** | **ERFÜLLT** | Stilisierte Neon-/Crystal-Kreaturen, kein Blut, keine Schusswaffen, faire Holo-Echo-Heists, PvP-Arena **Opt-In** (Standard `false`). |
| **Marketing-Grafik-Hygiene** | **HINWEIS** | `assets/marketing/thumbnail_1_heist.png` zeigt noch generische Goldmünzen — vor Live-Upload durch echten Studio-Screenshot (Energy/Prism-Design) ersetzen! |

## 2. Chat, UGC & Text-Filterung (`TextService`)

- **Clan-Namen, Clan-Tags & Beschreibungen (`ClanService.luau`):** Durchlaufen `TextService:FilterStringAsync()` (fail-closed — bei Fehler wird der ungefilterte Text **abgelehnt**, niemals gespeichert!). Zusätzlich Längen- & ASCII-Allowlist für Tags (`2–5` Großbuchstaben/Zahlen).
- **Keine ungefilterten Spielernachrichten** in globalen `MessagingService`-Broadcasts (`CrossServerService` überträgt nur `speciesId`, `rarity`, `worldId` und `displayName` aus sicherer Roblox-Quelle).
- **Trading (`TradingEnabled = false`):** Bleibt gesperrt, bis Alters-/Länderrestriktionen (`IsPaidItemTradingAllowed` aus `PolicyService`) und Anti-Scam-UX vollständig implementiert sind.

## 3. Datenschutz (DSGVO / CCPA / COPPA / Roblox ToS)

- **Datenminimierung:** Gespeichert werden ausschließlich pseudonyme `UserId`-Keys und Spielzustände (keine Klarnamen, keine E-Mails, keine IP-Adressen, keine Geräte-Fingerprints).
- **Kein externes Tracking:** `HttpService.HttpEnabled = false` (`default.project.json`).
- **Right-to-be-Forgotten (RTBF / Art. 17 DSGVO):**
  - `DataService.ErasePlayerDataRTBF(userId)` löscht das Profil (`RemoveAsync`) sowie Bestenlisten-Einträge.
  - `AuditLogService.PurgeUserEntries(userId)` löscht/anonymisiert Security-Audit-Einträge für die `UserId`.
- **Offizielle Roblox-Alters-/Regionseinstellung (2026):** Kein eigener externer Discord-/Social-Link im Spiel-UI ohne `PolicyService.AllowedExternalLinkReferences`-Prüfung!

## 4. Barrierefreiheit (Schema v3 `Accessibility`)
- **Farbenblind-Modi:** `None`, `Deuteranopia`, `Protanopia`, `Tritanopia` (zusätzlich Raritäts-Formen/Text-Labels — niemals nur Farbe!).
- **Reduced Motion:** Reduziert Partikel auf `0.25×` und stoppt Sky-Drift.
- **High-Contrast HUD + UI-Scale:** `0.85×` bis `1.30×`, Touch-Targets `>= 48px` (`Theme.MinTouchSize = 48`).
- **Text-Untertitel (`TextSubtitles`):** Visuelle Banner/Toasts für alle wichtigen Audio-Signale (Schild-Warnung, Raid-Alarm, Event-Start).
