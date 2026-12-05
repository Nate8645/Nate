# TIKTOK, SHORTS & REELS CONTENT FACTORY + TRAILER PLAN (`v2.5.0-rc1`)

**Stand:** `2026-12-05` · **Budget:** `CHF 0` · **Auto-Publish:** **DEAKTIVIERT** *(immer echte Gameplay-Aufnahmen & manuelle Freigabe!)*  
**Video-Produktionsstatus:** **`PENDING`** *(FFmpeg & echtes Roblox Studio Gameplay-Footage sind in dieser Linux-Sandbox nicht vorhanden. Reale Videos werden auf dem Creator-PC via **OBS Studio + FFmpeg** aus echtem Gameplay erstellt — keine Fake-Reaktionen, kein Fake-Gameplay!)*

---

## 1. Wiederverwendbare 9:16-Vertikal-Pipeline (`1080×1920`, TikTok / Shorts / Reels)

- **Format:** `1080 × 1920` (9:16), `60 fps` (oder `30 fps` auf GT 1030), `H.264 / yuv420p`, Audio `AAC 192 kbps`.
- **Safe-Zones:** Obere `240 px` & untere `360 px` freihalten (Platform-UI & Untertitel). Vorlage liegt bereit in `assets/marketing/roblox_ready_v25/vertical_9x16_template_1080x1920.jpg`.
- **Untertitel (kostenlos, lokal):** `whisper.cpp` oder `faster-whisper` (`INT8`) → `.srt` exportieren, dann mit FFmpeg einbrennen.
- **Fertigen Befehl erzeugen:**
  ```bash
  python3 scripts/marketing-ops.py --video-cmd --input raw_obs_clip.mp4 --output tiktok_01.mp4 --subs tiktok_01.srt
  ```
- **Plattform-Anpassung:**
  - *TikTok:* Schneller 1.5s-Hook, knackige 15–35s, Frage im Kommentar-CTA, keine fremden Wasserzeichen!
  - *YouTube Shorts:* Loop-Ende, prägnanter suchbarer Titel (`< 60 Zeichen`), 20–45s.
  - *Instagram Reels:* Sauberes Cover aus `roblox_ready_v25/`, 15–30s, kurze lesbare Caption.

---

## 2. Alle **50** originalen TikTok- / Shorts-Video-Konzepte

*Legende: Jedes Konzept umfasst **Hook · Gameplay-Aufnahme · Story-Struktur · On-Screen-Text · Schnitt · Dauer · Caption · Hashtags · CTA**.*

