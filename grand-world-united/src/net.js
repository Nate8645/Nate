// GRAND WORLD: UNITED — multiplayer client (real WebSocket networking).
// Connects to server/server.js. Only REAL connected players are shown —
// there are no fake/bot players. If the server is unreachable the game
// runs in honest single-player "Offline" mode.

export class MultiplayerClient {
  constructor(onStatus, onChat, onPlayers, onCoop) {
    this.onStatus = onStatus;
    this.onChat = onChat;
    this.onPlayers = onPlayers;
    this.onCoop = onCoop || (() => {});
    this.coop = null; // latest coop_state from server
    this.respawn = false;
    this.ws = null;
    this.connected = false;
    this.myId = null;
    this.room = 'public';
    this.players = new Map(); // id -> {name, crew, pos, heading, inVehicle}
    this.sendTimer = 0;
  }

  connect(url, room, name, crew) {
    this.disconnect();
    this.room = room || 'public';
    try {
      this.ws = new WebSocket(url);
    } catch (e) {
      this.onStatus('offline', 'Invalid server URL');
      return;
    }
    this.ws.onopen = () => {
      this.ws.send(JSON.stringify({ type: 'join', room: this.room, name, crew }));
    };
    this.ws.onmessage = (ev) => {
      let msg;
      try { msg = JSON.parse(ev.data); } catch { return; }
      if (msg.type === 'welcome') {
        this.connected = true;
        this.myId = msg.id;
        this.players.clear();
        for (const p of msg.players || []) {
          if (p.id !== this.myId) this.players.set(p.id, { ...p, pos: null, heading: 0 });
        }
        this.onStatus('online', `Connected to room "${this.room}" as ${name}`);
        this.onPlayers(this.playerList());
      } else if (msg.type === 'pos') {
        const p = this.players.get(msg.id);
        if (p) { p.pos = msg.pos; p.heading = msg.heading; p.inVehicle = msg.inVehicle; p.name = msg.name; }
        else {
          this.players.set(msg.id, { id: msg.id, name: msg.name, crew: msg.crew, pos: msg.pos, heading: msg.heading, inVehicle: msg.inVehicle });
          this.onPlayers(this.playerList()); // only re-render list when the roster changes
        }
      } else if (msg.type === 'chat') {
        this.onChat(msg.name, msg.text);
      } else if (msg.type === 'player_join') {
        this.players.set(msg.player.id, { ...msg.player, pos: null, heading: 0 });
        this.onPlayers(this.playerList());
        this.onChat('System', `${msg.player.name} joined the session`);
      } else if (msg.type === 'player_leave') {
        this.players.delete(msg.id);
        this.onPlayers(this.playerList());
        this.onChat('System', `${msg.name} left the session`);
      } else if (msg.type === 'coop_state') {
        this.coop = msg;
        this.onCoop({ kind: 'state', state: msg });
      } else if (msg.type === 'coop_complete') {
        this.coop = null;
        this.onCoop({ kind: 'complete', missionId: msg.missionId, participants: msg.participants });
      } else if (msg.type === 'coop_error') {
        this.onCoop({ kind: 'error', message: msg.message });
      } else if (msg.type === 'invite') {
        this.onChat('System', `${msg.fromName} invited you to crew/session "${msg.room}"`);
      } else if (msg.type === 'error') {
        this.onStatus('offline', msg.message);
      }
    };
    this.ws.onerror = () => this.onStatus('offline', 'Server unreachable — single-player mode');
    this.ws.onclose = () => {
      if (this.connected) this.onStatus('offline', 'Disconnected — single-player mode');
      this.connected = false;
      this.players.clear();
      this.onPlayers([]);
    };
  }

  disconnect() {
    if (this.ws) { try { this.ws.close(); } catch { /* noop */ } this.ws = null; }
    this.connected = false;
  }

  // Called every frame; throttles position sends to ~10 Hz.
  update(dt, pos, heading, inVehicle) {
    if (!this.connected || !this.ws || this.ws.readyState !== 1) return;
    this.sendTimer += dt;
    if (this.sendTimer < 0.1) return;
    this.sendTimer = 0;
    this.ws.send(JSON.stringify({
      type: 'pos',
      pos: { x: +pos.x.toFixed(2), y: +pos.y.toFixed(2), z: +pos.z.toFixed(2) },
      heading: +heading.toFixed(3),
      inVehicle: !!inVehicle,
    }));
  }

  sendChat(text) {
    if (this.connected && this.ws?.readyState === 1) {
      this.ws.send(JSON.stringify({ type: 'chat', text }));
    }
  }

  coopStart(world) {
    if (this.connected && this.ws?.readyState === 1) {
      this.ws.send(JSON.stringify({ type: 'coop_start', world }));
    }
  }
  coopJoin(world) {
    if (this.connected && this.ws?.readyState === 1) {
      this.ws.send(JSON.stringify({ type: 'coop_join', world }));
    }
  }
  coopReach() {
    if (this.connected && this.ws?.readyState === 1) {
      this.ws.send(JSON.stringify({ type: 'coop_reach' }));
    }
  }

  invite(targetId) {
    if (this.connected && this.ws?.readyState === 1) {
      this.ws.send(JSON.stringify({ type: 'invite', targetId }));
    }
  }

  playerList() {
    return [...this.players.values()].map((p) => ({ id: p.id, name: p.name, crew: p.crew }));
  }
}
