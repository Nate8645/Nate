# MONETIZATION SETUP & STUDIO TEST GUIDE (DE) — STEAL & SURVIVE 2027 (`v2.4.0-rc1`)

**Stand:** `2026-12-05` · **Für:** Creator / Betreiber (Windows & macOS Roblox Studio)  
**Wichtig:** **Alle `21` Produkt-IDs stehen absichtlich auf `0` (`TODO_CREATOR_HUB`).** Es wurden **keine** falschen IDs erfunden und **nichts** live auf Roblox veröffentlicht!

---

## Schritt 1 — `.rbxlx` herunterladen & sicher in Roblox Studio öffnen

1. Lade **`releases/StealAndSurvive2027.rbxlx`** herunter (`v2.4.0-rc1`).
2. Öffne die Datei per Doppelklick in **Roblox Studio**.
3. Stelle sicher, dass unter **Game Settings → Avatar** **`R15`** aktiv ist *(empfohlen für zukünftige Berechtigung zum erhöhten U.S.-18+-DevEx-Kurs von `$0.0054/R$` seit Juni 2026!)*.
4. Drücke **`F5` (Play)** — der Start funktioniert **sofort offline** (`PlaceId = 0`, automatischer lokaler Session-Lock-Mock).

---

## Schritt 2 — Ersttest mit `ID = 0` (Sicherheitsprüfung VOR der Veröffentlichung)

- Öffne den **Shop** im Spiel:
  - Prüfe die Filter-Buttons: **`ALL (21)`**, **`PASSES (8)`**, **`COSMETICS (10)`**, **`EVENTS (3)`**.
  - Prüfe, dass **jedes Produkt sicher deaktiviert ist** (kein echter Robux-Abzug, klare Meldung, keine Lua-Errors im **Output**-Fenster!).
  - Prüfe, dass **keine** falschen Rabatte, **keine** künstlichen Countdowns und **keine** Popups das Gameplay unterbrechen.
- Besuche die **neue 3D VIP Social Lounge** im offenen Feld bei **Winkel `67.5°`, Radius `138` Studs**:
  - Marmor-Terrasse, 4 Säulen, Pergola-Dach mit Schild **`VIP SOCIAL LOUNGE • 100% COSMETIC • NO P2W`**, 2 Sofas, Tisch.
  - Prüfe: **Null Flackern / Z-Fighting**, **null Neon-Blendung**, saubere Kollision.
- Öffne das **Tutorial (`[H]`)** → prüfe den neuen Eintrag **„Fairer Shop, Kosmetik & 7-Tage-Serie“**.

---

## Schritt 3 — Echte Produkte im Roblox Creator Hub anlegen (erst wenn du bereit bist!)

> ⚠️ **Wichtig (Roblox-Regel seit 30.05.2026):** Lege **alle** Game Passes und Developer Products **direkt in derselben Experience** an (Cross-Game-Verkäufe sind von Roblox deaktiviert!).

1. Speichere/Veröffentliche dein Place zunächst **privat** (nur für dich sichtbar) auf Roblox (`File → Publish to Roblox`).
2. Öffne **https://create.roblox.com → Creations → deine Experience → Monetization**.
3. Aktiviere bei jedem Produkt **Regional Pricing** *(Standard in 2026 — senkt Preise automatisch fair für kaufkraftschwächere Länder)*.
4. Lege die **8 Game Passes** unter **Passes** an:
   - `VIP` — *VIP Cosmetic Membership* (`299 R$`)
   - `SUPPORTER_BUNDLE` — *Founder's Prism Pack* (`499 R$`)
   - `BASE_DECOR_PACK` — *Premium Base Decoration Pack* (`199 R$`)
   - `CREATURE_SKINS` — *Exclusive Creature Appearance Pack* (`249 R$`)
   - `BASE_AUDIO_RADIO` — *Neon Synth Base Moods* (`249 R$`)
   - `THEME_PACK` — *Cosmic Themes Pack* (`149 R$`)
   - `EMOTES_TRAILS` — *Ultimate Animation Pack* (`149 R$`)
   - `NAMETAGS` — *Premium Nametag Collection* (`99 R$`)
