# FINAL MASTER AUDIT — `STEAL & SURVIVE 2027` (`v3.0.0-rc7` → `v3.0.0-rc8`)

**Projekt:** `STEAL & SURVIVE 2027` (Roblox Luau Experience)  
**Repository:** `Nate8645/Nate` · **Branch:** `arena/b75b80b7-nate`  
**Ausgangs-Commit (Baseline):** `1c620966baacadae2ab5e6fec6960df91db78efe` (`v3.0.0-rc7`)  
**Ziel-Release-Candidate:** `v3.0.0-rc8`  
**Datum (UTC):** `2026-12-04` · **Budget:** `CHF 0` (strikt kostenlos)  
**Flags:** `studio_verified: false` · `public_launch_allowed: false` · `auto_publish_enabled: false`  
**Projekt-Isolation:** Ausschließlich `STEAL & SURVIVE 2027` bearbeitet. Kein Branch-Wechsel, keine Änderungen an `OMNI WORLD 2027` (`c89eb91605`), keine Vendor-Dateien geändert (`src/shared/Vendor/`, `src/server/Vendor/` unberührt).

---

## 1. Scope & Methodik

Vollständige forensische Prüfung von:
- **85 `.luau`-Skripten** (`75` First-Party = `49.704` Zeilen nach Fixes [Baseline `49.490`]; `10` unberührte Vendor-Module)
- **13 Test-Suiten** (`tests/*.luau`, erweitert von `1.261` auf `1.286` Tests)
- **24 Tooling-/Build-/QA-Skripten** (`scripts/`)
- **56 definierten Remote-Keys** (`41` aktive Client→Server-`RemoteEvent`-Handler, `0` `OnServerInvoke`)
- **100 Kreaturen × 3 Evolutionsstufen = 300 prozedurale 3D-Modelle** (Live-VM-Instanziierung mit strikter Property-Typprüfung!)
- **Gesamte Welt (`WorldBuilder` + `WorldLandmarkBuilder` + `WorldVisualRebuild`)** (`4.188` Instanzen, `2.808` Parts)
- **Alle 8 Spielerbasen** (Ebenen 1–3, Tresore, Podeste, Holo-Lift, Besucher-Isolation, 9.-Spieler-Overflow)
- **180 lokale Assets** (`100` Kreaturen-`.glb`, `24` Umgebungs-`.glb`, `20` PBR-`.png`, `36` `.wav`)
- **Build-Artefakten** (`releases/StealAndSurvive2027.rbxlx`, `releases/StealAndSurvive2027-SourceKit.zip`, `releases/StealAndSurvive2027-Creatures100-GLB.zip`)

### Umgebungs- & Roblox-Studio-Probe (ehrlich dokumentiert)
| Prüfpunkt | Ergebnis |
|---|---|
| Host-OS / Hardware | Linux `6.1.158+ x86_64`, `2` vCPU, `3.8 GiB` RAM (`3.5 GiB` frei), **keine GPU**, `DISPLAY=UNSET` |
| Installierte Tools | `luau` (`0.748`), `luau-compile`, `luau-analyze`, `stylua` (`2.6.0`), `gltf-validator` (Node), `trimesh`, `node`, `npm`, `python3`, `git`, `gh` |
| Fehlende Tools | `RobloxStudioBeta`, `selene`, `rojo`, `wally`, `lune`, `blender`, `ffmpeg`, `ROBLOX_API_KEY` |
| Arena-Connector `roblox` | `list_connector_tools("roblox")` → **`unsupported`** |
| Roblox Cloud Egress | `apis.roblox.com` & `assetdelivery.roblox.com` → **TLS EOF (Sandbox-Firewall)** |
| **Kann Roblox Studio hier gestartet werden?** | **NEIN** — alle Studio-/Live-Cloud-/Hardware-Prüfungen bleiben ehrlich `BLOCKED` bzw. `NOT TESTED`. |

---

## 2. Übersicht aller Audit-Funde (`MA-01` .. `MA-16` + externe Blocker)

