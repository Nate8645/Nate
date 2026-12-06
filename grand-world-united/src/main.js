// GRAND WORLD: UNITED — main entry point.
// Boots Three.js, builds both cities, player, vehicles, AI, systems, UI,
// and the multiplayer client. Single-player works offline; multiplayer
// requires the relay server (server/server.js) — see docs/MULTIPLAYER.md.

import * as THREE from 'three';
import { buildWorld } from './world.js';
import { createPlayerMesh, applyAppearance, defaultAppearance, PlayerController, SKIN_TONES, SHIRT_COLORS, PANTS_COLORS, HAIR_COLORS } from './player.js';
import { Fleet, VEHICLE_TYPES } from './vehicles.js';
import { Pedestrians, Police } from './ai.js';
import { SaveSystem, defaultSave, Economy, MissionManager, Environment, HUD } from './systems.js';
import { MultiplayerClient } from './net.js';
import { AudioSystem } from './audio.js';

// ---------------------------------------------------------------- boot
const loadingText = document.getElementById('loading-text');
function setLoading(t) { if (loadingText) loadingText.textContent = t; }

let renderer, scene, camera, clock;
try {
  renderer = new THREE.WebGLRenderer({ antialias: true, powerPreference: 'high-performance' });
} catch (e) {
  document.getElementById('loading').innerHTML = '<h1>WebGL unavailable</h1><p>Your browser/device does not support WebGL, which this game requires.</p>';
  throw e;
}
renderer.setSize(innerWidth, innerHeight);
renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.domElement.className = 'game-canvas';
document.getElementById('game').appendChild(renderer.domElement);

scene = new THREE.Scene();
scene.background = new THREE.Color(0x87b5d9);
scene.fog = new THREE.Fog(0x87b5d9, 250, 1400);

camera = new THREE.PerspectiveCamera(62, innerWidth / innerHeight, 0.1, 4000);
camera.position.set(-520, 8, 200);

const hemi = new THREE.HemisphereLight(0xbfd9ff, 0x3a4a2a, 0.8);
scene.add(hemi);
const sun = new THREE.DirectionalLight(0xfff2d8, 2.2);
sun.castShadow = true;
sun.shadow.mapSize.set(2048, 2048);
sun.shadow.camera.left = -160; sun.shadow.camera.right = 160;
sun.shadow.camera.top = 160; sun.shadow.camera.bottom = -160;
sun.shadow.camera.near = 1; sun.shadow.camera.far = 1200;
sun.shadow.bias = -0.0004;
scene.add(sun, sun.target);

clock = new THREE.Clock();

// ---------------------------------------------------------------- world & actors
setLoading('Building West Coast + Leonida…');
const world = buildWorld(scene);

let save = SaveSystem.load() || defaultSave();
// migrate/repair older or partial saves so no field is ever undefined
const base = defaultSave();
save = { ...base, ...save, stats: { ...base.stats, ...(save.stats || {}) } };
if (!save.appearance) save.appearance = defaultAppearance();
if (!Array.isArray(save.ownedVehicles)) save.ownedVehicles = [];
if (!Array.isArray(save.properties)) save.properties = [];
const economy = new Economy(save);

const playerMesh = createPlayerMesh(save.appearance);
scene.add(playerMesh);
const player = new PlayerController(playerMesh, world);
{
  const saved = save.pos || world.spawn;
  const sp = world.safeSpawn(saved.x ?? world.spawn.x, saved.z ?? world.spawn.z, 1.2);
  player.teleport(sp.x, sp.z);
}

const fleet = new Fleet(scene, world);
fleet.seedTraffic();
// respawn owned vehicles near the player (boats go in the channel, helis on land)
for (const ov of save.ownedVehicles) {
  if (ov.type === 'boat') {
    const v = fleet.spawn('boat', 78, world.zones.marina.z - 10, ov.color, true);
    v.fuel = 100;
    continue;
  }
  const sp = world.safeSpawn(player.pos.x + 6, player.pos.z + 6, 2.5);
  const v = fleet.spawn(ov.type, sp.x, sp.z, ov.color, true);
  v.fuel = 100;
}

