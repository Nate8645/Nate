// GRAND WORLD: UNITED — procedural audio (WebAudio, no external sound files).
// Real synthesized sound: engine drone tied to speed, police siren tied to
// wanted level, rain noise in bad weather, UI blips, helicopter rotor.
// Browsers require a user gesture before audio may start, so the caller
// initializes it from the "Enter the United World" button.

export class AudioSystem {
  constructor() {
    this.ctx = null;
    this.enabled = true;
    this.master = null;
    this.engine = null;
    this.engineGain = null;
    this.siren = null;
    this.sirenGain = null;
    this.rain = null;
    this.rainGain = null;
    this.rotor = null;
    this.rotorGain = null;
  }

  // Must be called from a user gesture (click/keydown).
  init() {
    if (this.ctx) return;
    const AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return; // audio unsupported — game still runs silently
    try { this.ctx = new AC(); } catch { return; }

    this.master = this.ctx.createGain();
    this.master.gain.value = 0.22;
    this.master.connect(this.ctx.destination);

    // --- engine: sawtooth + lowpass, pitch follows speed ---
    const engOsc = this.ctx.createOscillator();
    engOsc.type = 'sawtooth';
    engOsc.frequency.value = 55;
    const engOsc2 = this.ctx.createOscillator();
    engOsc2.type = 'square';
    engOsc2.frequency.value = 27;
    const engFilter = this.ctx.createBiquadFilter();
    engFilter.type = 'lowpass';
    engFilter.frequency.value = 420;
    this.engineGain = this.ctx.createGain();
    this.engineGain.gain.value = 0;
    engOsc.connect(engFilter); engOsc2.connect(engFilter);
    engFilter.connect(this.engineGain).connect(this.master);
    engOsc.start(); engOsc2.start();
    this.engine = { osc: engOsc, osc2: engOsc2, filter: engFilter };

    // --- siren: two-tone oscillator ---
    const sirOsc = this.ctx.createOscillator();
    sirOsc.type = 'square';
    sirOsc.frequency.value = 700;
    this.sirenGain = this.ctx.createGain();
    this.sirenGain.gain.value = 0;
    sirOsc.connect(this.sirenGain).connect(this.master);
    sirOsc.start();
    this.siren = sirOsc;

    // --- rain: filtered white noise ---
    const len = this.ctx.sampleRate * 2;
    const buf = this.ctx.createBuffer(1, len, this.ctx.sampleRate);
    const data = buf.getChannelData(0);
    for (let i = 0; i < len; i++) data[i] = Math.random() * 2 - 1;
    const noise = this.ctx.createBufferSource();
    noise.buffer = buf; noise.loop = true;
    const rainFilter = this.ctx.createBiquadFilter();
    rainFilter.type = 'bandpass'; rainFilter.frequency.value = 2400; rainFilter.Q.value = 0.6;
    this.rainGain = this.ctx.createGain();
    this.rainGain.gain.value = 0;
    noise.connect(rainFilter).connect(this.rainGain).connect(this.master);
    noise.start();
    this.rain = noise;

    // --- helicopter rotor: gated noise ---
    const rotorGain = this.ctx.createGain();
    rotorGain.gain.value = 0;
    const rotorOsc = this.ctx.createOscillator();
    rotorOsc.type = 'triangle';
    rotorOsc.frequency.value = 14; // amplitude wobble
    const rotorMod = this.ctx.createGain();
    rotorMod.gain.value = 0.5;
    rotorOsc.connect(rotorMod).connect(rotorGain.gain);
    const rotorTone = this.ctx.createOscillator();
    rotorTone.type = 'sawtooth'; rotorTone.frequency.value = 180;
    const rotorFilter = this.ctx.createBiquadFilter();
    rotorFilter.type = 'lowpass'; rotorFilter.frequency.value = 600;
    rotorTone.connect(rotorFilter).connect(rotorGain).connect(this.master);
    rotorOsc.start(); rotorTone.start();
    this.rotorGain = rotorGain;
  }

  blip(freq = 880, dur = 0.08, type = 'sine') {
    if (!this.ctx || !this.enabled) return;
    const o = this.ctx.createOscillator();
    const g = this.ctx.createGain();
    o.type = type; o.frequency.value = freq;
    g.gain.setValueAtTime(0.14, this.ctx.currentTime);
    g.gain.exponentialRampToValueAtTime(0.001, this.ctx.currentTime + dur);
    o.connect(g).connect(this.master);
    o.start(); o.stop(this.ctx.currentTime + dur);
  }

  setMuted(muted) {
    this.enabled = !muted;
    if (this.master) this.master.gain.value = muted ? 0 : 0.22;
  }

  // Called every frame from the main loop.
  update(state) {
    if (!this.ctx || !this.enabled) return;
    const now = this.ctx.currentTime;
    const { speed = 0, inVehicle = false, vehicleType = null, wanted = 0, weather = 'clear', time = 12 } = state;

    // engine
    const engineOn = inVehicle && vehicleType !== 'heli' && vehicleType !== 'boat';
    const spd = Math.min(1, Math.abs(speed) / 60);
    this.engineGain.gain.setTargetAtTime(engineOn ? 0.12 + spd * 0.5 : 0, now, 0.15);
    if (engineOn && this.engine) {
      this.engine.osc.frequency.setTargetAtTime(45 + spd * 160, now, 0.08);
      this.engine.osc2.frequency.setTargetAtTime(22 + spd * 80, now, 0.08);
      this.engine.filter.frequency.setTargetAtTime(300 + spd * 1800, now, 0.1);
    }

    // siren (only when wanted and near)
    this.sirenGain.gain.setTargetAtTime(wanted > 0 ? 0.05 : 0, now, 0.3);
    if (wanted > 0 && this.siren) {
      const t = now % 1.0;
      this.siren.frequency.setTargetAtTime(t < 0.5 ? 720 : 960, now, 0.02);
    }

    // rain
    const raining = weather === 'rain';
    this.rainGain.gain.setTargetAtTime(raining ? 0.09 : 0, now, 0.8);

    // helicopter rotor
    this.rotorGain.gain.setTargetAtTime(vehicleType === 'heli' && inVehicle ? 0.08 : 0, now, 0.2);
  }
}
