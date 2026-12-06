// GRAND WORLD: UNITED — game systems: persistence, economy, missions,
// day/night + weather, HUD/minimap/phone UI wiring.
// All persistence is local (localStorage). Cloud saves are NOT implemented
// (see docs/MULTIPLAYER.md) — the game never claims otherwise.

import * as THREE from 'three';
import { VEHICLE_TYPES } from './vehicles.js';

const SAVE_KEY = 'gwu_save_v1';

// ---------------------------------------------------------------- persistence
export class SaveSystem {
  static load() {
    try {
      const raw = localStorage.getItem(SAVE_KEY);
      return raw ? JSON.parse(raw) : null;
    } catch { return null; }
  }
  static save(data) {
    try { localStorage.setItem(SAVE_KEY, JSON.stringify(data)); } catch { /* storage full/blocked */ }
  }
  static wipe() { try { localStorage.removeItem(SAVE_KEY); } catch { /* noop */ } }
}

export function defaultSave() {
  return {
    version: 1,
    playerName: 'Player',
    appearance: null, // filled by creator
    cash: 500,
    bank: 0,
    reputation: 0,
    level: 1,
    xp: 0,
    ownedVehicles: [],   // [{type, color}]
    properties: [],      // [propertyName]
    stats: { missions: 0, earned: 0, busted: 0, wasted: 0, distance: 0 },
    pos: { x: -520, z: 180 },
    timeOfDay: 10,
  };
}

// ---------------------------------------------------------------- economy
export class Economy {
  constructor(save) {
    this.save = save;
    this.incomeTimer = 0;
  }
  addCash(n) {
    this.save.cash += n;
    if (n > 0) this.save.stats.earned += n;
  }
  addXP(n) {
    this.save.xp += n;
    const need = this.save.level * 100;
    if (this.save.xp >= need) {
      this.save.xp -= need;
      this.save.level++;
      return true; // leveled up
    }
    return false;
  }
  deposit(n) { const a = Math.min(n, this.save.cash); this.save.cash -= a; this.save.bank += a; return a; }
  withdraw(n) { const a = Math.min(n, this.save.bank); this.save.bank -= a; this.save.cash += a; return a; }
  buyVehicle(type, color) {
    const spec = VEHICLE_TYPES[type];
    if (!spec || this.save.cash < spec.price) return false;
    this.save.cash -= spec.price;
    this.save.ownedVehicles.push({ type, color });
    return true;
  }
  // ---- vehicle insurance: pays a fraction of the value back if destroyed ----
  insurancePremium(type) {
    const spec = VEHICLE_TYPES[type];
    return spec ? Math.round(spec.price * 0.1) : 0;
  }
  buyInsurance(index) {
    const ov = this.save.ownedVehicles[index];
    if (!ov) return { ok: false, message: 'No such vehicle' };
    const premium = this.insurancePremium(ov.type);
    if (this.save.cash < premium) return { ok: false, message: 'Not enough cash' };
    this.save.cash -= premium;
    ov.insured = true;
    return { ok: true, premium };
  }
  claimInsurance(index) {
    const ov = this.save.ownedVehicles[index];
    if (!ov) return 0;
    const spec = VEHICLE_TYPES[ov.type];
    if (!ov.insured || !spec) return 0;
    const payout = Math.round(spec.price * 0.7);
    this.save.cash += payout;
    ov.insured = false; // one claim per policy
    return payout;
  }
  // ---- respray an owned vehicle (cosmetic customization) ----
  resprayOwned(index, color) {
    const ov = this.save.ownedVehicles[index];
    if (!ov) return false;
    const cost = 500;
    if (this.save.cash < cost) return false;
    this.save.cash -= cost;
    ov.color = color;
    return true;
  }

  buyProperty(prop) {
    if (this.save.cash < prop.price || this.save.properties.includes(prop.name)) return false;
    this.save.cash -= prop.price;
    this.save.properties.push(prop.name);
    return true;
  }
  // passive income from properties/businesses (called every frame with dt)
  update(dt, world, notify) {
    this.incomeTimer += dt;
    if (this.incomeTimer >= 30) {
      this.incomeTimer = 0;
      let total = 0;
      for (const name of this.save.properties) {
        const p = world.zones.properties.find((x) => x.name === name);
        if (p) total += p.income;
      }
      if (total > 0) {
        this.addCash(total);
        if (notify) notify(`Property income +$${total}`, 'money');
      }
    }
  }
}

