# RELEASE_CHECKLIST.md — Go-Live-Checkliste (`v1.0.0`)

## A. Code, Architektur & Sicherheit (bereits lokal erledigt)
- [x] Alle 34 First-Party `.luau`-Dateien mit `--!strict` versehen
- [x] `stylua --check` ohne Fehler bestanden
- [x] `luau-compile 0.748` auf allen 39 `.luau`-Dateien ohne Syntaxfehler
- [x] `scripts/static-security-audit.py`: 0 Errors, 0 Warnings
- [x] `tests/run_all.luau`: **35 / 35** Tests bestanden (inkl. Anti-Dupe, Idempotency, Fair-Raid, 100+ Kreaturen, Fuzzing)
- [x] 8-Spieler × 1.000-Ticks Benchmark: `96.64 ms` (`0.097 ms/Tick`)
- [x] `ServerScriptService.LoadStringEnabled = false` & `HttpService.HttpEnabled = false`
- [x] Vendored `ProfileStore` (Apache-2.0) + Lizenzdatei enthalten
- [x] `releases/StealAndSurvive2027.rbxlx` gebaut & XML-roundtrip-validiert
- [x] `releases/StealAndSurvive2027-SourceKit.zip` gebaut

## B. Windows / Roblox Studio Integration (vor Veröffentlichung)
- [ ] Optional: `.\scripts\install-windows.ps1 -ConfigureMcp -BuildPlace` ausgeführt
- [ ] `selene src/` und `lune run tests/lune_check.luau` ohne Fehler (lokal oder GitHub Actions CI)
- [ ] Place in Roblox Studio geöffnet & `scripts/studio-setup.luau` in Command Bar ausgeführt
- [ ] Solo Playtest (F5): 0 rote Fehler im Output
- [ ] Lokaler Multiplayer-Test (2 Clients): Gate-Breach, Raid-Alarm, Intercept, Holo-Echo, Shield-Block
- [ ] Mobile Device Emulator getestet (iPhone/Android Portrait & Landscape, Low-GFX Toggle, Touch-Buttons)
- [ ] Gamepad-Steuerung geprüft (`Q/B`, `F/Y`, `B/DPadDown`)
- [ ] **Game Settings → Avatar → Avatar Type = `R15`** (zwingend für U.S. 18+ DevEx $0.0054 Rate!)
- [ ] **Game Settings → Security → Enable Studio Access to API Services = `ON`** & Save/Rejoin getestet

## C. Assets & Monetarisierung (Creator Dashboard)
- [ ] 13 `.wav`-Dateien aus `assets/audio/` hochgeladen & `rbxassetid://...` in `AudioConfig.luau` eingetragen
- [ ] 5 Game Passes erstellt (`VIP`, `CREATURE_SKINS`, `THEME_PACK`, `EMOTES_TRAILS`, `NAMETAGS`) → IDs in `Monetization.luau`
- [ ] 5 Developer Products erstellt (`SERVER_BOSS_SUMMON`, `SERVER_PARTY_SURGE`, `SHIELD_SKIN_AURORA`, `SHARD_PACK_SMALL`, `CREATOR_TIP_JAR`) → IDs in `Monetization.luau`
- [ ] **Regional Pricing** für alle Passes & Produkte im Creator Dashboard aktiviert
- [ ] Studio Test-Käufe durchgeführt & Idempotenz im Output bestätigt
- [ ] Spiel-Icon (`assets/marketing/game_icon.png`) hochgeladen
- [ ] 3 Thumbnails (`assets/marketing/thumbnail_1..3.png`) hochgeladen & Moderationsstatus *Approved* bestätigt

## D. Compliance & Store-Seite
- [ ] **Content Maturity Questionnaire** wahrheitsgemäß ausgefüllt (**Paid Random Items = NEIN**, **Simulated Gambling = NEIN**)
- [ ] Player Emulator für regulierte Regionen (UK, NL, BE, AU, BR) kurz geprüft
- [ ] Max. Servergröße auf **8 Spieler** gestellt (passend zu 8 Plots!)
- [ ] Spielname & SEO-Beschreibung aus `docs/MARKETING_KIT.md` eingetragen
- [ ] Optional: Private Server aktiviert (`15 R$/Monat` oder kostenlos)
- [ ] **Explizite Nutzerfreigabe** erhalten → Access von *Private* auf **Public** stellen!

## E. Tag-1 nach Launch
- [ ] Creator Hub → *Analytics → Acquisition / Onboarding Funnel* prüfen (Ziel: >75 % Step 2)
- [ ] Server-Error-Rate im *Performance / Error Report* Dashboard prüfen (<0.5 % Ziel)
- [ ] Erste 3 TikToks / YouTube Shorts gemäß `docs/MARKETING_KIT.md` veröffentlichen
- [ ] Erstes Samstags-Update (`v1.1`) einplanen
