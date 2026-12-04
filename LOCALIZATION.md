# LOCALIZATION.md — 12-Sprachen-Globalisierung & RTL-Unterstützung (`v2.0.0-rc1`)

## 1. Implementierte Sprachen (`src/shared/Config/Localization.luau`)

Alle **12 Sprachen** enthalten vollständige, maschinell in `tests/run_v2_suite.luau` (`13_Localization` — 14/14 PASS) geprüfte Übersetzungen für **24 Kern-UI-Keys** (keine fehlenden Keys, keine leeren Strings, sichere Fallback-Kette → `en`).

| Code | Sprache | Nativer Name | Schreibrichtung | Status |
|---|---|---|---|---|
| `en` | Englisch *(Fallback)* | English | LTR | **INTEGRATED & VERIFIED (24/24)** |
| `de` | Deutsch | Deutsch | LTR | **INTEGRATED & VERIFIED (24/24)** |
| `fr` | Französisch | Français | LTR | **INTEGRATED & VERIFIED (24/24)** |
| `es` | Spanisch | Español | LTR | **INTEGRATED & VERIFIED (24/24)** |
| `pt` | Portugiesisch (BR/PT) | Português | LTR | **INTEGRATED & VERIFIED (24/24)** |
| `it` | Italienisch | Italiano | LTR | **INTEGRATED & VERIFIED (24/24)** |
| `tr` | Türkisch | Türkçe | LTR | **INTEGRATED & VERIFIED (24/24)** |
| `sq` | Albanisch | Shqip | LTR | **INTEGRATED & VERIFIED (24/24)** |
| **`ar`** | **Arabisch** | **العربية** | **RTL (`IsRTL = true`)** | **INTEGRATED & VERIFIED (24/24)** |
| `ja` | Japanisch | 日本語 | LTR | **INTEGRATED & VERIFIED (24/24)** |
| `ko` | Koreanisch | 한국어 | LTR | **INTEGRATED & VERIFIED (24/24)** |
| `id` | Indonesisch | Bahasa Indonesia | LTR | **INTEGRATED & VERIFIED (24/24)** |

## 2. Automatische Erkennung, Parameter-Substitution & RTL-Layout

- **Erkennung:** `Localization.ResolveLocale(preferred, robloxLocaleId)` normalisiert Roblox-Locale-Tags (z. B. `pt-br` → `pt`, `de-ch` → `de`, `ar-sa` → `ar`, `ja-jp` → `ja`) und fällt bei unbekannten Codes sicher auf `en` zurück.
- **Nutzer-Override:** Gespeichert in `data.Settings.PreferredLocale` (`"auto"` oder einer der 12 Codes), änderbar über `SetPreferredLocale` RemoteEvent.
- **Platzhalter-Formatierung:** `Localization.Format(locale, "hud_shield_active", { sec = 45 })` ersetzt `{sec}` sicher ohne Pattern-Injection.
- **RTL-Spiegelung (`ar`):** `AtmosphereController.ApplyLocaleLayout(rootGui, locale)` erkennt `Localization.IsRTL(locale)` und setzt `TextXAlignment = Right` sowie `HorizontalAlignment = Right` für markierte Container. *(Visuelle Prüfung von Arabisch, Japanisch & Koreanisch im echten Roblox Studio Font-Renderer steht in `S18` an!)*

## 3. Nächster Schritt für 100% UI-Abdeckung & Roblox Cloud Localization

1. Bestehende 24 Kern-Keys abdecken HUD, Events, Schilde, Crafting, Clans, Barrierefreiheit und Fair-Play-Hinweise.
2. Für **Lore-Texte (50+ Kreaturen, 36 Events, 12 Welten)**: im Creator Hub unter **Localization -> Automatic Translation** CSV-Export aktivieren und kritische Begriffe (Markennamen *Starlight Shards*, *Cosmetic Prisms*, *Dome Shield*) als Glossar sperren.
3. Optionales natives Human-Proofreading für `ar`, `ja`, `ko`, `sq` und `tr` vor großem Launch einplanen.