const audio = new AudioSystem();
const hud = new HUD();
const police = new Police(scene, world, fleet);
const peds = new Pedestrians(scene, world, 36);
function notifyWithSound(text, kind) {
  hud.notify(text, kind);
  if (kind === 'money') audio.blip(1046, 0.09);
  else if (kind === 'mission') audio.blip(660, 0.1);
  else if (kind === 'error') audio.blip(220, 0.16, 'square');
  else audio.blip(880, 0.05);
}
const missions = new MissionManager(scene, world, fleet, player, economy, police, notifyWithSound);
missions.onCoopReach = () => mp.coopReach(); // server confirms shared completion
const env = new Environment(scene, sun, hemi, world);
env.time = save.timeOfDay ?? 10;

// player vitals
let health = 100, armor = 50;
let saveTimer = 0, remoteAvatars = new Map();

// ---------------------------------------------------------------- input
const input = { keys: {} };
const TYPING = (el) => el && (el.tagName === 'INPUT' || el.tagName === 'SELECT' || el.tagName === 'TEXTAREA' || el.isContentEditable);
addEventListener('keydown', (e) => {
  if (TYPING(document.activeElement)) {
    if (e.code === 'Escape') document.activeElement.blur();
    return; // never trigger game hotkeys while typing (chat, name, search)
  }
  input.keys[e.code] = true;
  if (e.code === 'Tab') { e.preventDefault(); togglePhone(); }
  if (e.code === 'KeyM') togglePanel('worldmap');
  if (e.code === 'KeyI') { refreshInventory(); togglePanel('inventory'); }
  if (e.code === 'Escape') togglePanel('pause');
  if (e.code === 'KeyF') tryEnterExit();
  if (e.code === 'KeyE') interact();
  if (e.code === 'KeyJ') {
    audio.setMuted(audio.enabled);
    hud.notify(audio.enabled ? '🔊 Sound on' : '🔇 Sound muted', 'info');
  }
});
addEventListener('keyup', (e) => { input.keys[e.code] = false; });

let dragging = false, lastMX = 0, lastMY = 0;
renderer.domElement.addEventListener('pointerdown', (e) => { dragging = true; lastMX = e.clientX; lastMY = e.clientY; });
addEventListener('pointerup', () => { dragging = false; });
addEventListener('pointermove', (e) => {
  if (!dragging) return;
  player.applyMouse(e.clientX - lastMX, e.clientY - lastMY);
  lastMX = e.clientX; lastMY = e.clientY;
});
addEventListener('resize', () => {
  camera.aspect = innerWidth / innerHeight;
  camera.updateProjectionMatrix();
  renderer.setSize(innerWidth, innerHeight);
});

// ---------------------------------------------------------------- panels
function anyPanelOpen() { return !!document.querySelector('.panel.open'); }
function togglePhone() {
  // Tab closes any open panel; otherwise opens the phone on the Jobs tab
  if (anyPanelOpen()) {
    const phoneOpen = document.getElementById('phone').classList.contains('open');
    document.querySelectorAll('.panel').forEach((p) => p.classList.remove('open'));
    if (phoneOpen) return;
  }
  togglePanel('phone');
}
function togglePanel(id) {
  const el = document.getElementById(id);
  const open = el.classList.contains('open');
  document.querySelectorAll('.panel').forEach((p) => p.classList.remove('open'));
  if (!open) {
    el.classList.add('open');
    if (id === 'worldmap') hud.drawWorldMap(world, player);
    if (id === 'phone') refreshPhone();
  }
}
document.querySelectorAll('[data-close]').forEach((b) => b.addEventListener('click', () => {
  document.querySelectorAll('.panel').forEach((p) => p.classList.remove('open'));
}));
document.querySelectorAll('.tabs button').forEach((b) => b.addEventListener('click', () => {
  document.querySelectorAll('.tabs button').forEach((x) => x.classList.remove('active'));
  document.querySelectorAll('.tabpage').forEach((x) => x.classList.remove('active'));
  b.classList.add('active');
  document.getElementById('tab-' + b.dataset.tab).classList.add('active');
}));
document.querySelectorAll('[data-mission]').forEach((b) => b.addEventListener('click', () => {
  if (missions.startMission(b.dataset.mission)) {
    document.querySelectorAll('.panel').forEach((p) => p.classList.remove('open'));
  } else {
    hud.notify('Finish or cancel your current mission first', 'error');
  }
}));
document.getElementById('cancel-mission').addEventListener('click', () => { missions.cancel(); hud.notify('Mission cancelled', 'info'); });
document.getElementById('resume-btn').addEventListener('click', () => togglePanel('pause'));
document.getElementById('save-btn').addEventListener('click', () => { persist(); hud.notify('Saved', 'money'); });
document.getElementById('wipe-btn').addEventListener('click', () => { SaveSystem.wipe(); location.reload(); });

