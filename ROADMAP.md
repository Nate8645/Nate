# ROADMAP.md — Update-Plan & Skalierung auf 100+ Kreaturen

> **Markterkenntnis (Dez 2026):** *Steal An Egg* dominierte die Roblox-Charts (1.6M–1.87M CCU, 14.3M Peak) durch **konsequente wöchentliche Samstags-Updates** und wiederkehrende Server-Events. Unser Update-Takt folgt genau diesem Rhythmus — **jeden Samstag um 16:00 UTC**.

## Phase 1: Soft Launch (`v1.0.0` — Woche 1)
- Studio-QA abschließen, 13 Audio-`.wav` hochladen, 10 Monetarisierungs-IDs verknüpfen.
- Öffentlicher Launch mit **15 Launch-Kreaturen**, 4 Biomen, 6 viralen Events, Fair-Raid & Prestige.
- Erste 7 Tage: `AnalyticsService`-Onboarding-Funnel prüfen (Ziel: >75 % erreichen Schritt 2 „First Creature“ in <30s).

## Phase 2: Wöchentliche Samstags-Updates (Monat 1)
- **Woche 2 (`v1.1` — Social & Friends Update):** +10 neue Kreaturen (25 gesamt), **Game-Pass-Gifting**, Freundes-Boost (+10 % kostenlos beim gemeinsamen Server-Spiel), Basis-Besucher-Like-Button.
- **Woche 3 (`v1.2` — Cyber Tundra Biome):** 5. Biom, +12 Kreaturen (37 gesamt), **Blizzard-Freeze Survival Event**, neue Cryo-Dekorationen & optionale Blender-Hero-Meshes für Mythic/Divine.
- **Woche 4 (`v1.3` — Squad Heists & Defense Turrets):** Kosmetische Alarm-Drohnen, **2er-Team-Co-op-Boss-Hardmode**, saisonale Leaderboards, +13 Kreaturen (50 gesamt).

## Phase 3: Skalierung auf 100+ Kreaturen (Monat 2–3)
- Modulares Content-Pack-System über `Creatures.RegisterCreature()`:
  - `src/shared/Config/Packs/Pack02_DeepOcean.luau` (+15 Kreaturen → 65)
  - `src/shared/Config/Packs/Pack03_SkyCitadel.luau` (+15 Kreaturen → 80)
  - `src/shared/Config/Packs/Pack04_QuantumRift.luau` (+20 Kreaturen → **100+ Kreaturen!**)
- **Tauschsystem (Trading Plaza):** Nur mit strikter **`PolicyService.IsPaidItemTradingAllowed`**-Prüfung & beidseitiger Bestätigung + Anti-Scam-Wertanzeige.
- **Live-Community-Events & Creator-Codes** (kostenlose kosmetische Belohnungen für TikTok/YouTube-Shorts-Wachstum).
- **Lokalisierung (Roblox Automatic + geprüfte Übersetzungen):** EN, DE, ES, PT-BR, FR, JP, KR.

## Phase 4: Automatisierte Weiterentwicklung
- GitHub Actions CI prüft jeden PR automatisch mit StyLua, Selene, Luau-Compiler, Security Audit, 35+ VM-Tests, Rojo `.rbxl`-Build & Lune-Check.
- In-Game `FeedbackService` sammelt wöchentlich strukturierte Spielerwünsche (`CreatureIdea`, `BalanceNote`, `BugReport`, `MobileUX`) direkt für das nächste Samstags-Update.
