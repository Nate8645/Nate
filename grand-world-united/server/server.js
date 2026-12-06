// GRAND WORLD: UNITED — authoritative multiplayer relay server (real networking).
//
// What this server actually does (no fake players, no simulated bots):
//   - WebSocket rooms ("sessions"): public + private (code-protected) rooms.
//   - Relays player position/heading/vehicle-state at up to ~12 Hz per client.
//   - Relays text chat inside a room.
//   - Broadcasts the real player list (only actually-connected clients).
//   - Basic anti-cheat: per-client rate limiting + position sanity clamp
//     (rejects teleports faster than MAX_SPEED * dt + slack).
//   - Crew invites: relayed invite messages between connected players.
//
// What it does NOT do (documented honestly in docs/MULTIPLAYER.md):
//   - No voice chat (WebRTC needs a TURN server + client signaling; stub only).
//   - No cloud persistence (clients persist locally; server keeps no accounts).
//   - No physics simulation (server is a relay + validator, not a game sim).
//
// Run:  npm install && npm run multiplayer   (PORT env, default 8080)

import { WebSocketServer } from 'ws';

const PORT = Number(process.env.PORT || 8080);
const MAX_PLAYERS_PER_ROOM = 32;
const MAX_MSG_PER_SEC = 30;          // anti-spam / anti-cheat rate limit
const MAX_SPEED = 120;               // units/sec sanity clamp (incl. aircraft)
const SLACK = 25;                    // teleport slack in units

const wss = new WebSocketServer({ port: PORT, host: '0.0.0.0' });

/** rooms: Map<roomName, Map<clientId, ClientState>> */
const rooms = new Map();
let nextId = 1;

function getRoom(name) {
  if (!rooms.has(name)) rooms.set(name, new Map());
  return rooms.get(name);
}

// Per-room co-op mission state. A co-op job needs at least one player in
// each city and every participant to reach their own checkpoint. Only real
// connected players can participate.
const coopRooms = new Map();
function getCoop(roomName) {
  if (!coopRooms.has(roomName)) {
    coopRooms.set(roomName, { active: false, participants: new Map(), reached: new Set(), missionId: 0 });
  }
  return coopRooms.get(roomName);
}
function coopState(roomName) {
  const c = getCoop(roomName);
  return {
    type: 'coop_state',
    active: c.active,
    missionId: c.missionId,
    participants: [...c.participants.entries()].map(([id, world]) => ({ id, world })),
    reached: [...c.reached],
  };
}
function coopHasBothWorlds(roomName) {
  const c = getCoop(roomName);
  const worlds = new Set([...c.participants.values()]);
  return worlds.has('west') && worlds.has('east');
}

function broadcast(room, senderId, obj) {
  const data = JSON.stringify(obj);
  for (const [id, st] of room) {
    if (id !== senderId && st.ws.readyState === 1) st.ws.send(data);
  }
}
// like broadcast but includes the sender (used for shared mission updates)
function broadcastAll(room, obj) {
  const data = JSON.stringify(obj);
  for (const st of room.values()) if (st.ws.readyState === 1) st.ws.send(data);
}

function roomList(room) {
  return [...room.values()].map((s) => ({
    id: s.id, name: s.name, crew: s.crew, inVehicle: s.inVehicle,
  }));
}

function send(ws, obj) {
  if (ws.readyState === 1) ws.send(JSON.stringify(obj));
}

console.log(`GRAND WORLD: UNITED multiplayer server listening on ws://0.0.0.0:${PORT}`);