// ---------------------------------------------------------------- phone refresh
function refreshPhone() {
  document.getElementById('bank-info').textContent = `Cash: $${Math.floor(save.cash)} · Bank: $${Math.floor(save.bank)} · Level ${save.level} · Reputation ${save.reputation}`;
  const owned = document.getElementById('owned-list');
  const PAINTS = ['#c0392b', '#2980b9', '#27ae60', '#f39c12', '#8e44ad', '#ecf0f1', '#111820', '#00e5ff'];
  owned.innerHTML = save.ownedVehicles.length
    ? save.ownedVehicles.map((v, i) => {
      const spec = VEHICLE_TYPES[v.type] || {};
      return `<li>${spec.name || v.type}
        <span class="small">${v.insured ? ' · insured' : ''}</span>
        <button class="btn secondary" data-spawn="${i}">Deliver</button>
        <button class="btn secondary" data-insure="${i}">Insurance $${Math.round((spec.price || 0) * 0.1)}</button>
        <button class="btn secondary" data-claim="${i}" ${v.insured ? '' : 'disabled'}>Claim</button>
        <span class="paints">${PAINTS.map((c) => `<button class="swatch" data-paint="${i}:${c}" style="background:${c}"></button>`).join('')}</span>
      </li>`;
    }).join('')
    : '<li>No vehicles yet — buy one at a dealership.</li>';

  owned.querySelectorAll('[data-insure]').forEach((b) => b.addEventListener('click', () => {
    const r = economy.buyInsurance(Number(b.dataset.insure));
    hud.notify(r.ok ? `Insured for $${r.premium}` : r.message, r.ok ? 'money' : 'error');
    if (r.ok) audio.blip(1046, 0.09);
    refreshPhone();
  }));
  owned.querySelectorAll('[data-claim]').forEach((b) => b.addEventListener('click', () => {
    const payout = economy.claimInsurance(Number(b.dataset.claim));
    hud.notify(payout ? `Insurance paid out $${payout}` : 'No active policy', payout ? 'money' : 'error');
    refreshPhone();
  }));
  owned.querySelectorAll('[data-paint]').forEach((b) => b.addEventListener('click', () => {
    const [idx, color] = b.dataset.paint.split(':');
    if (save.cash < 500) { hud.notify('Respray costs $500', 'error'); return; }
    if (economy.resprayOwned(Number(idx), color)) {
      // repaint any live copy of that vehicle too
      const ovType = save.ownedVehicles[Number(idx)].type;
      for (const veh of fleet.vehicles) if (veh.owned && veh.type === ovType) veh.respray(color);
      hud.notify('Resprayed (-$500)', 'money');
    }
    refreshPhone();
  }));
  owned.querySelectorAll('[data-spawn]').forEach((b) => b.addEventListener('click', () => {
    const ov = save.ownedVehicles[Number(b.dataset.spawn)];
    if (ov.type === 'boat') {
      // boats belong in the water — deliver to the nearest marina
      const west = player.pos.x < 0;
      const m = west ? world.zones.marinaW : world.zones.marina;
      fleet.spawn('boat', west ? -78 : 78, m.z - 10, ov.color, true);
      hud.notify(`${VEHICLE_TYPES[ov.type].name} delivered to the marina`, 'money');
    } else {
      const sp = world.safeSpawn(player.pos.x + 8, player.pos.z + 8, 2.5);
      const veh = fleet.spawn(ov.type, sp.x, sp.z, ov.color, true);
      if (ov.color) veh.respray(ov.color);
      hud.notify(`${VEHICLE_TYPES[ov.type].name} delivered nearby`, 'money');
    }
  }));
  const shop = document.getElementById('shop-row');
  shop.innerHTML = '';
  for (const [type, spec] of Object.entries(VEHICLE_TYPES)) {
    if (spec.price <= 0) continue;
    const b = document.createElement('button');
    b.className = 'btn secondary';
    b.textContent = `${spec.name} $${spec.price.toLocaleString()}`;
    b.addEventListener('click', () => {
      if (economy.buyVehicle(type, spec.color)) {
        if (type === 'boat') {
          const west = player.pos.x < 0;
          fleet.spawn(type, west ? -78 : 78, (west ? world.zones.marinaW : world.zones.marina).z - 10, spec.color, true);
        } else {
          const sp = world.safeSpawn(player.pos.x + 9, player.pos.z + 9, 2.5);
          fleet.spawn(type, sp.x, sp.z, spec.color, true);
        }
        hud.notify(`Bought ${spec.name}!`, 'money');
        refreshPhone();
      } else hud.notify('Not enough cash', 'error');
    });
    shop.appendChild(b);
  }
  const props = document.getElementById('props-list');
  props.innerHTML = save.properties.length
    ? save.properties.map((n) => `<li>${n}</li>`).join('')
    : '<li>No properties yet — buy at green buildings (E nearby).</li>';
}

