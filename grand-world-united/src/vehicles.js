// GRAND WORLD: UNITED — vehicles: driving physics, traffic AI, police cars,
// ownership/garage, fuel, damage. All procedural meshes (no external assets).

import * as THREE from 'three';

export const VEHICLE_TYPES = {
  compact:  { name: 'Compact',  maxSpeed: 26, accel: 14, handling: 1.9, price: 4000,  color: 0x95a5a6 },
  sedan:    { name: 'Sedan',    maxSpeed: 32, accel: 15, handling: 1.7, price: 9000,  color: 0x2c3e50 },
  sports:   { name: 'Sports',   maxSpeed: 48, accel: 22, handling: 2.1, price: 35000, color: 0xc0392b },
  supercar: { name: 'Supercar', maxSpeed: 62, accel: 28, handling: 2.3, price: 120000, color: 0xf39c12 },
  suv:      { name: 'SUV',      maxSpeed: 36, accel: 16, handling: 1.5, price: 22000, color: 0x27ae60 },
  taxi:     { name: 'Taxi',     maxSpeed: 34, accel: 16, handling: 1.7, price: 8000,  color: 0xf1c40f },
  police:   { name: 'Police Cruiser', maxSpeed: 44, accel: 20, handling: 2.0, price: 0, color: 0x2471a3 },
  truck:    { name: 'Truck',    maxSpeed: 28, accel: 10, handling: 1.2, price: 18000, color: 0x7f8c8d },
  boat:     { name: 'Yacht',    maxSpeed: 24, accel: 10, handling: 1.0, price: 60000, color: 0xecf0f1 },
  heli:     { name: 'Helicopter', maxSpeed: 55, accel: 18, handling: 1.4, price: 150000, color: 0x1a1a2e },
};

let vehicleSeq = 1;

export class Vehicle {
  constructor(type, pos, color, owned = false) {
    this.id = 'veh' + (vehicleSeq++);
    this.type = type;
    this.spec = VEHICLE_TYPES[type] || VEHICLE_TYPES.sedan;
    this.owned = owned;
    this.health = 100;
    this.fuel = 100;
    this.speed = 0;
    this.yaw = Math.random() * Math.PI * 2;
    this.steer = 0;
    this.driver = null;      // PlayerController or null
    this.ai = null;          // {mode:'traffic'|'police'|'parked', loop, wp, target}
    this.dead = false;
    this.smokeT = 0;

    const g = new THREE.Group();
    const bodyColor = color ?? this.spec.color;
    const bodyMat = new THREE.MeshStandardMaterial({ color: bodyColor, roughness: 0.35, metalness: 0.4 });
    const darkMat = new THREE.MeshStandardMaterial({ color: 0x14181d, roughness: 0.6 });

    if (type === 'boat') {
      const hull = new THREE.Mesh(new THREE.BoxGeometry(3, 1.2, 9), bodyMat);
      hull.position.y = 0.8;
      const cabin = new THREE.Mesh(new THREE.BoxGeometry(2.2, 1.2, 3), darkMat);
      cabin.position.set(0, 1.8, -1);
      g.add(hull, cabin);
    } else if (type === 'heli') {
      const body = new THREE.Mesh(new THREE.BoxGeometry(2.2, 1.6, 5), bodyMat);
      body.position.y = 1.2;
      const rotor = new THREE.Mesh(new THREE.BoxGeometry(11, 0.15, 0.6), darkMat);
      rotor.position.y = 2.4;
      rotor.name = 'rotor';
      const tail = new THREE.Mesh(new THREE.BoxGeometry(0.5, 0.5, 4), bodyMat);
      tail.position.set(0, 1.4, -4);
      g.add(body, rotor, tail);
    } else {
      const big = type === 'truck' || type === 'suv';
      const body = new THREE.Mesh(new THREE.BoxGeometry(big ? 2.4 : 2.0, big ? 1.1 : 0.75, big ? 5.2 : 4.4), bodyMat);
      body.position.y = big ? 0.95 : 0.7;
      const cabin = new THREE.Mesh(new THREE.BoxGeometry(big ? 2.1 : 1.7, big ? 0.9 : 0.6, big ? 2.4 : 2.0), darkMat);
      cabin.position.set(0, big ? 1.85 : 1.35, big ? -0.4 : -0.2);
      g.add(body, cabin);
      // wheels
      const wheelGeo = new THREE.CylinderGeometry(0.42, 0.42, 0.35, 10);
      wheelGeo.rotateZ(Math.PI / 2);
      this.wheels = [];
      for (const [wx, wz] of [[-1.05, 1.6], [1.05, 1.6], [-1.05, -1.6], [1.05, -1.6]]) {
        const w = new THREE.Mesh(wheelGeo, darkMat);
        w.position.set(wx, 0.42, wz);
        g.add(w);
        this.wheels.push(w);
      }
      if (type === 'police') {
        const lightBar = new THREE.Mesh(new THREE.BoxGeometry(1.4, 0.3, 0.5), new THREE.MeshStandardMaterial({ color: 0x111, emissive: 0xff0000, emissiveIntensity: 2 }));
        lightBar.position.set(0, 2.05, -0.2);
        lightBar.name = 'lightbar';
        g.add(lightBar);
      }
      if (type === 'taxi') {
        const sign = new THREE.Mesh(new THREE.BoxGeometry(0.9, 0.35, 0.5), new THREE.MeshStandardMaterial({ color: 0x111, emissive: 0xffe066, emissiveIntensity: 1.5 }));
        sign.position.set(0, 2.0, -0.2);
        g.add(sign);
      }
    }
    g.traverse((m) => { if (m.isMesh) { m.castShadow = true; } });
    g.position.copy(pos);
    this.group = g;
    this.bodyMat = bodyMat;
    this.baseColor = bodyColor;
  }

