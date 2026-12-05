# STEAL & SURVIVE 2027 — `RC9` Private Beta Readiness Report

- **Version:** `v3.0.0-rc9` · **Testdatum (UTC):** `2026-12-04`
- **Aktuelles Urteil:** 🔴 **`NOT READY FOR PRIVATE BETA` (`public_launch_allowed: false`)**
- **Umgebung:** Headless Linux `6.1.158+ x86_64` (keine echten Studio-/Hardware-Tests gelaufen).
- **Kosten / Monetarisierung:** `CHF 0` · `21/21` Monetarisierungs-IDs bleiben `0` (kein echtes Geld, keine Robux-Abbuchung).
- **Methode:** Abgleich aller Pflicht-Voraussetzungen gegen echte Evidenz (`studio/blockers.json`, `G01–G24`).

---

## 1. Warum ist die Private Beta JETZT noch `NOT READY`?

Die Codebasis ist offline ausserordentlich solide (**`1,307/1,307` VM-Tests PASS, `104/104` compiled, `0` Security-Errors, `RC9-F1..RC9-F4` behoben**), **ABER** folgende Pflicht-Voraussetzungen für eine echte geschlossene Beta (`5–15` Tester im **privaten** Test-Place) sind mangels Roblox-Studio-Laufzeit **noch nicht bestanden**:

| Pflicht-Kriterium für Private Beta | Gate(s) | Aktueller Status | Erforderlich? |
|---|---|---|---|
| Offline Build, Tests, Security, 0 Fake-IDs | `G01, G03, G07–G10, G15–G16, G19–G20, G22` | **PASS (`11/11`)** | Ja |
| `.rbxlx` öffnet sauber in Roblox Studio & `0` rote Errors bei `F5` | `G02, G04, G23` | **`BLOCKED`** | **ZWINGEND** |
| Echter Spawn, Physik & Kern-Gameplay-Loop (`F5`) | `G05, G06` | **`BLOCKED`** | **ZWINGEND** |
| Visuelle Prüfung (HUD, 12 Modals, 2-Wege Holo-Lift, Respawn) | `G11` | **`NOT TESTED`** | **ZWINGEND** |
| Mobile-Emulator (`390×844` & `844×390`) | `G12` | **`NOT TESTED`** | Empfohlen vor Mobile-Testern |
| Gamepad-Test (Fokus-Erhalt, `LB/RB`, `R2`, `L3`, `B`) | `G13` | **`NOT TESTED`** | Empfohlen vor Controller-Testern |
| Live-DataStore-Test im **privaten** Test-Place (7-Schritte) | `G17` | **`BLOCKED`** | **ZWINGEND** |
| Multiplayer Local Server (`2 / 4` P; `8` P wenn RAM reicht) | `G18` | **`BLOCKED`** | **ZWINGEND** |
| Hardware-Baseline (Athlon 3000G / GT 1030, `720p/1080p`) | `G21` | **`NOT TESTED`** | **ZWINGEND** |
| Audio/3D-Asset-Upload auf Creator Hub (`180` Assets) | `G14` | **`BLOCKED`** | Optional für Technik-Beta (prozeduraler Fallback läuft), **ZWINGEND** vor Public Launch |
| Explizite Freigabe durch den Owner | `G24` | **`BLOCKED`** | **ZWINGEND** |

---

## 2. Vorbereiteter Private-Beta-Testplan *(erst starten, wenn obige ZWINGEND-Gates = `PASS`!)*

- **Phase A — Solo Smoke (Tag 0, nur Owner, ~15 Min.):** Privater Test-Place (`Friends / Private Whitelist`), `F5` + `studio-auto-qa.luau` + `studio-datastore-qa.luau` + `studio-perf-benchmark.luau`.
- **Phase B — Mini-Co-op (2–4 eingeladene Tester, 48 Std.):** Gemeinsamer Server, Spawn/Bases, Kreaturen fangen & fusionieren, fairer Vault-Raid + Dome-Shield, Co-op Void Boss, Leave & Rejoin nach 5 Min. (Save-Check!).
- **Phase C — Erweiterte geschlossene Beta (6–8 Tester gleichzeitig, 5–7 Tage):** Volle 8-Plot-Server-Last (umgeht das 8-GB-RAM-Limit des lokalen Studio-8P-Tests!), mindestens 1 Smartphone-Tester & 1 Controller-Tester.
- **Stop-Kriterien (sofort pausieren bei):** Datenverlust/Session-Lock-Hänger, Dupe-Exploit, Server-Crash, unspielbare `< 20 FPS` auf `720p Low`, feststeckender Spieler nach Respawn oder Holo-Lift.

---

## 3. Tester-Checkliste (kompakt zum Weitergeben)

1. **Erste 60 Sekunden:** Sauber gespawnt? Tutorial verständlich (`[H]`/`L3`)? Erster *Golden Glowfin* gefangen & abgeliefert?
2. **Basis & Holo-Lift:** Etage 1→2→3 hoch **und** 3→2→1 runter (`DescendPad`)? Vault einsammeln klappt?
3. **Menüs & Shop:** Alle 12 Panels lesbar, nichts abgeschnitten? Shop zeigt **keine** echten Kauf-Prompts (`ID=0`)?
4. **Multiplayer & Boss:** Anderer Spieler sichtbar? Raid gegen ungeschützte Basis fair? Dome-Shield blockt? Boss-Belohnung erhalten?
5. **Speichern & Rejoin:** Spiel verlassen, 30 s warten, neu beitreten → Energy, Shards & Kreaturen exakt noch da?
6. **Respawn:** Charakter resetten → HUD noch da, getragene Kreatur sauber gedroppt, Kamera stabil?
7. **Gerät & Gefühl:** Gerät/Auflösung, gefühlte Flüssigkeit/Ruckler, was war unklar, was hat am meisten Spass gemacht?

---

## 4. Strukturiertes Feedback-System

- **In-Game bereits eingebaut:** `FeedbackService` (validiert Kategorie, Rating `1–5`, Rate-Limit & `60 s` Cooldown, erreichbar über Settings-Panel `⚙ SETTINGS, HEALTH & FEEDBACK`).
- **Externes Bug-Template (pro Meldung):**
  - `Schweregrad:` `P0 Blocker` / `P1 Hoch` / `P2 Mittel` / `P3 Kosmetik`
  - `Gerät & Eingabe:` PC / Handy (Modell) · Maus+Tastatur / Touch / Gamepad (Modell) · Auflösung
  - `Server/Spielerzahl:` Solo / 2–4P / 5–8P · Uhrzeit (UTC)
  - `Schritte zur Reproduktion:` 1 → 2 → 3
  - `Erwartet vs. Tatsächlich:` + Screenshot / Video / F9-Console-Log

---

## 5. Durchgeführte Tests, Logs, Fixes & offene Punkte

- **Offline-Tests durchgeführt:** `1,307/1,307 PASS` (`scripts/run-tests.sh`).
- **Reale Beta-Tests durchgeführt:** `0` (noch nicht freigegeben).
- **Bugs/Fixes dieser Runde:** `RC9-F1..RC9-F4` (alle gefixt & in `releases/StealAndSurvive2027.rbxlx` verpackt).
- **Screenshots/Logs:** Keine echten Studio-Screenshots vorhanden.
- **Offen:** Ausführung des Windows-11-QA-Kits (`windows-rc9-qa-kit/START-HERE-DE.md`) + Owner-Freigabe (`G24`).
