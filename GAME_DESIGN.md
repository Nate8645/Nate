# GAME_DESIGN.md — STEAL & SURVIVE 2027

> **Stand `v1.0.0-rc2` (Viral Gameplay 2.0):** **10-Sekunden-Start-Hook** (`Golden glow_fin` direkt am Base-Tor) + interaktives **5-Schritt-Tutorial** (mit freiwilligem **SKIP**), **20 originale Kreaturen** across 8 Raritäten (inkl. **3 Secrets**: `rift_paradox`, `astral_leviathan`, `chrono_seraph`), **6 Mutationen** (`Normal` 1× bis `Voidtouched` 6× mit `CodexMutations`-Erstbonus), **8 Animationsstile**, freiwillige **Daily Challenges** (0 Streak-Strafen), **5 Playtime-Gifts** (`2m–35m`), **4 Co-op Server Missions** (`2×` Hype Surge für 30 s), **Gratis-Freundesbonus** (`+10 %/Freund`, max. `+40 %`, 0 Kaufzwang), **4 Jahreszeiten** (`winter_frost` Dez–Feb) & **Prestige 2.0** (7 Titel, `40 + (p-1)×15 💎`).

## 1. High-Concept Pitch
**STEAL & SURVIVE 2027** kombiniert den extrem erfolgreichen **Collect-Raid-Defend-Loop** der 2025/2026-Roblox-Spitzenreiter mit **kooperativen Survival-Events** — verpackt in eine zeitlose, leuchtend futuristische 2027-Ästhetik **ohne** frustrierenden permanenten Fortschrittsverlust und **ohne** Pay-to-Win.

## 2. Der erste 30-Sekunden-Einstieg (Zero-Friction Onboarding)
- **Sekunde 0–3:** Spieler spawnt in seiner eigenen neonbeleuchteten Basis (2-Minuten-Newcomer-Schutzschild aktiv). Ein Starter-**Voltpup** steht bereits auf Sockel #1 und produziert sichtbar Energie.
- **Sekunde 4–12:** Leuchtender Neon-Speedway führt den Blick direkt zur riesigen **Nexus Rift Zone** mit Himmel-Beacon. Onboarding-Pille: *"Follow your glowing neon road into the Central Nexus Rift & grab a creature!"*
- **Sekunde 13–22:** Spieler drückt `E` / Touch-Prompt auf eine wilde Kreatur → sie schwebt funkelnd hinter ihm; ein **leuchtender grün-goldener 3D-Lichtstrahl (Guide Beam)** zeigt sofort den Weg heim.
- **Sekunde 23–30:** Auto-Deposit beim Betreten des Home Drop-Pads → Kreatur landet auf Sockel #2, **NEW CODEX ENTRY! +Shards**, Einkommen steigt, Vault einsammeln → erstes Basis-Upgrade!

## 3. Kern-Gameplay-Schleife
1. **Sammeln:** Kreaturen im Nexus & 4 Biomen (*Solar Spire, Cryo Vault, Verdant Dome, Void Caldera*) einsammeln und heimtragen.
2. **Verdienen & Ausbauen:** Passive Energie im Vault sammeln → 6 Upgrade-Tracks (Sockel 4→12, Vault, Schutzschild, Laser-Tor, Hyper-Stride-Speed, Etagen 1→3).
3. **Fusionieren:** 3 identische entsperrte Kreaturen + Shards → **100 % garantierte Evolution** (`Mk.I → Mk.II → Mk.III`), höchste Variante bleibt erhalten!
4. **Überfallen & Verteidigen (Fair Heist):**
   - Gegnerisches Laser-Tor knacken (Alarm für Besitzer!).
   - Entweder **Vault-Core** (max. 22 % *ungesammelter* Energie) oder **Holo-Echo** einer *entsperrten* Kreatur schnappen (Bounty-Auszahlung — **Original bleibt unversehrt!**).
   - Ohne Teleport heim sprinten! Besitzer kann mit `B` heimkehren, Dieb abfangen → 100 % Loot zurück + **+50 % Defender Bounty + 3 Shards**!
5. **Überleben & Zusammenarbeiten:** Alle ~2.5–3.5 Minuten startet ein virales Server-Event, das Rivalen oft zu Verbündeten macht (*Meteor Shower, Ion Storm, Golden Surge, Giant Titan Parade, Astral Secret Portal, Co-op Void Titan Boss*).
6. **Prestige:** Ab 25.000 Energie aufsteigen → dauerhaft **+50 % Einkommen/Prestige**, Prestige-Krone auf dem Dach, +40 Shards; **Codex, Trophäen, Cosmetics, Shards & gesperrte Kreaturen bleiben 100 % erhalten!**

## 4. Alle 15 Launch-Kreaturen (8 Seltenheitsstufen)