- **CRITICAL (behoben):** `2` (`MA-01`, `MA-02`) — *beide hätten im echten Roblox-Studio-Betrieb sofort 9 Remotes lahmgelegt bzw. den Welt-Boot gecrasht!*
- **HIGH (behoben):** `6` (`MA-03`, `MA-04`, `MA-05`, `MA-06`, `MA-07`, `MA-16`)
- **MEDIUM (behoben):** `7` (`MA-08`, `MA-09`, `MA-10`, `MA-11`, `MA-12`, `MA-13`, `MA-14`)
- **LOW (behoben):** `1` (`MA-15`)
- **BLOCKED (extern, nicht lokal lösbar):** `4` Kernblocker (`MA-B01`..`MA-B04`, korrespondierend zu `BLK-01`..`BLK-11` in `studio/blockers.json`)
- **Geprüft & sauber (Cleared):** `8` kritische Bereiche ohne Befund (Abschnitt 4)

---

## 3. Detaillierte Findings (Pflichtschema)

### `MA-01` — **CRITICAL** · `Sanitizer.ExpectEnum` brach 9 Server-Remotes komplett
- **File:Line:** `src/shared/Util/Sanitizer.luau:60` + `src/server/init.server.luau` (Baseline `L1067, 1152, 1220, 1267, 1342, 1365, 1441, 1930, 1956`)
- **Problem:** `Sanitizer.ExpectEnum(value, allowed)` prüfte ausschließlich `allowed[s]` (erwartete ein Dictionary `{ [string]: boolean }`). Alle **9** Aufrufer in `init.server.luau` übergaben jedoch Arrays (`{ "LOW", "MEDIUM", "HIGH" }`, `{ "create", "join", "leave" }`, usw.). Dadurch gab `ExpectEnum` **immer `nil`** zurück — `GraphicsProfile`, `TriggerEmote`, `EquipAudioMood`, `ClanAction`, `WorldTeleport` (`Reserved` fiel still auf `"Public"` zurück), `ColorblindMode`, `SetInventorySort`, `PartyAction` und `SocialPing` waren im Live-Spiel **vollständig funktionsunfähig**.
- **Repro:** `Sanitizer.ExpectEnum("HIGH", { "LOW", "MEDIUM", "HIGH" })` → `nil` statt `"HIGH"`. (`FeedbackService.luau:47` war korrekt, da `ALLOWED_CATEGORIES` ein Dictionary ist.)
- **Proposed Fix:** (1) `Sanitizer.ExpectEnum` rückwärtskompatibel für Dictionaries (`{ [string]: boolean }`) **und** String-Arrays (`{ string }`) machen. (2) Alle 9 Aufrufer in `init.server.luau` auf vorallokierte `table.freeze({ key = true })`-Dictionaries umstellen (O(1)-Lookup, null Allokation pro Request).
- **Implemented Fix:** In `src/shared/Util/Sanitizer.luau` Typ-Union + Dictionary-Check (`tbl[s] == true`) + Array-Fallback ergänzt; in `src/server/init.server.luau` 9 eingefrorene Allowlists (`ALLOWED_GRAPHICS_PROFILES`, `ALLOWED_EMOTES`, `ALLOWED_AUDIO_MOODS`, `ALLOWED_CLAN_ACTIONS`, `ALLOWED_TELEPORT_MODES`, `ALLOWED_COLORBLIND_MODES`, `ALLOWED_SORT_MODES`, `ALLOWED_PARTY_ACTIONS`, `ALLOWED_SOCIAL_PINGS`) definiert und an allen 9 Remotes verdrahtet.
- **Verification:** `V30-156` & `V30-157` PASS; QA-4 bestätigt `0` verbleibende Inline-Array-Literale in `ExpectEnum` im gesamten `src/`-Baum.

