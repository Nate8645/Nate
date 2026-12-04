# Veröffentlichungs- & Compliance-Leitfaden (Roblox Creator Hub)

> **Wichtig:** Veröffentliche das Spiel erst nach abgeschlossenem Studio-Playtest (`TEST_REPORT.md` Abschnitt 4) und deiner eigenen finalen Prüfung!

---

## Schritt 1: Erst-Upload (zuerst als *Private*)
1. In Roblox Studio: **File → Publish to Roblox…**
2. Name: `⚡ STEAL & SURVIVE 2027`
3. Creator: Dein persönlicher Account oder deine **Roblox-Community/Gruppe** *(Tipp: Gruppe erleichtert spätere Team-Zusammenarbeit & Einnahmenaufteilung!)*.
4. Geräte: **Computer, Phone, Tablet, Console** aktivieren (Mobile- & Gamepad-Support ist eingebaut!).
5. Privacy: Zunächst **Private** lassen.

## Schritt 2: Kritische Game Settings in Studio prüfen
Öffne **Home → Game Settings**:
- **Avatar → Avatar Type:** **`R15`** wählen!
  - *Warum extrem wichtig?* Nur mit 100 % R15-Spielzeit qualifiziert sich das Spiel für die **U.S. 18+ DevEx-Rate ($0.0054/Robux statt $0.0038 = +42 % mehr Auszahlung!)** seit 8. Juni 2026.
- **Security → Enable Studio Access to API Services:** **`ON`** (ermöglicht echte `ProfileStore`-DataStore-Tests).
- **Security → Allow HTTP Requests:** **`OFF`** lassen (Angriffsfläche minimal!).
- **Places → Max Players:** **`8`** (exakt passend zu den 8 symmetrischen Basis-Plots!).
- **Monetization → Paid Private Servers:** Optional aktivieren (`15 R$/Monat` oder `0 R$` kostenlos für Freunde).

## Schritt 3: Game Passes & Developer Products anlegen
Im [Roblox Creator Dashboard](https://create.roblox.com/dashboard/creations) → dein Spiel → **Monetization**:

1. **5 Passes erstellen** (exakte Namen & Preise in `MONETIZATION.md`):
   - `VIP Architect Pass` (299 R$)
   - `Holo-Prism Creature Skins` (199 R$)
   - `Cosmic Themes Pack` (149 R$)
   - `Neon Trails & Emotes` (119 R$)
   - `Designer Nametags` (79 R$)
2. **5 Developer Products erstellen:**
   - `Summon Co-op Void Titan` (149 R$)
   - `Host Server Golden Surge` (99 R$)
   - `Aurora Prism Shield Skin` (69 R$)
   - `60 Cosmetic Shards` (49 R$)
   - `Support the Creator (Tip)` (25 R$)
3. Für **alle 10 Artikel** **Regional Pricing / Price Optimization** einschalten!
4. Alle 10 numerischen IDs in `src/shared/Config/Monetization.luau` eintragen.
5. In Studio **Play (F5)** drücken und Test-Käufe auslösen (*Studio-Testkäufe sind kostenlos!*).

## Schritt 4: Store-Seite, Icon & Thumbnails
1. **Game Icon** (`assets/marketing/game_icon.png`) hochladen.
2. **3 Thumbnails** (`assets/marketing/thumbnail_1_heist.png`, `thumbnail_2_creatures.png`, `thumbnail_3_boss_meteor.png`) hochladen.
   - *Moderations-Hinweis:* Bei `thumbnail_1_heist.png` prüfen, dass die stilisierten Münzen oben links von der Roblox-Moderation akzeptiert werden.
3. SEO-Beschreibung aus `docs/MARKETING_KIT.md` einfügen.
4. Genre: *Simulation / Survival / Tycoon*.

## Schritt 5: Content Maturity & Policy Compliance
Im Creator Dashboard → **Audience → Maturity & Compliance**:
- Fragebogen wahrheitsgemäß beantworten:
  - Gewalt: Keine / höchstens leichte cartoonhafte Sci-Fi-Effekte (Knockback, Laser-Beam auf Void Titan).
  - **Paid Random Items (Lootboxen/Gacha):** **NEIN** (`HAS_PAID_RANDOM_ITEMS = false`!).
  - **Simulated Gambling / Trading:** **NEIN** in v1.0.
  - Sprache / Blut / Horror: **NEIN**.
- In Studio kurz mit **Test → Player Emulator** die Länder **UK, NL, BE, AU, BR** durchtesten, um zu bestätigen, dass alle Menüs & Hinweise sauber funktionieren.

## Schritt 6: Live schalten & Analytics beobachten
1. Letzte vollständige Veröffentlichung: **File → Publish to Roblox** (`Alt+P`).
2. Im Creator Dashboard: **Access → Public** setzen.
3. Nach 24 Stunden unter **Analytics** prüfen:
   - **Onboarding Funnel (`AnalyticsService`):** Step 1 (Spawn) → Step 2 (1. Kreatur) → Step 3 (Vault) → Step 4 (Upgrade) → Step 5 (Fusion).
   - **Economy:** Balance von Energy-Sources vs. Sinks.
   - **Crash / Error Report:** Ziel `<0.5 %` Script-Fehler.
   - **Day-1 Retention & Avg. Session Length.**
4. Erstes **Samstags-Update** (`v1.1`) per **Roblox Event („Notify Me“)** ankündigen!
