# RELEASE BLOCKERS — STEAL & SURVIVE 2027 (`v3.0.0-rc2`)

## Aktueller Blocker-Stand `v3.0.0-rc6` (`2026-12-05`)

Alle **technisch im Sandbox-Umfeld lösbaren** Aufgaben sind erledigt (`1.246/1.246 PASS`, `124/124` GLBs `0/0/0/0` Khronos-valide, `StyLua 2.6.0` clean, `5` Security-Härtungen, `Audio`/`VFX`/`UI`-Fixes). Es verbleiben ausschließlich **externe Abhängigkeiten** (siehe `FINAL-ACCEPTANCE-REPORT.md` & `studio/blockers.json`):
1. **Kein Roblox Studio in Linux-Sandbox (`G09`/`G10`/`G11`/`G12`/`G13`):** Roblox Studio erfordert Windows/macOS mit GPU/GUI.
2. **Kein Netzwerkzugriff auf `apis.roblox.com` & keine Owner-Authentifizierung (`G07`/`G08`/`G14`/`G17`):** Sandbox-Firewall blockiert `apis.roblox.com`; Upload der `180` Assets & Erstellung der `21` Creator-Hub-Produkte erfordern Owner-Account.
3. **Keine Zielhardware / keine echten Spieler (`G18`/`G21`):** GT-1030-FPS-Messung & ~10-Spieler-Beta müssen real durchgeführt werden.
4. **Owner-Publikationsfreigabe (`G23`):** Kein automatisches Live-Publish (`auto_publish_enabled: false`).


**Maschinenlesbare Quelle:** `studio/blockers.json` · **Stand:** `2026-12-05`  
**Öffentliche Veröffentlichung (`v3.0.0`) derzeit erlaubt?** **❌ NEIN** — es bestehen noch **`1 × P0`** und **`4 × P1`** offene Real-World-Verifikations-Blocker *(alle Code-/Test-/Security-Gates `1–15` sind `0` Fehler!)*.

---

## P0 — Kritisch *(Public Release STRIKT VERBOTEN)*

| ID | Gate | Status | Beschreibung | Lösung |
|---|---:|---|---|---|
| **`BLK-01`** | **16** | `OPEN_PENDING_OWNER` | **Re-Test von `v3.0.0-rc2` in Roblox Studio (`F5`) ausstehend** *(`v3.0.0-final-rc` bestand 8/8 Basis-Checks; ruckelige Kreaturen-Bewegung wurde in `v3.0.0-rc2` behoben — flüssige Bewegung muss in Studio bestätigt werden!)* | `releases/StealAndSurvive2027.rbxlx` öffnen, `F5` drücken & **`PERF [F8]`** prüfen (`FINAL-STUDIO-TEST-GUIDE-DE.md`) |

---

## P1 — Hoch *(Public Release VERBOTEN bis behoben)*

| ID | Gate | Status | Beschreibung | Lösung |
|---|---:|---|---|---|
| **`BLK-02`** | **17** | `OPEN_PENDING_OWNER` | **Echter `2 / 4 / 8`-Spieler Local Server Test fehlt** *(Offline-VM ersetzt keine echte Replikation/Physik)* | Studio → *Test → Local Server* (`2 / 4 / 8`) + `scripts/studio-multiplayer-qa.luau` |
| **`BLK-03`** | **18** | `OPEN_PENDING_OWNER` | **Private Roblox-Veröffentlichung & Content Ratings Questionnaire fehlen** | `CREATOR-HUB-LAUNCH-GUIDE-DE.md` Schritte 4–10 |
| **`BLK-04`** | **19** | `OPEN_PENDING_OWNER` | **Echte Live-DataStore-Persistenz nicht verifiziert** *(unveröffentlichte `.rbxlx` nutzt lokal `PlaceId=0` Mock)* | Nach Private Publish: Join → Ändern → Leave → Rejoin prüfen |
| **`BLK-05`** | **21** | `OPEN_PENDING_OWNER` | **Closed Beta mit ~10 echten Spielern steht aus** | Nach Private Publish über `PRIVATE-BETA-GUIDE.md` durchführen |

