# PRIVATE & CLOSED BETA GUIDE — STEAL & SURVIVE 2027 (`v3.0.0-rc1`)

**Status:** **`PENDING`** *(keine erfundenen Tester, kein erfundenes Feedback, **keine** Einladungen ohne Owner-Freigabe!)*

---

## 1. Stufenweiser Beta-Rollout

| Stufe | Zielgruppe | Größe | Ziel | Weiter erst wenn… |
|---|---|---:|---|---|
| **Stufe 1** | Interner Owner-Test (`F5`) | `1` | Spawn, Loop, UI, 0 Errors | Alle 18 Solo-Checks grün |
| **Stufe 2** | Duo-Multiplayer-Test | `2` | Plots, Raids, Party, Disconnect | 0 Plot-/Raid-/Save-Bugs |
| **Stufe 3** | Kleine Vertrauensgruppe | `3–5` | Erst-Eindruck ohne Erklärung, Handy + PC | Tutorial klar ohne Hilfe |
| **Stufe 4** | **Closed Beta** *(Gate 21)* | **`~10`** | Echte 8p-Lobby, GT-1030/Mobile-FPS, Live-DataStore | 0 offene P0/P1-Blocker |
| **Stufe 5** | Erweiterte Beta *(optional)* | `25–50` | Multi-Server, `CrossServerService`, D1/D7-Test | Stabile Fehlerquote |
| **Stufe 6** | **Public Release Candidate** | `Open` | Explizite Freigabe (Gate 23) → `v3.0.0` | **Alle 23 Gates erfüllt!** |

---

## 2. Anleitung für eingeladene Beta-Tester (copy-paste)
1. Öffne den privaten Roblox-Link *(nur nach direkter Einladung durch den Owner!)*.
2. Spiele **15–30 Minuten ganz normal** — ohne dass dir jemand erklärt, was du tun sollst.
3. Probiere aus: Erste Kreatur sammeln, Basis upgraden, `[H]`-Tutorial öffnen, 4 Biome besuchen, Grafik-Profil testen (`LOW/MED/HIGH`), mit einem Freund eine Party & 1 Raid testen.
4. Falls du einen Bug findest: **Screenshot** + kurzes Formular unten! *(Hinweis: Beta-Audio kann still sein, falls WAVs noch nicht hochgeladen wurden; Shop-Items ohne ID zeigen bewusst `UNAVAILABLE`.)*

---

## 3. Kurzes Feedback-Formular (Zero-PII — keine privaten Daten!)
1. **Gerät & Grafik-Profil:** *(z. B. Windows PC / Android / iPhone / iPad · LOW / MED / HIGH)*
2. **Flüssigkeit (1–5):** Gab es Ruckler oder Abstürze? Wo genau?
3. **Erste 60 Sekunden (1–5):** War sofort klar, was dein erstes Ziel ist?
4. **Spaßfaktor (1–5):** Was hat am meisten Spaß gemacht?
5. **Größte Verwirrung / Bug:** Was hat nicht funktioniert oder genervt?
6. **Würdest du morgen wiederkommen?** *(Ja / Vielleicht / Nein — warum?)*

---

## 4. Bug-Report-Vorlage & Schweregrad
```text
Titel: [Kurze Beschreibung]
Schweregrad: [P0 Kritisch | P1 Hoch | P2 Mittel | P3 Niedrig]
Gerät / Spielerzahl im Server: [z. B. GT 1030 / 4 Spieler]
Schritte zum Nachstellen:
1. ...
2. ...
Erwartet: ...
Tatsächlich passiert: ...
F9-Konsolen-Fehler (falls sichtbar): [Text/Screenshot]
```
- **P0 (Kritisch):** Datenverlust, Crash, Durchfallen, Security/Exploit, Kauf-Dupe → **Stoppt Public Launch!**
- **P1 (Hoch):** Multiplayer/Progression defekt, kritische UI blockiert, dauerhafter Lag → **Stoppt Public Launch!**
- **P2 (Mittel):** Umgehbarer Fehler / kosmetisches Problem → Dokumentieren & priorisieren.
- **P3 (Niedrig):** Kleiner Feinschliff / Text-Nuance → Für `v3.0.1` / `v3.1.0`.

---

## 5. Release-Readiness-Dashboard (Stand `2026-12-05`)

| Bereich | Fortschritt | Status |
|---|---:|---|
| Automatisierte Gates (`1–15`) | **`15 / 15`** | **PASS** *(Offline / Build)* |
| Reale Studio- & Beta-Gates (`16–23`) | **`0 / 8`** | **`PENDING OWNER VERIFICATION`** |
| Eingeladene Beta-Tester | **`0`** | *Noch niemand eingeladen* |
| Offene P0 / P1 Blocker | **`1 P0, 4 P1`** | *Alle sind ausstehende Studio-/Beta-Prüfungen (`BLOCKERS.md`)* |
| **Öffentliche Veröffentlichung erlaubt?** | **NEIN** | *Freigabe erst nach Gates 16–23!* |