function refreshInventory() {
  const el = document.getElementById('inv-list');
  el.innerHTML = `
    <li>Cash: $${Math.floor(save.cash).toLocaleString()} · Bank: $${Math.floor(save.bank).toLocaleString()}</li>
    <li>Level ${save.level} · XP ${save.xp}/${save.level * 100} · Reputation ${save.reputation}</li>
    <li>Vehicles owned: ${save.ownedVehicles.length}</li>
    <li>Properties: ${save.properties.join(', ') || 'none'}</li>
    <li>Missions completed: ${save.stats.missions}</li>
    <li>Total earned: $${Math.floor(save.stats.earned).toLocaleString()}</li>
    <li>Busted: ${save.stats.busted} · Wasted: ${save.stats.wasted}</li>
    <li>Distance driven/walked: ${(save.stats.distance / 1000).toFixed(1)} km</li>`;
}

document.getElementById('deposit-btn').addEventListener('click', () => {
  const n = Number(document.getElementById('bank-amount').value) || 0;
  hud.notify(`Deposited $${economy.deposit(n)}`, 'money'); refreshPhone();
});
document.getElementById('withdraw-btn').addEventListener('click', () => {
  const n = Number(document.getElementById('bank-amount').value) || 0;
  hud.notify(`Withdrew $${economy.withdraw(n)}`, 'money'); refreshPhone();
});

// character tab
function fillSelect(id, colors) {
  const s = document.getElementById(id);
  s.innerHTML = colors.map((c) => `<option value="${c}">${c}</option>`).join('');
}
fillSelect('char-skin', SKIN_TONES); fillSelect('char-shirt', SHIRT_COLORS);
fillSelect('char-pants', PANTS_COLORS); fillSelect('char-hair', HAIR_COLORS);
document.getElementById('char-name').value = save.playerName;
document.getElementById('char-skin').value = save.appearance.skin;
document.getElementById('char-shirt').value = save.appearance.shirt;
document.getElementById('char-pants').value = save.appearance.pants;
document.getElementById('char-hair').value = save.appearance.hair;
document.getElementById('char-hairstyle').value = String(save.appearance.hairStyle);
document.getElementById('char-save').addEventListener('click', () => {
  save.playerName = document.getElementById('char-name').value || 'Player';
  save.appearance = {
    skin: document.getElementById('char-skin').value,
    shirt: document.getElementById('char-shirt').value,
    pants: document.getElementById('char-pants').value,
    hair: document.getElementById('char-hair').value,
    hairStyle: Number(document.getElementById('char-hairstyle').value),
  };
  applyAppearance(playerMesh, save.appearance);
  persist();
  hud.notify('Character updated', 'money');
});