---

## P2 — Mittel *(Dokumentiert & priorisiert — blockiert kostenloses `16+`-Soft-Launch-Testing nicht)*

| ID | Gate | Status | Beschreibung | Lösung |
|---|---:|---|---|---|
| **`BLK-06`** | 20 | `OPEN_OPTIONAL_MONETIZATION` | Alle `21` Produkt-IDs stehen auf `0` (Shop zeigt sicher `UNAVAILABLE`) | Optional: im Creator Hub anlegen + kostenlose Studio-Testkäufe |
| **`BLK-07`** | 16 | `OPEN_ASSET_UPLOAD` | Alle `36` originalen WAVs haben `AssetId = nil` *(nil-guarded, still aber fehlerfrei)* | Gratis im Studio Asset Manager hochladen (`100/30d` Quote!) + Universe-ID freigeben |
| **`BLK-08`** | 14 | `OPEN_CONCEPT_ONLY` | Thumbnails sind *Promotional Concept Art*; Trailer-MP4s fehlen | Echte Studio-Screenshots & OBS-Clips nach `F5` aufnehmen |
| **`BLK-09`** | 18 | `OPEN_COST_DECISION` | **2026 Roblox-Regel:** Erweiterung auf *Kids & Select (5–15 J.)* erfordert erstattbare **`1,000 Robux`** (oder 2-Mo. Roblox Plus/Premium) + `100` engagierte Plays | **Kostenlos (`0 R$`) auf `16+` starten**; Gebühr nur bei ausdrücklicher Owner-Zustimmung |

---

## P3 — Niedrig *(Nach-Launch-Polish / `v3.1.0`)*

| ID | Status | Beschreibung | Lösung |
|---|---:|---|---|
| **`BLK-10`** | `OPEN_POLISH` | `11 / 13` Sprachen als `NeedsNativeReview` markiert (`en` & `de` geprüft) | Schrittweise Native-Speaker-QA über `localization/*.csv` |
| **`BLK-11`** | `OPEN_POLISH` | `SourceKit.zip` liegt bei `~60.8 MB` *(GitHub `GH001`-Hinweis `> 50 MB`, deutlich unter `100 MB`)* | Künftig Rohbilder nicht unkomprimiert in `releases/` aufblähen |

---

## Behobene Code-Mängel in `v3.0.0-rc1` & `v3.0.0-final-rc` *(RESOLVED)*
- ✅ **`FIX-301` (`LiveOpsService.luau`):** Veraltetes `MinClientVersion = "2.0.0-rc1"` → `Constants.GAME_VERSION` (`"3.0.0-final-rc"`).
- ✅ **`FIX-302` (`PanelsController.luau`):** Rohes `"SETUP ID"` im öffentlichen Shop → `"UNAVAILABLE"`.
- ✅ **`FIX-303` (`src/client/init.client.luau`):** Interner Dateipfad & veralteter Doc-Link im Live-Shop durch `RunService:IsStudio()`-Guard geschützt.
- ✅ **`FIX-304` (`src/server/init.server.luau`):** Notfall-Kill-Switch `RaidsEnabled` auf allen 3 Raid-Prompts aktiv verdrahtet (`V30-061`).
- ✅ **`FIX-305` (`src/server/init.server.luau`):** Notfall-`MaintenanceMode` in `onPlayerAdded` aktiv verdrahtet (Studio & Creator behalten Zugang, `V30-062`).
- ✅ **`FIX-306` (`src/server/init.server.luau`):** `HighlightService` (`SpectacularEvolution`, `BaseDefenseVictory`) & `RevenueAnalyticsService` (`FirstCreature`, `FirstUpgrade`, `Highlight`) live verdrahtet (`V30-063..064`).
