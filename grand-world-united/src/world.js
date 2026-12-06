// GRAND WORLD: UNITED — world generation.
// One continuous map: West Coast city (Los Santos-inspired, x<0) and
// Leonida / Vice City-inspired city (x>0), joined by a highway bridge over
// the central channel. Airports in both cities provide fast travel.
// Everything is procedural (no external assets) so the game runs anywhere.

import * as THREE from 'three';

// ---------------------------------------------------------------- textures
function canvasTexture(w, h, draw) {
  const c = document.createElement('canvas');
  c.width = w; c.height = h;
  draw(c.getContext('2d'), w, h);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

function buildingTexture(base, litRatio = 0.55) {
  return canvasTexture(128, 256, (g, w, h) => {
    g.fillStyle = base; g.fillRect(0, 0, w, h);
    const cols = 8, rows = 20;
    for (let y = 0; y < rows; y++) {
      for (let x = 0; x < cols; x++) {
        const lit = Math.random() < litRatio;
        g.fillStyle = lit ? (Math.random() < 0.85 ? '#ffe9a8' : '#bfe3ff') : 'rgba(10,14,20,0.85)';
        g.fillRect(6 + x * 15, 8 + y * 12, 9, 7);
      }
    }
  });
}

// NS road: center line runs along the texture V axis (drives along z).
// EW road: same pattern rotated (drives along x).
function roadTexture(horizontal = false) {
  return canvasTexture(128, 128, (g, w, h) => {
    g.fillStyle = '#2b2f36'; g.fillRect(0, 0, w, h);
    g.fillStyle = '#f5d76e';
    if (horizontal) g.fillRect(0, h / 2 - 2, w, 4);
    else g.fillRect(w / 2 - 2, 0, 4, h);
    g.fillStyle = '#e8e8e8';
    if (horizontal) { g.fillRect(0, 4, w, 3); g.fillRect(0, h - 7, w, 3); }
    else { g.fillRect(4, 0, 3, h); g.fillRect(w - 7, 0, 3, h); }
  });
}

function sandTexture() {
  return canvasTexture(128, 128, (g, w, h) => {
    g.fillStyle = '#e8d8a8'; g.fillRect(0, 0, w, h);
    for (let i = 0; i < 600; i++) {
      g.fillStyle = Math.random() < 0.5 ? 'rgba(190,170,110,0.5)' : 'rgba(255,244,200,0.5)';
      g.fillRect(Math.random() * w, Math.random() * h, 2, 2);
    }
  });
}

// ---------------------------------------------------------------- helpers
function box(w, h, d, mat, x, y, z, ry = 0) {
  const m = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), mat);
  m.position.set(x, y, z);
  m.rotation.y = ry;
  m.castShadow = true; m.receiveShadow = true;
  return m;
}

function plane(w, d, mat, x, y, z, ry = 0) {
  const m = new THREE.Mesh(new THREE.PlaneGeometry(w, d), mat);
  m.rotation.x = -Math.PI / 2;
  m.rotation.z = ry;
  m.position.set(x, y, z);
  m.receiveShadow = true;
  return m;
}

// ---------------------------------------------------------------- geography
// |x| < 130      water channel (crossed by the bridge at z≈0)
// 130..1000      land
// 1000..1080     beach
// > 1080         ocean
const CHANNEL_HALF = 130;
const LAND_EDGE = 1000;
const OCEAN_EDGE = 1080;
const BRIDGE_DECK_HALF = 150;
const BRIDGE_RAMP_END = 240;
const BRIDGE_HALF_DEPTH = 13;
const DECK_Y = 6;