// ---------------------------------------------------------------- creator
fillSelect('c-skin', SKIN_TONES); fillSelect('c-shirt', SHIRT_COLORS);
fillSelect('c-pants', PANTS_COLORS); fillSelect('c-hair', HAIR_COLORS);
const hadSave = !!SaveSystem.load();
if (hadSave) document.getElementById('c-continue').style.display = 'inline-block';
document.getElementById('creator').classList.add('open');
document.getElementById('c-start').addEventListener('click', () => {
  audio.init(); // browsers require a user gesture before audio starts
  save.playerName = document.getElementById('c-name').value || 'Player';
  save.appearance = {
    skin: document.getElementById('c-skin').value,
    shirt: document.getElementById('c-shirt').value,
    pants: document.getElementById('c-pants').value,
    hair: document.getElementById('c-hair').value,
    hairStyle: Number(document.getElementById('c-hairstyle').value),
  };
  applyAppearance(playerMesh, save.appearance);
  document.getElementById('creator').classList.remove('open');
  persist();
});
document.getElementById('c-continue').addEventListener('click', () => {
  audio.init();
  document.getElementById('creator').classList.remove('open');
});
// unlock audio on first interaction even if the player never used the creator
addEventListener('pointerdown', () => audio.init(), { once: true });
addEventListener('keydown', () => audio.init(), { once: true });

// ---------------------------------------------------------------- interactions (E)
function nearZone(zone, extra = 0) {
  return Math.hypot(player.pos.x - zone.x, player.pos.z - zone.z) < zone.r + extra;
}
function fadeTeleport(x, z, label) {
  const fade = document.getElementById('fade');
  fade.style.opacity = '1';
  setTimeout(() => {
    player.teleport(x, z);
    if (player.inVehicle) { player.inVehicle.pos.set(x, world.getGroundHeight(x, z), z); }
    fade.style.opacity = '0';
    hud.notify(label, 'mission');
  }, 550);
}
function interact() {
  const z = world.zones;
  if (nearZone(z.airportW)) { fadeTeleport(z.airportV.x, z.airportV.z - 30, '✈️ Flight landed: Escobar Intl (Leonida)'); return; }
  if (nearZone(z.airportV)) { fadeTeleport(z.airportW.x, z.airportW.z - 30, '✈️ Flight landed: Los Santos Intl (West Coast)'); return; }
  if (nearZone(z.dealership) || nearZone(z.dealershipV)) { togglePanel('phone'); document.querySelector('[data-tab="garage"]').click(); return; }
  if (nearZone(z.missionBoard) || nearZone(z.missionBoardV)) { togglePanel('missionboard'); return; }
  if (nearZone(z.hospital) || nearZone(z.hospitalV)) {
    if (save.cash >= 100) { save.cash -= 100; health = 100; hud.notify('Treated at hospital (-$100)', 'money'); }
    else hud.notify('Hospital costs $100', 'error');
    return;
  }
  for (const p of z.properties) {
    if (nearZone(p)) {
      if (economy.buyProperty(p)) hud.notify(`Bought ${p.name} for $${p.price.toLocaleString()} (income $${p.income}/30s)`, 'money');
      else hud.notify(save.properties.includes(p.name) ? 'Already owned' : 'Not enough cash', 'error');
      return;
    }
  }
  for (const g of z.gas) {
    if (nearZone(g) && player.inVehicle) {
      player.inVehicle.fuel = 100;
      player.inVehicle.health = Math.min(100, player.inVehicle.health + 30);
      hud.notify('Refueled + repaired ($50)', 'money');
      save.cash = Math.max(0, save.cash - 50);
      return;
    }
  }
  hud.notify('Nothing to interact with here', 'info');
}