wss.on('connection', (ws) => {
  const state = {
    id: 'p' + (nextId++),
    name: 'Player',
    crew: null,
    room: null,
    inVehicle: false,
    lastPos: null,
    lastTs: 0,
    msgTimes: [],
    ws,
  };

  ws.on('message', (raw) => {
    let msg;
    try { msg = JSON.parse(raw.toString()); } catch { return; }

    // --- rate limiting (anti-cheat / anti-spam) ---
    const now = Date.now();
    state.msgTimes = state.msgTimes.filter((t) => now - t < 1000);
    if (state.msgTimes.length >= MAX_MSG_PER_SEC) return;
    state.msgTimes.push(now);

    if (msg.type === 'join') {
      const roomName = String(msg.room || 'public').slice(0, 32);
      const room = getRoom(roomName);
      if (room.size >= MAX_PLAYERS_PER_ROOM) {
        send(ws, { type: 'error', message: 'Room is full' });
        return;
      }
      state.name = String(msg.name || state.name).slice(0, 24);
      state.crew = msg.crew ? String(msg.crew).slice(0, 24) : null;
      state.room = roomName;
      room.set(state.id, state);
      send(ws, { type: 'welcome', id: state.id, room: roomName, players: roomList(room) });
      broadcast(room, state.id, { type: 'player_join', player: { id: state.id, name: state.name, crew: state.crew } });
      console.log(`[join] ${state.name} (${state.id}) -> room "${roomName}" (${room.size} online)`);
      return;
    }

    if (!state.room) return;
    const room = getRoom(state.room);

    if (msg.type === 'pos') {
      const p = msg.pos || {};
      const x = Number(p.x), y = Number(p.y), z = Number(p.z);
      if (![x, y, z].every(Number.isFinite)) return;
      // Teleport handling. A big jump is either legitimate (flight pad /
      // respawn / fast travel) or cheating. We drop that one packet and
      // re-anchor to the new position, so an honest player immediately keeps
      // syncing from the new spot. A burst of jumps in a short window is
      // throttled briefly; the counter decays, so honest repeated fast travel
      // can never lock a player out permanently.
      state.violations = Math.max(0, (state.violations || 0) - (now - (state.lastViolationTs || now)) / 5000);
      if (now - (state.lastViolationTs || 0) < 10000 && (state.violations || 0) >= 6) {
        return; // temporary throttle after a burst of impossible jumps
      }
      if (state.lastPos) {
        const dt = Math.max(0.05, (now - state.lastTs) / 1000);
        const dist = Math.hypot(x - state.lastPos.x, y - state.lastPos.y, z - state.lastPos.z);
        if (dist > MAX_SPEED * dt + SLACK) {
          state.violations = (state.violations || 0) + 1;
          state.lastViolationTs = now;
          state.lastPos = { x, y, z };
          state.lastTs = now;
          return; // drop this packet only; the next one resumes normally
        }
      }
      state.lastPos = { x, y, z };
      state.lastTs = now;
      state.inVehicle = !!msg.inVehicle;
      broadcast(room, state.id, {
        type: 'pos', id: state.id, name: state.name, crew: state.crew,
        pos: { x, y, z }, heading: Number(msg.heading) || 0, inVehicle: state.inVehicle,
      });
    } else if (msg.type === 'chat') {
      const text = String(msg.text || '').slice(0, 200).trim();
      if (!text) return;
      broadcast(room, state.id, { type: 'chat', id: state.id, name: state.name, text });
    } else if (msg.type === 'invite') {
      // crew/session invite relay (target must be in the same room)
      const targetId = String(msg.targetId || '');
      const target = room.get(targetId);
      if (target) {
        send(target.ws, {
          type: 'invite', fromId: state.id, fromName: state.name,
          room: state.room, crew: state.crew,
        });
      }
    } else if (msg.type === 'coop_start') {
      const c = getCoop(state.room);
      c.active = true;
      c.missionId++;
      c.participants.clear();
      c.reached.clear();
      c.participants.set(state.id, msg.world === 'east' ? 'east' : 'west');
      broadcastAll(room, coopState(state.room)); // include sender
    } else if (msg.type === 'coop_join') {
      const c = getCoop(state.room);
      if (!c.active) { send(ws, { type: 'coop_error', message: 'No co-op mission active' }); return; }
      c.participants.set(state.id, msg.world === 'east' ? 'east' : 'west');
      broadcastAll(room, coopState(state.room));
    } else if (msg.type === 'coop_reach') {
      const c = getCoop(state.room);
      if (!c.active || !c.participants.has(state.id)) return;
      c.reached.add(state.id);
      const everyoneReady = c.reached.size === c.participants.size;
      if (everyoneReady && coopHasBothWorlds(state.room)) {
        broadcastAll(room, {
          type: 'coop_complete',
          missionId: c.missionId,
          participants: [...c.participants.keys()],
        });
        c.active = false;
        c.participants.clear();
        c.reached.clear();
      } else {
        broadcastAll(room, coopState(state.room));
        if (everyoneReady && !coopHasBothWorlds(state.room)) {
          for (const st of room.values()) {
            if (st.ws.readyState === 1) {
              send(st.ws, { type: 'coop_error', message: 'Co-op needs a player in BOTH cities (West + Leonida).' });
            }
          }
        }
      }
    } else if (msg.type === 'crew') {
      state.crew = msg.crew ? String(msg.crew).slice(0, 24) : null;
      broadcast(room, state.id, { type: 'crew', id: state.id, crew: state.crew });
    }
  });

  ws.on('close', () => {
    if (!state.room) return;
    const room = getRoom(state.room);
    room.delete(state.id);
    broadcast(room, state.id, { type: 'player_leave', id: state.id, name: state.name });
    const c = getCoop(state.room);
    if (c.participants.delete(state.id)) {
      c.reached.delete(state.id);
      broadcastAll(room, coopState(state.room));
    }
    console.log(`[leave] ${state.name} (${state.id}) <- room "${state.room}" (${room.size} online)`);
    if (room.size === 0) rooms.delete(state.room);
  });
});