5. Lege die **13 Developer Products** unter **Developer Products** an:
   - `PRISM_PACK_SMALL` (`49 R$`), `PRISM_PACK_MEDIUM` (`149 R$`), `PRISM_PACK_LARGE` (`399 R$`)
   - `BASE_THEME_UNLOCK` (`199 R$`), `CREATURE_APPEARANCE_BUNDLE` (`299 R$`), `CELEBRATION_EFFECTS_PACK` (`99 R$`), `SEASONAL_COSMETIC_BUNDLE` (`399 R$`), `SHIELD_SKIN_AURORA` (`69 R$`)
   - `SERVER_PARTY_SURGE` (`99 R$`), `SERVER_BOSS_SUMMON` (`149 R$`), `SERVER_PORTAL_KEY` (`199 R$`)
   - `CREATOR_TIP_JAR` (`49 R$`), `ULTIMATE_SUPPORTER_TIP` (`999 R$`)
6. Trage jede echte numerische ID in **`ReplicatedStorage → Shared → Config → Monetization`** (`src/shared/Config/Monetization.luau`) anstelle von `0` ein.

---

## Schritt 4 — Kauf- & Compliance-Test in Roblox Studio (GRATIS — kein echtes Robux wird abgezogen!)

1. **Testkäufe in Studio:** In Roblox Studio kosten `Developer Product`- und `Game Pass`-Testkäufe **0 echte Robux**.
   - Teste 1 Game Pass (`VIP`) → `[VIP]`-Tag & Cosmetics freigeschaltet → **Rejoin** → weiterhin aktiv.
   - Teste 1 Prism-Paket (`PRISM_PACK_SMALL`) → exakt `+60 CosmeticPrisms`, **`Shards` bleiben unverändert!**
   - Teste `BASE_THEME_UNLOCK` **zweimal** → 1. Kauf schaltet `cyberpunk_hq` frei, 2. Kauf vergütet automatisch **`+260 CosmeticPrisms`**.
   - Teste **`RESTORE PURCHASES`**-Button im Shop.
2. **Regional- & Policy-Test:** Aktiviere in Roblox Studio den **Player Emulator** (`Test → Emulator`) und teste Regionen wie **CH, DE, US, UK, NL, BE, AU, BR** — da SS27 **0 bezahlte Zufalls-Items** enthält, muss der Shop in **allen** Ländern vollständig nutzbar bleiben!
3. **Multiplayer-Check (`Gate 11`):** Starte einen Local Server mit `2 / 4 / 8` Spielern und führe `scripts/studio-multiplayer-qa.luau` in der Server Command Bar aus.
4. **Visueller Check (`Gate 10`):** Siehe `STUDIO-VISUAL-TEST-GUIDE-DE.md` (Beleuchtung, Biome, Basen, Rampen, Mobile-Ansicht, FPS).

---

## Schritt 5 — Lokalen Revenue-Simulator selbst starten

```bash
python3 scripts/simulate-revenue.py
# oder maschinenlesbares JSON:
python3 scripts/simulate-revenue.py --json
```

---

## Schritt 6 — Offizielle DevEx-Checkliste (vor erster Auszahlung)

- [ ] Mindestens **`30.000` *Earned Robux*** *(nur aus legitimen In-Game-Verkäufen / Creator Rewards; nicht gekauft!)*
- [ ] Alter `13+` (oder elterliche Zustimmung), verifizierte E-Mail-Adresse, regelkonformer Account
- [ ] Gültige **Steuerformulare** (`W-8BEN` für Schweiz / Nicht-US) im DevEx-Portal (Tipalti)
- [ ] Erfahrung erfüllt **Roblox Terms of Use & Community Standards** (inkl. Alterskennzeichnung / Experience Questionnaire!)
- [ ] **Nie vergessen:** Erst **nach** bestandenen Studio-Gates 10, 11 & 12 auf **Public** stellen!
