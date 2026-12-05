# FINALER ROBLOX STUDIO TESTGUIDE (DE) — `STEAL & SURVIVE 2027 v3.0.0-rc2`

**Datei zum Öffnen:** `releases/StealAndSurvive2027.rbxlx`  
**Status:** **`v3.0.0-final-rc` bestand 8/8 Basis-Checks**; **`v3.0.0-rc2` (Creature Performance Hotfix)** steht auf **`PENDING OWNER VERIFICATION`** *(bitte insbesondere Punkte 12, 16 & die neue Kreaturen-Flüssigkeit prüfen!)*

---

## 1. Vorbereitung (1 Minute)
1. Lade `StealAndSurvive2027.rbxlx` vom GitHub Pre-Release **`v3.0.0-rc2`** herunter.
2. Öffne die Datei in **Roblox Studio** (Windows/macOS).
3. Öffne **View → Output**, damit du eventuelle rote Fehlermeldungen sofort siehst.
4. Deaktiviere fremde/unnötige Studio-Plugins *(bekanntes altes Plugin `5654704133` bleibt deaktiviert)*.

---

## 2. Solo-Test (`F5` drücken — ca. 5–10 Min.) — **18 Punkte**

- [ ] **1. Datei öffnet fehlerfrei** (keine XML-Warnung).
- [ ] **2. Sicherer Spawn:** Dein Charakter steht fest auf dem sonnigen *Grand Nexus* (`ClockTime = 14.0`).
- [ ] **3. Kein Durchfallen:** Lauf über Boden, Rampen, Himmelsbrücken & alle 4 Biome (*Solar Spire, Cryo Vault, Verdant Dome, Void Caldera*).
- [ ] **4. Kein Flackern / Z-Fighting:** Prüfe Bodenkanten am Brunnen, an den 8 Basen & bei der VIP Social Lounge.
- [ ] **5. `0` rote Client-Fehler** im Output-Fenster (`F9`).
- [ ] **6. `0` rote Server-Fehler** im Output-Fenster (`F9`).
- [ ] **7. Erste 5 Minuten & Tutorial (`[H]`):** Start-Kreatur *Golden Glowfin* direkt nahe dem Tor einsammeln → zurück zur Basis → Tutorial-Schritte testen → **Restart/Replay testen:** gibt es **keine** doppelten Belohnungen?
- [ ] **8. Platzieren & Einkommen:** Kreatur im Slot platzieren → Tresor füllt sich sichtbar → einsammeln.
- [ ] **9. Upgrades & Evolution:** Basis-Upgrade kaufen; 3 gleiche Kreaturen per 3-zu-1-Fusion zu `Mk.II` entwickeln; **Lock-Schutz** testen (gesperrte Kreatur bleibt geschützt).
- [ ] **10. Schild (`[F]`):** Manuellen Energie-Schild aktivieren & abwarten.
- [ ] **11. Crafting, Quests, Achievements & Prestige:** Alle 12 Modal-Panels öffnen, keine abgeschnittenen Texte, jeder Button reagiert.
- [ ] **12. Kreaturen-Bewegung & Grafik-Profile (`LOW / MED / HIGH`):** Im Settings-Menü alle 3 Profile **`LOW`**, **`MED`** und **`HIGH`** umschalten:
  - Wilde Boden-Kreaturen wechseln flüssig zwischen **Idle** (Atmen, Kopf-Umschauen) & **Walking** (kein endloses Drehen mehr!).
  - Flügel, Beine, Schwänze & Schlangen-Segmente bewegen sich weich; Augen bleiben fest am Kopf.
  - Getragene Kreatur folgt dir beim Sprinten butterweich (**kein 4-Hz-Teleporting!**) und springt beim Home-TP (`[B]`) sauber mit.
  - Nahe Kreaturen bleiben **auch auf `LOW`** jeden Frame flüssig.
- [ ] **13. 13 Sprachen & Arabisch RTL:** Im Accessibility-Panel Sprache wechseln (z. B. `Deutsch`, `Polski`, `العربية`).
- [ ] **14. Mobile-Ansicht:** Im Tab *Test → Device* ein Smartphone & ein Tablet simulieren — alle Buttons gut tippbar?
- [ ] **15. Shop sauber:** Unkonfigurierte Produkte (`ID = 0`) zeigen **`UNAVAILABLE`** (und **kein** `"SETUP ID"`!).
- [ ] **16. `[F8]` Studio Performance Diagnostics (oder Button `PERF [F8]` unten links):** Prüfe live **FPS**, **Frame ms**, **Creature ms**, **Active/Rendered**, **LOD**, **Anim Hz**, **Network Hz** und **`Diagnosis ->`** *(zeigt sofort ob Rendering, Netzwerk oder Movement-Logik bremst!)*.
- [ ] **17. Audio *(nach Upload)*:** Vor Upload ist das Spiel absichtlich still ohne Fehler (`AssetId = nil`); nach deinem Gratis-Upload der `36` WAVs prüfen, ob Töne spielen.
- [ ] **18. Echte Testkäufe *(falls IDs eingetragen)*:** Kostenloser Studio-Testkauf gewährt exakt 1× (`0` echte Robux abgebucht!).

---

## 3. Multiplayer-Test (**`2`, `4` und `8` Spieler**)

**Starten:** Tab **Test** → *Clients and Servers* → **Local Server** → Spielerzahl wählen → **Start**.  
*(Hinweis für **8 GB RAM**: Teste zuerst **`2`**, dann **`4`** Clients! Für **`8` Clients** schließe andere Programme oder teste nach Private Publish gemeinsam mit deinen Beta-Testern!)*

- [ ] **Gleichzeitiger Join:** Alle Spieler erhalten **verschiedene** Basen (kein Konflikt).
- [ ] **Gleichzeitiges Sammeln:** 2 Spieler klicken gleichzeitig dieselbe Kreatur → **nur 1** erhält sie (kein Dupe).
- [ ] **Raid & Verteidigung:** Neulings-Schild blockt Raid; nach Ablauf funktionieren Fair Raid, Intercept (`Highlight`!) & Energie-Rückgabe.
- [ ] **Tod & Respawn:** *Reset Character* während Raid → gestohlene Transit-Energie geht ans Opfer zurück.
- [ ] **Disconnect & Reconnect:** 1 Client schließen → Plot wird freigegeben, keine hängenden Objekte; Rejoin funktioniert.
- [ ] **Party & Koop:** Party erstellen (max. `4`), Preset-Pings (`wave`, `gg`), Koop-Mission abschließen.
- [ ] **Währung & Server-Shutdown:** Kontostände stimmen; *Cleanup* speichert sauber via `BindToClose`.
- [ ] **Live-DataStore *(nach Private Publish)*:** Joinen → Energy/Kreatur sammeln → Spiel komplett schließen → 10 Sek. warten → neu joinen → **alles gespeichert!**
- [ ] **Optionales QA-Skript:** Inhalt von `scripts/studio-multiplayer-qa.luau` in die Server-Command-Bar einfügen & ausführen → alle Checks `OK`.

**Stoppen:** Wenn ein roter Fehler auftritt, kopiere die genaue Zeile aus dem Output-Fenster und melde sie zurück — dann beheben wir sie gezielt vor dem Public Launch!