// ---------------------------------------------------------------- missions
export class MissionManager {
  constructor(scene, world, fleet, player, economy, police, notify) {
    this.scene = scene;
    this.world = world;
    this.fleet = fleet;
    this.player = player;
    this.economy = economy;
    this.police = police;
    this.notify = notify;
    this.current = null; // {type, stage, target, reward, timer, marker}
    this.marker = null;
    this.dailyDone = false;
  }

  _setMarker(x, z, color = 0xf39c12) {
    this._clearMarker();
    const g = new THREE.Group();
    const cyl = new THREE.Mesh(
      new THREE.CylinderGeometry(4, 4, 30, 20, 1, true),
      new THREE.MeshBasicMaterial({ color, transparent: true, opacity: 0.35, side: THREE.DoubleSide, depthWrite: false }),
    );
    cyl.position.y = 15;
    const ring = new THREE.Mesh(
      new THREE.RingGeometry(3, 4.2, 24),
      new THREE.MeshBasicMaterial({ color, transparent: true, opacity: 0.9, side: THREE.DoubleSide }),
    );
    ring.rotation.x = -Math.PI / 2;
    ring.position.y = 0.3;
    g.add(cyl, ring);
    g.position.set(x, this.world.getGroundHeight(x, z), z);
    this.scene.add(g);
    this.marker = g;
  }
  _clearMarker() {
    if (this.marker) { this.scene.remove(this.marker); this.marker = null; }
  }

  _randPoint(cityCx) {
    // choose a point in the city that is on land and not inside a building
    for (let i = 0; i < 40; i++) {
      const x = cityCx + (Math.random() - 0.5) * 500;
      const z = (Math.random() - 0.5) * 500;
      if (!this.world.inWater(x, z) && !this.world.isBlocked(x, z, 1)) return { x, z };
    }
    return { x: cityCx, z: 0 };
  }

  startMission(type) {
    if (this.current) return false;
    const west = this.player.pos.x < 0;
    const cx = west ? -600 : 600;
    const otherCx = west ? 600 : -600;

    if (type === 'delivery') {
      const from = this._randPoint(cx), to = this._randPoint(cx);
      this.current = { type, stage: 0, reward: 800 + Math.floor(Math.random() * 700), timer: 90, from, to, label: 'Delivery' };
      this._setMarker(from.x, from.z, 0x2ecc71);
    } else if (type === 'taxi') {
      const from = this._randPoint(cx), to = this._randPoint(cx);
      this.current = { type, stage: 0, reward: 600 + Math.floor(Math.random() * 600), timer: 120, from, to, label: 'Taxi fare' };
      this._setMarker(from.x, from.z, 0xf1c40f);
    } else if (type === 'race') {
      const pts = [];
      for (let i = 0; i < 5; i++) pts.push(this._randPoint(cx));
      this.current = { type, stage: 0, reward: 1500, timer: 150, points: pts, label: 'Street race' };
      this._setMarker(pts[0].x, pts[0].z, 0xe74c3c);
    } else if (type === 'heist') {
      const from = this._randPoint(cx), to = this._randPoint(cx);
      this.current = { type, stage: 0, reward: 4000, timer: 180, from, to, label: 'Heist: steal & deliver' };
      this._setMarker(from.x, from.z, 0x9b59b6);
    } else if (type === 'crossworld') {
      const from = { x: this.player.pos.x, z: this.player.pos.z };
      const to = this._randPoint(otherCx);
      this.current = { type, stage: 0, reward: 2500, timer: 240, from, to, label: 'Cross-world run' };
      this._setMarker(to.x, to.z, 0x00e5ff);
    } else if (type === 'coop') {
      // Cross-world CO-OP: each player must reach their own checkpoint in
      // their city. The server only completes it when participants exist in
      // BOTH cities — so this genuinely requires another real player.
      const west = this.player.pos.x < 0;
      const to = this._randPoint(west ? -600 : 600);
      this.current = { type, stage: 0, reward: 5000, timer: 300, to, west, label: 'Cross-World Co-op (needs a partner)' };
      this._setMarker(to.x, to.z, 0x00e5ff);
    } else if (type === 'daily') {
      const to = this._randPoint(cx);
      this.current = { type, stage: 0, reward: 1000, timer: 120, to, label: 'Daily challenge: reach the marker' };
      this._setMarker(to.x, to.z, 0x1abc9c);
    } else return false;

    this.notify(`Mission started: ${this.current.label} — follow the marker`, 'mission');
    return true;
  }

  cancel() {
    this.current = null;
    this._clearMarker();
  }

  // Called when the server confirms the shared co-op mission succeeded.
  completeCoop() {
    if (!this.current || this.current.type !== 'coop') return;
    this._complete();
    this.economy.addCash(1000); // teamwork bonus
    this.notify('Co-op complete! Teamwork bonus +$1000', 'money');
  }