function tryEnterExit() {
  if (player.inVehicle) {
    const v = player.inVehicle;
    v.driver = null;
    player.inVehicle = null;
    player.pos.set(v.pos.x + 2.5, world.getGroundHeight(v.pos.x + 2.5, v.pos.z), v.pos.z);
    hud.notify(`Exited ${v.spec.name}`, 'info');
  } else {
    const v = fleet.nearest(player.pos, 9);
    if (v) {
      if (v.ai && v.ai.mode === 'traffic') v.ai = null; // stop the traffic driver
      v.driver = player;
      player.inVehicle = v;
      player.vel.set(0, 0, 0);
      hud.notify(`Entered ${v.spec.name} — WASD drive, F exit`, 'info');
    }
  }
}

// ---------------------------------------------------------------- multiplayer
// Default the relay URL to the same host that served this page (port 8080),
// so multiplayer works both locally and in hosted previews.
document.getElementById('mp-url').value = `ws://${location.hostname}:8080`;
const mp = new MultiplayerClient(
  (status, msg) => {
    const el = document.getElementById('mp-status');
    el.textContent = msg;
    el.className = status === 'online' ? 'online' : 'offline';
    hud.notify(msg, status === 'online' ? 'money' : 'error');
  },
  (name, text) => {
    const log = document.getElementById('chat-log');
    const div = document.createElement('div');
    div.textContent = `${name}: ${text}`;
    log.appendChild(div);
    log.scrollTop = log.scrollHeight;
  },
  (ev) => {
    if (ev.kind === 'complete') {
      missions.completeCoop();
      return;
    }
    if (ev.kind === 'error') { hud.notify(ev.message, 'error'); return; }
    // state update: refresh the co-op panel
    const st = ev.state;
    const el = document.getElementById('coop-status');
    if (!el) return;
    if (!st.active) {
      el.textContent = 'No co-op mission running in this session.';
    } else {
      const worlds = new Set(st.participants.map((p) => p.world));
      const both = worlds.has('west') && worlds.has('east');
      el.innerHTML = `Mission #${st.missionId} active · ${st.participants.length} player(s) · `
        + (both ? '<b style="color:#7dff8a">both cities covered ✔</b>' : '<b style="color:#ff8a8a">need a player in each city</b>')
        + ` · ${st.reached.length} at checkpoint`;
    }
  },
  (players) => {
    const ul = document.getElementById('mp-players');
    ul.innerHTML = players.length
      ? players.map((p) => `<li>${p.name}${p.crew ? ` [${p.crew}]` : ''} <button class="btn secondary" data-invite="${p.id}">Invite</button></li>`).join('')
      : '<li>No other players connected (real players only — no bots).</li>';
    ul.querySelectorAll('[data-invite]').forEach((b) => b.addEventListener('click', () => mp.invite(b.dataset.invite)));
  },
);
document.getElementById('mp-connect').addEventListener('click', () => {
  mp.connect(
    document.getElementById('mp-url').value.trim(),
    document.getElementById('mp-room').value.trim() || 'public',
    save.playerName,
    document.getElementById('mp-crew').value.trim() || null,
  );
});
document.getElementById('mp-disconnect').addEventListener('click', () => mp.disconnect());
// ---- cross-world co-op controls ----
const myWorld = () => (player.pos.x < 0 ? 'west' : 'east');
document.getElementById('coop-start').addEventListener('click', () => {
  if (!mp.connected) { hud.notify('Connect to a session first (relay server required)', 'error'); return; }
  mp.coopStart(myWorld());
  if (missions.startMission('coop')) hud.notify('Co-op mission started — partner needed in the other city', 'mission');
});
document.getElementById('coop-join').addEventListener('click', () => {
  if (!mp.connected) { hud.notify('Connect to a session first', 'error'); return; }
  mp.coopJoin(myWorld());
  if (missions.startMission('coop')) hud.notify('Joined co-op — reach your checkpoint', 'mission');
});
document.getElementById('chat-input').addEventListener('keydown', (e) => {
  if (e.key === 'Enter') {
    mp.sendChat(e.target.value);
    e.target.value = '';
  }
});

// remote player avatars (real players only)
function syncRemoteAvatars() {
  const seen = new Set();
  for (const [id, p] of mp.players) {
    if (!p.pos) continue;
    seen.add(id);
    let av = remoteAvatars.get(id);
    if (!av) {
      av = createPlayerMesh(defaultAppearance());
      scene.add(av);
      remoteAvatars.set(id, av);
    }
    av.position.set(p.pos.x, p.pos.y, p.pos.z);
    av.rotation.y = p.heading;
    av.visible = true;
  }
  for (const [id, av] of remoteAvatars) {
    if (!seen.has(id)) { scene.remove(av); remoteAvatars.delete(id); }
  }
}

