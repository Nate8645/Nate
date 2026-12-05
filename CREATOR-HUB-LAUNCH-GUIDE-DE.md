# ROBLOX CREATOR HUB LAUNCH-ASSISTENT (DEUTSCH) — `STEAL & SURVIVE 2027 v3.0.0-final-rc`

**Für Einsteiger geschrieben — Schritt für Schritt (`23` Schritte) · Stand: `2026-12-05`**  
*Alle Roblox-Anforderungen wurden am **05.12.2026** gegen die offizielle Dokumentation (`create.roblox.com`) geprüft!*

> 💰 **WICHTIGER KOSTEN- & 2026-REGEL-HINWEIS (BITTE ZUERST LESEN!):**
> - **Privates Veröffentlichen, Studio-Tests, `36` Audio-Uploads (`100/Monat` gratis!), Game-Pass-/Dev-Product-Erstellung & öffentliches Veröffentlichen für `16+` (altersgeprüft) & Trusted Friends sind 100 % KOSTENLOS (`0 Robux / CHF 0`)!**
> - **⚠️ KOSTENPFLICHTIGE OPTION — Erweiterung auf ALLE Altersgruppen (*Roblox Kids* 5–8 & *Roblox Select* 9–15, neue Roblox-Regel 2026):**  
>   Möchtest du später zusätzlich Kinder/Jugendliche unter 16 erreichen, verlangt Roblox laut offizieller Doku (`create.roblox.com/docs/production/publishing/kids-and-select`):
>   1. Account-Verifikation *(Gesichts-Altersschätzung `<18` oder Ausweis `18+`)* + **2-Faktor-Authentifizierung (2FA)**
>   2. Vollständigen Content Ratings Questionnaire (*Minimal / Mild / Moderate*)
>   3. **Entweder** ein seit **2 Monaten aktives Roblox Plus / Premium Abo** **ODER** eine **einmalige, erstattbare Gebühr von `1,000 Robux`** *(wird zurückerstattet, wenn das Spiel 60 Tage lang 25 stark engagierte Spieler ohne permanente Moderation hält!)*
>   4. **Evaluationsphase:** Mind. **`100` Unique Plays** von stark engagierten altersgeprüften Spielern innerhalb von 60 Tagen (zuerst im `16+`-Testmodus).
>   - **Empfehlung bei Budget `CHF 0`:** **Starte komplett KOSTENLOS im `Private`- und dann im `16+`-Modus!** Zahle die `1,000 Robux` **nur**, wenn du selbst ausdrücklich entscheidest, auf *Kids & Select* zu erweitern!

---

## Alle **23** Schritte zum sicheren Launch

1. **Finale `.rbxlx`-Datei herunterladen & öffnen:**  
   Lade `releases/StealAndSurvive2027.rbxlx` vom GitHub-Release **`v3.0.0-final-rc`** herunter und öffne sie per Doppelklick in **Roblox Studio** (Windows/macOS). *(Deaktiviere fremde/unnötige Studio-Plugins!)*
2. **Solo-Test mit `F5`:**  
   Drücke **`F5`** (Play). Prüfe sicheren Spawn, Bewegung, Tutorial (`[H]`), Kreaturen sammeln & Basis-Upgrade anhand von **`FINAL-STUDIO-TEST-GUIDE-DE.md`**. Stoppe mit **`Shift + F5`**.
3. **Multiplayer-Test starten:**  
   Gehe zum Tab **Test** → *Clients and Servers* → wähle **Local Server** + **`2 Players`** (danach `4`, und wenn dein PC genug RAM hat `8`) → **Start**. Prüfe Basis-Trennung, Raids & Disconnect.
4. **Erlebnis PRIVAT veröffentlichen:**  
   Klicke oben links **File → Publish to Roblox** → Titel: **`Steal & Survive 2027`** → klicke **Create / Publish**. Standardmäßig ist das Spiel **privat** (nur für dich sichtbar)!
5. **Roblox Creator Hub öffnen:**  
   Öffne im Browser **https://create.roblox.com** → melde dich mit deinem Roblox-Konto an → **Creations** → klicke auf **Steal & Survive 2027**.
6. **Experience-Einstellungen konfigurieren:**  
   Unter **Configure → Settings**: Prüfe Titel, Genre, Beschreibung (copy-paste aus Abschnitt B unten!). **Avatar-Typ auf `R15` lassen** *(Pflicht für den höheren US-18+-DevEx-Kurs `$0.0054/R$`!)*.  
   Aktiviere in **Studio → Game Settings → Security**: **`Enable Studio Access to API Services`** (damit der Studio-isolierte DataStore getestet werden kann!).
7. **Unterstützte Geräte einstellen:**  
   Wähle **Computer, Phone, Tablet** *(Console optional nach eigenem Test)*.
8. **Server-Spielerkapazität setzen:**  
   Unter **Places → Start Place → Configure → Maximum Visitor Count:** **`8`** eintragen *(exakt passend zu den 8 Basen & flüssigen FPS auf GT 1030 / Mobile!)*.