  _complete() {
    const m = this.current;
    this.economy.addCash(m.reward);
    const leveled = this.economy.addXP(40);
    this.economy.save.stats.missions++;
    this.economy.save.reputation += m.type === 'heist' ? 5 : 2;
    if (leveled) this.notify(`Level up! Now level ${this.economy.save.level}`, 'money');
    this.notify(`Mission complete! +$${m.reward} (+40 XP)`, 'money');
    this.current = null;
    this._clearMarker();
  }

  update(dt) {
    const m = this.current;
    if (!m) return;
    m.timer -= dt;
    if (m.timer <= 0) {
      this.notify(`Mission failed: ${m.label} (time out)`, 'error');
      this.cancel();
      return;
    }
    const p = this.player.pos;
    const distTo = (pt) => Math.hypot(p.x - pt.x, p.z - pt.z);

    if (m.type === 'delivery' || m.type === 'taxi') {
      if (m.stage === 0 && distTo(m.from) < 10) {
        m.stage = 1;
        this._setMarker(m.to.x, m.to.z, 0x2ecc71);
        this.notify('Pickup done — head to the drop-off', 'mission');
      } else if (m.stage === 1 && distTo(m.to) < 10) this._complete();
    } else if (m.type === 'race') {
      const pt = m.points[m.stage];
      if (distTo(pt) < 12) {
        m.stage++;
        if (m.stage >= m.points.length) this._complete();
        else {
          this._setMarker(m.points[m.stage].x, m.points[m.stage].z, 0xe74c3c);
          this.notify(`Checkpoint ${m.stage}/${m.points.length}`, 'mission');
        }
      }
    } else if (m.type === 'heist') {
      if (m.stage === 0 && distTo(m.from) < 10) {
        m.stage = 1;
        this.police.addWanted(2, 'heist');
        this._setMarker(m.to.x, m.to.z, 0x9b59b6);
        this.notify('Vehicle stolen! Lose the heat and deliver it', 'mission');
      } else if (m.stage === 1 && distTo(m.to) < 10) this._complete();
    } else if (m.type === 'crossworld') {
      if (distTo(m.to) < 14) this._complete();
    } else if (m.type === 'coop') {
      // reaching the checkpoint signals the server; completion (and reward)
      // arrives from the server only when everyone + both cities are ready
      if (!m.signaled && distTo(m.to) < 14) {
        m.signaled = true;
        this.onCoopReach?.();
        this.notify('Checkpoint reached — waiting for your cross-world partner…', 'mission');
      }
    } else if (m.type === 'daily') {
      if (distTo(m.to) < 10) { this.dailyDone = true; this._complete(); }
    }
  }

  objectiveText() {
    const m = this.current;
    if (!m) return '';
    const p = this.player.pos;
    let pt;
    if (m.type === 'race') pt = m.points[m.stage];
    else if (m.type === 'crossworld' || m.type === 'daily' || m.type === 'coop') pt = m.to;
    else pt = m.stage === 0 ? m.from : m.to;
    if (!pt) return '';
    const d = Math.round(Math.hypot(p.x - pt.x, p.z - pt.z));
    return `${m.label} — ${d}m — ${Math.ceil(m.timer)}s`;
  }
}

