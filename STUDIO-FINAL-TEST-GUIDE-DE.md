# FINALER ROBLOX STUDIO AKZEPTANZ- & MULTIPLAYER-TESTGUIDE (DE) — `v3.0.0-rc1`

**Gesamtstatus:** **`PENDING OWNER VERIFICATION`** *(Roblox Studio ist in dieser Linux-Sandbox nicht verfügbar. Offline-Tests ersetzen diese Prüfung **nicht**!)*

---

## Teil A — **18** Finale Studio-Akzeptanz-Prüfpunkte (`F5` Solo — Gate 16)

| # | Prüfpunkt | Erwartetes Ergebnis | Status |
|---:|---|---|---|
| 1 | Spiel öffnet korrekt | `StealAndSurvive2027.rbxlx` lädt ohne XML-Warnung in Studio | `PENDING OWNER VERIFICATION` |
| 2 | Charakter spawnt sicher | Steht stabil auf Grand Nexus (Tageslicht `14.0`) | `PENDING OWNER VERIFICATION` |
| 3 | Kein Durchfallen durch Map | Boden, Rampen, Himmelsbrücken & Basen tragen sicher | `PENDING OWNER VERIFICATION` |
| 4 | Kein sichtbares Flackern | Kein Z-Fighting an Nexus, 4 Biomen, VIP Lounge & Basen | `PENDING OWNER VERIFICATION` |
| 5 | Keine kritischen Client-Fehler | Output-Fenster (`F9`): `0` rote Client-Errors | `PENDING OWNER VERIFICATION` |
| 6 | Keine kritischen Server-Fehler | Output-Fenster (`F9`): `0` rote Server-Errors | `PENDING OWNER VERIFICATION` |
| 7 | Tutorial funktioniert | `[H]` & permanenter HUD-Button öffnen 6 Kapitel; Belohnung **nur 1×** | `PENDING OWNER VERIFICATION` |
| 8 | Kreaturen einsammelbar | *Golden Glowfin* direkt nahe Start-Tor aufheben & zurückbringen | `PENDING OWNER VERIFICATION` |
| 9 | Basen funktionieren | Plot-Zuweisung, Platzieren, Schild (`[F]`), 15 Themes | `PENDING OWNER VERIFICATION` |
| 10 | Währung verdienbar | Tresor füllt sich durch platzierte Kreaturen & lässt sich leeren | `PENDING OWNER VERIFICATION` |
| 11 | Upgrades & Evolution | Floor-Upgrade + 3-zu-1-Fusion + Lock-Schutz funktionieren | `PENDING OWNER VERIFICATION` |
| 12 | Multiplayer funktioniert | Siehe Teil B (`2 / 4 / 8` Spieler) | `PENDING OWNER VERIFICATION` |
| 13 | Raids & Verteidigung | Neulings-Schild blockt; fairer Raid + Intercept sauber | `PENDING OWNER VERIFICATION` |
| 14 | Daten bleiben erhalten | Nach Private Publish: Verlassen → Rejoin → Stand identisch | `PENDING OWNER VERIFICATION` |
| 15 | Mobile-UI funktioniert | Studio *Device Emulator* (Phone & Tablet): nichts abgeschnitten | `PENDING OWNER VERIFICATION` |
| 16 | Shop zeigt sauber an | Unkonfigurierte Items zeigen **`UNAVAILABLE`** (kein `"SETUP ID"`!) | `PENDING OWNER VERIFICATION` |
| 17 | Echte Testkäufe *(falls aktiv)* | Kostenloser Studio-Testkauf gewährt exakt 1× (keine Doppel-Buchung) | `PENDING OWNER VERIFICATION` |
| 18 | Audio spielt *(nach Upload)* | Erst nach Upload der 36 WAVs & `AssetId`-Eintrag hörbar | `PENDING OWNER VERIFICATION` |

---

## Teil B — Einfache Multiplayer-Test-Checkliste (`1 / 2 / 4 / 8` Spieler — Gate 17)

**So startest du in Roblox Studio:** Tab **Test** → *Clients and Servers* → **Local Server** → Spielerzahl wählen → **Start**.  
*(Tipp für **8 GB RAM**: Teste zuerst **`2`**, dann **`4`** Clients! Für **`8` Clients** schließe Browser/Programme oder teste nach Private Publish mit echten Beta-Testern!)*

- [ ] **1 Spieler:** Normaler Join, Plot 1, Welcome-Kreatur, `[H]`-Tutorial, Clean Leave.
- [ ] **2 Spieler (gleichzeitiger Join):** Beide erhalten **unterschiedliche** Basen (kein Konflikt!).
- [ ] **2 Spieler (gleichzeitiges Sammeln):** Wenn beide dieselbe wilde Kreatur anklicken, bekommt sie **nur 1 Spieler** (kein Dupe!).
- [ ] **2 Spieler (Platzieren, Raid & Verteidigung):** Schild blockt Raid; nach Ablauf fairer Raid, Intercept & Rückgabe funktionieren.
- [ ] **2 Spieler (Tod & Respawn):** Reset Character während Raid → Transit-Energie geht sauber zurück ans Opfer!
- [ ] **2 Spieler (Disconnect & Reconnect):** Client 2 schließen → Plot wird sauber freigegeben, keine hängende Kreatur; Rejoin OK.
- [ ] **2 / 4 Spieler (Party & Koop):** Party erstellen, Freunde beitreten, Koop-Mission abschließen, Preset-Pings (`wave`, `gg`) sichtbar.
- [ ] **4 / 8 Spieler (Währung & Shutdown):** Kontostände stimmen bei allen; Server stoppen (*Cleanup*) speichert sauber via `BindToClose`.
- [ ] **Optionales QA-Skript:** Im Server-Command-Bar ausführen: Inhalt von `scripts/studio-multiplayer-qa.luau` einfügen → alle Checks `OK`!