  get pos() { return this.group.position; }
  get forward() { return new THREE.Vector3(Math.sin(this.yaw), 0, Math.cos(this.yaw)); }

  damage(amount) {
    this.health = Math.max(0, this.health - amount);
    if (this.health <= 0) this.dead = true;
  }

  // Vehicle customization: repaint the body. Returns false if the paint
  // is invalid. Cosmetic only — physics stats stay tied to the model.
  respray(color) {
    const c = typeof color === 'string' ? new THREE.Color(color) : color;
    if (c === undefined || Number.isNaN(c.getHex())) return false;
    this.bodyMat.color.set(c);
    this.baseColor = c.getHex();
    return true;
  }

  // Arcade driving model. input: {throttle:-1..1, steer:-1..1}
  drive(dt, input, world) {
    const spec = this.spec;
    const isBoat = this.type === 'boat';
    const isHeli = this.type === 'heli';

    if (isHeli) {
      // helicopter: vertical lift with W/S, horizontal with throttle
      const lift = input.throttle * 14 * dt;
      this.pos.y += lift;
      const groundY = world.getGroundHeight(this.pos.x, this.pos.z);
      if (this.pos.y < groundY + 1) this.pos.y = groundY + 1;
      if (this.pos.y > 90) this.pos.y = 90;
      this.speed += input.steer * 0; // heli uses yaw below
      const fwdSpeed = Math.abs(this.speed);
      this.yaw += input.steer * spec.handling * dt * (0.4 + fwdSpeed / 60);
      const target = input.throttle * spec.maxSpeed * 0.7;
      this.speed += (target - this.speed) * Math.min(1, dt * 1.2);
    } else {
      this.speed += input.throttle * spec.accel * dt;
      // drag + rolling resistance
      this.speed -= this.speed * 0.6 * dt;
      if (Math.abs(this.speed) < 0.1 && input.throttle === 0) this.speed = 0;
      this.speed = THREE.MathUtils.clamp(this.speed, -spec.maxSpeed * 0.35, spec.maxSpeed);
      const speedFactor = THREE.MathUtils.clamp(Math.abs(this.speed) / 12, 0, 1);
      this.yaw += input.steer * spec.handling * speedFactor * dt * (this.speed >= 0 ? 1 : -1);
    }

    const fwd = this.forward;
    const prev = this.pos.clone();
    this.pos.addScaledVector(fwd, this.speed * dt);

    // land vehicles stop at the water's edge instead of driving underwater
    if (!isBoat && !isHeli && world.inWater(this.pos.x, this.pos.z)) {
      this.pos.x = prev.x; this.pos.z = prev.z;
      this.speed *= -0.2;
    }

    // ground / water
    const groundY = world.getGroundHeight(this.pos.x, this.pos.z);
    if (!isHeli) {
      if (isBoat) {
        this.pos.y = world.inWater(this.pos.x, this.pos.z) ? 0.4 : Math.max(groundY, 0.4);
        if (!world.inWater(this.pos.x, this.pos.z)) this.speed *= 0.9; // beached
      } else {
        this.pos.y = groundY;
      }
    }
    this.pos.x = THREE.MathUtils.clamp(this.pos.x, -1150, 1150);
    this.pos.z = THREE.MathUtils.clamp(this.pos.z, -1150, 1150);

    // building collision (circle r=1.6) + damage on hard impact
    const r = 1.6;
    for (const c of world.colliders) {
      if (this.pos.x > c.minX - r && this.pos.x < c.maxX + r && this.pos.z > c.minZ - r && this.pos.z < c.maxZ + r) {
        const impact = Math.abs(this.speed);
        const dxl = this.pos.x - (c.minX - r), dxr = (c.maxX + r) - this.pos.x;
        const dzl = this.pos.z - (c.minZ - r), dzr = (c.maxZ + r) - this.pos.z;
        const m = Math.min(dxl, dxr, dzl, dzr);
        if (m === dxl) this.pos.x = c.minX - r;
        else if (m === dxr) this.pos.x = c.maxX + r;
        else if (m === dzl) this.pos.z = c.minZ - r;
        else this.pos.z = c.maxZ + r;
        if (impact > 12) this.damage((impact - 12) * 1.2);
        this.speed *= 0.4;
      }
    }

    // vehicle-vs-vehicle soft collision handled by caller (fleet)

    // fuel burn
    if (Math.abs(this.speed) > 1) this.fuel = Math.max(0, this.fuel - dt * 0.35);
    if (this.fuel <= 0) this.speed *= Math.max(0, 1 - dt * 2);

    // wheels spin + heli rotor
    if (this.wheels) for (const w of this.wheels) w.rotation.x += this.speed * dt * 2.2;
    const rotor = this.group.getObjectByName('rotor');
    if (rotor) rotor.rotation.y += dt * (this.driver ? 25 : 2);

    this.group.rotation.y = this.yaw;
    this.group.position.copy(this.pos);
    return prev;
  }

