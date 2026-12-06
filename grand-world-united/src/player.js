// GRAND WORLD: UNITED — player character + third-person controller.
// Customizable appearance (skin, shirt, pants, hair) persisted in the save.

import * as THREE from 'three';

export const SKIN_TONES = ['#f1c27d', '#e0ac69', '#c68642', '#8d5524', '#ffdbac'];
export const SHIRT_COLORS = ['#c0392b', '#2980b9', '#27ae60', '#f39c12', '#8e44ad', '#ecf0f1', '#16a085', '#e67e22'];
export const PANTS_COLORS = ['#2c3e50', '#34495e', '#7f8c8d', '#1a1a2e', '#5d4037'];
export const HAIR_COLORS = ['#1a1a1a', '#4a2c14', '#d4a017', '#b03a2e', '#ecf0f1', '#5d6d7e'];

export function defaultAppearance() {
  return { skin: SKIN_TONES[0], shirt: SHIRT_COLORS[0], pants: PANTS_COLORS[0], hair: HAIR_COLORS[0], hairStyle: 0 };
}

export function createPlayerMesh(appearance) {
  const g = new THREE.Group();
  const skin = new THREE.MeshStandardMaterial({ color: appearance.skin, roughness: 0.8 });
  const shirt = new THREE.MeshStandardMaterial({ color: appearance.shirt, roughness: 0.9 });
  const pants = new THREE.MeshStandardMaterial({ color: appearance.pants, roughness: 0.9 });
  const hair = new THREE.MeshStandardMaterial({ color: appearance.hair, roughness: 1 });

  const torso = new THREE.Mesh(new THREE.BoxGeometry(0.9, 1.1, 0.5), shirt);
  torso.position.y = 1.35;
  const head = new THREE.Mesh(new THREE.BoxGeometry(0.55, 0.55, 0.55), skin);
  head.position.y = 2.2;
  const hairMesh = new THREE.Mesh(new THREE.BoxGeometry(0.6, 0.25, 0.6), hair);
  hairMesh.position.y = 2.52;
  const legL = new THREE.Mesh(new THREE.BoxGeometry(0.32, 0.9, 0.35), pants);
  legL.position.set(-0.22, 0.45, 0);
  const legR = legL.clone(); legR.position.x = 0.22;
  const armL = new THREE.Mesh(new THREE.BoxGeometry(0.22, 0.85, 0.25), shirt);
  armL.position.set(-0.58, 1.35, 0);
  const armR = armL.clone(); armR.position.x = 0.58;
  for (const m of [torso, head, hairMesh, legL, legR, armL, armR]) { m.castShadow = true; g.add(m); }
  g.userData = { torso, head, hairMesh, legL, legR, armL, armR, mats: { skin, shirt, pants, hair } };
  return g;
}

export function applyAppearance(mesh, appearance) {
  const u = mesh.userData;
  u.mats.skin.color.set(appearance.skin);
  u.mats.shirt.color.set(appearance.shirt);
  u.mats.pants.color.set(appearance.pants);
  u.mats.hair.color.set(appearance.hair);
  u.hairMesh.visible = appearance.hairStyle !== 2; // style 2 = bald
  u.hairMesh.scale.y = appearance.hairStyle === 1 ? 1.8 : 1; // style 1 = long
}

// ---------------------------------------------------------------- controller
export class PlayerController {
  constructor(mesh, world) {
    this.mesh = mesh;
    this.world = world;
    this.pos = new THREE.Vector3(-540, 0, 110); // spawn plaza near West mission board
    this.vel = new THREE.Vector3();
    this.yaw = 0;          // facing
    this.camYaw = Math.PI; // camera orbit
    this.camPitch = 0.32;
    this.onGround = true;
    this.speed = 0;
    this.walkPhase = 0;
    this.inVehicle = null; // Vehicle or null
  }

  teleport(x, z) {
    this.pos.set(x, this.world.getGroundHeight(x, z), z);
    this.vel.set(0, 0, 0);
  }

