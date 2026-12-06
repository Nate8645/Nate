# GRAND WORLD: UNITED

A playable 3D open-world game that merges two GTA-inspired cities into **one connected world**:

- **West Coast** (Los Santos-inspired): downtown skyscrapers, suburbs, beaches, mountains, desert, airport, industrial districts.
- **Leonida / Vice City-inspired**: neon downtown, palm beaches, marina, swamp, airport, nightlife district.
- **Connected** by a drivable highway bridge, airports with flight pads (fast travel), and marinas for boats. Character, money, vehicles and properties persist across both worlds — it is one continuous map, not two levels.

## Run it

```bash
cd grand-world-united
npm install
npm start                 # game + static server on http://localhost:3000
```

Open http://localhost:3000, create a character, and play.

### Multiplayer (optional, real networking)

```bash
npm run multiplayer       # WebSocket relay on ws://localhost:8080
```

In-game: **Tab → Multiplayer → Connect**. Only real connected players appear — there are no fake players or bots. If the relay is not running, the game honestly runs in single-player "Offline" mode.

See [docs/MULTIPLAYER.md](docs/MULTIPLAYER.md) for exactly what does and does not work.

## Controls

| Key | Action |
|---|---|
| WASD / arrows | Move / drive |
| Mouse drag | Camera |
| Shift | Sprint |
| Space | Jump |
| F | Enter / exit vehicle |
| E | Interact (flight pad, dealership, hospital, property, gas, mission board) |
| Tab | Phone (jobs, garage, properties, bank, multiplayer, character) |
| M | World map |
| I | Inventory & stats |
| J | Mute / unmute sound |
| Esc | Pause menu |

## Implemented and tested

- **Two connected cities** on one map + drivable bridge with ramps + 2 airports (fast travel) + 2 marinas
- **Player**: third-person controller, swim, jump, customization (skin/shirt/pants/hair), character creator
- **10 vehicle types** (compact, sedan, sports, supercar, SUV, taxi, police, truck, yacht, helicopter): arcade physics, collision, damage, fuel, gas stations, dealership, garage delivery, **insurance** (premium/payout) and **repaint customization**
- **Traffic AI** on road loops including a cross-city bridge loop; **pedestrians** that wander, flee from fast vehicles and react to being run over; **police pursuit AI** with a 5-star wanted system, busted/wasted, fines and hospital bills
- **Missions**: delivery, taxi, street race, heist, cross-world run, daily challenge — markers, timers, rewards, XP, levels, reputation, mission stats
- **Real multiplayer co-op missions**: a cross-world job that only completes when real players are present in **both** cities (server-verified, see below)
- **Economy**: cash/bank, dealership, 6 buyable properties with passive income, XP/levels, reputation, vehicle insurance, respray
- **Environment**: day/night cycle, weather (clear/rain/fog), streetlights and neon at night, animated water, dynamic shadows that follow the player
- **Procedural audio** (WebAudio, no asset files): speed-linked engine, siren when wanted, rain noise, helicopter rotor, UI blips, mute toggle
- **GTA-style UI**: radial minimap, world map, health/armor bars, money/bank, wanted stars, speedometer, objective tracker, notifications, phone with 6 tabs, inventory, character manager
- **Persistence**: automatic local save every 10 s + on exit (localStorage). No account needed.
- **Performance**: distance culling for traffic, shared geometry, capped pixel ratio, 2048² shadow map that re-centres on the player

## What is NOT implemented (honest list)

| Missing | Why / what it needs |
|---|---|
| **Voice chat** | Requires WebRTC signaling + a TURN server (e.g. coturn). Protocol described in docs/MULTIPLAYER.md; not claimed as working. |
| **Cloud saves / accounts** | Saves are local to the browser (localStorage). A server DB + auth would be required. |
| **Server-authoritative physics** | The relay validates movement and rate-limits, but the simulation is client-side. |
| **AA/AAA art & models** | Everything is procedural low-poly geometry generated in code — optimised for running anywhere, not photorealism. |
| **Passenger seats** | Vehicles are driver-only; you cannot sit in another player's car yet. |
| **Dynamic world events, NPC conversations, weekly events, PvP arenas** | Not built. Random encounters are approximated by the wanted/police system. |
| **Buildbox** | This is a web project (ES modules + Three.js); it is not a Buildbox project. |

## Tests

```bash
npm run test        # 30 gameplay simulation tests (world, physics, AI, economy, persistence)
npm run test:boot   # boots the REAL main.js headlessly and plays 800+ frames
npm run check       # syntax check every source file
npm run mp-test     # 15 real WebSocket relay tests incl. co-op + anti-cheat
```

The multiplayer test needs the relay running (`npm run multiplayer`). All test suites currently pass.

## Project layout

```
grand-world-united/
├── index.html            # game shell + full GTA-style UI
├── src/
│   ├── main.js           # boot, game loop, input, interactions, UI wiring
│   ├── world.js          # procedural generation of both cities + geography
│   ├── player.js         # character mesh + third-person controller
│   ├── vehicles.js       # vehicle physics, traffic/police driving, fleet
│   ├── ai.js             # pedestrians + police/wanted system
│   ├── systems.js        # save, economy, missions, day/night, weather, HUD
│   ├── net.js            # WebSocket multiplayer client
│   └── audio.js          # procedural WebAudio sound
├── server/
│   ├── static.js         # zero-dependency static file server (port 3000)
│   └── server.js         # WebSocket relay: rooms, sync, chat, co-op, anti-cheat (8080)
├── test/                 # simulation, boot, and multiplayer tests
├── vendor/               # local three.js (no CDN dependency)
└── docs/
    ├── ARCHITECTURE.md
    ├── MULTIPLAYER.md
    └── PHASES.md
```