  // Simple AI steering toward a target point. Returns throttle/steer.
  aiDrive(dt, target, world, maxSpeedScale = 0.6) {
    const to = new THREE.Vector3(target.x - this.pos.x, 0, target.z - this.pos.z);
    const dist = to.length();
    if (dist < 4) return { throttle: 0, steer: 0, arrived: true };
    const desiredYaw = Math.atan2(to.x, to.z);
    let dy = desiredYaw - this.yaw;
    while (dy > Math.PI) dy -= Math.PI * 2;
    while (dy < -Math.PI) dy += Math.PI * 2;
    const steer = THREE.MathUtils.clamp(dy * 1.6, -1, 1);
    const throttle = Math.abs(dy) > 1.2 ? 0.3 : 1;
    // cap speed for AI
    const cap = this.spec.maxSpeed * maxSpeedScale;
    if (Math.abs(this.speed) > cap) this.speed = cap;
    this.drive(dt, { throttle, steer }, world);
    return { throttle, steer, arrived: false };
  }
}

// ---------------------------------------------------------------- fleet
export class Fleet {
  constructor(scene, world) {
    this.scene = scene;
    this.world = world;
    this.vehicles = [];
  }

  spawn(type, x, z, color, owned = false) {
    const v = new Vehicle(type, new THREE.Vector3(x, this.world.getGroundHeight(x, z), z), color, owned);
    this.scene.add(v.group);
    this.vehicles.push(v);
    return v;
  }

  remove(v) {
    this.scene.remove(v.group);
    this.vehicles = this.vehicles.filter((x) => x !== v);
  }

  nearest(pos, maxDist = 8) {
    let best = null, bestD = maxDist;
    for (const v of this.vehicles) {
      if (v.driver || v.dead) continue;
      const d = v.pos.distanceTo(pos);
      if (d < bestD) { bestD = d; best = v; }
    }
    return best;
  }