  update(dt, input, camera) {
    if (this.inVehicle) {
      // camera follows the vehicle (handled by vehicle system); keep mesh hidden-ish
      this.mesh.visible = false;
      this.pos.copy(this.inVehicle.group.position);
      return;
    }
    this.mesh.visible = true;

    const sprint = input.keys['ShiftLeft'] || input.keys['ShiftRight'];
    const inWater = this.world.inWater(this.pos.x, this.pos.z);
    let maxSpeed = sprint ? 11 : 5.5;
    if (inWater) maxSpeed *= 0.45;

    // movement relative to camera yaw
    const fwd = new THREE.Vector3(-Math.sin(this.camYaw), 0, -Math.cos(this.camYaw));
    const right = new THREE.Vector3(-fwd.z, 0, fwd.x);
    const move = new THREE.Vector3();
    if (input.keys['KeyW'] || input.keys['ArrowUp']) move.add(fwd);
    if (input.keys['KeyS'] || input.keys['ArrowDown']) move.sub(fwd);
    if (input.keys['KeyD'] || input.keys['ArrowRight']) move.add(right);
    if (input.keys['KeyA'] || input.keys['ArrowLeft']) move.sub(right);
    if (move.lengthSq() > 0) {
      move.normalize().multiplyScalar(maxSpeed);
      this.yaw = Math.atan2(move.x, move.z);
    }
    this.vel.x = move.x; this.vel.z = move.z;

    // gravity + jump
    const groundY = this.world.getGroundHeight(this.pos.x, this.pos.z);
    this.vel.y -= 22 * dt;
    if (input.keys['Space'] && this.onGround && !inWater) {
      this.vel.y = 8.5;
      this.onGround = false;
    }
    this.pos.addScaledVector(this.vel, dt);
    if (inWater) {
      // float at the surface (ground under water is at -1.2)
      this.pos.y = Math.max(this.pos.y, 0.9);
      this.vel.y = 0;
      this.onGround = false;
    } else if (this.pos.y <= groundY) {
      this.pos.y = groundY;
      this.vel.y = 0;
      this.onGround = true;
    }

    // world bounds
    this.pos.x = THREE.MathUtils.clamp(this.pos.x, -1150, 1150);
    this.pos.z = THREE.MathUtils.clamp(this.pos.z, -1150, 1150);

    // building collision (circle vs AABB, push-out)
    const r = 0.7;
    for (const c of this.world.colliders) {
      if (this.pos.x > c.minX - r && this.pos.x < c.maxX + r && this.pos.z > c.minZ - r && this.pos.z < c.maxZ + r) {
        const dxl = this.pos.x - (c.minX - r), dxr = (c.maxX + r) - this.pos.x;
        const dzl = this.pos.z - (c.minZ - r), dzr = (c.maxZ + r) - this.pos.z;
        const m = Math.min(dxl, dxr, dzl, dzr);
        if (m === dxl) this.pos.x = c.minX - r;
        else if (m === dxr) this.pos.x = c.maxX + r;
        else if (m === dzl) this.pos.z = c.minZ - r;
        else this.pos.z = c.maxZ + r;
      }
    }

    // mesh transform + walk animation
    this.mesh.position.copy(this.pos);
    this.mesh.rotation.y = this.yaw;
    const moving = Math.hypot(this.vel.x, this.vel.z);
    this.speed = moving;
    if (moving > 0.5 && this.onGround) {
      this.walkPhase += dt * (sprint ? 13 : 8);
      const s = Math.sin(this.walkPhase) * 0.6;
      const u = this.mesh.userData;
      u.legL.rotation.x = s; u.legR.rotation.x = -s;
      u.armL.rotation.x = -s; u.armR.rotation.x = s;
    } else {
      const u = this.mesh.userData;
      u.legL.rotation.x *= 0.8; u.legR.rotation.x *= 0.8;
      u.armL.rotation.x *= 0.8; u.armR.rotation.x *= 0.8;
    }

    // third-person camera
    const camDist = 9;
    const target = new THREE.Vector3(this.pos.x, this.pos.y + 2.2, this.pos.z);
    const camPos = new THREE.Vector3(
      target.x + Math.sin(this.camYaw) * Math.cos(this.camPitch) * camDist,
      target.y + Math.sin(this.camPitch) * camDist,
      target.z + Math.cos(this.camYaw) * Math.cos(this.camPitch) * camDist,
    );
    camera.position.lerp(camPos, 1 - Math.exp(-8 * dt));
    camera.lookAt(target);
  }

  // mouse drag orbit
  applyMouse(dx, dy) {
    this.camYaw -= dx * 0.005;
    this.camPitch = THREE.MathUtils.clamp(this.camPitch + dy * 0.004, -0.2, 1.1);
  }
}
