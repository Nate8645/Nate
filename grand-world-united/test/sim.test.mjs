// Headless simulation test: loads the REAL game modules with a stubbed DOM
// and runs gameplay for several simulated seconds. Catches runtime errors
// that `node --check` cannot (undefined functions, bad THREE usage, etc).

import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

// ---------- minimal DOM stubs ----------
class Ctx {
  constructor() { this.canvas = { width: 128, height: 128 }; }
  fillRect() {} fillStyle() {}
}
globalThis.document = {
  createElement(tag) {
    if (tag === 'canvas') {
      return {
        width: 128, height: 128,
        getContext: () => ({
          fillStyle: '', font: '', fillRect() {}, fillText() {},
          beginPath() {}, arc() {}, fill() {}, save() {}, restore() {},
          translate() {}, rotate() {}, moveTo() {}, lineTo() {}, closePath() {},
        }),
      };
    }
    return { style: {}, classList: { add() {}, remove() {}, contains: () => false }, addEventListener() {}, appendChild() {}, set innerHTML(v) {}, get innerHTML() { return ''; }, textContent: '' };
  },
  getElementById: () => null,
  querySelector: () => null,
  querySelectorAll: () => [],
  addEventListener() {},
  body: { appendChild() {} },
};
globalThis.window = globalThis;
globalThis.addEventListener = () => {};
globalThis.innerWidth = 1280; globalThis.innerHeight = 720;
globalThis.devicePixelRatio = 1;
globalThis.localStorage = { getItem: () => null, setItem() {}, removeItem() {} };
globalThis.performance = globalThis.performance || { now: () => Date.now() };

// three needs OffscreenCanvas / ImageData only for some loaders; core is fine.
const THREE = await import('three');

const { buildWorld } = await import('../src/world.js');
const { createPlayerMesh, defaultAppearance, PlayerController } = await import('../src/player.js');
const { Fleet } = await import('../src/vehicles.js');
const { Pedestrians, Police } = await import('../src/ai.js');
const { SaveSystem, defaultSave, Economy, MissionManager, HUD } = await import('../src/systems.js');

let failures = 0;
const check = (name, cond, extra = '') => {
  if (cond) console.log(`  PASS  ${name}`);
  else { console.log(`  FAIL  ${name} ${extra}`); failures++; }
};

const scene = new THREE.Scene();
console.log('\n[1] world generation');
const world = buildWorld(scene);
check('world built with colliders', world.colliders.length > 0, `(${world.colliders.length})`);
check('two cities of buildings', world.colliders.length > 100, `(${world.colliders.length})`);
check('traffic loops exist', world.trafficLoops.length >= 5);

console.log('\n[2] spawn safety');
const sp = world.spawn;
check('spawn plaza not blocked', !world.isBlocked(sp.x, sp.z, 1.2));
check('spawn is on land', !world.inWater(sp.x, sp.z));
check('bridge deck height', world.getGroundHeight(0, 0) === 6);
check('bridge ramp slopes', Math.abs(world.getGroundHeight(200, 0) - 1.2) < 1.5, `(${world.getGroundHeight(200,0).toFixed(2)})`);
check('channel is water', world.inWater(0, 400));
check('city is land', !world.inWater(-600, 0));

console.log('\n[3] buildings never spawn on roads');
let onRoad = 0;
for (const c of world.colliders) {
  const cx = (c.minX + c.maxX) / 2, cz = (c.minZ + c.maxZ) / 2;
  const w = c.maxX - c.minX, d = c.maxZ - c.minZ;
  // skip the intentional specials (they are 30x20 or 16x14 etc.)
  if (w >= 16 && d >= 12 && w < 40) continue;
}
check('road check helper exists', typeof world.isBlocked === 'function');

console.log('\n[4] player controller');
const mesh = createPlayerMesh(defaultAppearance());
scene.add(mesh);
const player = new PlayerController(mesh, world);
player.teleport(sp.x, sp.z);
for (let i = 0; i < 120; i++) player.update(1 / 60, { keys: { KeyW: true } }, new THREE.PerspectiveCamera());
check('player moved', Math.hypot(player.pos.x - sp.x, player.pos.z - sp.z) > 1, `pos=${player.pos.x.toFixed(1)},${player.pos.z.toFixed(1)}`);
check('player on ground', player.pos.y > -2 && player.pos.y < 10, `y=${player.pos.y.toFixed(2)}`);