### A. Seltene Kreaturen & Mutationen (`01–08`)
1. **Erste 10 Sekunden:** Hook *„Ich gebe dir 10 Sekunden für dein erstes Golden-Pet!“* | Footage: Spawn → Golden Glowfin | Story: Spawn→Sprint→Pickup→Deposit | Text: `0:01 SPAWN -> 0:08 GOLDEN!` | Schnitt: Live-Timer | `15s` | Caption: *Direkt vor der Tür — ohne 1 Robux.* | `#roblox #robloxdev #stealandsurvive2027` | CTA: *Schaffst du es schneller?*
2. **Prismatic-Mutation:** Hook *„Warum leuchtet diese Kreatur in Regenbogenfarben?“* | Footage: Prismatic-Fund + Codex | Story: Entdeckung→Zoom→Codex-Bonus | Text: `PRISMATIC FOUND! 0 ROBUX` | Schnitt: Chime-Cut | `18s` | Caption: *Reines Glück beim Erkunden, keine Lootbox.* | `#robloxgames #creaturecollector` | CTA: *Welche Mutation magst du?*
3. **Voidtouched-Alarm:** Hook *„Schau niemals weg, wenn der Vulkan bricht…“* | Footage: Void Caldera Spawn | Story: Vulkan-Anlauf→Fund→Heimrennen | Text: `VOIDTOUCHED IN CALDERA` | Schnitt: Herzschlag-Zoom | `22s` | Caption: *Sicher in den Tresor geschafft!* | `#roblox #robloxshorts` | CTA: *Hättest du es riskiert?*
4. **Top 5 süßeste Kreaturen:** Hook *„Bewerte unsere 5 niedlichsten Kreaturen (1–10)!“* | Footage: `InspectCreature`-Kamera | Story: 5× 3s-Showcase | Text: `#5 bis #1` | Schnitt: Beat-Sync | `20s` | Caption: *Alle 100 Arten selbst gebaut.* | `#robloxart #indiedev` | CTA: *Nummer in die Kommentare!*
5. **1 von 100 Codex-Jagd:** Hook *„Tag 1: Alle 100 Kreaturen ohne Pay-to-Win sammeln!“* | Footage: Codex-UI + 3 Fänge | Story: Ziel→3 Biome→Fortschritt `4/100` | Text: `SERIE: 4/100 FREE` | Schnitt: Schnelle Jump-Cuts | `28s` | Caption: *Keine Abkürzungen, 100 % F2P.* | `#robloxchallenge #f2p` | CTA: *Folge für Tag 2!*
6. **Cryo-Gletscher-Schatz:** Hook *„In diesem Eislabor versteckt sich meine Lieblingskreatur“* | Footage: Cryo Vault Radar-Lab | Story: Torbogen→Eisspitzen→Fang | Text: `CRYO VAULT GUIDE` | Schnitt: Sanfte Kamerafahrt | `20s` | Caption: *Jedes Biom hat eigene Architektur.* | `#roblox #gaming` | CTA: *Eis oder Vulkan?*
7. **Solar-Pyramiden-Sprint:** Hook *„Rauf auf die 5-stufige Pyramide in 4 Sekunden“* | Footage: Solar Spire Rampe | Story: Rampenlauf→Spitze→Fang | Text: `SOLAR SPIRE PEAK` | Schnitt: Whoosh-Cuts | `16s` | Caption: *Die Aussicht lohnt sich immer.* | `#roblox #robloxfyp` | CTA: *Team Solar?*
8. **Verdant-Wasserfall-Fund:** Hook *„Hinter dem Wasserfall wartet…“* | Footage: Verdant Dome Wasserfall | Story: Anlauf→Kieselbecken→Ruinenbogen | Text: `VERDANT DOME` | Schnitt: Natur-Ambience WAV | `19s` | Caption: *Ruhiges Sammeln statt Stress.* | `#cozygaming #roblox` | CTA: *Welches Biom zuerst?*

### B. Lustige Gameplay-Momente (`09–14`)
9. **Schild 0,2 Sek. vorher:** Hook *„Der knappste Schild-Klick des Jahres!“* | Footage: Raider am Tor → `[F]` Shield | Story: Alarm→Sprint→Schild zu | Text: `0.2s GERETTET` | Schnitt: Freeze-Frame | `14s` | Caption: *Knapp daneben ist auch vorbei.* | `#robloxfunny #clutch` | CTA: *1–10 wie knapp?*
10. **Abgefangen auf halbem Weg:** Hook *„Er dachte, mein Tresor gehört ihm…“* | Footage: Fairer Intercept-Moment | Story: Heist-Meldung→Verfolgung→Rückholung | Text: `NICHT HEUTE!` | Schnitt: Zoom + Boing-SFX | `17s` | Caption: *Energie sauber zurückgeholt!* | `#roblox #stealandsurvive` | CTA: *Team Raider oder Defender?*
11. **Disconnect-Schutz getestet:** Hook *„Was passiert, wenn ein Dieb ALT+F4 drückt?“* | Footage: 2-Spieler Studio Local Test | Story: Heist→Leave→Energie zurück | Text: `ANTI-EXPLOIT CHECK` | Schnitt: Split-Text | `21s` | Caption: *Transit-Energie geht sofort ans Opfer zurück.* | `#robloxdev #anticheat` | CTA: *Welchen Exploit als Nächstes testen?*
12. **Meine Kreaturen schlafen:** Hook *„Wenn du kurz AFK bist…“* | Footage: `sleeping` & `happiness` Animation | Story: Zoom auf 3 Kreaturen | Text: `15 ANIMATION STATES` | Schnitt: Ruhige Musik | `15s` | Caption: *Jede Kreatur hat Stimmung & Leben.* | `#roblox #cute` | CTA: *Welche Animation fehlt noch?*
13. **Himmelsbrücken-Stau:** Hook *„4 Freunde, 1 schmale Holzbrücke“* | Footage: 4-Spieler-Squad auf Skybridge | Story: Wettrennen→Winken (`wave`) | Text: `BRÜCKEN-RENNEN` | Schnitt: Schnelle Perspektivwechsel | `18s` | Caption: *Mit Freunden einfach doppelt witzig.* | `#robloxfriends #coop` | CTA: *Markiere deinen Duo-Partner!*
14. **Wenn der Nachbar Floor 3 hat:** Hook *„Mein Starter-Zaun vs. mein Nachbar“* | Footage: Plot 1 (Floor 1) → Schwenk zu Floor 3 | Story: Vergleich→Motivation | Text: `TAG 1 VS. TAG 7` | Schnitt: Langsamer Pan | `15s` | Caption: *Komplett ohne Geld erreichbar.* | `#robloxtycoon #relatable` | CTA: *Wie hoch ist deine Base?*

