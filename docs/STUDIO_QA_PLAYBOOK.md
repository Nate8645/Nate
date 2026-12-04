# Roblox Studio QA Playbook — 12 Interactive Playtests (`S1–S12`)

> **Status: `0 / 12 AUSGEFÜHRT (OFFEN)`**
> Roblox Studio läuft nicht nativ in der Linux-Debian-12-Sandbox. Alle 55 lokalen Tests in `TEST_REPORT.md` wurden in der offiziellen **Luau 0.748 CLI VM** mit `tests/MockRoblox.luau` ausgeführt — sie ersetzen **NICHT** die folgenden 12 echten Studio-Playtests auf Windows/macOS!

## Vorbereitung auf Windows PC

1. Projekt-Ordner öffnen und `.\START-ROBLOX.ps1` ausführen (oder direkt `releases\StealAndSurvive2027.rbxlx` doppelklicken).
2. In Roblox Studio öffnen: **View → Output** und **View → MicroProfiler** / **Script Performance**.
3. **Avatar-Typ prüfen** (*Home → Game Settings → Avatar*): **R15** erzwingen (Voraussetzung für U.S. 18+ DevEx `$0.0054/R$`).
4. Optional für Live-Sync: `.\CONNECT-STUDIO.ps1` starten und im Studio unter *Plugins → Rojo → Connect (`localhost:34872`)* verbinden.

---

## Die 12 offenen Studio-Playtests

| ID | Testfall | Ziel / Prüfkriterium | Modus | Status |
|---|---|---|---|---|
| **S1** | **Place-Import & Erststart** | `.rbxlx` öffnet ohne XML-/Import-Fehler; Output zeigt `[SS27 Server] ... v1.0.0-rc2` & `[SS27 Client] ... HUD initialized!` ohne rote Exceptions. | Play (F5) | ⬜ OFFEN |
| **S2** | **Premium-Welt & Beleuchtung** | Central Nexus (3 rotierende Astrolab-Ringe, Beacon-Partikel), 8 Speedway-Portalbögen, 4 Biom-Landmarks (Solar, Cryo, Verdant, Void), schwebende Kristall-Laternen, saisonaler Winter-Frost-Himmel sichtbar. | Play (F5) | ⬜ OFFEN |
| **S3** | **10-Sekunden-Start & Tutorial** | Neuling startet mit *Voltpup* + leuchtendem **Golden Glowfin** direkt vor dem eigenen Base-Tor. 5-Schritt-Tutorial-Leiste führt durch Fang → Drop-Pad → Vault → Upgrade → Shield; **SKIP**-Button funktioniert ohne Gratis-Währung. | Play (F5) | ⬜ OFFEN |
| **S4** | **20 Kreaturen, 6 Mutationen & Animationen** | Kreaturen spawnen mit 8 Animationsstilen (`hover`, `bounce`, `orbit`, `flap`, `pulse`, `slither`, `glide`, `phase`), Augen-Catchlights, `glimmer_stag`-Geweih, `Prismatic`-HSV-Farbwechsel & `Voidtouched`-Aura. | Play (F5) + Command Bar | ⬜ OFFEN |
| **S5** | **Base-Upgrades, Themes & 3-zu-1-Fusion** | Pedestals, Vault, Shield, Gate, Speed & Stockwerke (1→3) upgraden; 3 identische Kreaturen im Fusion Lab zu Mk.II/Mk.III entwickeln (inkl. Celebrations-Overlay & Konfetti). | Play (F5) | ⬜ OFFEN |
| **S6** | **Quests, Playtime-Gifts & Co-op Server-Mission** | `[QUESTS]`-Tab zeigt aktive Saison, 3 tägliche UTC-Challenges, Playtime-Meilensteine (2m–35m) und Shared-Server-Mission mit Fortschrittsbalken; Claim vergibt Energy/Shards genau 1×. | Play (F5) | ⬜ OFFEN |
| **S7** | **Faires Multiplayer-Raiding & Anti-Griefing** | 2 Test-Clients starten: Neulings-Schild (120 s) blockt Raid; nach Ablauf Gate brechen, max. 22 % Vault stehlen, Verteidiger-Intercept gibt Beute zurück, **keine Kreatur geht dauerhaft verloren** (Holo-Echo), Disconnect mitten im Raid gibt Beute zurück. | Test → Local Server (2 Players) | ⬜ OFFEN |
| **S8** | **Gratis-Freundesbonus & Co-op Server-Hype** | Bei Freunden auf demselben Server erscheint `👥 +10%..+40% FRIENDS` im HUD ohne Kaufzwang; Abschluss der Server-Mission aktiviert `2X SERVER HYPE (30s)` für alle Spieler. | Team Test / Private Server (2+ Players) | ⬜ OFFEN |
| **S9** | **6 Server-Events & Co-op Void Boss** | Events (`GoldenSurge`, `IonStorm`, `GravityGlitch`, `MythicMeteor`, `SecretPortal`, `VoidBossRaid`) starten sauber ohne Überlappung; Biom-/Event-Beleuchtung & Kamera-Shake (`RbxUtil/Shake`) wirken flüssig; Boss-Kill belohnt alle Teilnehmer. | Play (F5) / Local Server | ⬜ OFFEN |
| **S10** | **DataStore / ProfileStore Persistenz & Migration** | *Game Settings → Security → Enable Studio Access to API Services* aktivieren; Kreatur fangen, Rejoin testen → Energy, Shards, Codex, `CodexMutations`, Quests, Prestige & Settings bleiben erhalten; Server-Shutdown (`BindToClose`) speichert sauber. | Published Private Place (Play) | ⬜ OFFEN |
| **S11** | **Monetarisierung 2.0 & Dynamic Pricing** | Mit `ID = 0`: Shop zeigt sauber `SETUP ID (~R$ ...)`, Klick gibt freundlichen Hinweis ohne Crash. Nach Anlegen echter Creator-Dashboard-IDs: `MarketplaceService:GetProductInfo()` zeigt dynamische/regionale Preise; Studio-Testkauf vergibt genau 1× + löst Hologramm-Celebration aus. | Play / Published Test Place | ⬜ OFFEN |
| **S12** | **Mobile-UI, Low-GFX & Performance (60 FPS)** | Studio Device Emulator (*iPhone 15*, *Samsung Galaxy*, *iPad*): Alle 6 Dock-Buttons & Touch-Flächen ≥ 48 px ohne Überlappung; *Mobile Low-GFX Mode* reduziert Partikel/Anim-Last; Server-Heartbeat stabil (< 2 ms/Frame bei 8 Spielern). | Device Emulator + MicroProfiler | ⬜ OFFEN |