9. **Alters- & Inhaltsfragebogen (*Maturity & Compliance*) ausfüllen:**  
   Gehe zu **Publish Settings → Content Rating** *(Voraussetzung: Account `>= 2 Tage` alt + Age-Check)*.
   - *Schneller kostenloser 16+-Start:* Beantworte Frage 1 (*Enthält das Spiel altersbeschränkte 18+-Inhalte?*) mit **No** → Label *„Content May Vary“* (`16+`, **0 Robux**).
   - *Präzises Label (`Minimal`/`Mild`):* Fülle alle Fragen ehrlich aus (`0` echtes Blut, `0` Glücksspiel, `0` bezahlte Zufalls-Lootboxen!).
10. **Zugriff konfigurieren (*Audience / Access*):**  
    Lasse das Spiel während der Einrichtung & Tests auf **Private** *(frühe Tester über den offiziellen **Invite**-Button / Playtesters einladen!)*.
11. **Game-Icon hochladen (`512×512`):**  
    Lade `assets/marketing/roblox_ready_v25/game_icon_v25_512x512.png` hoch *(oder später ein echtes Studio-Icon — beachte: Concept Art ehrlich kennzeichnen!)*.
12. **Custom 16:9-Thumbnails hochladen *(PFLICHT seit 19.10.2026!)*:**  
    Lade **`2–5` Thumbnails** (`1920×1080`, `< 3 MB`) aus `assets/marketing/roblox_ready_v25/thumb_1..5_*_1920x1080.jpg` im **Home Page Tab** hoch *(aktiviert Thumbnail Personalization!)*. Empfohlen: Nach deinem F5-Test auch **echte Studio-Screenshots** hochladen!
13. **Originale Audio-Dateien hochladen *(100 % KOSTENLOS!)*:**  
    Öffne in Roblox Studio **Asset Manager → Import** → wähle die **`36` `.wav`-Dateien** aus `assets/audio/` *(Quote 2026: **`100` gratis / 30 Tage** ohne ID-Check, `2,000` mit ID-Check!)*.  
    ⚠️ **Wichtig:** Neues Audio ist **privat by default**! Öffne im Creator Hub jede Datei → **Permissions → Experiences** → füge deine **Universe ID** hinzu! Trage dann die echten `rbxassetid://...` IDs in `src/shared/Config/AudioConfig.luau` ein.
14. **Game Passes erstellen *(optional, kostenlos!)*:**  
    Creator Hub → **Monetization → Passes → Create pass**. Liste aller 8 Passes + Preise: **`PRODUCT-CATALOG.md`**. Icons `<= 512×512` (wichtiges Motiv mittig im Kreis!).
15. **Developer Products erstellen *(optional, kostenlos!)*:**  
    Creator Hub → **Monetization → Developer Products → Create developer product**. Liste aller 13 Produkte + Preise: **`PRODUCT-CATALOG.md`**. Aktiviere optional **Dynamic / Regional Pricing**.
16. **Echte Produkt-IDs auslesen:**  
    Bei jedem Pass/Produkt auf **`⋯` → Copy Asset ID / Product ID** klicken *(**niemals** IDs raten oder erfinden!)*.
17. **Produkt-IDs im Spiel eintragen:**  
    In `src/shared/Config/Monetization.luau` die jeweilige `0` durch deine echte ID ersetzen. Alle Produkte, die du noch nicht anbieten willst, bleiben auf **`0`** (erscheinen automatisch sicher als `UNAVAILABLE`!). Danach **File → Publish to Roblox**.
18. **Persistenz (DataStore) live testen:**  
    Spiele auf deinem **privat** veröffentlichten Place → sammle 1 Kreatur & Energy → verlasse das Spiel komplett → warte 10 Sek. → tritt erneut bei → **Alles noch da?** *(Studio nutzt automatisch den getrennten Store `StealAndSurvive2027_StudioDev_v1` — deine Live-Spielerdaten werden von Studio niemals überschrieben!)*
19. **Kaufverarbeitung kostenlos testen:**  
    In Roblox Studio sind Testkäufe **immer kostenlos** (es werden **keine** echten Robux abgebucht!). Teste 1 Pass + 1 DevProduct + *Restore Purchases* (Details: `MONETIZATION-SETUP-GUIDE-DE.md`). **Keine echten Live-Käufe ohne deine Entscheidung!**
20. **Closed Beta vorbereiten:**  
    Optional 13-Sprachen-CSV hochladen (*Localization → Translation → Upload CSV*: `localization/StealAndSurvive2027_RobloxLocalization.csv`). Lade dann `~10` vertrauenswürdige Tester gemäß **`PRIVATE-BETA-GUIDE.md`** ein.
21. **Analytics prüfen:**  
    Creator Hub → **Analytics**: Prüfe `Error Report`, `Retention`, `Engagement`, `Economy` *(erst nach echten Spielern gefüllt!)*.