### C. Basis-Fortschritt & 15 Themes (`15–20`)
15. **Floor 1 → Floor 3 Timelapse:** Hook *„Von 1 kleinen Pad zur goldenen Zitadelle“* | Footage: Etagen-Upgrades | Story: Floor 1→2→3 Sky-Beacon | Text: `FLOOR 1 -> 2 -> 3` | Schnitt: Match-Cut | `22s` | Caption: *Jede Etage ändert deine Architektur!* | `#robloxbuild #progression` | CTA: *Welcher Tier gefällt dir?*
16. **Cyberpunk HQ vs. Ancient Temple:** Hook *„Welches Basis-Theme wählst du?“* | Footage: Theme-Wechsel | Story: 5s Cyberpunk vs. 5s Temple | Text: `LINKS ODER RECHTS?` | Schnitt: Wisch-Blende | `16s` | Caption: *Alle 15 Themes rein visuell (0 P2W).* | `#roblox #design` | CTA: *1 oder 2 in die Kommentare!*
17. **Alle 8 neuen Themes in 24 Sek.:** Hook *„8 brandneue Basis-Welten — 0 % Pay-to-Win“* | Footage: Schneller Schnitt durch 8 Themes | Story: 3s je Theme | Text: Theme-Name oben | Schnitt: Beat-Drop | `24s` | Caption: *Golden Palace, Crystal Fortress, Frozen Citadel…* | `#robloxupdate #gaming` | CTA: *Dein Favorit?*
18. **Crystal Fortress vs. Frozen Citadel:** Hook *„Zwei Eis-Basen — erkennst du den Unterschied?“* | Footage: Detail-Schwenk | Story: Farben & Wände | Text: `DETAIL-CHECK` | Schnitt: A/B-Cut | `17s` | Caption: *Ohne blendendes Neon, 100 % lesbar.* | `#roblox #aesthetics` | CTA: *Crystal oder Frozen?*
19. **Space Station HQ Tour:** Hook *„Ich habe eine Raumstation im Nexus gebaut“* | Footage: Space Station + Deko | Story: Eingang→Hof→Dach | Text: `SPACE STATION TOUR` | Schnitt: Ruhiger Walk | `25s` | Caption: *Mit Shards komplett gratis freispielbar.* | `#roblox #scifi` | CTA: *Nächstes Theme-Wunsch?*
20. **VIP Social Lounge Rundgang:** Hook *„Das fairste VIP-System auf Roblox?“* | Footage: VIP Pavilion (`67.5°, r=138`) | Story: Schild `NO P2W`→Sofas→Stats `1.0x` | Text: `VIP = 0% PAY TO WIN` | Schnitt: Klarer Info-Text | `22s` | Caption: *Schöner Treffpunkt, null Spielvorteil.* | `#roblox #fairplay` | CTA: *Sollten alle Spiele so sein?*