### `MA-02` — **CRITICAL** · 3 defekte 4-Arg-`addShopSign`-Aufrufe (15 Studio-Boot-Crashes)
- **File:Line:** `src/server/Services/WorldVisualRebuild.luau:209` (Signatur) + Baseline `L2758` (`WindmillDoor`), `L3030` (`BazaarCounter`), `L3123` (`LodgeDoor`)
- **Problem:** `addShopSign(parent, face: Enum.NormalId, title, subtitle, bgCol: Color3, accentCol: Color3)` erwartet **6** Parameter, wurde aber bei *World 1 Sanctuary Mill*, *World 2 Oasis Bazaar* und *World 3 Alpine Lodge* nur mit **4** Argumenten aufgerufen (ohne `face` und `bgCol`). Im echten Roblox Studio wirft bereits `SurfaceGui.Face = "🌬 SANCTUARY MILL"` einen harten Laufzeitfehler und bricht `WorldVisualRebuild.BuildAll()` ab (insgesamt **15 ungültige Property-Zuweisungen**: `SurfaceGui.Face=string`, `Frame.BackgroundColor3=nil`, `UIStroke.Color=nil`, `TextLabel.Text=Color3`, `TextLabel.TextColor3=nil`). Im alten `MockRoblox` fiel das nicht auf, weil der Mock Properties ungetypt speicherte.
- **Repro:** `WorldBuilder.Build()` in der Luau-VM ausführen und anschließend jeden `SurfaceGui`/`TextLabel`/`Frame`/`UIStroke`-Typ prüfen → 15 Typfehler in `WindmillDoor`, `BazaarCounter`, `LodgeDoor`.
- **Proposed Fix:** Alle 3 Aufrufe auf vollständige 6 typisierte Argumente (`Enum.NormalId.Front`, Titel, Untertitel, kontrastreicher dunkler Hintergrund `Color3`, Biom-Akzentfarbe `Color3`) korrigieren; Nil-Guard `if not parent then return end` in `addShopSign` ergänzen.
- **Implemented Fix:** Alle 3 Aufrufe und Nil-Guard in `src/server/Services/WorldVisualRebuild.luau` korrigiert.
- **Verification:** Live-VM-Property-Audit aller `4.188` Welt-Instanzen: **`errs = 0`** (von `15` auf `0`); alle 3 Schilder `part=true sg=true face=Front`; `V30-158` & `V30-159` PASS.

### `MA-03` — **HIGH** · Base-Isolation-Lücke am Holo-Lift (Zutritt trotz Schild/gesperrtem Tor)
- **File:Line:** `src/server/Services/BaseService.luau:1019`
- **Problem:** Der `ProximityPrompt` des Holo-Lifts (Ebenen 1 ↔ 2 ↔ 3) teleportierte **jeden** beliebigen Spieler ohne Prüfung — Fremde konnten ein verschlossenes Lasertor, einen aktiven Dome-Shield oder `VisitorsAllowed == false` komplett umgehen und in Obergeschosse eindringen.
- **Repro:** Fremdspieler löst `Holo-Lift`-Prompt auf einer fremden 2-Etagen-Basis mit `VisitorsAllowed = false` aus → wurde hochteleportiert.
- **Proposed Fix:** Server-autoritative Zutrittsprüfung im `prompt.Triggered`-Callback: Besitzer immer erlaubt; Nicht-Besitzer nur bei `BaseService.IsGateBreached(ownerUserId)` ODER (`not BaseService.IsShieldActive(ownerUserId)` und `ownerData.Settings.VisitorsAllowed == true`).
- **Implemented Fix:** In `src/server/Services/BaseService.luau` umgesetzt.
- **Verification:** `V30-162` PASS (prüft alle 5 Fälle: blockiert bei `VisitorsAllowed=false`, erlaubt bei `VisitorsAllowed=true` & Schild aus, blockiert bei aktivem Schild trotz `VisitorsAllowed=true`, erlaubt bei gebrochenem Tor, Besitzer immer erlaubt).