// ---------------------------------------------------------------- day/night + weather
export class Environment {
  constructor(scene, sun, hemi, world) {
    this.scene = scene;
    this.sun = sun;
    this.hemi = hemi;
    this.world = world;
    this.time = 10; // hours 0..24
    this.weather = 'clear'; // clear | rain | fog
    this.weatherTimer = 120;
    this.rain = null;
    this._makeRain();
  }
  _makeRain() {
    const geo = new THREE.BufferGeometry();
    const N = 1500;
    const pos = new Float32Array(N * 3);
    for (let i = 0; i < N; i++) {
      pos[i * 3] = (Math.random() - 0.5) * 120;
      pos[i * 3 + 1] = Math.random() * 60;
      pos[i * 3 + 2] = (Math.random() - 0.5) * 120;
    }
    geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
    this.rain = new THREE.Points(geo, new THREE.PointsMaterial({ color: 0x9db8d8, size: 0.35, transparent: true, opacity: 0.7 }));
    this.rain.visible = false;
    this.scene.add(this.rain);
  }
  cycleWeather() {
    const opts = ['clear', 'clear', 'clear', 'rain', 'fog'];
    this.weather = opts[Math.floor(Math.random() * opts.length)];
    this.weatherTimer = 90 + Math.random() * 120;
  }
  update(dt, camera, playerPos) {
    this.time = (this.time + dt * 0.02) % 24; // 1 game-hour ≈ 50s real
    this.weatherTimer -= dt;
    if (this.weatherTimer <= 0) this.cycleWeather();

    const t = this.time;
    const sunAngle = ((t - 6) / 12) * Math.PI; // sunrise 6h, sunset 18h
    const dayFactor = THREE.MathUtils.clamp(Math.sin(sunAngle), 0, 1);
    const night = 1 - dayFactor;

    this.sun.position.set(Math.cos(sunAngle) * 400, Math.sin(sunAngle) * 400 + 20, 150);
    this.sun.intensity = 0.15 + dayFactor * 2.4;
    this.hemi.intensity = 0.25 + dayFactor * 0.6;

    const sky = new THREE.Color().setHSL(0.58, 0.5, 0.12 + dayFactor * 0.5);
    if (this.weather === 'fog') sky.lerp(new THREE.Color(0x8a9299), 0.6);
    if (this.weather === 'rain') sky.lerp(new THREE.Color(0x4a5560), 0.5);
    this.scene.background = sky;
    this.scene.fog = new THREE.Fog(sky, this.weather === 'fog' ? 60 : 250, this.weather === 'fog' ? 500 : 1400);

    // streetlights + neon glow at night
    const lampI = 0.3 + night * 2.2;
    for (const l of this.world.lampMeshes) l.material.emissiveIntensity = lampI;

    // rain follows camera
    this.rain.visible = this.weather === 'rain';
    if (this.rain.visible) {
      this.rain.position.set(camera.position.x, camera.position.y, camera.position.z);
      const pos = this.rain.geometry.attributes.position;
      for (let i = 0; i < pos.count; i++) {
        let y = pos.getY(i) - dt * 55;
        if (y < 0) y = 60;
        pos.setY(i, y);
      }
      pos.needsUpdate = true;
    }
    // sun shadow follows player for crisp shadows
    this.sun.target.position.copy(playerPos);
    this.sun.position.add(playerPos);
  }
}

// ---------------------------------------------------------------- HUD / UI
export class HUD {
  constructor() {
    this.el = {};
    for (const id of ['cash', 'bank', 'wanted', 'health-fill', 'armor-fill', 'objective', 'notify', 'speed', 'clock', 'weather', 'level', 'minimap', 'worldmap', 'phone', 'inventory', 'missionboard', 'pause', 'creator', 'chat-log', 'chat-input', 'bust-overlay', 'fade']) {
      this.el[id] = document.getElementById(id);
    }
    this.notifyTimer = 0;
    this.mapCanvas = this.el['worldmap']?.querySelector('canvas');
  }

  notify(text, kind = 'info') {
    const n = this.el['notify'];
    n.textContent = text;
    n.className = 'show ' + kind;
    this.notifyTimer = 4;
  }

  update(dt, state) {
    if (!this.el['cash']) return; // DOM not ready (headless/tests)
    this.el['cash'].textContent = '$' + Math.floor(state.cash).toLocaleString();
    this.el['bank'].textContent = 'BANK $' + Math.floor(state.bank).toLocaleString();
    this.el['wanted'].textContent = '★'.repeat(state.wanted) + '☆'.repeat(5 - state.wanted);
    this.el['health-fill'].style.width = Math.max(0, state.health) + '%';
    this.el['armor-fill'].style.width = Math.max(0, state.armor) + '%';
    this.el['objective'].textContent = state.objective || '';
    this.el['clock'].textContent = `${String(Math.floor(state.time)).padStart(2, '0')}:${String(Math.floor((state.time % 1) * 60)).padStart(2, '0')}`;
    this.el['weather'].textContent = state.weather;
    this.el['level'].textContent = `LV ${state.level} · REP ${state.reputation}`;
    if (state.inVehicle) {
      this.el['speed'].style.display = 'block';
      this.el['speed'].textContent = Math.round(Math.abs(state.speedKmh)) + ' km/h';
    } else {
      this.el['speed'].style.display = 'none';
    }
    if (this.notifyTimer > 0) {
      this.notifyTimer -= dt;
      if (this.notifyTimer <= 0) this.el['notify'].className = '';
    }
  }