### D. Epische Verteidigung & Arena (`21–25`)
21. **Neulings-Schild erklärt:** Hook *„Wirst du in Minute 1 ausgeraubt? NEIN!“* | Footage: Newcomer-Shield | Story: Raider prallt ab→Erklärung | Text: `FAIRER ANFÄNGERSCHUTZ` | Schnitt: Klarer Zoom | `16s` | Caption: *Erst in Ruhe lernen, dann Taktik.* | `#roblox #newplayer` | CTA: *Findest du das fair?*
22. **Perfekte Tresor-Taktik:** Hook *„3 einfache Tipps, um deinen Tresor zu schützen“* | Footage: Shield, Vault Collect, Gate | Story: Tipp 1→2→3 | Text: `1. LEEREN 2. SCHILD 3. TOR` | Schnitt: Nummerierte Cards | `26s` | Caption: *So verlierst du nie deinen Fortschritt.* | `#robloxtips #guide` | CTA: *Speichere für später!*
23. **Opt-in PvP-Arena Tour:** Hook *„Nur kämpfen, wenn DU es willst!“* | Footage: Arena (`292.5°`), `SAFE PREP A/B` | Story: Tribünen→Deckung→Scoreboard | Text: `OPT-IN • FAIR • NO P2W` | Schnitt: Dynamischer Orbit | `21s` | Caption: *Kein Zwangs-PvP, reine Fairness.* | `#robloxpvp #gaming` | CTA: *1v1 mit deinem Freund?*
24. **Aurora-Schild-Skin:** Hook *„Gleiche Dauer, neuer Look“* | Footage: Standard-Schild vs. Aurora | Story: Timer-Vergleich | Text: `IDENTISCHE DAUER!` | Schnitt: Side-by-Side | `15s` | Caption: *Kosmetik bleibt Kosmetik.* | `#roblox #nop2w` | CTA: *Gefällt dir Aurora?*
25. **Base-Defense-Highlight speichern:** Hook *„Wusstest du, dass du Highlights speichern kannst?“* | Footage: Defense → Save Moment Button | Story: Aktion→Freiwilliger Screenshot-Dialog | Text: `NUR MIT DEINEM KLICK` | Schnitt: UI-Zoom | `18s` | Caption: *Nutzt Roblox' offizielle Capture-API.* | `#roblox #feature` | CTA: *Teile deinen besten Moment!*

### E. Kreaturen-Evolution (`26–31`)
26. **3-zu-1-Evolution ohne Zufall:** Hook *„Kein 1-%-Fail! 3 gleiche = sichere Evolution“* | Footage: Fusion-Panel → `Mk.II` | Story: 3 Pets→Fusion→`Mk.II` | Text: `100% DETERMINISTISCH` | Schnitt: Evolution-Kamera | `20s` | Caption: *Respektiert deine Spielzeit.* | `#roblox #evolution` | CTA: *Lieber sicher oder Glück?*
27. **Mk.I → Mk.II → Mk.III Showcase:** Hook *„Vom Mini-Welpen zum gepanzerten Champion“* | Footage: Alle 3 Stufen nebeneinander | Story: Krone, Hörner, Flügel, Medaillon | Text: `MK.I -> MK.II -> MK.III` | Schnitt: Zoom-Sequenz | `22s` | Caption: *Sichtbares Wachstum auf jeder Stufe.* | `#roblox #3dart` | CTA: *Bewertung 1–10?*
28. **Vorher/Nachher Vergleichskarte:** Hook *„Lohnt sich die Evolution wirklich?“* | Footage: `EvolutionCompareCard` UI | Story: Werte vorher→nachher | Text: `KLARE WERTE` | Schnitt: Snappy-Cut | `17s` | Caption: *Transparent vor jedem Klick.* | `#robloxdev #uidesign` | CTA: *Welche Art zuerst?*
29. **Kreaturen-Kosmetik (8 Slots):** Hook *„8 Slots um deine Kreatur anzuziehen!“* | Footage: Flügel, Krone, Schal, Trail | Story: Gratis-Items + Premium-Items | Text: `STAT BONUS = 0` | Schnitt: Schnelle Outfit-Cuts | `23s` | Caption: *Gratis Day-7-Schal inklusive!* | `#roblox #customization` | CTA: *Krone oder Flügel?*
30. **Beste Mutation bleibt erhalten:** Hook *„Verliere ich mein Golden-Pet bei der Fusion?“* | Footage: 1 Golden + 2 Normal → Golden Mk.II | Story: Frage→Beweis | Text: `BESTE VARIANTE BLEIBT!` | Schnitt: Checkmark-SFX | `16s` | Caption: *Kein fieses Verlieren seltener Funde.* | `#robloxtips #fairgame` | CTA: *Wusstest du das?*
31. **Tag-7-Schal komplett gratis:** Hook *„Gratis-Kosmetik — sogar wenn du 1 Tag verpasst!“* | Footage: 7-Tage-Kalender | Story: 48h-Schonfrist erklärt | Text: `1 TAG SCHONFRIST • 0 R$` | Schnitt: Ruhig & freundlich | `19s` | Caption: *Kein bezahlter Streak-Repair.* | `#roblox #ethicalgaming` | CTA: *Faires System?*

