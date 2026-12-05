# GLOBAL LOCALIZATION GUIDE — STEAL & SURVIVE 2027 (`v2.5.0-rc1`)

**Stand:** `2026-12-05` · **Quelle:** `src/shared/Config/Localization.luau`  
**Roblox-CSV-Export:** **`localization/StealAndSurvive2027_RobloxLocalization.csv`** *(`33 Keys × 13 Sprachen`, `8,904 Bytes`, UTF-8 RFC-4180 — in Gate `[7/7]` automatisch verifiziert!)*

---

## 1. Alle **13** unterstützten Sprachen *(12/12 Phase-9-Zielsprachen + erhaltenes `sq`)*

| # | Code | Sprache (nativ) | Englisch | Textrichtung | Native-Speaker-Review | Status |
|---:|---|---|---|---|---|---|
| 1 | `en` | English | English | LTR | Baseline geprüft | **Aktiv** |
| 2 | `de` | Deutsch | German | LTR | Baseline geprüft | **Aktiv** |
| 3 | `es` | Español | Spanish | LTR | ⚠️ **Review erforderlich** | **Aktiv** |
| 4 | `pt` | Português | Portuguese | LTR | ⚠️ **Review erforderlich** | **Aktiv** |
| 5 | `fr` | Français | French | LTR | ⚠️ **Review erforderlich** | **Aktiv** |
| 6 | `it` | Italiano | Italian | LTR | ⚠️ **Review erforderlich** | **Aktiv** |
| 7 | `tr` | Türkçe | Turkish | LTR | ⚠️ **Review erforderlich** | **Aktiv** |
| 8 | **`pl`** *(NEU)* | **Polski** | **Polish** | LTR | ⚠️ **Review erforderlich** | **Aktiv** |
| 9 | `ja` | 日本語 | Japanese | LTR | ⚠️ **Review erforderlich** | **Aktiv** |
| 10 | `ko` | 한국어 | Korean | LTR | ⚠️ **Review erforderlich** | **Aktiv** |
| 11 | `id` | Bahasa Indonesia | Indonesian | LTR | ⚠️ **Review erforderlich** | **Aktiv** |
| 12 | `ar` | العربية | Arabic | **RTL (`IsRTL=true`)** | ⚠️ **Review erforderlich** | **Aktiv** |
| 13 | `sq` *(erhalten)* | Shqip | Albanian | LTR | ⚠️ **Review erforderlich** | **Aktiv** |

---

## 2. Abgedeckte Bereiche & neue Phase-9-Schlüssel

- **Kern-UI & Navigation:** `nav_base`, `nav_codex`, `nav_fuse`, `nav_quests`, `nav_shop`, `nav_menu`
- **HUD, Tutorial, Quests, PvP, Clan, Crafting, Welten, Barrierefreiheit:** inkl. `hud_friends_bonus` (`+{pct}%`), `shop_fair_promise`, `tut_welcome`, `access_colorblind`, `access_reduced_motion`, `access_ui_scale`
- **Neue Phase-9-Growth-Keys (in allen 13 Sprachen!):** `social_invite`, `social_party`, `highlight_capture`, `event_global`, `coop_title`, `challenge_weekly`, `challenge_monthly`, `desc_tagline`
- **Bilinguale Tiefentexte (`de` & `en`):** `TutorialData.luau` (alle 6 Kapitel, `FirstFiveMinutes`, System-Guides inkl. `fair_monetization_retention`) & `WorldLandmarkBuilder.luau` (4 Relikt-Hinweise).
- **Hinweis für Kreaturen- & Event-Langtexte:** Im Roblox Creator Hub können *Automatic Text Capture* & Cloud-`LocalizationTable` ergänzend aktiviert werden, damit auch alle 100 Kreaturennamen/-beschreibungen und 10 globalen Live-Event-Kampagnen vollständig übersetzt & von Muttersprachlern geprüft werden können.

---

## 3. Textlängen- & RTL-Hinweise (Arabisch `ar`)

- **Expansion-Puffer:** Deutsch, Polnisch, Französisch & Russisch/Spanisch können bis **`+35 %` länger** sein als Englisch → UI-Buttons nutzen `TextWrapped = true` / flexible `UDim2`-Breiten & `MinTouchSize >= 48 px`.
- **Rechts-nach-Links (`ar`):** `Localization.IsRTL("ar")` liefert `true`. Bei aktivem Arabisch `TextXAlignment.Right` nutzen und keine gemischten Platzhalter-Splits zerreißen (`{pct}` bleibt intakt). Roblox' native Engine rendert arabische Ligaturen korrekt bei unterstützten Fonts (`SourceSans` / `Gotham` / `BuilderSans`).

---

## 4. Import in Roblox Creator Hub & Regenerierung

```bash
# CSV lokal neu erzeugen (nutzt echte Luau 0.748 VM!):
python3 scripts/export-localization-csv.py

# Konsistenz prüfen (auch Teil von bash scripts/run-tests.sh):
python3 scripts/export-localization-csv.py --check
```
1. Öffne **Roblox Creator Hub → Experience → Localization → Translation → Upload CSV**.
2. Lade **`localization/StealAndSurvive2027_RobloxLocalization.csv`** hoch.
3. Prüfe lokalisierte Titel & Beschreibungen pro Sprache und plane schrittweise Native-Speaker-Reviews für alle `11` markierten Sprachen (z. B. über kostenlose Open-Source-Plattform **Weblate** oder geprüfte Community-Tester).