---

## Hilfreiche Studio Command-Bar Snippets (nur im Play-Test / Server-Kontext!)

```lua
-- S4: Alle 20 Kreaturen als Prismatic nebeneinander inspizieren
local RS = game:GetService("ReplicatedStorage")
local Creatures = require(RS.Shared.Config.Creatures)
local Builder = require(RS.Shared.Procedural.CreatureModelBuilder)
for i, def in ipairs(Creatures.GetAll()) do
    local m = Builder.Build(def.Id, CFrame.new((i - 10) * 8, 8, 25), {
        Stage = 1,
        Variant = if i % 2 == 0 then "Prismatic" else "Voidtouched",
        ShowBillboard = true,
    })
    m.Parent = workspace
end
```

```lua
-- S9: Void Boss Event im Studio-Test manuell auslösen (Server Command Bar)
local EventService = require(game.ServerScriptService.Server.Services.EventService)
EventService.StartEvent("VoidBossRaid", "StudioQA")
```

## Ergebnis-Protokoll (nach echtem Test ausfüllen)

- **Tester / Datum:** _noch offen_
- **Roblox Studio Version:** _noch offen_
- **Bestandene Tests:** `0 / 12`
- **Auffälligkeiten / Screenshot-Austausch:** `assets/marketing/preview_nexus_lobby.png` und `preview_biomes_bases.png` nach S2 durch **echte Roblox-Studio-Screenshots** ersetzen!