### F. Versteckte Geheimnisse & Erkundung (`32–36`)
32. **Relikt #1 SolarMesa:** Hook *„90 % laufen an diesem Geheimnis vorbei…“* *(erst nutzen wenn faktisch geprüft — sonst: „Hast du dieses Relikt schon entdeckt?“)* | Footage: Rampe `r=178` → SolarMesa | Text: `RELIC 1/4: SOLARMESA` | `18s` | `#robloxsecrets` | CTA: *Willst du #2 sehen?*
33. **Relikt #2 CryoRidge:** Hook *„Geheimes Relikt hoch über dem Eis“* | Footage: CryoRidge Klippe | Text: `RELIC 2/4` | `18s` | `#roblox #explore` | CTA: *Gefunden?*
34. **Relikt #3 VerdantBluff:** Hook *„Über die Himmelsbrücke zum Wald-Relikt“* | Footage: Skybridge → VerdantBluff | Text: `RELIC 3/4` | `19s` | `#roblox` | CTA: *Noch 1 übrig!*
35. **Relikt #4 VoidCrag:** Hook *„Das letzte geheime Relikt am Vulkan!“* | Footage: VoidCrag | Text: `RELIC 4/4 COMPLETE!` | `20s` | `#robloxsecrets` | CTA: *Alle 4 geschafft?*
36. **Astral Sky Portal:** Hook *„Wenn sich dieses Portal öffnet, renn rein!“* | Footage: `SecretPortal` Event | Text: `55 SEKUNDEN OFFEN` | `21s` | `#robloxevent` | CTA: *Was hast du oben gefunden?*

### G. Multiplayer & Koop (`37–41`)
37. **Void Titan Co-op Boss:** Hook *„Der ganze Server gegen EINEN Titan!“* | Footage: `VoidBossRaid` | Story: Alle greifen an→geteilte Belohnung | Text: `ALLE GEWINNEN ZUSAMMEN` | `26s` | `#robloxboss #coop` | CTA: *Würdest du mitkämpfen?*
38. **Gratis Freunde-Bonus:** Hook *„Bis zu +40 % Bonus — komplett kostenlos“* | Footage: Freunde joinen + HUD-Badge | Text: `+10% PRO FREUND` | `16s` | `#robloxfriends` | CTA: *Lade dein Squad ein!*
39. **2-Spieler Duo-Mission:** Hook *„Duo-Challenge: 6 Kreaturen in 1 Runde!“* | Footage: 2P Party Objective | Text: `DUO MISSION` | `24s` | `#robloxcoop` | CTA: *Wer ist dein Duo?*
40. **4-Spieler Biom-Rallye:** Hook *„4 Freunde, 4 Biome gleichzeitig!“* | Footage: 4P Party Rallye | Text: `SQUAD RALLYE` | `25s` | `#roblox` | CTA: *Welches Biom übernimmst du?*
41. **Sichere Preset-Pings:** Hook *„Teamplay auch ohne Chat!“* | Footage: `wave / gg / help_boss` Pings | Text: `SICHER & SCHNELL` | `15s` | `#robloxsafety` | CTA: *Ideal für Mobile!*

### H. Devlogs & Behind-the-Scenes (`42–46`)
42. **CHF 0 Budget Devlog:** Hook *„Ein komplettes Roblox-Spiel mit 0 CHF Budget?“* | Footage: Welt-Übersicht + Code | Text: `BUDGET: 0 CHF` | `32s` | `#gamedev #robloxdev` | CTA: *Was sollen wir verbessern?*
43. **1.106 automatisierte Tests:** Hook *„Warum dieses Spiel kaum abstürzen soll“* | Footage: Terminal `run-tests.sh` (`1106/1106`) | Text: `1,106 TESTS • 0 FEHLER` | `20s` | `#coding #luau #robloxdev` | CTA: *Schreibt uns jeden Bug!*
44. **Zero-Z-Fighting-Magie:** Hook *„Hasst du flackernde Böden in Roblox?“* | Footage: Saubere Marmor-/Biom-Kanten | Text: `0 OVERLAPS • 0 FLACKERN` | `21s` | `#robloxdev #3d` | CTA: *Achtet ihr auf sowas?*
45. **Läuft auf GT 1030 & alten Handys:** Hook *„Low-End-PC-Check: LOW / MEDIUM / HIGH“* | Footage: Grafik-Strip Wechsel | Text: `3 GRAFIK-PROFILE` | `22s` | `#lowendpc #robloxmobile` | CTA: *Auf welchem Gerät spielst du?*
46. **13 Sprachen eingebaut:** Hook *„Sprichst du Deutsch, Polnisch, Arabisch oder Japanisch?“* | Footage: Sprachwechsel + RTL | Text: `13 SPRACHEN` | `19s` | `#globalgaming #roblox` | CTA: *Welche Sprache fehlt?*

