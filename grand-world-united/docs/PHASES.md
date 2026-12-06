# Development phases — status report

"Done" = implemented, wired into the game, and covered by automated tests. "Partial" = a playable subset of the full vision. "Missing" = documented honestly, not claimed.

| Phase | Scope | Status | Notes |
|---|---|---|---|
| **1. Playable foundation + first city** | ✅ Done | West Coast city (downtown, suburbs, beach, desert, mountains), character controller, camera, HUD, minimap, persistence |
| **2. Second city** | ✅ Done | Leonida / Vice City: neon downtown, palms, marina, swamp, second airport, nightlife district |
| **3. Connect both worlds** | ✅ Done | One continuous map, drivable bridge with ramps, 2 flight pads (fast travel), 2 marinas, shared character/economy — crossing the bridge is covered by a test |
| **4. Multiplayer** | ⚠️ Partial | Real relay: sessions, sync, chat, roster, invites, **server-verified cross-world co-op missions**, teleport-safe anti-cheat. **Voice chat and cloud accounts are not implemented** (see MULTIPLAYER.md) |
| **5. Vehicles + player systems** | ✅ Done | 10 types, physics, damage, fuel, dealership, garage delivery, insurance, respray, customization, bank, inventory, stats. Passenger seats missing |
| **6. Missions, NPCs, police AI** | ✅ Done | 6 mission types + co-op, traffic loops incl. cross-city, pedestrians with reactions, 5-star pursuit, busted/wasted, hospital/gas interactions |
| **7. Economy, businesses, properties** | ✅ Done | Jobs, dealership, 6 properties with passive income, XP/levels/reputation, bank deposit/withdraw, insurance economy |
| **8. Graphics, optimization, sound** | ⚠️ Partial | Day/night, weather, shadows, neon, distance culling, procedural WebAudio (engine, siren, rain, rotor, UI). **No AAA assets**, no licensed music, no cinematic camera director |
| **9. Stress testing / bug fixing** | ⚠️ Partial | 30 simulation + boot/soak (800+ frames) + 15 multiplayer tests pass; real-world multi-client play needs manual testing with 2+ browsers |
| **10. Final playable release** | ⚠️ Partial | Playable single-player game + optional real multiplayer. **Not a commercial MMO** — see the honest "not implemented" table in README.md |

## Spec checklist (§2–§11)

| Requirement | Status |
|---|---|
| Two huge connected worlds: city1 (downtown, skyscrapers, luxury, beach, mountains, desert, airport, highway, garages→garage UI, industrial, residential, nightlife) | ✅ (procedural approximations) |
| World 2: tropical metropolis, neon, palms, hotels→condos, shopping→properties, marina, swamp, islands→marina/coast, clubs→nightclub property, airport, bridges | ✅ |
| Connection: airports & flights, bridges & highways, boats & ferries→boats, player transport, shared servers, seamless transitions | ✅ (ferries not built; bridge + flights are) |
| Travel without losing character, money, inventory, progress | ✅ (one map + local save) |
| Persistent online world, multiple players, sync, vehicle systems, shared missions, interactions, voice chat, text chat, friends, invitations, crews, private/public sessions, properties, server persistence, anti-cheat | ⚠️ Everything except **voice chat**, **friends persistence**, **server-side cloud persistence** (documented) |
| Customizable character, clothing, hairstyles, apartment, bank, cash, vehicles, inventory, stats, reputation, skills, mission history | ✅ (skills ≈ XP/level; apartments ≈ purchasable properties) |
| Vehicle ecosystem incl. sports→yachts→helicopters/planes | ⚠️ Jets & commercial aircraft exist as **scenery** only, not flyable; helicopter is flyable |
| Realistic driving physics (arcade), damage, customization (paint), ownership, garages, dealerships, fuel, insurance, passengers, persistence | ⚠️ All except **passenger seats** |
| Legal jobs, robberies/heists, car business, nightclubs, property investment, criminal orgs→crews, crew missions→co-op, pursuits, reputation, economy, trading | ⚠️ Player-to-player **trading not built**; the rest is |
| Police patrols & pursuits, emergency→hospital, pedestrians, traffic, civilian reactions, dynamic events, NPC conversation, day/night, weather | ⚠️ Dynamic world events + NPC dialogue **not built** |
| Story/co-op missions, MP heists, races, street races, PvP, world events, random encounters, daily challenges, weekly events, cross-world missions | ⚠️ Co-op heist = co-op mission (not instanced robbery), PvP arenas + weekly events **not built** |
| High-quality environments, lighting, shadows, water, weather, day/night, vehicle models, character animation, sound, cinematic camera | ⚠️ Procedural art, textured buildings, animated water, walking/driving animation, procedural audio; **no cinematic camera director**, no HD assets |
| Interactive minimap, full map, HUD, health/armor, money, speedometer, notifications, player list, inventory, smartphone, navigation, online menu, character management | ✅ |
| Modular expandable project, 10 phased priorities | ✅ |

## Known limitations / next steps

1. **Voice chat** — needs TURN infrastructure; protocol is documented, not implemented.
2. **Cloud saves** — local only by design (no backend).
3. **Passengers** — vehicles are single-occupant.
4. **Planes** — airport jets are scenery; only helicopters fly.
5. **Trading** — no player-to-player item/money transfer.
6. **NPC dialogue & world events** — absent.
7. **Art** — all procedural; real asset pipeline would be the next big step.
8. **Scale test** — the relay was tested with 2 clients; 32-player behaviour is designed for but not load-tested.
