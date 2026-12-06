# Multiplayer — what works, what doesn't

## Implemented **and tested** (see `npm run mp-test`)

- **Real WebSocket relay server** (`server/server.js`, Node + `ws`, port 8080) — 15 automated tests pass against it.
- **Sessions/rooms**: default `public` room + named rooms (treated as soft private codes), max 32 players each.
- **Player synchronisation**: position / heading / vehicle-state relayed at ~10 Hz per client; remote players rendered as real avatars.
- **Text chat**: room-scoped, relayed to all members.
- **Player list & roster events**: only actually-connected clients. No bots.
- **Crew invites**: relayed to the target player in the same room.
- **Cross-world co-op missions** (server-side shared state):
  - A player starts a co-op (`coop_start`) declaring their city (west/east).
  - Others join (`coop_join`); each participant reaches their own checkpoint (`coop_reach`).
  - The server completes the mission **only when every participant has reached it AND participants exist in both cities**. Otherwise it sends `coop_error` explaining that both cities are needed.
  - Participants who disconnect are removed and the shared state is re-broadcast.
- **Teleport-safe anti-cheat**:
  - Per-client rate limiting (30 msg/s).
  - Position sanity check (drops one packet on an impossible jump, re-anchors, so legitimate fast travel keeps syncing).
  - Burst-of-jumps throttle that **decays**, so an honest player using the flight pads repeatedly is never permanently silenced.
- **Graceful offline mode**: if the relay is unreachable, the game keeps playing single-player and says so.

### Run it

```bash
cd grand-world-united
npm install
npm run multiplayer   # terminal 1: relay on 8080
npm start             # terminal 2: game on 3000
```

In-game: **Tab → Multiplayer → Connect** (defaults to `ws://<host>:8080`). Open a second browser tab to see two real players sync.

## Not implemented (documented, never claimed)

| Feature | Status | What's needed |
|---|---|---|
| Voice chat | ❌ Not built | WebRTC signaling (can reuse the relay) + TURN/STUN (e.g. coturn) + client audio pipeline |
| Cloud saves / accounts | ❌ Local only | Auth + database (e.g. Postgres) + server-side save API |
| Server-authoritative physics | ❌ Relay + validation only | Authoritative simulation server with spatial partitioning |
| Friends list persistence | ❌ Not built | Account system + social-graph DB |
| Password-protected private sessions | ⚠️ Room name acts as a soft code | Real auth + room ACLs |
| Full anti-cheat | ⚠️ Rate-limit + teleport sanity + decay throttle | Server-authoritative state, signed messages, behaviour analytics |
| Passenger seats in other players' vehicles | ❌ Driver-only | Seat ownership + sync of occupant state |

## Protocol

**Client → server**
| Message | Payload |
|---|---|
| `join` | `{room, name, crew}` |
| `pos` | `{pos:{x,y,z}, heading, inVehicle}` |
| `chat` | `{text}` |
| `invite` | `{targetId}` |
| `crew` | `{crew}` |
| `coop_start` | `{world: 'west' \| 'east'}` |
| `coop_join` | `{world}` |
| `coop_reach` | `{}` |

**Server → client**
| Message | Payload |
|---|---|
| `welcome` | `{id, room, players[]}` |
| `pos` | `{id, name, crew, pos, heading, inVehicle}` |
| `chat` | `{id, name, text}` |
| `player_join` / `player_leave` | `{player}` / `{id, name}` |
| `invite` | `{fromId, fromName, room, crew}` |
| `crew` | `{id, crew}` |
| `coop_state` | `{active, missionId, participants[], reached[]}` |
| `coop_complete` | `{missionId, participants[]}` |
| `coop_error` | `{message}` |
| `error` | `{message}` |

## Scaling path (not implemented)

For MMO scale: authoritative simulation (tick-based, spatial partition), Postgres persistence, auth/JWT, TURN for voice, asset streaming, and sharded rooms. The message protocol above is deliberately small and stateless enough to survive that migration.