### `MA-04` — **HIGH** · Fehlende Distanz- & Deleted-HRP-Checks bei Raids & Intercept
- **File:Line:** `src/server/Services/RaidService.luau` (`TryBreachGate`, `TryStealVaultCore`, `TryStealCreatureEcho`, `TryIntercept`) + `src/server/init.server.luau` (`InterceptRaider`)
- **Problem:** (1) `TryStealVaultCore` und `TryStealCreatureEcho` prüften nicht die Distanz des Räubers zur Zielbasis (Remote-Diebstahl quer über die Map möglich). (2) Wenn ein Exploit-Client seinen `HumanoidRootPart` bei vorhandenem `Character` löschte (`Character ~= nil`, `GetCharacterPosition == nil`), wurden Distanzprüfungen stillschweigend übersprungen. (3) `InterceptRaider`-Remote verlangte keine aktive Charakterposition.
- **Repro:** Gespawnten Räuber bei `(999, 5, 999)` oder nach `HumanoidRootPart:Destroy()` `TryStealVaultCore` / `TryStealCreatureEcho` / `TryBreachGate` ausführen → früher akzeptiert.
- **Proposed Fix:** `if player.Character ~= nil and not pos` ablehnen + Anti-Exploit-Strike vergeben (erhält Kompatibilität mit charakterlosen Mock-Tests); Distanzradius `46` Studs zum Basiszentrum für Vault- & Echo-Heists (deckt den gesamten Plot inkl. Tor & Obergeschosse ab, blockiert aber jeden Angriff von außerhalb des Plots); Live-Position in `InterceptRaider` erzwingen.
- **Implemented Fix:** In `src/server/Services/RaidService.luau` und `src/server/init.server.luau` umgesetzt; `tests/run_v22_infra_suite.luau` (`setupRaidActors` / `breachAndExpireShield`) angepasst, damit Test-Räuber realistisch innerhalb des gebrochenen Plots stehen (Anti-Exploit wurde **nicht** abgeschwächt!).
- **Verification:** `V30-164` & `V30-165` PASS; alle `55` Baseline-Tests & `115` v2.2-Infra-Tests PASS.

### `MA-05` — **HIGH** · Asynchrone Disconnect-Race nach `DataService.LoadPlayerProfile`
- **File:Line:** `src/server/init.server.luau` (Baseline `L1620–1626`)
- **Problem:** Wenn ein Spieler während eines langsamen `DataService.LoadPlayerProfile(player)`-Yields die Verbindung trennt, ist `PlayerRemoving` bereits abgelaufen — das Profil blieb session-locked im Speicher und belegte dauerhaft einen der 8 Basis-Plots (*Ghost Base*).
- **Repro:** `player.Parent = nil` während/direkt nach `LoadPlayerProfile`.
- **Proposed Fix:** Unmittelbar nach `LoadPlayerProfile` prüfen `if not player.Parent then DataService.ReleasePlayerProfile(player.UserId); return end`.
- **Implemented Fix:** In `src/server/init.server.luau` ergänzt.
- **Verification:** `V30-172` & `V30-179` PASS.

### `MA-06` — **HIGH** · `NaN`/`Inf` überlebte `DataService.MigrateData`
- **File:Line:** `src/server/Services/DataService.luau` (Baseline `L282–290`)
- **Problem:** In Luau liefert `math.clamp(0/0, 0.85, 1.30)` wieder `NaN`! Korrupte `NaN`/`Inf`-Werte in `Accessibility.UiScale` und allen 6 `Upgrades.*Level` passierten die Profil-Sanitisierung; außerdem wurden `Settings.{Sfx,Music,Ui,Env}Volume` nicht gegen `NaN`/`Inf`/Bereichsüberschreitungen bereinigt.
- **Repro:** `DataService.MigrateData({ Accessibility = { UiScale = 0/0 }, Upgrades = { FloorLevel = 0/0 }, Settings = { SfxVolume = 0/0 } })` → enthielt `NaN`.
- **Proposed Fix:** Hilfsfunktion `sanitizeFiniteClamp` mit `MathUtil.IsFiniteNumber` für `UiScale`, alle 4 Audio-Lautstärken und alle 6 Upgrade-Level (inkl. `math.floor`).
- **Implemented Fix:** In `src/server/Services/DataService.luau` implementiert.
- **Verification:** `V30-161` PASS.

