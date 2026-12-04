# TEST_REPORT — STEAL & SURVIVE 2027 (`v1.0.0-rc2`)

> **Datum:** 2026-12-04 (UTC) · **Branch:** `arena/b75b80b7-nate`
> **Striktes Transparenz-Prinzip:** Wir trennen sauber zwischen **(A) Statischen Prüfungen**, **(B) Lokalen Luau-VM-Tests (Mock-Runtime)** und **(C) Echten Roblox-Studio-Tests (noch OFFEN!)**. Es werden **keine** Studio-Tests als bestanden gemeldet, solange sie nicht in echtem Roblox Studio gelaufen sind.

---

## Gesamtergebnis auf einen Blick

| Kategorie | Ergebnis | Details |
|---|---|---|
| **(A) Statische Prüfungen (Gates 1–4 & 6)** | **5 / 5 PASS** | StyLua, `luau-compile` (46/46), `luau-analyze --mode=strict` (9/9), Security-Audit (37/37, 0 Fehler/Warnungen), `.rbxlx`-XML-Validierung (64 Instanzen, 42 Scripts) |
| **(B) Lokale Luau 0.748 VM Tests (Gate 5)** | **55 / 55 PASS** | 14 Test-Suiten (+20 neue Phase-2-Tests gegenüber `v0.9.0-rc1`!), inkl. vendored `Sleitnick/RbxUtil` (`Signal`, `Trove`, `Spring`, `Shake`) |
| **(B) Performance-Benchmark (8 Spieler)** | **PASS (`0.094 ms/tick`)** | 8 Spieler × 1.000 Economy-Ticks = **94,37 ms** (Limit: 2.500 ms) |
| **(C) Echte Roblox Studio Playtests (`S1–S12`)** | **0 / 12 OFFEN** | Playbook fertig in [`docs/STUDIO_QA_PLAYBOOK.md`](docs/STUDIO_QA_PLAYBOOK.md); erfordert Windows/macOS mit Roblox Studio |

---

## (A) Statische Prüfungen (verifiziert)

| Gate | Tool / Version | Geprüfter Umfang | Ergebnis |
|---|---|---|---|
| **1. Formatting** | `stylua 2.6.0` | `src/` & `tests/` (exkl. vendored `Vendor/**`) | **PASS** (0 Abweichungen) |
| **2. Bytecode Compile** | `luau-compile 0.748 --binary` | Alle **46** `.luau`-Dateien (`src/`, `tests/`, `scripts/` inkl. `ProfileStore` & `RbxUtil`) | **PASS** (46/46, 0 Syntaxfehler) |
| **3. Strict Typecheck** | `luau-analyze 0.748 --mode=strict` | **9** reine Standalone-Module (`Constants`, `Types`, `MathUtil`, `Upgrades`, `Events`, `Monetization`, `AudioConfig`, `Quests`, `Seasons`) | **PASS** (9/9, 0 TypeErrors) |
| **4. Security & Anti-Pattern Audit** | `scripts/static-security-audit.py` | **37** First-Party `.luau`-Dateien (`--!strict`, kein `loadstring`/`getfenv`, kein deprecated `wait`/`spawn`/`delay`, keine Secrets, keine Fake-`rbxassetid://`, keine Fake-Monetization-IDs) | **PASS** (0 Errors, 0 Warnings) |
| **6. Place-Build & XML-Roundtrip** | `scripts/build-rbxlx.py` | `releases/StealAndSurvive2027.rbxlx` (`xml.etree.ElementTree.fromstring`) & `releases/StealAndSurvive2027-SourceKit.zip` | **PASS** (64 Instanzen, 42 Scripts) |

*Hinweis zu `luau-analyze`:* Die Standalone-CLI `luau-analyze 0.748` besitzt kein `--defs`-Flag für Roblox-Engine-Globals; daher werden Engine-abhängige Module durch `luau-compile` + die 55 VM-Laufzeittests geprüft. Auf Windows steht `luau-lsp 1.70.1` + `selene 0.33.0` über `INSTALL-TOOLS.ps1` / `RUN-TESTS.ps1` bereit.

---

## (B) Lokale Luau 0.748 VM Unit- & Integrationstests (`55 / 55 PASS`)

Ausgeführt via `bash scripts/run-tests.sh` (`scripts/run-luau-tests.py` + `tests/MockRoblox.luau` + `tests/run_all.luau`):