// ---------------------------------------------------------------- persistence
function persist() {
  save.pos = { x: player.pos.x, z: player.pos.z };
  save.timeOfDay = env.time;
  SaveSystem.save(save);
}
addEventListener('beforeunload', persist);

// ---------------------------------------------------------------- busted / wasted
function onBusted() {
  save.stats.busted++;
  const fine = Math.min(save.cash, 500 + police.wanted * 250);
  save.cash -= fine;
  police.clear();
  health = 100;
  const overlay = document.getElementById('bust-overlay');
  overlay.style.display = 'flex';
  setTimeout(() => { overlay.style.display = 'none'; }, 1800);
  fadeTeleport(world.zones.police.x, world.zones.police.z + 30, `Busted! Fine -$${fine}. Released at the station.`);
  hud.notify(`Busted! Fine -$${fine}`, 'error');
}
function onWasted() {
  save.stats.wasted++;
  const bill = Math.min(save.cash, 300);
  save.cash -= bill;
  police.clear();
  if (player.inVehicle) { player.inVehicle.driver = null; player.inVehicle = null; }
  health = 100;
  fadeTeleport(world.zones.hospital.x, world.zones.hospital.z + 30, `Wasted! Hospital bill -$${bill}.`);
}

// ---------------------------------------------------------------- main loop
setLoading('Ready!');
document.getElementById('loading').style.display = 'none';

let firstFrame = true;
function loop() {
  requestAnimationFrame(loop);
  const dt = Math.min(clock.getDelta(), 0.05);
  const t = clock.elapsedTime;

  player.update(dt, input, camera);
  // performance: skip physics/render for distant unowned traffic
  const nearGold = (v) => v.driver || v.owned || v.pos.distanceToSquared(player.pos) < 320 * 320;
  for (const v of fleet.vehicles) {
    const visible = nearGold(v);
    v.group.visible = visible;
    v.active = visible;
  }
  fleet.update(dt, player, input, camera, (dmg) => {
    if (armor > 0) { armor = Math.max(0, armor - dmg); }
    else health = Math.max(0, health - dmg);
    if (health <= 0) onWasted();
  });
  peds.update(dt, player, fleet, (reason) => {
    if (reason === 'hit_and_run') { police.addWanted(1, reason); hud.notify('Wanted! Hit and run', 'error'); }
  });
  police.update(dt, player, onBusted);
  missions.update(dt);
  economy.update(dt, world, (t, k) => hud.notify(t, k));
  env.update(dt, camera, player.pos);
  world.update(dt, t);
  audio.update({
    speed: player.inVehicle ? player.inVehicle.speed : 0,
    inVehicle: !!player.inVehicle,
    vehicleType: player.inVehicle ? player.inVehicle.type : null,
    wanted: police.wanted,
    weather: env.weather,
    time: env.time,
  });

  // health regen + distance stat
  if (health > 0 && health < 100) health = Math.min(100, health + dt * 1.5);
  save.stats.distance += player.speed * dt;

  // autosave
  saveTimer += dt;
  if (saveTimer > 10) { saveTimer = 0; persist(); }

  // multiplayer sync
  mp.update(dt, player.pos, player.yaw, !!player.inVehicle);
  syncRemoteAvatars();

  // HUD
  hud.update(dt, {
    cash: save.cash, bank: save.bank, wanted: police.wanted,
    health, armor, objective: missions.objectiveText(),
    time: env.time, weather: env.weather, level: save.level, reputation: save.reputation,
    inVehicle: !!player.inVehicle,
    speedKmh: player.inVehicle ? Math.abs(player.inVehicle.speed) * 3.6 : 0,
  });
  hud.drawMinimap(world, player, fleet, missions, police);

  renderer.render(scene, camera);
  if (firstFrame) { firstFrame = false; }
}
loop();