### `MA-07` — **HIGH** · Prestige während aktivem Raid oder aktivem Loot-/Kreatur-Carry
- **File:Line:** `src/server/init.server.luau` (`TriggerPrestige`, Baseline `L952`) + `TeleportHome` (`L1005`) + `UnequipCreature` (`L884`)
- **Problem:** (1) Ein Spieler konnte `TriggerPrestige` auslösen, während er gestohlenen Raid-Loot oder eine wilde Kreatur trug oder aktiv geraidet wurde (Basis/Tresor/Podeste wurden unter einem laufenden Heist zurückgesetzt). (2) `TeleportHome` erlaubte sofortiges Heim-Teleportieren beim Tragen einer wilden Kreatur. (3) `UnequipCreature` konnte eine Kreatur während eines aktiven Holo-Echo-Heists vom Podest ins Lager ziehen.
- **Repro:** `TriggerPrestige` mit `IsCarryingLoot == true` oder laufendem Raid; `TeleportHome` mit `CreatureService.IsCarrying == true`; `UnequipCreature` bei `IsCreatureEchoLocked == true`.
- **Proposed Fix:** Carry-Guards bei `TriggerPrestige` & `TeleportHome`, `RaidService.AbortRaidsAgainstVictim` nach erfolgreichem Prestige, `RaidService.IsCreatureEchoLocked`-Guard bei `UnequipCreature`.
- **Implemented Fix:** Alle 3 Guards in `src/server/init.server.luau` eingebaut.
- **Verification:** `V30-172` PASS.

### `MA-08` — **MEDIUM** · Unregistrierter Boss-Sound `"event_fanfare"`, doppelter `boss_phase` & stumme Boss-Treffer
- **File:Line:** `src/client/init.client.luau` (Baseline `L589, 599–606`) + `src/client/Controllers/SoundController.luau:121`
- **Problem:** (1) Bei Boss-Sieg spielte der Client `"event_fanfare"`, der in `AudioConfig.luau` nicht existiert (echter Key: `event_victory_fanfare`). (2) `boss_phase` wurde doppelt abgespielt (über `rSoundEvent` vom Server **und** direkt in `rBossPhaseUpdate`). (3) Nicht-tödliche Boss-Treffer zeigten kein schwebendes Schadens-Feedback (`BossDamageFeedback`).
- **Proposed Fix:** Auf `"event_victory_fanfare"` umstellen (+ Alias `event_fanfare = "event_victory_fanfare"` in `SoundController`), doppeltes `SoundController.Play("boss_phase")` entfernen, Floating-Damage `-{dmg} 💥` für reguläre Treffer anzeigen.
- **Implemented Fix:** In `src/client/init.client.luau` und `src/client/Controllers/SoundController.luau` umgesetzt.
- **Verification:** `V30-167`, `V30-168` & QA-3 (`36` Keys, `7` Aliase, `0` fehlende Sound-Aufrufe) PASS.

### `MA-09` — **MEDIUM** · Toter `base_tier_upgrade`-Sound-Check (`BaseTier`/`Floors`)
- **File:Line:** `src/server/init.server.luau` (Baseline `L817`)
- **Problem:** Prüfte `trackId == "BaseTier" or trackId == "Floors"` — beide Keys existieren nicht in `Upgrades.luau` (echte Keys: `"FloorLevel"` und `"SlotsLevel"`). Der Upgrade-Sound wurde daher nie ausgelöst.
- **Implemented Fix:** Geändert auf `trackId == "FloorLevel" or trackId == "SlotsLevel"`.
- **Verification:** `V30-169` PASS.