| Suite | Tests | Ergebnis | Abgedeckte Systeme |
|---|---:|---|---|
| **1. Config, Rarity, 20 Creatures & Compliance** | 5 | **5/5 PASS** | 8 Raritäten (Summe `100.0`), **20 Kreaturen** (inkl. 3 Secrets), `CreatureModelBuilder` für alle 20, 0 Fake-IDs, 13 WAVs mit `AssetId = nil` |
| **2. Math, Economy & Input Sanitization** | 4 | **4/4 PASS** | `NaN`/`Inf`/`-Inf`/Negativ-Schutz, String/Int/Sparse/Control-Char-Filter, Stage/Variant/Prestige/Event-Multiplikatoren, 2h Offline-Cap |
| **3. Security, Rate Limiting & Anti-Duplication** | 4 | **4/4 PASS** | Token-Bucket Burst/Throttle/Refill, globaler UID-Dupe-Ledger, Speed-Monitor + Teleport-Grace, Auto-Kick bei Strike-Limit |
| **4. DataStore Persistence, Session Lock & Migration** | 2 | **2/2 PASS** | Pre-v1 Migration + NaN-Bereinigung, Session-Lock gegen fremde Server + Handoff + Reconnect |
| **5. World, Base Building, Upgrades & Prestige** | 2 | **2/2 PASS** | 8 Plot-Anker, Nexus, 4 Biome, Secret Island, 3 Easter Eggs; Plot-Zuweisung, Tick, Vault, Floor-Voraussetzung, Prestige |
| **6. Creature Spawning, Carry-Home, Codex & Fusion** | 3 | **3/3 PASS** | 10.000 gewichtete Rolls, Anti-Race-Condition-Pickup + Codex-Bonus, deterministische 3-zu-1-Fusion & Self-Fusion-Dupe-Schutz |
| **7. Fair Raid / Steal & Anti-Griefing** | 2 | **2/2 PASS** | 120s Neulings-Schild, Gate-Breach, 22 %-Vault-Cap, Intercept, Disconnect-Loot-Rückgabe |
| **8. Viral Events, Co-op Void Boss & Easter Eggs** | 2 | **2/2 PASS** | Void Boss Shared-Reward + `boss_slayer`, 3 Easter Eggs + `egg_hunter` |
| **9. Monetization Idempotency & Policy** | 2 | **2/2 PASS** | `ID == 0` Safe-Guard, `ProcessReceipt`-Idempotenz (Replay vergibt nicht doppelt) |
| **10. Extensibility (100+), Multiplayer & Perf** | 9 | **9/9 PASS** | `RegisterCreature()` 100+, Shield-Reseal/Cooldown, Themes/Decor, Lock/Skins, alle 6 Events, Fuzzing, Theme/Sound nil-Guard, Feedback-Cooldown, **8 Spieler × 1.000 Ticks (`0.094 ms/tick`)** |
| **11. Phase 2 — Vendored `Sleitnick/RbxUtil`** | **4** | **4/4 PASS** | **NEU:** `Signal` (Connect/Fire/Disconnect), `Trove` (Destroyables/Signals/Instances), `Spring` (`SmoothDamp`-Konvergenz), `Shake` (Start/Update/Stop) |
| **12. Phase 2 — Premium Visuals, 6 Mutations & Seasons** | **6** | **6/6 PASS** | **NEU:** 6 Mutationen (`1x–6x`), `CodexMutations` Erstbonus (`+30/+45 💎`, kein Duplikat), `glimmer_stag`-Geweih + `SS27_PrismaticPart` + `Voidtouched` + `astral_ink`, Nexus-Astrolab (`SS27_SpinRing`) + Laternen + 4 Biome, **10s-Welcome-Creature** (`Golden glow_fin`), 4 Jahreszeiten (Dez → `winter_frost`, `1.2x`) |
| **13. Phase 2 — Viral Gameplay 2.0, Quests & Friends** | **6** | **6/6 PASS** | **NEU:** Schema **v1 → v2** Migration ohne Datenverlust, 3 deterministische UTC-Daily-Quests (Anti-Double-Claim), Playtime-Gifts (`pt_2m`..`pt_35m` + `aurora_spark`), Co-op Server-Mission + `2x` Hype Surge (30s) für alle Online-Spieler, 5-Schritt-Tutorial + Skip (0 Exploit-Währung), **Gratis-Freundesbonus** (`+10 %/Freund`, Cap `+40 %`) |
| **14. Phase 2 — Monetization 2.0, Prestige 2.0 & NextGoal** | **4** | **4/4 PASS** | **NEU:** 7 Passes + 7 DevProducts (`ID = 0`, 0 P2W, 0 Random), `SUPPORTER_BUNDLE` + `BASE_AUDIO_RADIO` + `prism_palace`, `SHARD_PACK_MEDIUM` (180 💎) & `SERVER_PORTAL_KEY` (`SecretPortal`) inkl. Idempotenz & `OnCelebration`, Prestige-Titel (`Rift Rookie` → High-Tier) & Shard-Skalierung (`40/55/70`) + `ComputeNextGoal` |

---

## (C) Offene Roblox Studio Tests (`0 / 12` — NICHT in Linux ausführbar)

Die vollständigen Schritt-für-Schritt-Anleitungen, Command-Bar-Snippets und Checkboxen liegen in **[`docs/STUDIO_QA_PLAYBOOK.md`](docs/STUDIO_QA_PLAYBOOK.md)**:

- `S1` Place-Import & Erststart · `S2` Premium-Welt & Beleuchtung · `S3` 10-Sekunden-Start & Tutorial
- `S4` 20 Kreaturen, 6 Mutationen & Animationen · `S5` Base-Upgrades, Themes & 3-zu-1-Fusion
- `S6` Quests, Playtime-Gifts & Co-op Server-Mission · `S7` Faires Multiplayer-Raiding & Anti-Griefing
- `S8` Gratis-Freundesbonus & Co-op Server-Hype · `S9` 6 Server-Events & Co-op Void Boss
- `S10` DataStore / ProfileStore Persistenz & Migration · `S11` Monetarisierung 2.0 & Dynamic Pricing
- `S12` Mobile-UI, Low-GFX & Performance (60 FPS)

---

## Was beim Testen real gefunden & behoben wurde

1. **Phase 1:** Vault-Überlauf floss vor Fix teilweise verloren → sicher in `Energy` / Vault-Cap korrigiert; ungenutzte `toColor3` in `EventService.luau` entfernt.
2. **Phase 2:** Versehentlich beim Hinzufügen von Augen-Catchlights ersetztes `RightEye` in `CreatureModelBuilder.luau` sofort erkannt und per Test (`LeftEye ~= nil and RightEye ~= nil`) abgesichert; ungenutzter `RunService`-Import in `VisualEffectsController.luau` & totes `ONBOARDING_TIPS`-Table in `HudController.luau` entfernt; `ServerCreatures` & `ServerUpgrades` Co-op-Missions-Hooks in `init.server.luau` ergänzt.