// ---------------------------------------------------------------- world
export function buildWorld(scene) {
  const colliders = [];   // {minX,maxX,minZ,maxZ}
  const reserved = [];    // {x,z,r} keep random buildings away from these

  const zones = {
    dealership: { x: -660, z: 180, r: 30, label: 'Dealership (West)' },
    dealershipV: { x: 660, z: 180, r: 30, label: 'Dealership (Leonida)' },
    hospital: { x: -660, z: -180, r: 25, label: 'Hospital (West)' },
    hospitalV: { x: 660, z: -180, r: 25, label: 'Hospital (Leonida)' },
    police: { x: -660, z: -300, r: 25, label: 'Police Station (West)' },
    policeV: { x: 660, z: -300, r: 25, label: 'Police Station (Leonida)' },
    airportW: { x: -700, z: 800, r: 40, label: 'Los Santos Intl (flight pad)' },
    airportV: { x: 700, z: 800, r: 40, label: 'Escobar Intl (flight pad)' },
    marina: { x: 125, z: 620, r: 35, label: 'Marina (Leonida)' },
    marinaW: { x: -125, z: 620, r: 35, label: 'Marina (West)' },
    gas: [],
    properties: [],
    missionBoard: { x: -540, z: 60, r: 20, label: 'Mission Board (West)' },
    missionBoardV: { x: 540, z: 60, r: 20, label: 'Mission Board (Leonida)' },
  };

  const roadTexNS = roadTexture(false);
  roadTexNS.wrapS = roadTexNS.wrapT = THREE.RepeatWrapping;
  const roadTexEW = roadTexture(true);
  roadTexEW.wrapS = roadTexEW.wrapT = THREE.RepeatWrapping;
  const sandTex = sandTexture();
  sandTex.wrapS = sandTex.wrapT = THREE.RepeatWrapping;

  // ---- base ground ----
  const ground = plane(2400, 2400, new THREE.MeshStandardMaterial({ color: 0x4a7c3a, roughness: 1 }), 0, -0.05, 0);
  scene.add(ground);

  // ---- water channel + oceans ----
  const waterMat = new THREE.MeshStandardMaterial({ color: 0x1a5f8a, roughness: 0.25, metalness: 0.1, transparent: true, opacity: 0.92 });
  const channel = plane(CHANNEL_HALF * 2, 2400, waterMat, 0, 0.25, 0);
  channel.name = 'water';
  scene.add(channel);
  const oceanW = plane(600, 2400, waterMat, -(OCEAN_EDGE + 300), 0.25, 0);
  const oceanE = plane(600, 2400, waterMat, (OCEAN_EDGE + 300), 0.25, 0);
  scene.add(oceanW, oceanE);

  // ---- beaches ----
  const beachMat = new THREE.MeshStandardMaterial({ map: sandTex, roughness: 1 });
  const beachW = plane(LAND_EDGE ? 80 : 0, 2400, beachMat, -(LAND_EDGE + 40), 0.02, 0);
  const beachE = plane(80, 2400, beachMat, (LAND_EDGE + 40), 0.02, 0);
  scene.add(beachW, beachE);

  // ---- desert (south-west) + swamp (south-east) ----
  const desert = plane(240, 300, new THREE.MeshStandardMaterial({ color: 0xd9b878, roughness: 1 }), -880, 0.01, 860);
  const swamp = plane(240, 300, new THREE.MeshStandardMaterial({ color: 0x2e4a2a, roughness: 1 }), 860, 0.01, 1000);
  scene.add(desert, swamp);

  // ---- mountains (north-west, inland) ----
  const rockMat = new THREE.MeshStandardMaterial({ color: 0x6b6f75, roughness: 1, flatShading: true });
  for (let i = 0; i < 14; i++) {
    const h = 60 + Math.random() * 90;
    const cone = new THREE.Mesh(new THREE.ConeGeometry(50 + Math.random() * 50, h, 6), rockMat);
    cone.position.set(-930 + Math.random() * 220, h / 2 - 2, -960 + Math.random() * 300);
    cone.castShadow = true;
    scene.add(cone);
  }
  // swamp cypress (south-east)
  const cypressMat = new THREE.MeshStandardMaterial({ color: 0x1f3a22, roughness: 1 });
  for (let i = 0; i < 40; i++) {
    const h = 12 + Math.random() * 14;
    const cone = new THREE.Mesh(new THREE.ConeGeometry(4 + Math.random() * 3, h, 5), cypressMat);
    cone.position.set(760 + Math.random() * 200, h / 2, 940 + Math.random() * 160);
    scene.add(cone);
  }

  // ---- roads ----
  function roadStrip(x, z, w, d, y = 0.06) {
    const horizontal = w > d;
    const tex = (horizontal ? roadTexEW : roadTexNS).clone();
    tex.needsUpdate = true;
    tex.repeat.set(Math.max(1, Math.round(w / 24)), Math.max(1, Math.round(d / 24)));
    const m = plane(w, d, new THREE.MeshStandardMaterial({ map: tex, roughness: 0.9 }), x, y, z);
    scene.add(m);
    return m;
  }
  // 7 north-south avenues + 7 east-west avenues per city (grid every 120)
  for (const cx of [-600, 600]) {
    for (let i = -3; i <= 3; i++) {
      roadStrip(cx + i * 120, 0, 22, 1250);        // N-S avenues
      roadStrip(cx, i * 120, 720, 22);              // E-W avenues
    }
  }
  // bridge approach road connecting both cities' mid avenue (z=0)
  roadStrip(0, 0, BRIDGE_RAMP_END * 2, 26);

  // ---- bridge: elevated deck + ramps ----
  const deckMat = new THREE.MeshStandardMaterial({ color: 0x6f757d, roughness: 0.85 });
  const deck = box(BRIDGE_DECK_HALF * 2, 2, 26, deckMat, 0, DECK_Y - 1, 0);
  scene.add(deck);
  roadStrip(0, 0, BRIDGE_DECK_HALF * 2 - 2, 24, DECK_Y + 0.03);
  const rampLen = Math.hypot(BRIDGE_RAMP_END - BRIDGE_DECK_HALF, DECK_Y);
  const rampAngle = Math.atan2(DECK_Y, BRIDGE_RAMP_END - BRIDGE_DECK_HALF);
  for (const sgn of [-1, 1]) {
    const ramp = box(rampLen, 1.2, 26, deckMat, sgn * (BRIDGE_DECK_HALF + (BRIDGE_RAMP_END - BRIDGE_DECK_HALF) / 2), DECK_Y / 2 - 0.6, 0);
    ramp.rotation.z = -sgn * rampAngle;
    scene.add(ramp);
    // ramp rails
    for (const rz of [-12.5, 12.5]) {
      const rail = box(rampLen, 1, 0.6, deckMat, ramp.position.x, DECK_Y / 2 + 0.1, rz);
      rail.rotation.z = -sgn * rampAngle;
      scene.add(rail);
    }
  }
  for (const px of [-100, -50, 0, 50, 100]) scene.add(box(6, DECK_Y, 20, deckMat, px, DECK_Y / 2 - 1, 0));
  // bridge rails with neon (Leonida side glows)
  const railMat = new THREE.MeshStandardMaterial({ color: 0x333, emissive: 0xff2d95, emissiveIntensity: 0.6 });
  for (const rz of [-12.5, 12.5]) {
    scene.add(box(BRIDGE_DECK_HALF * 2, 1, 0.8, railMat, 0, DECK_Y + 0.5, rz));
  }

  // ---- road grid helpers (used to keep buildings off the streets) ----
  const CITY_ROADS = new Map();
  for (const cx of [-600, 600]) {
    CITY_ROADS.set(cx, {
      xs: [-3, -2, -1, 0, 1, 2, 3].map((i) => cx + i * 120),
      zs: [-3, -2, -1, 0, 1, 2, 3].map((i) => i * 120),
    });
  }
  function nearestCity(x) { return x < 0 ? -600 : 600; }
  function isOnRoad(x, z, hw, hd) {
    const g = CITY_ROADS.get(nearestCity(x));
    if (!g) return true;
    // inside the city grid footprint only
    if (x < g.xs[0] - 20 || x > g.xs[g.xs.length - 1] + 20) return false;
    if (z < g.zs[0] - 20 || z > g.zs[g.zs.length - 1] + 20) return false;
    for (const rx of g.xs) if (Math.abs(x - rx) < hw + 14) return true;
    for (const rz of g.zs) if (Math.abs(z - rz) < hd + 14) return true;
    return false;
  }
  function isReserved(x, z, r) {
    for (const res of reserved) if (Math.hypot(x - res.x, z - res.z) < r + res.r) return true;
    return false;
  }
  function isOpenLand(x, z) {
    return Math.abs(x) > CHANNEL_HALF + 24 && Math.abs(x) < LAND_EDGE - 30;
  }

  // ---- generic building placement with reservation ----
  const westPalette = ['#9aa3ad', '#b8bec6', '#7d8894', '#c9cfd6', '#8fa3b8'];
  const vicePalette = ['#e8d8c8', '#f2c9d8', '#c9e8f2', '#ffe9c9', '#d8c9f2'];
  const texCache = new Map();
  function getTex(base) {
    if (!texCache.has(base)) texCache.set(base, buildingTexture(base));
    return texCache.get(base);
  }

  function addBuilding(x, z, w, d, h, palette, neon = false) {
    const base = palette[Math.floor(Math.random() * palette.length)];
    const mat = new THREE.MeshStandardMaterial({ map: getTex(base), roughness: 0.85 });
    const b = box(w, h, d, mat, x, h / 2, z);
    scene.add(b);
    colliders.push({ minX: x - w / 2, maxX: x + w / 2, minZ: z - d / 2, maxZ: z + d / 2 });
    if (neon) {
      const strip = box(w + 0.4, 1.2, d + 0.4, new THREE.MeshStandardMaterial({ color: 0x111, emissive: Math.random() < 0.5 ? 0xff2d95 : 0x00e5ff, emissiveIntensity: 1.6 }), x, h - 2, z);
      scene.add(strip);
    }
    return b;
  }

  // ---- specials, properties, gas stations (placed before random fill) ----
  function reserve(zone, pad = 30) { reserved.push({ x: zone.x, z: zone.z, r: zone.r + pad }); }
  for (const z of [zones.dealership, zones.dealershipV, zones.hospital, zones.hospitalV,
    zones.police, zones.policeV, zones.missionBoard, zones.missionBoardV]) reserve(z);
  reserve(zones.airportW, 90); reserve(zones.airportV, 90);
  reserve(zones.marina, 20); reserve(zones.marinaW, 20);
  reserved.push({ x: -540, z: 110, r: 26 }); // player spawn plaza

  function special(x, z, color, h = 12) {
    const b = box(30, h, 20, new THREE.MeshStandardMaterial({ color, roughness: 0.6, emissive: color, emissiveIntensity: 0.15 }), x, h / 2, z);
    scene.add(b);
    colliders.push({ minX: x - 15, maxX: x + 15, minZ: z - 10, maxZ: z + 10 });
    const sign = box(32, 3, 1, new THREE.MeshStandardMaterial({ color: 0x111, emissive: color, emissiveIntensity: 1.2 }), x, h + 1.5, z + 10.4);
    scene.add(sign);
    return b;
  }
  special(zones.dealership.x, zones.dealership.z, 0x2980b9);
  special(zones.dealershipV.x, zones.dealershipV.z, 0xff2d95);
  special(zones.hospital.x, zones.hospital.z, 0xe74c3c);
  special(zones.hospitalV.x, zones.hospitalV.z, 0xe74c3c);
  special(zones.police.x, zones.police.z, 0x2471a3);
  special(zones.policeV.x, zones.policeV.z, 0x2471a3);
  special(zones.missionBoard.x, zones.missionBoard.z, 0xf39c12, 8);
  special(zones.missionBoardV.x, zones.missionBoardV.z, 0xf39c12, 8);

  // ---- properties for sale ----
  const propSpots = [
    { x: -660, z: 300, price: 25000, name: 'West Apartment', income: 120 },
    { x: -780, z: -180, price: 45000, name: 'West Villa', income: 260 },
    { x: 660, z: 300, price: 30000, name: 'Leonida Condo', income: 150 },
    { x: 780, z: -180, price: 60000, name: 'Leonida Mansion', income: 380 },
    { x: 660, z: 540, price: 90000, name: 'Vice Nightclub', income: 650 },
    { x: -660, z: 540, price: 80000, name: 'West Car Wash', income: 550 },
  ];
  for (const p of propSpots) {
    const b = box(16, 10, 14, new THREE.MeshStandardMaterial({ color: 0x27ae60, roughness: 0.7, emissive: 0x27ae60, emissiveIntensity: 0.2 }), p.x, 5, p.z);
    scene.add(b);
    colliders.push({ minX: p.x - 8, maxX: p.x + 8, minZ: p.z - 7, maxZ: p.z + 7 });
    zones.properties.push({ ...p, r: 22 });
    reserved.push({ x: p.x, z: p.z, r: 45 });
  }

  // ---- gas stations ----
  function gasStation(x, z) {
    scene.add(box(24, 1, 18, new THREE.MeshStandardMaterial({ color: 0xd8d8d8 }), x, 0.5, z));
    scene.add(box(20, 5, 14, new THREE.MeshStandardMaterial({ color: 0xc0392b }), x, 2.5, z - 12));
    scene.add(box(18, 0.6, 14, new THREE.MeshStandardMaterial({ color: 0x333 }), x, 5.5, z + 2));
    const zone = { x, z, r: 20, label: 'Gas Station' };
    zones.gas.push(zone);
    reserved.push({ x, z, r: 40 });
  }
  gasStation(-540, -420); gasStation(540, -420);
  gasStation(-660, 420); gasStation(660, 420);

  // ---- airports (south of both cities, clear of the street grid) ----
  function airport(x, z) {
    scene.add(plane(320, 30, new THREE.MeshStandardMaterial({ color: 0x33373d, roughness: 0.9 }), x, 0.08, z));
    // runway markings
    for (let i = -4; i <= 4; i++) {
      scene.add(plane(14, 1.2, new THREE.MeshStandardMaterial({ color: 0xe8e8e8 }), x + i * 32, 0.1, z));
    }
    const terminal = box(60, 14, 24, new THREE.MeshStandardMaterial({ color: 0xcfd6dd, roughness: 0.7 }), x, 7, z + 40);
    scene.add(terminal);
    colliders.push({ minX: x - 30, maxX: x + 30, minZ: z + 28, maxZ: z + 52 });
    // parked plane
    const planeG = new THREE.Group();
    const fus = new THREE.Mesh(new THREE.CylinderGeometry(3, 3, 34, 10), new THREE.MeshStandardMaterial({ color: 0xe8ecf0, roughness: 0.4, metalness: 0.3 }));
    fus.rotation.z = Math.PI / 2;
    fus.position.y = 4;
    const wing = new THREE.Mesh(new THREE.BoxGeometry(8, 0.6, 30), new THREE.MeshStandardMaterial({ color: 0xd0d6dd }));
    wing.position.y = 4;
    const tail = new THREE.Mesh(new THREE.BoxGeometry(5, 6, 0.6), new THREE.MeshStandardMaterial({ color: 0xc0392b }));
    tail.position.set(-16, 6, 0);
    planeG.add(fus, wing, tail);
    planeG.position.set(x - 100, 0, z);
    scene.add(planeG);
    // flight pad marker
    const pad = new THREE.Mesh(new THREE.CylinderGeometry(10, 10, 0.4, 24), new THREE.MeshStandardMaterial({ color: 0x00e5ff, emissive: 0x00e5ff, emissiveIntensity: 0.7, transparent: true, opacity: 0.7 }));
    pad.position.set(x, 0.4, z);
    scene.add(pad);
  }
  airport(zones.airportW.x, zones.airportW.z);
  airport(zones.airportV.x, zones.airportV.z);

  // ---- marinas (piers in the channel) ----
  function marina(x, z) {
    const dockMat = new THREE.MeshStandardMaterial({ color: 0x8a6a45, roughness: 1 });
    const sgn = Math.sign(x);
    for (let i = 0; i < 3; i++) {
      scene.add(box(26, 1, 5, dockMat, sgn * 112, 1.2, z - 24 + i * 24));
    }
    for (let i = 0; i < 4; i++) {
      scene.add(box(14, 3, 4.5, new THREE.MeshStandardMaterial({ color: 0xf0f0f0, roughness: 0.3 }), sgn * 72, 0.9, z - 30 + i * 20));
    }
  }
  marina(zones.marina.x, zones.marina.z);
  marina(zones.marinaW.x, zones.marinaW.z);

  // ---- both cities ----
  function buildCity(cx, palette, neon) {
    const houseMats = palette.map((c) => new THREE.MeshStandardMaterial({ color: c, roughness: 0.9 }));
    // downtown cluster (tall)
    let placed = 0, tries = 0;
    while (placed < 26 && tries < 400) {
      tries++;
      const gx = cx + (Math.random() - 0.5) * 300;
      const gz = (Math.random() - 0.5) * 300;
      const w = 22 + Math.random() * 14, d = 22 + Math.random() * 14;
      if (!isOpenLand(gx, gz) || isOnRoad(gx, gz, w / 2, d / 2) || isReserved(gx, gz, Math.max(w, d) / 2)) continue;
      addBuilding(gx, gz, w, d, 55 + Math.random() * 110, palette, neon);
      placed++;
    }
    // mid-rise ring
    placed = 0; tries = 0;
    while (placed < 40 && tries < 600) {
      tries++;
      const gx = cx + (Math.random() - 0.5) * 560;
      const gz = (Math.random() - 0.5) * 560;
      const w = 18 + Math.random() * 12, d = 18 + Math.random() * 12;
      if (!isOpenLand(gx, gz) || isOnRoad(gx, gz, w / 2, d / 2) || isReserved(gx, gz, Math.max(w, d) / 2)) continue;
      addBuilding(gx, gz, w, d, 18 + Math.random() * 35, palette, neon && Math.random() < 0.3);
      placed++;
    }
    // suburbs (houses)
    placed = 0; tries = 0;
    while (placed < 45 && tries < 500) {
      tries++;
      const gx = cx + (Math.random() - 0.5) * 640;
      const gz = (Math.random() - 0.5) * 640;
      const w = 12 + Math.random() * 8, d = 12 + Math.random() * 8, h = 6 + Math.random() * 5;
      if (!isOpenLand(gx, gz) || isOnRoad(gx, gz, w / 2, d / 2) || isReserved(gx, gz, Math.max(w, d) / 2)) continue;
      const mat = houseMats[Math.floor(Math.random() * houseMats.length)];
      scene.add(box(w, h, d, mat, gx, h / 2, gz));
      colliders.push({ minX: gx - w / 2, maxX: gx + w / 2, minZ: gz - d / 2, maxZ: gz + d / 2 });
      scene.add(box(w + 2, 2, d + 2, new THREE.MeshStandardMaterial({ color: 0x5a3a2a, roughness: 1 }), gx, h + 1, gz));
      placed++;
    }
  }
  buildCity(-600, westPalette, false);
  buildCity(600, vicePalette, true);

  // ---- palm trees ----
  const trunkMat = new THREE.MeshStandardMaterial({ color: 0x8a6a45, roughness: 1 });
  const leafMat = new THREE.MeshStandardMaterial({ color: 0x2e8b3a, roughness: 1, side: THREE.DoubleSide });
  function palm(x, z, s = 1) {
    const g = new THREE.Group();
    const trunk = new THREE.Mesh(new THREE.CylinderGeometry(0.5 * s, 0.7 * s, 10 * s, 6), trunkMat);
    trunk.position.y = 5 * s;
    trunk.castShadow = true;
    g.add(trunk);
    for (let i = 0; i < 6; i++) {
      const leaf = new THREE.Mesh(new THREE.PlaneGeometry(7 * s, 1.6 * s), leafMat);
      leaf.position.y = 10 * s;
      leaf.rotation.y = (i / 6) * Math.PI * 2;
      leaf.rotation.z = 0.5;
      leaf.translateX(2.5 * s);
      g.add(leaf);
    }
    g.position.set(x, 0, z);
    scene.add(g);
  }
  for (let z = -1000; z <= 1000; z += 55) {
    palm(-(LAND_EDGE + 40) + Math.random() * 10, z + Math.random() * 20);
    palm((LAND_EDGE + 40) + Math.random() * 10, z + Math.random() * 20);
  }
  for (let i = 0; i < 45; i++) {
    const px = 600 + (Math.random() - 0.5) * 620;
    const pz = (Math.random() - 0.5) * 620;
    if (isOnRoad(px, pz, 1, 1)) continue;
    palm(px, pz);
  }

  // ---- streetlights ----
  const poleMat = new THREE.MeshStandardMaterial({ color: 0x444a52, roughness: 0.6, metalness: 0.5 });
  const lampMat = new THREE.MeshStandardMaterial({ color: 0xfff2c0, emissive: 0xffdf8a, emissiveIntensity: 0.4 });
  const lampMeshes = [];
  function streetlight(x, z) {
    const pole = new THREE.Mesh(new THREE.CylinderGeometry(0.25, 0.25, 9, 6), poleMat);
    pole.position.set(x, 4.5, z);
    pole.castShadow = true;
    const lamp = new THREE.Mesh(new THREE.BoxGeometry(1.6, 0.5, 0.8), lampMat.clone());
    lamp.position.set(x, 9, z);
    scene.add(pole, lamp);
    lampMeshes.push(lamp);
  }
  for (const cx of [-600, 600]) {
    for (let i = -3; i <= 3; i++) {
      streetlight(cx + i * 120 + 14, -200);
      streetlight(cx + i * 120 + 14, 200);
      streetlight(cx - 200, i * 120 + 14);
      streetlight(cx + 200, i * 120 + 14);
    }
  }

  // ---- traffic loops (all waypoints sit on actual roads) ----
  const V = (x, y, z) => new THREE.Vector3(x, y, z);
  function rectLoop(cx, half) {
    return [V(cx - half, 0, -half), V(cx + half, 0, -half), V(cx + half, 0, half), V(cx - half, 0, half)];
  }
  const trafficLoops = [
    rectLoop(-600, 240), rectLoop(600, 240),
    rectLoop(-600, 120), rectLoop(600, 120),
    // cross-city bridge loop: eastbound lane z=+6, westbound lane z=-6
    [
      V(-600, 0, 6), V(-300, 0, 6), V(0, DECK_Y, 6), V(300, 0, 6), V(600, 0, 6),
      V(600, 0, -6), V(300, 0, -6), V(0, DECK_Y, -6), V(-300, 0, -6), V(-600, 0, -6),
    ],
  ];

  // ---- ground height (bridge deck + ramps + water) ----
  function getGroundHeight(x, z) {
    const ax = Math.abs(x);
    if (Math.abs(z) <= BRIDGE_HALF_DEPTH) {
      if (ax <= BRIDGE_DECK_HALF) return DECK_Y;
      if (ax <= BRIDGE_RAMP_END) return DECK_Y * (1 - (ax - BRIDGE_DECK_HALF) / (BRIDGE_RAMP_END - BRIDGE_DECK_HALF));
    }
    if (ax < CHANNEL_HALF || ax > OCEAN_EDGE) return -1.2;
    return 0;
  }
  function inWater(x, z) { return getGroundHeight(x, z) < 0; }

  // ---- collision / spawn helpers ----
  function isBlocked(x, z, r = 0.8) {
    if (Math.abs(x) > 1140 || Math.abs(z) > 1140) return true;
    if (inWater(x, z)) return true;
    for (const c of colliders) {
      if (x > c.minX - r && x < c.maxX + r && z > c.minZ - r && z < c.maxZ + r) return true;
    }
    return false;
  }
  function safeSpawn(x, z, r = 1.2) {
    if (!isBlocked(x, z, r)) return { x, z };
    for (let ring = 1; ring <= 12; ring++) {
      const d = ring * 5;
      for (let a = 0; a < 12; a++) {
        const ang = (a / 12) * Math.PI * 2;
        const nx = x + Math.cos(ang) * d, nz = z + Math.sin(ang) * d;
        if (!isBlocked(nx, nz, r)) return { x: nx, z: nz };
      }
    }
    return { x, z };
  }

  // ---- animated water ----
  const waterMeshes = [channel, oceanW, oceanE];
  function update(dt, t) {
    waterMat.color.setHSL(0.55, 0.65, 0.28 + Math.sin(t * 0.6) * 0.03);
    for (const m of waterMeshes) m.position.y = 0.25 + Math.sin(t * 0.8 + m.position.x * 0.01) * 0.08;
  }

  return {
    colliders, zones, trafficLoops, reserved,
    getGroundHeight, inWater, isBlocked, safeSpawn, update, lampMeshes,
    constants: { CHANNEL_HALF, LAND_EDGE, OCEAN_EDGE, BRIDGE_DECK_HALF, BRIDGE_RAMP_END, DECK_Y },
    spawn: { x: -540, z: 110 },
  };
}