  update(dt, player, input, camera, onCrash) {
    for (const v of [...this.vehicles]) {
      if (v.active === false) continue; // culled for performance
      if (v.dead) {
        // burnt-out wreck: stop, smoke, no driver
        v.speed = 0;
        if (v.driver) { v.driver.inVehicle = null; v.driver = null; }
        continue;
      }
      if (v.driver) {
        const throttle = (input.keys['KeyW'] || input.keys['ArrowUp'] ? 1 : 0) - (input.keys['KeyS'] || input.keys['ArrowDown'] ? 0.6 : 0);
        const steer = (input.keys['KeyA'] || input.keys['ArrowLeft'] ? 1 : 0) - (input.keys['KeyD'] || input.keys['ArrowRight'] ? 1 : 0);
        const prevSpeed = v.speed;
        v.drive(dt, { throttle, steer }, this.world);
        // crash damage to player on hard impacts
        if (Math.abs(prevSpeed) > 18 && Math.abs(v.speed) < Math.abs(prevSpeed) * 0.5 && onCrash) {
          onCrash(Math.abs(prevSpeed) * 0.4);
        }
        // camera follows vehicle
        const target = new THREE.Vector3(v.pos.x, v.pos.y + 2.5, v.pos.z);
        const camDist = 11;
        const camPos = new THREE.Vector3(
          target.x - Math.sin(v.yaw) * camDist,
          target.y + 4.5,
          target.z - Math.cos(v.yaw) * camDist,
        );
        camera.position.lerp(camPos, 1 - Math.exp(-5 * dt));
        camera.lookAt(target);
        // keep player synced
        player.pos.copy(v.pos);
        player.camYaw = v.yaw + Math.PI;
      } else if (v.ai?.mode === 'traffic') {
        const loop = v.ai.loop;
        const wp = loop[v.ai.wp % loop.length];
        const res = v.aiDrive(dt, wp, this.world, 0.45);
        if (res.arrived) v.ai.wp++;
        // slow down if player directly ahead
        const toPlayer = new THREE.Vector3(player.pos.x - v.pos.x, 0, player.pos.z - v.pos.z);
        if (toPlayer.length() < 10 && toPlayer.normalize().dot(v.forward) > 0.7) v.speed *= 0.9;
      } else if (v.ai?.mode === 'police') {
        const target = new THREE.Vector3(player.pos.x, player.pos.y, player.pos.z);
        v.aiDrive(dt, target, this.world, 0.95);
        const bar = v.group.getObjectByName('lightbar');
        if (bar) bar.material.emissive.setHex(Math.floor(performance.now() / 200) % 2 ? 0xff0000 : 0x2266ff);
      }
      // soft vehicle separation
      for (const o of this.vehicles) {
        if (o === v) continue;
        const d = v.pos.distanceTo(o.pos);
        if (d > 0.01 && d < 3.2) {
          const push = v.pos.clone().sub(o.pos).normalize().multiplyScalar((3.2 - d) * 0.5);
          v.pos.add(push);
          if (Math.abs(v.speed) > 10) v.damage(2);
        }
      }
    }
  }

  // Populate traffic + parked cars in both cities.
  seedTraffic() {
    const types = ['compact', 'sedan', 'suv', 'taxi', 'sports', 'truck'];
    for (const loop of this.world.trafficLoops) {
      // bridge loop gets about half as much traffic as city loops
      const n = loop.length > 4 ? 2 : 4;
      for (let i = 0; i < n; i++) {
        const wp = loop[Math.floor(Math.random() * loop.length)];
        const p = this.world.safeSpawn(wp.x, wp.z, 2);
        const v = this.spawn(types[Math.floor(Math.random() * types.length)], p.x, p.z);
        v.ai = { mode: 'traffic', loop, wp: Math.floor(Math.random() * loop.length) };
      }
    }
    // parked cars around downtowns (never inside a building)
    for (const cx of [-600, 600]) {
      for (let i = 0; i < 10; i++) {
        const p = this.world.safeSpawn(cx + (Math.random() - 0.5) * 400, (Math.random() - 0.5) * 400, 2.2);
        this.spawn(types[Math.floor(Math.random() * types.length)], p.x, p.z);
      }
    }
    // starter cars beside the spawn plaza
    this.spawn('sedan', -528, 96, 0x2980b9);
    this.spawn('sports', -512, 96, 0xc0392b);
    // boats in the channel beside the marinas (channel is |x| < 130)
    this.spawn('boat', 90, this.world.zones.marina.z - 10);
    this.spawn('boat', -90, this.world.zones.marinaW.z - 10);
    // helicopters on the airport aprons
    this.spawn('heli', this.world.zones.airportW.x - 40, this.world.zones.airportW.z - 30);
    this.spawn('heli', this.world.zones.airportV.x - 40, this.world.zones.airportV.z - 30);
  }
}