### I. Live-Event-Ankündigungen (`47–50`)
47. **Legendary Rift Invasion:** Hook *„Dieses Wochenende: Rift Invasion!“* | Footage: Portal-Event | Text: `ECHTER ZEITPLAN • KEIN FAKE-TIMER` | `18s` | `#robloxevent` | CTA: *Bist du dabei?*
48. **Golden Creature Festival:** Hook *„48 Stunden pures Gold im Nexus!“* | Footage: Golden Surge | Text: `GOLDEN FESTIVAL` | `17s` | `#roblox` | CTA: *Hol dir das Event-Badge!*
49. **Meteor Storm Survival:** Hook *„Weiche jedem Ring aus & sammle Shards“* | Footage: `MeteorShower` | Text: `METEOR STORM` | `19s` | `#roblox` | CTA: *Schaffst du 3 Wellen?*
50. **Global Collection Challenge:** Hook *„Schafft die Community das gemeinsame Ziel?“* | Footage: Fountain Plaza + Codex | Text: `COMMUNITY GOAL` | `22s` | `#robloxcommunity` | CTA: *Jede Kreatur zählt!*

---

## 3. Professioneller Game-Trailer-Produktionsplan *(Status: `PENDING` bis echtes Studio-Footage aufgenommen wurde)*

| Format | Dauer | Ziel | Musik-Anforderung |
|---|---|---|---|
| **Teaser** | **15 Sek.** | Schneller TikTok/Shorts-Teaser & Game-Page-Loop | Eigene/lizenzfreie treibende Synth-Fanfare (128 BPM) |
| **Gameplay-Trailer** | **30 Sek.** | Zeigt echten Core-Loop (`Collect → Base → Defend → Evolve`) | Helle futuristische Abenteuer-Melodie + `assets/audio/` WAVs |
| **Launch-Trailer** | **60 Sek.** | Komplette Welt, 4 Biome, Koop-Boss, VIP-Lounge & Fair-Play-Versprechen | 3-Akt-Aufbau (Ruhig → Action → Finale Fanfare) |

### Shot-List — **60-Sekunden Launch-Trailer** *(für 30s: Shots 1,2,4,6,8; für 15s: Shots 1,4,8)*
1. **`0:00–0:06` (Reveal):** Ruhiger Kran-Schwenk über den sonnigen Grand Nexus & 3-stufigen Brunnen (*Text: „WELCOME TO THE NEXUS“*).
2. **`0:06–0:14` (Hook):** Spieler spawnt, schnappt *Golden Glowfin* direkt am Tor, deponiert ihn (*SFX: Pickup + Deposit Chime*).
3. **`0:14–0:24` (4 Biome):** 4 schnelle 2.5s-Cuts: *Solar Spire Pyramide → Cryo Vault Labor → Verdant Wasserfall → Void Caldera Vulkan*.
4. **`0:24–0:33` (Steal & Defend):** Rival-Raid-Alarm → knappe Schild-Aktivierung (`[F]`) → fairer Intercept!
5. **`0:33–0:42` (Evolution):** 3 Kreaturen im Labor → Evolution-Kamera → `Mk.III` mit Krone, Flügeln & Rüstung!
6. **`0:42–0:50` (Koop & Basis):** 4 Freunde auf Himmelsbrücke + Co-op *Void Titan* Boss + Floor-1→Floor-3-Zitadelle.
7. **`0:50–0:55` (Fair Play):** Schnelle Einblendung: *„100 CREATURES • 15 BASE THEMES • ZERO PAY-TO-WIN“*.
8. **`0:55–1:00` (End-Screen):** Volt-Pup-Wappen (`game_icon_v25_512x512.png`) + **`STEAL & SURVIVE 2027`** + *„PLAY FREE ON ROBLOX“*.

### OBS-Aufnahme-Checkliste (auch für GT 1030 / Athlon 3000G!)
- Grafik-Profil im Spiel auf `MEDIUM` (oder `HIGH` bei starkem PC); Auflösung `1920×1080` (`30` oder `60 fps`), Encoder `NVENC`/`x264 veryfast`, `CQP 20 / CRF 20`.
- `Shift+C` / freie Studio-Kamera nur in ruhigen Schwenks; **niemals** fremde echte Spielernamen ohne Zustimmung im Video hervorheben!
