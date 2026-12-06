# Architecture

## Stack

- **Client**: vanilla ES modules + Three.js (CDN import map), no build step. Runs in any modern browser.
- **Static server**: `server/static.js` (Node, zero dependencies) serves the game on port 3000.
- **Multiplayer server**: `server/server.js` (Node + `ws`) — WebSocket relay with rooms, chat, and validation.
- **Persistence**: `localStorage` (key `gwu_save_v1`). No backend database.

## Module map

| File | Responsibility |
|---|---|
| `src/main.js` | Boot, game loop, input, panels, interactions, busted/wasted, autosave |
| `src/world.js` | Procedural generation of both cities, bridge, airports, marinas, roads, colliders, zones, ground-height queries |
| `src/player.js` | Character mesh + appearance, third-person controller, camera |
| `src/vehicles.js` | Vehicle class (10 types), arcade driving physics, traffic/police AI driving, fleet management |
| `src/ai.js` | Pedestrian NPCs (wander/flee/react), police manager (wanted stars, pursuit, bust) |
| `src/systems.js` | Save system, economy (bank, dealership, properties, XP), mission manager, day/night + weather, HUD/minimap/world-map |
| `src/net.js` | WebSocket client: rooms, position sync, chat, roster, invites, co-op state |
| `src/audio.js` | Procedural WebAudio: engine, siren, rain, rotor, UI blips, mute |
| `server/server.js` | Relay + validator: rooms, sync, chat, roster, invites, cross-world co-op missions, anti-cheat |
| `test/` | Simulation tests, headless boot test, real multiplayer protocol tests |
| `server/static.js` | Static file server |

## World layout (one continuous map, units ≈ meters)

- West Coast city centered at x=-600; Leonida at x=+600. Road grid every 120 units.
- Water channel |x|<130 crossed by an elevated bridge at z=0: deck y=6 for |x|≤150, ramps down to ground over 150<|x|≤240.
- Land |x|≤1000, beach 1000–1080, ocean beyond. Desert south-west, swamp south-east, mountains north-west.
- Airports at (±700, 800) with flight pads; marina piers in the channel at z≈620.
- Buildings are placed with a reservation + road-occupancy check so they never sit on a street or spawn zone.
- `world.safeSpawn(x,z)` and `world.isBlocked(x,z)` guarantee playable spawns (used by player, traffic, police, pedestrians).
- `world.getGroundHeight(x,z)` abstracts bridge/water/land so player, vehicles, and AI share one rule set.

## Key design decisions

- **One map, not two scenes**: traveling between worlds never unloads state — character, money, inventory, and progress are inherently preserved.
- **Procedural everything**: no external assets → instant load, no licensing issues, works offline except the Three.js CDN.
- **Arcade physics**: simple, stable, fun; collision is circle-vs-AABB push-out against a collider list.
- **Shadow follows player**: directional shadow camera re-centers on the player for crisp shadows without a giant shadow map.
- **Honest multiplayer**: the client only ever renders players that actually connected to the relay server. No simulated players anywhere.
- **Server-verified co-op**: cross-world mission completion is decided by the relay, which requires participants in both cities — it cannot be faked locally.
- **Procedural audio**: WebAudio oscillators + noise, so there are no binary sound assets and no licensing issues.
- **Distance culling**: traffic and parked cars beyond ~320 m skip physics and rendering.

## Testing

| Command | What it proves |
|---|---|
| `npm run check` | every source file parses |
| `npm run test` | 30 gameplay assertions against the real modules (world geography, spawn safety, driving, boats, AI, police, economy, insurance, missions, persistence) |
| `npm run test:boot` | imports the **real** `src/main.js` with a DOM stub, plays 800+ frames with simulated input, opens panels, runs all mission types |
| `npm run mp-test` | 15 assertions against the real relay over real WebSockets (sync, chat, roster, invites, teleport regression, rate limiting, co-op, leave) |

## Scaling path (not implemented)

For a production MMO-scale game: replace the relay with an authoritative simulation server (Node + spatial partitioning), add a database (Postgres) + auth, TURN for voice, and asset streaming. The message protocol is deliberately small and stateless enough to survive that migration.
