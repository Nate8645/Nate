# Roblox Studio QA Playbook — 20 Interactive Playtests (`S1–S20`, `v2.0.0-rc1`)

> **Status: `0 / 20 AUSGEFÜHRT (OFFEN)`**  
> Roblox Studio läuft nicht nativ in der Linux-Debian-12-Sandbox. Alle **`314 / 314`** lokalen Tests in `TEST_REPORT.md` wurden in der offiziellen **Luau 0.748 CLI VM** mit `tests/MockRoblox.luau` ausgeführt — sie ersetzen **NICHT** die folgenden 20 echten Studio-Playtests auf Windows/macOS!  
> **Schnellstart auf Windows:** `.\RUN-STUDIO-QA.ps1` führt dich interaktiv durch `S1–S20` und schreibt automatisch einen datierten Markdown-Report in `reports/`.

## Vorbereitung auf Windows PC

1. Projekt-Ordner öffnen und `.\START-ROBLOX.ps1` ausführen (oder direkt `releases\StealAndSurvive2027.rbxlx` doppelklicken).
2. In Roblox Studio öffnen: **View → Output**, **View → MicroProfiler (`Ctrl+F6`)** & **Script Performance**.
3. **Avatar-Typ prüfen** (*Home → Game Settings → Avatar*): **R15** sicherstellen.
4. Optional für Live-Sync: `.\CONNECT-STUDIO.ps1` starten und im Studio unter *Plugins → Rojo → Connect (`localhost:34872`)* verbinden.

---

## Die 20 offenen Studio-Playtests (`S1–S12` Baseline + `S13–S20` Million-Player v2.0)

