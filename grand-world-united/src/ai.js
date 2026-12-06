// GRAND WORLD: UNITED — NPC pedestrians + police/wanted AI.
// Pedestrians wander sidewalks, flee from danger, react to crimes.
// Police spawn scaled to wanted level, pursue, and bust the player.

import * as THREE from 'three';
import { createPlayerMesh, defaultAppearance, SKIN_TONES, SHIRT_COLORS, PANTS_COLORS, HAIR_COLORS } from './player.js';

export class Pedestrians {
  constructor(scene, world, count = 36) {
    this.scene = scene;
    this.world = world;
    this.peds = [];
    for (let i = 0; i < count; i++) {
      const app = {
        skin: SKIN_TONES[Math.floor(Math.random() * SKIN_TONES.length)],
        shirt: SHIRT_COLORS[Math.floor(Math.random() * SHIRT_COLORS.length)],
        pants: PANTS_COLORS[Math.floor(Math.random() * PANTS_COLORS.length)],
        hair: HAIR_COLORS[Math.floor(Math.random() * HAIR_COLORS.length)],
        hairStyle: Math.floor(Math.random() * 3),
      };
      const mesh = createPlayerMesh(app);
      const sp = world.safeSpawn(
        (Math.random() < 0.5 ? -600 : 600) + (Math.random() - 0.5) * 600,
        (Math.random() - 0.5) * 600,
        1,
      );
      mesh.position.set(sp.x, 0, sp.z);
      const x = sp.x, z = sp.z;
      scene.add(mesh);
      this.peds.push({
        mesh, pos: mesh.position, target: new THREE.Vector3(x, 0, z),
        speed: 1.2 + Math.random() * 1.2, phase: Math.random() * 10,
        flee: 0, down: 0, yaw: 0,
      });
    }
  }

  randomTarget(p) {
    const cx = p.pos.x < 0 ? -600 : 600;
    const sp = this.world.safeSpawn(cx + (Math.random() - 0.5) * 640, (Math.random() - 0.5) * 640, 1);
    p.target.set(sp.x, 0, sp.z);
  }

  update(dt, player, fleet, onCrime) {
    for (const p of this.peds) {
      if (p.down > 0) {
        p.down -= dt;
        p.mesh.rotation.x = Math.min(Math.PI / 2, p.mesh.rotation.x + dt * 3);
        if (p.down <= 0) { p.mesh.rotation.x = 0; this.randomTarget(p); }
        continue;
      }
      // flee from fast vehicles / wanted player nearby
      let threat = null;
      const dp = p.pos.distanceTo(player.pos);
      if (dp < 12 && (player.inVehicle && Math.abs(player.inVehicle.speed) > 8)) threat = player.pos;
      for (const v of fleet.vehicles) {
        if (Math.abs(v.speed) > 10 && p.pos.distanceTo(v.pos) < 10) { threat = v.pos; break; }
      }
      if (threat) {
        p.flee = 2;
        p.target.copy(p.pos).add(p.pos.clone().sub(threat).normalize().multiplyScalar(30));
      }
      if (p.flee > 0) p.flee -= dt;

      const to = new THREE.Vector3(p.target.x - p.pos.x, 0, p.target.z - p.pos.z);
      if (to.length() < 2) this.randomTarget(p);
      to.normalize();
      const spd = p.flee > 0 ? 4.5 : p.speed;
      const nx = p.pos.x + to.x * spd * dt, nz = p.pos.z + to.z * spd * dt;
      if (this.world.inWater(nx, nz)) { this.randomTarget(p); continue; }
      p.pos.x = nx; p.pos.z = nz;
      p.pos.y = this.world.getGroundHeight(p.pos.x, p.pos.z);
      p.yaw = Math.atan2(to.x, to.z);
      p.mesh.rotation.y = p.yaw;
      // walk anim
      p.phase += dt * (p.flee > 0 ? 14 : 7);
      const s = Math.sin(p.phase) * 0.5;
      const u = p.mesh.userData;
      u.legL.rotation.x = s; u.legR.rotation.x = -s;
      u.armL.rotation.x = -s; u.armR.rotation.x = s;

      // run over by player vehicle?
      if (player.inVehicle && Math.abs(player.inVehicle.speed) > 6 && p.pos.distanceTo(player.pos) < 1.8) {
        p.down = 6;
        p.mesh.rotation.x = 0;
        if (onCrime) onCrime('hit_and_run');
      }
    }
  }
}

// ---------------------------------------------------------------- police
export class Police {
  constructor(scene, world, fleet) {
    this.scene = scene;
    this.world = world;
    this.fleet = fleet;
    this.wanted = 0;          // 0..5 stars
    this.heat = 0;            // decays when hidden
    this.bustTimer = 0;
    this.spawnCooldown = 0;
  }

  addWanted(amount, reason) {
    this.wanted = Math.min(5, this.wanted + amount);
    this.heat = 100;
  }

  update(dt, player, onBusted) {
    // heat decays; wanted drops when heat runs out
    if (this.wanted > 0) {
      this.heat -= dt * 4;
      if (this.heat <= 0) {
        this.wanted = Math.max(0, this.wanted - 1);
        this.heat = 60;
      }
    }
    this.spawnCooldown -= dt;

    const desired = this.wanted; // 1 star = 1 cruiser, up to 5
    const current = this.fleet.vehicles.filter((v) => v.ai?.mode === 'police').length;

    if (current < desired && this.spawnCooldown <= 0) {
      // spawn at a distance from the player, on roads
      const ang = Math.random() * Math.PI * 2;
      const d = 70 + Math.random() * 50;
      const x = THREE.MathUtils.clamp(player.pos.x + Math.cos(ang) * d, -1100, 1100);
      const z = THREE.MathUtils.clamp(player.pos.z + Math.sin(ang) * d, -1100, 1100);
      const sp = this.world.safeSpawn(x, z, 2);
      if (!this.world.inWater(sp.x, sp.z)) {
        const v = this.fleet.spawn('police', sp.x, sp.z, 0x2471a3);
        v.ai = { mode: 'police' };
        this.spawnCooldown = 2;
      }
    }
    // despawn extras when wanted drops
    if (current > desired) {
      const cops = this.fleet.vehicles.filter((v) => v.ai?.mode === 'police');
      for (let i = desired; i < cops.length; i++) this.fleet.remove(cops[i]);
    }

    // bust check: cop close + player slow
    const playerSpeed = player.inVehicle ? Math.abs(player.inVehicle.speed) : player.speed;
    const nearCop = this.fleet.vehicles.some(
      (v) => v.ai?.mode === 'police' && v.pos.distanceTo(player.pos) < 7,
    );
    if (this.wanted > 0 && nearCop && playerSpeed < 2.5) {
      this.bustTimer += dt;
      if (this.bustTimer > 2.5 && onBusted) {
        onBusted();
        this.bustTimer = 0;
      }
    } else {
      this.bustTimer = Math.max(0, this.bustTimer - dt);
    }
  }

  clear() {
    this.wanted = 0; this.heat = 0; this.bustTimer = 0;
    for (const v of [...this.fleet.vehicles]) {
      if (v.ai?.mode === 'police') this.fleet.remove(v);
    }
  }
}
