# RELEASE POLICY & 20-STEP PUBLIC LAUNCH PROCEDURE (`v3.0.0-rc1`)

**Versionierung (SemVer):** `MAJOR.MINOR.PATCH[-rcN]`  
- **`vX.Y.Z-rcN` (Pre-Release):** Alle automatisierten lokalen Gates bestanden; reale Studio-/Beta-Prüfung ausstehend.
- **`vX.Y.Z` (Production Release):** Erst wenn **alle 23 Gates** (`RELEASE-CHECKLIST.md`) erfüllt und **0 offene P0/P1-Blocker** vorhanden sind!

---

## Verbindliche 20-Schritte-Veröffentlichungssequenz *(keinen Schritt überspringen!)*

| Schritt | Aktion | Gate / Nachweis | Wer? |
|---:|---|---|---|
| **STEP 1** | Finalen Release Candidate `StealAndSurvive2027.rbxlx` von GitHub herunterladen + SHA-256 prüfen | Gate 13 | Owner |
| **STEP 2** | Datei lokal in **Roblox Studio** (Windows/macOS) öffnen | Gate 16 | Owner |
| **STEP 3** | Vollständigen **Solo-Test (`F5`)** nach `STUDIO-FINAL-TEST-GUIDE-DE.md` durchführen | Gate 16 | Owner |
| **STEP 4** | **Multiplayer-Test (`2 / 4 / 8` Spieler)** im Studio Local Server + `studio-multiplayer-qa.luau` | Gate 17 | Owner |
| **STEP 5** | Gefundene kritische Probleme (`P0/P1`) beheben & `run-tests.sh` neu ausführen | Gate 22 | Studio / Owner |
| **STEP 6** | **Explizite Owner-Freigabe** für die private Veröffentlichung einholen | Approval | **Owner** |
| **STEP 7** | Place **privat** auf Roblox veröffentlichen (`File > Publish to Roblox`) | Gate 18 | Owner |
| **STEP 8** | Echte **DataStore-Persistenz** auf dem privat veröffentlichten Place testen (Join→Ändern→Leave→Rejoin) | Gate 19 | Owner |
| **STEP 9** | Freigegebene originale Assets hochladen (`36` WAVs gratis, Icon, `2–5` Thumbnails `<3 MB`, 13-Sprachen-CSV) | Gate 14 | Owner |
| **STEP 10** | Optional: Freigegebene Robux-Produkte im Creator Hub anlegen & echte IDs in `Monetization.luau` eintragen | Gate 20 | Owner |
| **STEP 11** | **Kaufsicherheit** mit kostenlosen Studio-Testkäufen & Player-Emulator verifizieren | Gate 20 | Owner |
| **STEP 12** | Kontrollierte **Closed Beta** durchführen (`~10` Tester, optional `25–50`, `PRIVATE-BETA-GUIDE.md`) | Gate 21 | Owner |
| **STEP 13** | Echtes Spieler-Feedback & Performance-Logs auswerten | Gate 21 | Owner |
| **STEP 14** | Verbleibende kritische (`P0/P1`) Fehler beheben & erneut testen | Gate 22 | Studio / Owner |
| **STEP 15** | **Alle 23 Release-Abnahme-Gates** (`RELEASE-CHECKLIST.md`) prüfen | Gates 1–22 | QA / Owner |
| **STEP 16** | **Explizite finale Owner-Freigabe** für den Public Launch einholen *(inkl. Entscheidung `16+ FREE` vs. `Kids & Select`)* | **Gate 23** | **Owner** |
| **STEP 17** | Place auf **Public** schalten | Public Launch | Owner |
| **STEP 18** | Echte Spieleraktivität & Server-Logs überwachen (`First 72 Hours`, `LIVE-OPERATIONS.md`) | Live Ops | Owner |
| **STEP 19** | Performance, `<60s` Bounce & Retention-Signale im Creator Hub auswerten | Analytics | Owner |
| **STEP 20** | Erstes Nach-Launch-Update vorbereiten (`v3.0.1` Hotfixes → `v3.1.0 RIFT INVASION`) | Roadmap | Studio / Owner |

## Git- & Backup-Regeln
- **Niemals** `git push --force` auf `arena/b75b80b7-nate`.
- Vor jedem Live-Publish bekannte gute `.rbxlx`-Datei mit Tag und SHA-256 archivieren (`BACKUP-PROJECT.ps1` / GitHub Tags `v2.0.0-rc4`, `v2.4.0-rc1`, `v2.5.0-rc1`, `v3.0.0-rc1`).