| ID | Testfall | Ziel / Prüfkriterium | Modus | Status |
|---|---|---|---|---|
| **S1** | **Place-Import & Erststart** | `.rbxlx` (`60` Scripts, `83` Instanzen) öffnet ohne XML-/Import-Fehler; Output zeigt `[SS27 Server] ... v2.0.0-rc1` & `[SS27 Client] ... HUD initialized!` ohne rote Exceptions. | Play (F5) | ⬜ OFFEN |
| **S2** | **Premium-Welt & Beleuchtung** | Central Nexus (3 rotierende Astrolab-Ringe, Beacon-Partikel), 8 Speedway-Portalbögen, 4 Biom-Landmarks, schwebende Kristall-Laternen, saisonaler Himmel + `StreamingEnabled` (`96/512`) sichtbar. | Play (F5) | ⬜ OFFEN |
| **S3** | **10-Sekunden-Start & Tutorial** | Neuling startet mit *Voltpup* + leuchtendem **Golden Glowfin** direkt vor dem eigenen Base-Tor. 5-Schritt-Tutorial führt durch Fang → Drop-Pad → Vault → Upgrade → Shield; **SKIP** vergibt 0 Gratis-Währung. | Play (F5) | ⬜ OFFEN |
| **S4** | **50 Kreaturen, 19 Silhouetten & 12 Mutationen** | Alle 3 Packs (`Pack01` 20, `Pack02_Realms` 15, `Pack03_Cosmos` 15) + neue Silhouetten (`mammoth`, `mech`, `griffin`, `whale`) + `Prismatic`/`Voidtouched`/`Glitch`/`Celestial` bauen sauber ohne nil-Errors. | Play (F5) + Command Bar | ⬜ OFFEN |
| **S5** | **Base-Upgrades, Themes & 3-zu-1-Fusion** | Pedestals, Vault, Shield, Gate, Speed & Stockwerke (1→3) upgraden; 3 identische Kreaturen im Fusion Lab zu Mk.II/Mk.III entwickeln (inkl. Celebration-Overlay & Konfetti). | Play (F5) | ⬜ OFFEN |
| **S6** | **Quests, Playtime-Gifts & Co-op Server-Mission** | `[QUESTS]`-Tab zeigt aktive Saison, 3 tägliche UTC-Challenges, Playtime-Meilensteine (2m–35m) und Shared-Server-Mission; Claim vergibt Energy/Shards genau 1×. | Play (F5) | ⬜ OFFEN |
| **S7** | **Faires Multiplayer-Raiding & Anti-Griefing** | 2 Test-Clients: Neulings-Schild (120 s) blockt Raid; nach Ablauf Gate brechen, max. 22 % Vault stehlen, Verteidiger-Intercept gibt Beute zurück, **keine Kreatur geht dauerhaft verloren** (Holo-Echo), Disconnect gibt Beute zurück. | Local Server (2 Players) | ⬜ OFFEN |
| **S8** | **Gratis-Freundesbonus & Co-op Server-Hype** | Bei Freunden auf demselben Server erscheint `👥 +10%..+40% FRIENDS` im HUD ohne Kaufzwang; Abschluss der Server-Mission aktiviert `2X SERVER HYPE (30s)` für alle. | Team Test (2+ Players) | ⬜ OFFEN |
| **S9** | **36 Server-Events & 5 Co-op Bosse** | Stichprobe über Event-Kategorien (`GoldenSurge`, `VoidBossRaid`, `SolarTitanRaid`, `GlacierWyrmRaid`, `ElderCanopyRaid`, `SaturdayLiveFinale`, `PeaceDomeTruce`) startet/endet sauber; Boss-Kill belohnt alle Teilnehmer. | Play (F5) / Command Bar | ⬜ OFFEN |
| **S10** | **DataStore / ProfileStore Schema v3 & RTBF** | API Services aktivieren; fangen & rejoin → Energy, Shards, `CosmeticPrisms`, `Resources`, `CodexMutations`, `Accessibility` bleiben erhalten; `ErasePlayerDataRTBF` & `AuditLogService.PurgeUserEntries` löschen sauber. | Published Private Place | ⬜ OFFEN |
| **S11** | **Fair Monetization 3.0 (`PRISM_PACK_*`, Pass Trial & Cooldowns)** | Mit `ID = 0`: Shop zeigt `SETUP ID (~R$ ...)` ohne Crash; `SHARD_PACK_*` komplett entfernt! Nach ID-Setup: `PRISM_PACK_*` gewährt nur `CosmeticPrisms`; bezahlte Events achten `600s`-Server- & `2/h`-Spieler-Cap; Pass Free Trial getrennt von Permanent-Besitz. | Published Test Place | ⬜ OFFEN |
| **S12** | **Mobile-UI, Adaptive LOD & Performance** | Device Emulator (*iPhone 15*, *Samsung Galaxy*, *iPad*): Touch-Targets ≥ 48 px ohne Überlappung; `AtmosphereController` skaliert Partikel bei Low-GFX / `< 32 FPS`; MicroProfiler dokumentieren. | Device Emulator + MicroProfiler | ⬜ OFFEN |
| **S13** | **Multi-Place Matchmaking (`TeleportAsync` + GUID)** | `MatchmakingService.RequestWorldTeleport` lehnt `PlaceId = 0` freundlich ab; nach Anlegen eines echten Wave-2 Sub-Places funktioniert `TeleportAsync` + `ReservedServerId` GUID ohne Legacy-API-Warnung. | Published Multi-Place | ⬜ OFFEN |
| **S14** | **Cross-Server 64-Shard MemoryStore & MessagingService** | 2 veröffentlichte Server (oder Command Bar): `CrossServerService.AddGoalProgress` flusht sauber; `PublishRareDrop` bleibt `<= 1024 B`; bei Quota-Limit greift `CircuitBreaker` ohne Spiel-Lag. | Published Private Place | ⬜ OFFEN |
| **S15** | **Deterministisches Crafting (12 Rezepte, 0 RNG)** | Server Command Bar / Remote `CraftRecipe`: Ressourcen & Energy werden exakt abgezogen, Crafting liefert exakt das Ziel-Item (0 RNG), unzureichende Ressourcen werden sauber abgelehnt. | Play (F5) | ⬜ OFFEN |
| **S16** | **Clans & `TextService` Fail-Closed-Filter** | Clan gründen (500 Energy), Tag `2–5` Zeichen, Einladung an 2. Client; blockierte Wörter werden durch `TextService:FilterStringAsync` abgelehnt/gefiltert. | Local Server (2 Players) | ⬜ OFFEN |
| **S17** | **LiveOps Feature Flags, Rollback & Kill-Switch** | Nicht-Admin-Aufrufe werden verweigert; Creator schaltet `PurchasesEnabled = false` → Kaufprompts stoppen sofort; `LiveOpsService.Rollback` stellt Vorversion her; `TradingEnabled` bleibt `false`. | Play (F5) | ⬜ OFFEN |
| **S18** | **12 Sprachen & Arabisch RTL Rendering** | `Localization.Format` + `AtmosphereController.ApplyLocaleLayout` testen: `en`, `de`, `tr`, `sq`, `ar` (rechtsbündig!), `ja`, `ko`, `id` — keine abgeschnittenen Boxen oder fehlenden Glyphen. | Play (F5) + Emulator | ⬜ OFFEN |
| **S19** | **Barrierefreiheit & Opt-In PvP** | `UpdateAccessibility` Remote: `ColorblindMode`, `ReducedMotion` (stoppt Sky-Drift), `UiScale` (`0.85..1.30`), `HighContrastHud`, `TextSubtitles`. `PvpOptIn` startet bei `false` und erfordert expliziten Opt-In. | Play (F5) | ⬜ OFFEN |
| **S20** | **15-Minuten-Soak & Anti-Cheat-Stichprobe** | 4-Spieler Local Server 15 Min laufen lassen: `F9 → Memory` stabil (kein Leak nach 20+ Spawns); absichtliches Spammen von Remotes triggert `SecurityService` Rate-Limit + `AuditLogService`-Eintrag ohne Server-Crash. | Local Server (4 Players) | ⬜ OFFEN |

