---
name: steal-survive-roblox
description: Projektspezifische Entwicklungs-, Security-, Fair-Heist- und Test-Konventionen fuer das Roblox-Spiel STEAL & SURVIVE 2027 (Rojo 7.7.1, Luau 0.748 strict, ProfileStore).
---

# STEAL & SURVIVE 2027 — Roblox Studio Engineering Skill

Verwende diesen Skill bei jeder Weiterentwicklung in diesem Repository.

## 1. Vor jeder Aenderung lesen
- `PROJECT_MEMORY.md` (ADRs & bekannte Fixes)
- `BLOCKERS.md` (offene Studio-/Creator-Hub-Punkte)
- `ARCHITECTURE.md` (DataModel & Service-Lifecycle)

## 2. Unverrueckbare Guardrails
1. **`--!strict`** in Zeile 1 jeder First-Party-`.luau`-Datei unter `src/`.
2. **Server-Autoritaet:** Clients senden nur Intents; alle Formeln leben ausschliesslich in `src/shared/Util/EconomyCalc.luau`.
3. **Fair-Heist-Regel:** Niemals originale oder gesperrte (`Locked == true`) Kreaturen dauerhaft loeschen. Vault-Heist max. 22 % *ungesammelter* Energie. Bei Abbruch/Intercept/Disconnect 100 % verlustfrei inkl. Overflow-Transfer in `Energy` erstatten.
4. **Monetarisierung:** Kein Pay-to-Win, keine Paid Random Items ohne vorherige Policy-Check- & Odds-Disclosure-Pruefung (`PolicyService`). Niemals erfundene `GamePassId`/`ProductId` oder `rbxassetid://`-IDs eintragen.
5. **Keine deprecated APIs:** Immer `task.wait`, `task.spawn`, `task.delay` nutzen; kein `loadstring`, `getfenv`, `setfenv` in `src/`.
6. **R15-Pflicht:** Niemals R6-Avatare erzwingen (sichert U.S. 18+ DevEx Rate $0.0054/Robux).

## 3. Neue Kreatur hinzufuegen (Skalierung auf 100+)
- Entweder in `src/shared/Config/Creatures.luau` ergaenzen oder ein neues Pack-Modul aufrufen, das `Creatures.RegisterCreature(def)` nutzt.
- Pflichtfelder: eindeutige `Id`, `Name`, gueltige `Rarity` (aus 8 Stufen), `Biome`, `BaseIncome > 0`, `Ability`, `AnimStyle`, `BodyShape`, 3 RGB-Farbtripel, exakt 3 `EvolutionNames`.
- Keine urheberrechtlich geschuetzten Figuren oder kurzlebigen Memes.

## 4. Verifikation nach jeder Aenderung
- Linux / Arena.ai / CI: `bash scripts/run-tests.sh`
- Windows PowerShell: `.\scripts\build-windows.ps1`
- Immer **ehrlich** zwischen statischen Tests, lokalen Luau-VM-Tests und echten Roblox-Studio-Tests unterscheiden.