### `MA-10` — **MEDIUM** · Ökonomie-Ledger-, Overflow-, Cooldown-, Integer- & UserId-Inkonsistenzen
- **File:Line:** `src/server/init.server.luau` (`ClanAction create`, `BulkLockRarity`, `ChallengePvpDuel`, `SocialPing`), `src/server/Services/BaseService.luau:1634`, `src/server/Services/CraftingService.luau:107`
- **Problem:** (1) Clan-Gründung zog Energie direkt ab statt über `EconomyLedgerService.ApplyDebit`. (2) PvP-Duell-Shards (+3/+1) umgingen `EconomyLedgerService.ApplyCredit`. (3) `CraftingService` nutzte rohes `data.Shards +=` statt `MathUtil.SafeAdd`. (4) `BulkLockRarity` akzeptierte Floats (`ExpectNumber` statt `ExpectInt`). (5) `lastDuelAt or 0` & `LastBellRingAt = 0` blockierten Duelle/Türklingel in den ersten 20s/5s nach Serverstart. (6) `ChallengePvpDuel`/`SocialPing` begrenzten UserIds auf `9_999_999_999` statt `1e12`.
- **Implemented Fix:** Alle 6 Stellen bereinigt (`ApplyDebit` inkl. Rollback bei Fehlschlag, `ApplyCredit`, `MathUtil.SafeAdd`, `ExpectInt`, `-1e9`-Initialisierung, `1e12`-Obergrenze).
- **Verification:** `V30-163`, `V30-170`, `V30-172` & `V30-177` PASS.

### `MA-11` — **MEDIUM** · `FastTravelBiome` ohne Cooldown & Spawn-Prüfung
- **File:Line:** `src/server/init.server.luau` (`FastTravelBiome`, Baseline `L1468–1512`)
- **Problem:** `FastTravelBiome` erlaubte Teleport-Anfragen ohne eigenen Cooldown und ohne Prüfung auf gespawnte Charakterposition. *(Hinweis nach Prüfung von `Worlds.luau`: `VerdantDome`/`crystal_forest` liegt physisch auf der Start-Insel und bleibt absichtlich begeh-/erreichbar; `RequiredPrestige` wird für Sub-Place-Teleports über `WorldTeleport` via `Worlds.CanEnter` durchgesetzt.)*
- **Implemented Fix:** Server-seitigen `2.0s`-Cooldown (`lastFastTravelAt`, bereinigt in `onPlayerRemoving`) und `SecurityService.GetCharacterPosition(player)`-Prüfung ergänzt.
- **Verification:** `V30-172` PASS.

### `MA-12` — **MEDIUM** · Rohe interne `SpeciesId` im Spieler-`ProximityPrompt`
- **File:Line:** `src/server/Services/BaseService.luau:428`
- **Problem:** `PedestalCreaturePrompt.ObjectText` zeigte internen Snake-Case-Key (z. B. `"volt_pup"`) statt des Anzeigenamens (`"Volt Pup"`).
- **Implemented Fix:** `Creatures` in `BaseService.luau` eingebunden und `def.Name` (Fallback `inst.SpeciesId`) gesetzt.
- **Verification:** Live-VM-Audit aller 8 Basen + `V30-163` PASS.

### `MA-13` — **MEDIUM** · Interner Dateiname `MONETIZATION.md` in Spieler-Benachrichtigung
- **File:Line:** `src/server/Services/MonetizationService.luau:296, 323`
- **Problem:** Bei `Id == 0` erhielten Spieler eine Meldung mit `"See MONETIZATION.md."`.
- **Implemented Fix:** Ersetzt durch saubere Spieler-Meldung `"{def.Name} is coming soon (preview mode, ID = 0)."` (`Id == 0`-Preview-Sperre bleibt strikt aktiv).
- **Verification:** `V30-166` + Baseline-Monetization-Test PASS.

### `MA-14` — **MEDIUM** · Mobile-Clipping bei `EventBanner` & `RaidAlert`
- **File:Line:** `src/client/Controllers/HudController.luau:314, 369`
- **Problem:** `RaidAlert` (`520px` fix) und `EventBanner` (`420px` fix) ragten auf schmalen Smartphone-Displays (`360–414px`) über den Bildschirmrand hinaus.
- **Implemented Fix:** Beide Banner auf responsive Breite `UDim2.new(0.92, 0, 0, ...)` mit `UISizeConstraint` (`MaxSize` `420×76` bzw. `520×52`, `MinSize` `240×68` / `260×48`) umgestellt.
- **Verification:** `V30-171` PASS. *(Echte visuelle Kontrolle im Studio Device Emulator bleibt `NOT TESTED` unter `G11`/`G12`.)*

