# PROJECT_MEMORY.md — Persistentes KI-Gedächtnis

**Projekt:** STEAL & SURVIVE 2027  
**Repository:** `Nate8645/Nate` (Branch `arena/b75b80b7-nate`, Basis `660ecd1290d7b6e37af1923a35ad7fbd07bb8e8b`)  
**Letzte Aktualisierung:** 2026-12-04  
**Aktuelle Version:** `0.9.0-rc1`

---

## 1. Kernentscheidungen (Architecture Decision Records)

| ID | Entscheidung | Begründung |
|---|---|---|
| ADR-01 | **Fair-Heist-Modell statt permanentem Verlust** | Marktforschung 2026 zeigt: *Steal a Brainrot* & *Steal An Egg* boomen massiv, aber der größte Frustfaktor ist permanenter Verlust wertvoller Kreaturen. Lösung: Vault-Lock schützt Kreaturen komplett; Raids stehlen max. 22 % *ungesammelter* Vault-Energie oder eine **Holo-Echo-Kopie** (Bounty-Auszahlung), Originale bleiben erhalten! |
| ADR-02 | **100 % originelle Sci-Fi-/Biolumineszenz-IP** | Keine Internet-Memes (kurzlebig) und keine geschützten Marken/Figuren. Zeitloser, leuchtender 2027-Look mit 15 eigenen Kreaturen und 4 Biomen. |
| ADR-03 | **Keine Paid Random Items in v1.0** | Vermeidet regulatorische Sperren (UK/NL/BE/AU/BR) gemäß Roblox-Update vom Mai 2026; Fusion (3-zu-1) ist **100 % deterministisch**. `PolicyService` ist trotzdem bereits integriert für spätere Updates. |
| ADR-04 | **R15-Pflicht für Avatare** | Seit 8. Juni 2026 zahlt Roblox für berechtigte Käufe verifizierter U.S.-18+-Spieler **$0.0054/Robux** statt $0.0038 (+42 % höhere DevEx-Marge!), wenn 100 % der Spielzeit R15 genutzt wird. |
| ADR-05 | **Vendored `ProfileStore` (Apache-2.0) + Memory-Fallback** | `ProfileService` ist deprecated zugunsten von `ProfileStore`. Pinned Commit `45c9847cbcf1fc260369c50eb335aba7c35aecdd` in `src/server/Vendor/ProfileStore.luau` (SHA-256 `ad437372...c95f`). Automatischer Session-Lock-Fallback wenn Studio API Services aus sind oder headless getestet wird. |
| ADR-06 | **Kein einziger falscher/erfundener Asset- oder Produkt-ID-Wert** | Alle `GamePassId`/`ProductId` stehen explizit auf `0`, alle `AudioConfig.AssetId` auf `nil` mit Verweis auf 13 echte, selbst generierte `.wav`-Dateien unter `assets/audio/`. Verhindert 403/Asset-Fehler und hält die Strikte-Ehrlichkeits-Regel ein. |
| ADR-07 | **Luau 0.748 aus offiziellem Quellcode gebaut + `.rbxlx`-Generator** | GitHub-Release-Asset-Redirects (`release-assets.githubusercontent.com`) sind in der Arena.ai-Sandbox blockiert; `codeload.github.com` & `registry.npmjs.org` funktionieren. Lösung: **StyLua 2.6.0** über npm (`@johnnymorganz/stylua-bin`), **offizielles Luau 0.748 (`luau`, `luau-analyze`, `luau-compile`)** aus `luau-lang/luau@0.748` kompiliert, plus stdlib Python `.rbxlx`-Rojo-Builder (`scripts/build-rbxlx.py`). |
| ADR-08 | **Bestehendes Repo-Plugin unberührt** | `.claude/`, `.claude-plugin/` und `ultra-enterprise-os/` wurden vollständig beibehalten. Neuer Projekt-Skill unter `.claude/skills/steal-survive-roblox/SKILL.md` ergänzt. |

---

## 2. Gefundene & behobene Fehler (Session 2026-12-04)

1. **`gh release download` → `EOF`:** Ursache war die Sandbox-Egress-Allowlist (`release-assets.githubusercontent.com` nicht freigegeben). Behoben über `codeload.github.com` (Luau 0.748 Source-Build + ProfileStore) und `registry.npmjs.org` (StyLua 2.6.0).
2. **`CreatureModelBuilder.luau` (Zeile 139):** Versehentlicher `scale.Magnitude`-Aufruf auf einer `number` vor Cleanup entdeckt und vor dem ersten Test entfernt.
3. **`RaidService.luau` (`returnLootToVictim` — echter Produktions-Bug durch Test #7 entdeckt!):** Wenn der Vault des Verteidigers während der Verfolgungsjagd durch passives Einkommen voll lief, hätte `math.min(cap, VaultEnergy + carry.EnergyAmount)` zurückeroberte Energie abgeschnitten. **Fix:** Überlauf wird jetzt verlustfrei direkt dem sicheren `Energy`-Konto gutgeschrieben.
4. **`tests/run_all.luau` Clock-Reihenfolge & `_G` Readonly:** Luau 0.748 CLI friert `_G` ein → auf saubere `require`-Module umgestellt; `SetClockForTesting()` nach `ResetForTesting()` verschoben.

---

## 3. Verifizierter Projektstand

- **Erste-Hand Luau-Dateien:** 34 Module in `src/` (+ `ProfileStore.luau` Vendor + 3 Tests + 1 Studio-Setup-Script = **39 `.luau`-Dateien** gesamt).
- **Kompilierung (`luau-compile 0.748`):** 39/39 Dateien bestanden (0 Syntaxfehler).
- **Formatierung (`stylua 2.6.0`):** 100 % bestanden.
- **Static Analysis (`luau-analyze 0.748 --mode=strict`):** 7/7 standalone Module (0 TypeErrors).
- **Static Security Audit (`scripts/static-security-audit.py`):** 34/34 Dateien, 0 Errors, 0 Warnings.
- **Luau 0.748 VM Testsuite (`tests/run_all.luau`):** **35/35 PASSED, 0 FAILED** (`8 Spieler × 1.000 Ticks = 96.64 ms`).
- **Build-Artefakte:** `releases/StealAndSurvive2027.rbxlx` (XML-roundtrip-validiert, 56 Instances, 35 Scripts) + `releases/StealAndSurvive2027-SourceKit.zip`.
- **Marketing & Audio:** `assets/marketing/` (Icon + 3 Thumbnails, visuell geprüft), `assets/audio/` (13 originale `.wav`-Dateien + `MANIFEST.json`).

---

## 4. Nächste Schritte für die nächste Session / auf Windows-PC

1. `releases/StealAndSurvive2027.rbxlx` in Roblox Studio öffnen (oder `.\scripts\install-windows.ps1` + `rojo serve`).
2. `scripts/studio-setup.luau` in der Studio Command Bar ausführen.
3. Interaktiven Playtest (1 Spieler & lokaler 2-Spieler-Server-Test in Studio) durchführen und `TEST_REPORT.md` Abschnitt 4 ausfüllen.
4. 13 `.wav`-Dateien aus `assets/audio/` im Asset Manager hochladen → IDs in `src/shared/Config/AudioConfig.luau` eintragen.
5. 5 Game Passes + 5 Developer Products im Creator Dashboard erstellen (mit **Regional Pricing**!) → IDs in `src/shared/Config/Monetization.luau` eintragen.
6. Icon + 3 Thumbnails hochladen, Content-Maturity-Fragebogen ausfüllen (Paid Random Items = **Nein**), R15 erzwingen und nach Freigabe des Nutzers veröffentlichen.