| # | Name (Mk.I / II / III) | Seltenheit | Chance | Biom | Basis/s | Fähigkeit | Animation |
|---:|---|---|---:|---|---:|---|---|
| 1 | Voltpup / Arcfox / Stormfang | Common | 44.0 % (÷3) | Nexus | 4 | +3 % WalkSpeed | `bounce` |
| 2 | Mosshopper / Fernstride / Canopyrex | Common | 44.0 % (÷3) | VerdantDome | 5 | +2 % Total Income | `bounce` |
| 3 | Pebblecore / Quartzling / Monolithon | Common | 44.0 % (÷3) | SolarSpire | 5 | +3 % Vault Cap | `hover` |
| 4 | Glowfin / Aetherkoi / Tideprism | Uncommon | 26.0 % (÷3) | CryoVault | 10 | +8 % Shard Magnet | `slither` |
| 5 | Sparkowl / Prismhoot / Astralbeak | Uncommon | 26.0 % (÷3) | Nexus | 11 | +5 % Gate Breach Time | `flap` |
| 6 | Frostmite / Glacioclaw / Cryotitan | Uncommon | 26.0 % (÷3) | CryoVault | 12 | -4 % Shield Cooldown | `bounce` |
| 7 | Amberlynx / Sunstalker / Heliopard | Rare | 15.0 % (÷3) | SolarSpire | 24 | +6 % WalkSpeed | `bounce` |
| 8 | Vinedrake / Florawyrm / Sylvanlord | Rare | 15.0 % (÷3) | VerdantDome | 26 | +5 % Total Income | `flap` |
| 9 | Prismjelly / Lucidusa / Aurorabell | Rare | 15.0 % (÷3) | CryoVault | 25 | +10 % Disaster Shards | `pulse` |
| 10 | Magmashell / Calderadon / Pyrobastion | Epic | 8.2 % (÷2) | SolarSpire | 58 | +12 % Vault Cap | `pulse` |
| 11 | Chronomoth / Tempawing / Aeonflutter | Epic | 8.2 % (÷2) | VoidCaldera | 62 | -8 % Shield Cooldown | `flap` |
| 12 | Aegislion / Bastionmane / Sovereign Aegis | Legendary | 4.0 % | SolarSpire | 140 | +18 % Gate Lock | `hover` |
| 13 | Nebulacoil / Quasarwyrm / Galaxor | Mythic | 1.8 % | VoidCaldera | 340 | +25 % Boss Damage | `orbit` |
| 14 | Solaris Prime / Helios Ascendant / Dawn Eternal | Divine | 0.75 % | Nexus | 820 | +20 % Total Income | `flap` |
| 15 | Paradox Echo / Horizon Shift / Omega Rift | **SECRET** | 0.25 % | AstralSecret | 2,100 | +35 % Total Income | `orbit` |

**Varianten (kostenlose World-Spawns):** `Normal` (1.0×), `Giant` (2.0×, 5 %), `Golden` (2.5×, 6 %, **24 % während Golden Surge!**), `Radiant` (4.0×, 1.5 %).  
**Erweiterbarkeit:** `Creatures.RegisterCreature(def)` validiert und registriert neue Kreaturenpacks modular (automatisiert bis 100 Kreaturen getestet).

## 5. Virale Server-Events & Easter Eggs
- **Meteor Shower (42s):** Rote Boden-Warnringe → Einschlag mit spaßigem Knockback (kein frustrierender Sofort-Tod) → fallende *Starlight Shards*.
- **Ion Overcharge Storm (38s):** Schutzschilde schützen + **2X Vault-Produktion**!
- **Golden Rift Surge (50s):** **4X Golden-Spawn-Chance** + 2 Sofort-Spawns im Nexus.
- **Giant Titan Parade (45s):** Ein **3×-großer goldener Solaris Prime** kreist durch den Nexus und hinterlässt einsammelbare Shard-Spuren (perfekt für TikTok/Shorts!).
- **Astral Portal Opened (55s):** Leuchtender Vortex teleportiert Spieler auf die **Astral Secret Sky Island** (`Y=175`) mit **14× erhöhter Secret-Chance**!
- **Co-op Void Titan Boss (75s):** Riesiger Boss über dem Nexus + 4 Lade-Prismen + HUD-Beam-Button. Alle Mitwirkenden erhalten fette Shards, Energie & die `boss_slayer`-Trophäe!
- **3 Versteckte Easter Eggs:** *Sun-Forged Relic* (SolarSpire), *Frozen Echo* (CryoVault), *Glitch Monolith* (VoidCaldera) → 65 Shards + `egg_hunter`-Trophäe.

## 6. Basis-System & Anti-Griefing
- 8 symmetrische Plots, 3 ausbaubare Etagen (Sockel 5–8 ab Etage 2, Sockel 9–12 ab Etage 3).
- 5 Themes (*Neon Cyber, Verdant Bio-Lab, Cryo Prism, Solar Sovereign [VIP], Void Singularity*).
- 4 Hof-Dekorationen (*Holo Crystal Tree, Plasma Fountain, Starlight Archway, Sovereign Obelisk [VIP]*).
- 7 Trophäen sichtbar auf dem Trophäen-Regal.
- Besucher-Klingel (abschaltbar in Settings).
- **Anti-Spawn-Camp / Anti-Bullying:** 120s Start-Immunität, 90s Post-Raid-Immunität, 120s Cooldown je Angreifer→Opfer-Paar, Auto-Lock ab Legendary & nach jeder Fusion.