### `MA-15` — **LOW** · `luau-analyze`-Hygiene (unwrapped `string.gsub` & ungenutzte Locals)
- **File:Line:** `src/client/Controllers/ExpansionPanels.luau:145`, `src/server/Services/ClanService.luau:115`, `src/server/Services/WorldBuilder.luau:981`, `src/server/init.server.luau:36`, `src/server/Services/CrossServerService.luau:48`, `src/client/Controllers/AnimationController.luau:191`
- **Problem:** 3× Multi-Return `string.gsub(...)` direkt an 1-Arg-`string.lower`/`string.upper` übergeben; 3 ungenutzte/write-only Locals (`LiveEventCampaignService`, `COMMUNITY_GOAL_SHARDS`, `lastCreatureUpdateMs`).
- **Implemented Fix:** `(string.gsub(...))` geklammert; ungenutzte Locals sauber mit `_`-Präfix markiert (ohne API-/Dateizahl-Änderungen).
- **Verification:** `V30-173` + QA-5 (`0` targeted `luau-analyze` diagnostics) PASS.

### `MA-16` — **HIGH (Packaging / Projekt-Isolation)** · Projektfremde `OMNI WORLD`-Dateien in `SourceKit.zip`
- **File:Line:** `scripts/build-rbxlx.py` (`build_source_zip`)
- **Problem:** `build_source_zip()` schloss `reports/` nicht aus, sodass beim Baseline-Build die unzugehörige `OMNI WORLD`-Audit-Datei `reports/SUPREME_VERIFICATION_REPORT.md` sowie `reports/logs/` in `releases/StealAndSurvive2027-SourceKit.zip` (`595` Dateien) landeten.
- **Implemented Fix:** Expliziter Filter in `scripts/build-rbxlx.py`, der `reports/SUPREME_VERIFICATION_REPORT.md` und `reports/logs/` aus `SourceKit.zip` ausschließt, während die 3 offiziellen `STEAL & SURVIVE 2027`-Berichte (`reports/FINAL_MASTER_*.md`, `reports/FINAL_TEST_RESULTS.md`) sauber enthalten bleiben.
- **Verification:** QA-1 bestätigt **`0` geleakte/projektfremde Dateien** in `StealAndSurvive2027-SourceKit.zip`.

---

## 4. Bekannte, bewusst unveränderte / niedrigprioritäre Beobachtungen & Cleared Checks

### Cleared (geprüft & einwandfrei)
1. **Alle `41` C→S-Remotes** besitzen explizite `SecurityService`-Rate-Limit-Buckets; **`0` `OnServerInvoke`** (kein Server-Yield-DoS).
2. **`QuestService`** (`L327, 387, 603`): Claim-Guards, Anti-Replay & UTC-Tagesreset sauber.
3. **`CreatureService.FuseCreatures`**: Duplikat-UID-Schutz, Stage-3-Cap, atomare UID-Vorregistrierung, Echo-Lock-Prüfung.
4. **`CreatureService.ApplySkin`**: Eigentumsprüfung sauber.
5. **`FeedbackService`**: `ALLOWED_CATEGORIES` korrekt als Dictionary, Rate-Limit + 60s-Cooldown.
6. **`EconomyLedgerService.ApplyCredit` / `ApplyDebit`**: Idempotenz gegen Tx-Replay (`V30-177`), `MAX_CURRENCY_BALANCE`-Clamp.
7. **`MonetizationService`**: Alle `21/21` Katalogeinträge `Id == 0` (Kauf-Sperre aktiv), `0` bezahlte Zufallsbelohnungen / Lootboxen, `0` P2W; `THEME_PACK`-Unlocks sauber.
8. **All 10 `Rarities.luau` Weights > 0** (Summe exakt `100.0`: `44, 25, 14.5, 8.2, 4.2, 2.1, 1.0, 0.55, 0.35, 0.10`) → alle 100 Spezies rechnerisch erreichbar.