---

## Hilfreiche Studio Command-Bar Snippets (Server-Kontext im Play-Test)

```lua
-- S4: Alle 50 Kreaturen (alle 3 Packs) in einem Raster inspizieren
local RS = game:GetService("ReplicatedStorage")
local Creatures = require(RS.Shared.Config.Creatures)
local Builder = require(RS.Shared.Procedural.CreatureModelBuilder)
local all = Creatures.GetAll()
for i, def in ipairs(all) do
    local col = (i - 1) % 10
    local row = math.floor((i - 1) / 10)
    local m = Builder.Build(def.Id, CFrame.new((col - 4.5) * 10, 8, 25 + row * 12), {
        Stage = 1,
        Variant = if i % 4 == 0 then "Celestial" elseif i % 3 == 0 then "Prismatic" else "Normal",
        ShowBillboard = true,
    })
    m.Parent = workspace
end
print("Spawned creatures:", #all)
```

```lua
-- S9: Saturday Live Finale / Koop-Boss im Studio-Test auslösen
local EventService = require(game.ServerScriptService.Server.Services.EventService)
EventService.StartEvent("SolarTitanRaid", "StudioQA")
```

## Phase 4 Erweiterungen (`v2.0.0-rc2` — S21 bis S25)

| # | Szenario (Echter Roblox Studio Playtest — **im Linux-Sandbox NICHT ausführbar!**) | Status | Umgebung |
|---|---|---|---|
| **S21** | **100 Kreaturen (Packs 01–06) + 24 3D-Formen** (`wyrm`, `sphinx`, `mantis`, `nautilus`, `golem`) + `coil`/`stalk` Animationen spawnen ohne Clipping | ⬜ OPEN | Studio only |
| **S22** | **Alle 12 UI-Panels im scrollbaren Bottom-Dock** (`BASE`, `BAG`, `CODEX`, `FUSE`, `CRAFT`, `CLAN`, `WORLDS`, `PVP`, `QUESTS`, `SHOP`, `A11Y`, `MENU`) — **NULL tote Buttons!** | ⬜ OPEN | Studio only |
| **S23** | **Volle Gamepad-Controller-Steuerung** (`LB/RB` Tab-Wechsel, `B` schließen/Dash, `X` Vault, `Y` Shield, `L2` Dash, `DPad` Shortcuts + Live-Glyph-Wechsel) | ⬜ OPEN | Studio only |
| **S24** | **Shop Confirmation Modal** (`spr` Spring-Motion, `ReducedMotion`-Snap), `RESTORE PURCHASES`, Pass-Free-Trial (`TRIAL` vs `OWNED`), `600s` & `2/h` Cooldown-Anzeige | ⬜ OPEN | Studio only |
| **S25** | **12 Sprachen + Arabisch RTL-Layout**, UI-Scale `0.85×–1.30×`, `WeatherChanged` Live-Himmelwechsel (alle 12 Presets), 3-Phasen-Koop-Boss (`BossPhaseUpdate` + `boss_phase.wav`), animierte `TAG_WORLD_PORTAL`-Portale & Opt-In PvP Duel Ring | ⬜ OPEN | Studio only |

## Ergebnis-Protokoll (nach echtem Test via `.\LAUNCH-GAME.ps1` / `.\RUN-STUDIO-QA.ps1` füllen)

- **Offline Luau 0.748 VM Basis (verifiziert `2026-12-04`):** `577 / 577 PASSED (0 FAILED)` — ersetzt KEINEN echten Studio-Playtest!
- **Tester / Datum:** _noch offen_
- **Roblox Studio Version:** _noch offen_
- **Bestandene Studio-Tests:** `0 / 25` (`S1–S25`)
- **Screenshot-Hinweis:** Alle 14 PNGs in `assets/marketing/` (inkl. ersetztem `thumbnail_1_heist.png` **ohne Münzmotiv** + neuer Thumbnails `4–10`) sind **AI-Konzeptkunst** — nach `S2` echte Studio-Screenshots aufnehmen!