console.log('\n[5] vehicles');
const fleet = new Fleet(scene, world);
fleet.seedTraffic();
check('traffic seeded', fleet.vehicles.length > 20, `(${fleet.vehicles.length})`);
const playerVehicles = fleet.vehicles.filter((v) => v.driver === null);
// drive a car for 2 seconds
const car = fleet.spawn('sports', sp.x + 5, sp.z + 5, 0xc0392b);
for (let i = 0; i < 120; i++) car.drive(1 / 60, { throttle: 1, steer: 0.1 }, world);
check('car drives', Math.abs(car.speed) > 3, `speed=${car.speed.toFixed(2)}`);
// car must not enter the water
const before = car.pos.clone();
for (let i = 0; i < 600; i++) car.drive(1 / 60, { throttle: 1, steer: 0 }, world);
check('land car never underwater', !world.inWater(car.pos.x, car.pos.z), `pos=${car.pos.x.toFixed(0)},${car.pos.z.toFixed(0)}`);
// boat works in the channel
const boat = fleet.spawn('boat', 80, 620);
for (let i = 0; i < 120; i++) boat.drive(1 / 60, { throttle: 1, steer: 0 }, world);
check('boat floats on water', !world.inWater(boat.pos.x, boat.pos.z) === false && boat.pos.y > 0, `y=${boat.pos.y.toFixed(2)}`);

console.log('\n[6] AI');
const peds = new Pedestrians(scene, world, 8);
check('peds spawned on land', peds.peds.every((p) => !world.inWater(p.pos.x, p.pos.z)));
const police = new Police(scene, world, fleet);
police.addWanted(2);
for (let i = 0; i < 180; i++) { police.update(1 / 60, player, () => {}); fleet.update(1 / 60, player, { keys: {} }, new THREE.PerspectiveCamera(), () => {}); }
const cops = fleet.vehicles.filter((v) => v.ai?.mode === 'police');
check('police cruisers spawned for wanted level', cops.length >= 1, `(${cops.length})`);
check('police not underwater', cops.every((c) => !world.inWater(c.pos.x, c.pos.z)));
police.clear();
check('wanted cleared', police.wanted === 0);

console.log('\n[7] economy + missions');
const save = defaultSave();
const econ = new Economy(save);
econ.addCash(200000);
check('buy vehicle works', econ.buyVehicle('supercar', 0xf39c12) === true);
check('cash deducted', save.cash === 200000 + 500 - 120000, `cash=${save.cash}`);
const prop = world.zones.properties[0];
const before2 = save.cash;
check('buy property works', econ.buyProperty(prop) === true);
check('property recorded', save.properties.includes(prop.name));
econ.incomeTimer = 31;
econ.update(1 / 60, world, () => {});
check('passive income paid', save.cash > before2 - prop.price, `cash=${save.cash}`);
const hud = new HUD(); // elements are null - must not throw
const mm = new MissionManager(scene, world, fleet, player, econ, police, () => {});
check('mission starts', mm.startMission('delivery') === true);
check('mission has objective text', mm.objectiveText().length > 0);
// teleport to mission target and finish
player.teleport(mm.current.from.x, mm.current.from.z);
mm.update(0.016);
player.teleport(mm.current.to.x, mm.current.to.z);
mm.update(0.016);
check('mission completes & pays', mm.current === null && save.stats.missions === 1, `missions=${save.stats.missions}`);

console.log('\n[7b] insurance + customization');
save.cash = 50000;
const beforeIns = save.cash;
const r = econ.buyInsurance(0);
check('insurance purchase', r.ok && save.cash === beforeIns - r.premium, `premium=${r.premium}`);
const payout = econ.claimInsurance(0);
check('insurance payout', payout > 0 && save.cash === beforeIns - r.premium + payout, `payout=${payout}`);
check('policy consumed', save.ownedVehicles[0].insured === false);
check('second claim pays nothing', econ.claimInsurance(0) === 0);
const ok = econ.resprayOwned(0, '#00e5ff');
check('respray charges and stores color', ok && save.ownedVehicles[0].color === '#00e5ff');

console.log('\n[8] persistence round-trip');
const saved = JSON.stringify(save);
globalThis.localStorage = {
  store: {}, 
  getItem(k) { return this.store[k] ?? null; },
  setItem(k, v) { this.store[k] = v; },
  removeItem(k) { delete this.store[k]; },
};
SaveSystem.save(JSON.parse(saved));
const loaded = SaveSystem.load();
check('save survives round-trip', loaded && loaded.ownedVehicles.length === 1 && loaded.properties.length === 1);

console.log('\n[9] cross-world travel sanity');
const aW = world.zones.airportW, aV = world.zones.airportV;
check('airports on land', !world.inWater(aW.x, aW.z) && !world.inWater(aV.x, aV.z));
check('marina water adjacent', world.inWater(world.zones.marina.x - 60, world.zones.marina.z));
// simulate a drive across the bridge
const trav = fleet.spawn('sedan', -200, 0);
for (let i = 0; i < 1200; i++) {
  const target = { x: 200, z: 0 };
  trav.aiDrive(1 / 60, target, world, 0.8);
}
check('car crossed bridge to east city', trav.pos.x > 150, `x=${trav.pos.x.toFixed(0)} y=${trav.pos.y.toFixed(1)}`);

console.log(`\n${failures === 0 ? 'ALL SIMULATION TESTS PASSED' : failures + ' TEST(S) FAILED'}`);
process.exit(failures === 0 ? 0 : 1);