### Bewusst dokumentierte Rest-Hinweise (kein Blocker für `rc8`)
- `StreamingEnabled = false` in `default.project.json:15` — bei nur **`5.760` geschätzten Parts** im vollen 8-Spieler-Server (`2.808` Welt + `1.280` für 8 Basen + `~1.672` für 40 wilde Kreaturen) ist das aktuelle Insel-Layout kompakt genug ohne Streaming-Pop-in; kann nach echtem GT-1030-/Mobile-Profiling in Studio optional aktiviert werden.
- `ClanService.luau` erlaubt gleichnamige Clans und löst 1-Spieler-Clans beim Disconnect nicht automatisch auf (bewusst im In-Memory-Sitzungsmodell belassen, damit Clan-Daten im Rejoin nicht versehentlich gelöscht werden; für künftige persistente Clan-DataStores vormerken).
- `InterceptRaider`, `RequestPurchasePass`, `RequestPurchaseProduct` haben derzeit `0` direkte Client-Aufrufer (Auto-Intercept läuft serverseitig bei `RaidService.luau:663`; Shop ruft `MarketplaceService` erst nach ID-Freischaltung ab). Bewusst erhalten, da Remotes-Anzahl (`56`) vertraglich getestet ist.
- `Secret Island`-Raritätsboost (`CreatureService.luau:123–134`) hebt bis `Secret` an; `Celestial`/`Transcendent` nutzen ihre globale Basis-Chance (`0.35%` / `0.10%`).
- `45` untimed `WaitForChild`-Aufrufe in `src/client/Controllers/` betreffen garantierte statische `ReplicatedStorage`-Module (kein Netzwerk-Yield), optional mit Timeout in einem späteren Wartungspass verfeinerbar.

---

## 5. Externe Blocker (`BLOCKED` — außerhalb dieser Linux-Sandbox)

| ID | Schwere | Ursache | Auswirkung | Lösung durch Owner |
|---|---|---|---|---|
| **MA-B01** (`BLK-01/02`) | `BLOCKED` (P0/P1) | Kein `RobloxStudioBeta`, keine GPU, `DISPLAY=UNSET`, Connector `unsupported` | Kein F5-Solo-Playtest, kein 2/4/8-Client-Local-Server, keine echten Studio-Screenshots | `releases/StealAndSurvive2027.rbxlx` auf Windows/macOS in Roblox Studio öffnen, F5 + `[F8] -> RUN AUTO-QA` + Local Server (2/4/8) ausführen |
| **MA-B02** (`BLK-07`) | `BLOCKED` (P2) | Keine `ROBLOX_API_KEY`/Owner-Auth & `apis.roblox.com` TLS-EOF | `0/180` Assets hochgeladen (`36` WAV, `20` PBR PNG, `124` GLB); Spiel nutzt prozedurale 3D-Modelle & läuft stumm bis Upload | `python3 scripts/roblox-open-cloud.py upload-assets --creator-user-id <ID>` + `apply-uploaded-assets.py` (oder Studio Asset Manager) |
| **MA-B03** (`BLK-03/04`) | `BLOCKED` (P1) | Unveröffentlichte Datei (`PlaceId = 0`), keine Live-Roblox-Cloud | Live-`DataStoreService` / `MemoryStoreService` / `MessagingService` nicht gegen echte Roblox-Server getestet | Privat in Studio veröffentlichen, Content Ratings ausfüllen, Save/Rejoin testen |
| **MA-B04** (`BLK-05/06/09`) | `BLOCKED` (P1/P2) | Kein Ziel-PC (Athlon 3000G / GT 1030), kein Smartphone/Gamepad, keine Owner-Freigabe | Keine echten Hardware-FPS, keine Closed Beta, keine Live-Monetarisierung (`21/21` IDs = `0`), kein Public Launch | Closed Beta (~10 Tester), optional Creator-Hub-IDs, explizite Owner-Freigabe |