22. **Berechtigung für Public-Veröffentlichung prüfen:**  
    Alle **23 Gates** in **`RELEASE-CHECKLIST.md`** abhaken · `0` offene `P0`/`P1`-Blocker in **`BLOCKERS.md`** · Age-Check & Content-Rating aktiv · Custom Thumbnail aktiv.
23. **Öffentlichen Launch freigeben:**  
    Erst wenn du selbst zufrieden bist: Creator Hub → **Audience / Access → Public** → speichern! Starte den **First 72 Hours Plan** (`LIVE-OPERATIONS.md`).

---

## Abschnitt B — Fertige Finale Store-Page-Texte (Copy-Paste — EN & DE)

*(Ohne Keyword-Stuffing, ohne Versprechen nicht verfügbarer Features!)*

### English Listing (Primary)
- **Title:** `Steal & Survive 2027`
- **Short Description:** `Collect 100 original creatures, build & shield your 3-floor base, evolve companions, and play fair co-op with friends — 100% free, zero Pay-to-Win!`
- **Full Description:**
  ```text
  Welcome to STEAL & SURVIVE 2027 — a bright, fast-paced creature-collecting & base-defense
  adventure for solo explorers and friend squads!

  HOW TO PLAY:
  1. Grab glowing wild creatures right outside the Grand Nexus and bring them home.
  2. Deploy companions inside your vault to earn steady Energy.
  3. Upgrade your 3-floor base, activate dome shields against playful rival heists, and evolve
     3 matching creatures into armored Mk.II & Mk.III forms!

  FEATURES:
  • 100 Original Creatures across 4 sunlit biomes (Solar Spire, Cryo Vault, Verdant Dome, Void Caldera)
  • Deterministic 3-to-1 Evolution (no random failure!) & rare visual mutations
  • 3-Floor Citadel Upgrades + 15 visual base themes + 24 cosmetic creature accessories
  • 2-Player & 4-Player Co-op Objectives, free Friend Bonus (+10% to +40%) & optional opt-in PvP Arena
  • Interactive 6-Chapter Tutorial — press [H] or tap the Guide button anytime!
  • 13 Languages (EN, DE, ES, PT, FR, IT, TR, PL, JA, KO, ID, AR RTL & SQ)
  • Built-in LOW / MEDIUM / HIGH graphics settings for PC, phones & tablets

  UPDATE v3.0.0 — GLOBAL LAUNCH:
  • Polished shop & onboarding, 10 global live-event templates, co-op objectives & 13-language support.

  FAIR PLAY & CONTENT DISCLOSURE:
  • 100% playable for free. ZERO Pay-to-Win. ZERO paid random lootboxes.
  • Mild, cartoon-style fantasy creature defense & optional arena duels (no realistic violence).
  • Some optional cosmetic items may appear as preview/unavailable until enabled.
  ```

### Deutsche Beschreibung (DACH / Lokalisierung `de`)
- **Titel:** `Steal & Survive 2027`
- **Kurzbeschreibung:** `Sammle 100 originale Kreaturen, baue & schütze deine 3-Etagen-Basis, entwickle Gefährten weiter und spiele fair im Koop — 100 % gratis, kein Pay-to-Win!`
- **Vollständige Beschreibung:**
  ```text
  Willkommen bei STEAL & SURVIVE 2027 — einem hellen, schnellen Kreaturen-Sammel- &
  Basis-Verteidigungs-Abenteuer für Solo-Spieler und Freundes-Squads!

  SO FUNKTIONIERT'S:
  1. Schnappe dir wilde Kreaturen direkt vor dem Grand Nexus und bringe sie nach Hause.
  2. Platziere sie in deiner Basis, um kontinuierlich Energy zu sammeln.
  3. Baue deine 3-Etagen-Zitadelle aus, schütze deinen Tresor mit Energie-Schilden und entwickle
     3 gleiche Kreaturen sicher zu gepanzerten Mk.II- & Mk.III-Stufen weiter!

  HIGHLIGHTS:
  • 100 einzigartige Kreaturen in 4 Biomen (Solar Spire, Cryo Vault, Verdant Dome, Void Caldera)
  • Sichere 3-zu-1-Evolution (kein Zufallsverlust!) & seltene visuelle Mutationen
  • 3 Basis-Etagen + 15 visuelle Basis-Themes + 24 rein kosmetische Accessoires
  • 2P- & 4P-Koop-Missionen, kostenloser Freunde-Bonus (+10 % bis +40 %) & optionale PvP-Arena
  • Interaktives 6-Kapitel-Tutorial — jederzeit über [H] oder den Guide-Button öffnen!
  • 13 Sprachen & LOW / MEDIUM / HIGH Grafik-Profile für PC, Smartphones & Tablets

  FAIR-PLAY- & INHALTSHINWEIS:
  • 100 % kostenlos spielbar. KEIN Pay-to-Win. KEINE bezahlten Zufalls-Lootboxen.
  • Freundliche Fantasy-Verteidigung & optionale Arena-Duelle ohne realistische Gewalt.
  • Optionale Kosmetik-Pakete ohne konfigurierte ID sind als „UNAVAILABLE“ markiert.
  ```