  drawMinimap(world, player, fleet, mission, police) {
    const c = this.el['minimap'];
    if (!c) return;
    const g = c.getContext('2d');
    const W = c.width, H = c.height;
    const S = W / 2400; // world -1200..1200 -> canvas
    const px = (x) => (x + 1200) * S;
    const pz = (z) => (z + 1200) * S;
    g.fillStyle = '#2e4a2a'; g.fillRect(0, 0, W, H);
    g.fillStyle = '#1a5f8a';
    g.fillRect(px(-130), 0, 260 * S, H); // channel
    g.fillRect(0, 0, px(-900), H); g.fillRect(px(900), 0, W - px(900), H); // oceans
    g.fillStyle = '#3a3f46';
    for (const cx of [-600, 600]) {
      for (let i = -4; i <= 4; i++) {
        g.fillRect(px(cx + i * 120 - 3), 0, 6 * S, H);
        g.fillRect(px(cx - 360), pz(i * 120 - 3), 720 * S, 6 * S);
      }
    }
    g.fillStyle = '#555';
    g.fillRect(px(-150), pz(-13), 300 * S, 26 * S); // bridge
    // zones
    g.fillStyle = '#f39c12';
    for (const z of [world.zones.dealership, world.zones.dealershipV, world.zones.airportW, world.zones.airportV]) {
      g.beginPath(); g.arc(px(z.x), pz(z.z), 4, 0, 7); g.fill();
    }
    // police
    g.fillStyle = '#4488ff';
    for (const v of fleet.vehicles) {
      if (v.ai?.mode === 'police') { g.beginPath(); g.arc(px(v.pos.x), pz(v.pos.z), 3, 0, 7); g.fill(); }
    }
    // mission marker
    if (mission?.marker) {
      g.fillStyle = '#f39c12';
      g.beginPath(); g.arc(px(mission.marker.position.x), pz(mission.marker.position.z), 5, 0, 7); g.fill();
    }
    // player arrow
    g.save();
    g.translate(px(player.pos.x), pz(player.pos.z));
    g.rotate(Math.atan2(Math.sin(player.yaw), Math.cos(player.yaw)) + Math.PI);
    g.fillStyle = '#fff';
    g.beginPath(); g.moveTo(0, -7); g.lineTo(5, 6); g.lineTo(-5, 6); g.closePath(); g.fill();
    g.restore();
  }

  drawWorldMap(world, player) {
    const c = this.mapCanvas;
    if (!c) return;
    const g = c.getContext('2d');
    const W = c.width, H = c.height;
    const S = W / 2400;
    const px = (x) => (x + 1200) * S;
    const pz = (z) => (z + 1200) * S;
    g.fillStyle = '#22331f'; g.fillRect(0, 0, W, H);
    g.fillStyle = '#1a5f8a';
    g.fillRect(px(-130), 0, 260 * S, H);
    g.fillRect(0, 0, px(-900), H); g.fillRect(px(900), 0, W - px(900), H);
    g.fillStyle = '#e8d8a8';
    g.fillRect(px(-995), pz(-1150), 90 * S, 2300 * S);
    g.fillRect(px(905), pz(-1150), 90 * S, 2300 * S);
    g.fillStyle = '#3a3f46';
    for (const cx of [-600, 600]) {
      for (let i = -4; i <= 4; i++) {
        g.fillRect(px(cx + i * 120 - 3), 0, 6 * S, H);
        g.fillRect(px(cx - 360), pz(i * 120 - 3), 720 * S, 6 * S);
      }
    }
    g.fillStyle = '#555';
    g.fillRect(px(-150), pz(-13), 300 * S, 26 * S);
    g.font = 'bold 13px sans-serif';
    g.fillStyle = '#fff';
    g.fillText('LOS SANTOS (WEST)', px(-820), pz(-560));
    g.fillText('LEONIDA / VICE CITY', px(330), pz(-560));
    g.fillText('BRIDGE', px(-40), pz(-30));
    const labels = [
      [world.zones.dealership, 'Dealership'], [world.zones.dealershipV, 'Dealership V'],
      [world.zones.hospital, 'Hospital'], [world.zones.hospitalV, 'Hospital V'],
      [world.zones.police, 'Police'], [world.zones.policeV, 'Police V'],
      [world.zones.airportW, 'Airport W'], [world.zones.airportV, 'Airport V'],
      [world.zones.marina, 'Marina'], [world.zones.marinaW, 'Marina W'],
      [world.zones.missionBoard, 'Missions W'], [world.zones.missionBoardV, 'Missions V'],
    ];
    g.fillStyle = '#f39c12';
    for (const [z, label] of labels) {
      g.beginPath(); g.arc(px(z.x), pz(z.z), 4, 0, 7); g.fill();
      g.fillStyle = '#fff'; g.fillText(label, px(z.x) + 7, pz(z.z) + 4);
      g.fillStyle = '#f39c12';
    }
    g.fillStyle = '#fff';
    g.beginPath(); g.arc(px(player.pos.x), pz(player.pos.z), 6, 0, 7); g.fill();
  }
}
