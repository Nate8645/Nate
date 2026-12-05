#!/usr/bin/env python3
"""
generate-audio.py
STEAL & SURVIVE 2027 — Procedural royalty-free WAV synthesizer (stdlib only).
Generates 12 original futuristic SFX + 1 seamless ambient Nexus drone in assets/audio/.
100% original audio — zero copyright restrictions; ready for Roblox Creator Hub upload.
"""

import json
import math
import os
import random
import struct
import wave

SAMPLE_RATE = 44100
OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "audio")


def write_wav(filename: str, samples: list[float]) -> dict:
    os.makedirs(OUT_DIR, exist_ok=True)
    path = os.path.join(OUT_DIR, filename)
    peak = max((abs(s) for s in samples), default=1.0)
    scale = 0.86 / peak if peak > 0.86 else 1.0
    pcm = bytearray()
    for s in samples:
        clamped = max(-1.0, min(1.0, s * scale))
        pcm.extend(struct.pack("<h", int(clamped * 32767)))
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        wf.writeframes(bytes(pcm))
    return {
        "file": f"assets/audio/{filename}",
        "key": os.path.splitext(filename)[0],
        "sampleRate": SAMPLE_RATE,
        "channels": 1,
        "durationSeconds": round(len(samples) / SAMPLE_RATE, 3),
        "sizeBytes": os.path.getsize(path),
    }


def env_ad(t: float, attack: float, duration: float, curve: float = 1.8) -> float:
    if t < 0 or t >= duration:
        return 0.0
    if t < attack:
        return t / max(attack, 1e-6)
    rem = (duration - t) / max(duration - attack, 1e-6)
    return max(0.0, rem) ** curve


def synth_tone_seq(notes: list[tuple[float, float, float]], timbre: str = "sine", total_len: float | None = None) -> list[float]:
    if total_len is None:
        total_len = max(start + dur for start, dur, _ in notes) + 0.04
    n = int(total_len * SAMPLE_RATE)
    buf = [0.0] * n
    for start, dur, freq in notes:
        i0 = int(start * SAMPLE_RATE)
        i1 = min(n, int((start + dur) * SAMPLE_RATE))
        for i in range(i0, i1):
            t = (i - i0) / SAMPLE_RATE
            e = env_ad(t, 0.008, dur, 2.0)
            ph = 2.0 * math.pi * freq * t
            if timbre == "sine":
                v = math.sin(ph) + 0.22 * math.sin(2 * ph)
            elif timbre == "bell":
                v = math.sin(ph) + 0.45 * math.sin(2.0 * ph) * math.exp(-t * 8) + 0.25 * math.sin(3.0 * ph) * math.exp(-t * 14)
            elif timbre == "synth":
                v = 0.65 * math.sin(ph) + 0.25 * (1.0 if math.sin(ph) >= 0 else -1.0) * math.exp(-t * 6) + 0.2 * math.sin(2 * ph)
            else:
                v = math.sin(ph)
            buf[i] += v * e * 0.45
    return buf


def synth_sweep(dur: float, f0: float, f1: float, add_noise: float = 0.0) -> list[float]:
    rng = random.Random(42)
    n = int(dur * SAMPLE_RATE)
    buf = [0.0] * n
    phase = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        u = t / dur
        freq = f0 * ((f1 / max(f0, 1.0)) ** u)
        phase += 2.0 * math.pi * freq / SAMPLE_RATE
        e = env_ad(t, 0.012, dur, 1.7)
        noise = (rng.uniform(-1.0, 1.0) * add_noise) if add_noise > 0 else 0.0
        buf[i] = (math.sin(phase) * 0.7 + 0.25 * math.sin(phase * 1.5) + noise) * e * 0.75
    return buf


def synth_meteor(dur: float = 0.85) -> list[float]:
    rng = random.Random(2027)
    n = int(dur * SAMPLE_RATE)
    buf = [0.0] * n
    phase = 0.0
    lp = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        u = t / dur
        freq = 135.0 * ((32.0 / 135.0) ** u)
        phase += 2.0 * math.pi * freq / SAMPLE_RATE
        raw_n = rng.uniform(-1.0, 1.0)
        lp = lp * 0.88 + raw_n * 0.12
        e = env_ad(t, 0.005, dur, 2.3)
        buf[i] = (math.sin(phase) * 0.75 + lp * 1.1) * e * 0.8
    return buf


def synth_alarm(dur: float = 0.9) -> list[float]:
    n = int(dur * SAMPLE_RATE)
    buf = [0.0] * n
    phase = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        cycle = (t * 3.0) % 1.0
        freq = 580.0 + 340.0 * math.sin(cycle * math.pi)
        phase += 2.0 * math.pi * freq / SAMPLE_RATE
        pulse = 0.35 + 0.65 * math.sin(cycle * math.pi)
        fade = env_ad(t, 0.015, dur, 0.7)
        buf[i] = (0.65 * math.sin(phase) + 0.22 * math.sin(phase * 3)) * pulse * fade * 0.65
    return buf


def synth_ambient_loop(dur: float = 4.0) -> list[float]:
    """Seamless harmonic futuristic Nexus pad loop (exact integer cycle frequencies)."""
    n = int(dur * SAMPLE_RATE)
    buf = [0.0] * n
    # Choose frequencies with exact integer cycles over 4.0s for click-free looping!
    freqs = [110.0, 165.0, 220.0, 277.25, 330.0, 440.0]
    amps = [0.24, 0.16, 0.18, 0.10, 0.11, 0.06]
    for i in range(n):
        t = i / SAMPLE_RATE
        shimmer = 0.78 + 0.22 * math.sin(2.0 * math.pi * 0.5 * t)
        val = 0.0
        for f, a in zip(freqs, amps):
            val += a * math.sin(2.0 * math.pi * f * t)
        buf[i] = val * shimmer * 0.55
    return buf


def main() -> None:
    manifest = []
    manifest.append(write_wav("ui_click.wav", synth_sweep(0.08, 920, 1380)))
    manifest.append(write_wav("collect_energy.wav", synth_tone_seq([(0.0, 0.14, 784), (0.06, 0.22, 1046.5)], "bell")))
    manifest.append(write_wav("collect_shard.wav", synth_tone_seq([(0.0, 0.16, 1046.5), (0.05, 0.18, 1318.5), (0.10, 0.28, 1568.0)], "bell")))
    manifest.append(write_wav("creature_pickup.wav", synth_sweep(0.24, 380, 960)))
    manifest.append(write_wav("creature_deploy.wav", synth_tone_seq([(0.0, 0.18, 440), (0.07, 0.18, 554.4), (0.14, 0.30, 659.3)], "synth")))
    manifest.append(write_wav("rare_spawn.wav", synth_tone_seq([(0.0, 0.35, 523.3), (0.09, 0.35, 659.3), (0.18, 0.40, 784.0), (0.27, 0.55, 1046.5)], "bell")))
    manifest.append(write_wav("upgrade_success.wav", synth_tone_seq([(0.0, 0.15, 587.3), (0.08, 0.15, 740.0), (0.16, 0.32, 880.0)], "synth")))
    manifest.append(write_wav("fusion_evolve.wav", synth_tone_seq([(0.0, 0.25, 392.0), (0.10, 0.28, 523.3), (0.20, 0.30, 659.3), (0.30, 0.40, 784.0), (0.40, 0.60, 1046.5)], "bell")))
    manifest.append(write_wav("shield_activate.wav", synth_sweep(0.45, 220, 680, add_noise=0.05)))
    manifest.append(write_wav("raid_alarm.wav", synth_alarm(0.9)))
    manifest.append(write_wav("meteor_impact.wav", synth_meteor(0.85)))
    manifest.append(write_wav("prestige_ascend.wav", synth_tone_seq([(0.0, 0.4, 523.3), (0.1, 0.45, 659.3), (0.2, 0.5, 784.0), (0.3, 0.6, 1046.5), (0.42, 0.8, 1318.5)], "bell")))
    manifest.append(write_wav("ambient_nexus.wav", synth_ambient_loop(4.0)))
    # Phase 4 (v2.0.0-rc2) — 7 additional original SFX (total: 20 WAVs)
    manifest.append(write_wav("ui_tab.wav", synth_sweep(0.06, 680, 1120)))
    manifest.append(write_wav("craft_success.wav", synth_tone_seq([(0.0, 0.14, 523.3), (0.07, 0.14, 659.3), (0.14, 0.18, 784.0), (0.22, 0.36, 1046.5)], "synth")))
    manifest.append(write_wav("clan_fanfare.wav", synth_tone_seq([(0.0, 0.22, 392.0), (0.10, 0.22, 523.3), (0.20, 0.42, 784.0)], "bell")))
    manifest.append(write_wav("portal_whoosh.wav", synth_sweep(0.52, 160, 920, add_noise=0.08)))
    manifest.append(write_wav("weather_shift.wav", synth_sweep(0.65, 420, 260, add_noise=0.06)))
    manifest.append(write_wav("boss_phase.wav", synth_meteor(0.65)))
    manifest.append(write_wav("pvp_duel.wav", synth_tone_seq([(0.0, 0.12, 440.0), (0.09, 0.12, 587.3), (0.18, 0.26, 880.0)], "synth")))
    # Phase 5 (v2.1.0-rc1) — 4 additional tutorial & progression SFX (total: 24 WAVs)
    manifest.append(write_wav("tutorial_open.wav", synth_tone_seq([(0.0, 0.11, 587.3), (0.055, 0.16, 880.0)], "bell")))
    manifest.append(write_wav("tutorial_step.wav", synth_tone_seq([(0.0, 0.12, 523.3), (0.06, 0.14, 659.3), (0.12, 0.24, 987.8)], "bell")))
    manifest.append(write_wav("tutorial_complete.wav", synth_tone_seq([(0.0, 0.22, 523.3), (0.08, 0.24, 659.3), (0.16, 0.28, 784.0), (0.24, 0.34, 1046.5), (0.34, 0.58, 1318.5)], "bell")))
    manifest.append(write_wav("milestone_claim.wav", synth_tone_seq([(0.0, 0.15, 659.3), (0.07, 0.18, 880.0), (0.15, 0.22, 1174.7), (0.24, 0.38, 1318.5)], "bell")))
    # Phase 7 (v2.3.0-rc1) — 12 additional original WAVs: 4 biome ambiences, 4 creature moods, 4 cinematic fanfares (total: 36 WAVs)
    def synth_biome_pad(freqs, duration=4.0, amp=0.14):
        n = int(SAMPLE_RATE * duration)
        out = []
        for i in range(n):
            t = i / SAMPLE_RATE
            lfo = 0.72 + 0.28 * math.sin(2.0 * math.pi * (t / duration))
            s = sum(math.sin(2.0 * math.pi * f * t) for f in freqs) / max(1, len(freqs))
            fade = min(1.0, i / (SAMPLE_RATE * 0.15), (n - 1 - i) / (SAMPLE_RATE * 0.15))
            out.append(s * amp * lfo * fade)
        return out

    manifest.append(write_wav("ambient_solar_spire.wav", synth_biome_pad([220.0, 277.18, 329.63, 440.0], 4.0, 0.13)))
    manifest.append(write_wav("ambient_cryo_vault.wav", synth_biome_pad([392.0, 493.88, 587.33, 783.99], 4.0, 0.11)))
    manifest.append(write_wav("ambient_verdant_dome.wav", synth_biome_pad([261.63, 329.63, 392.0, 523.25], 4.0, 0.12)))
    manifest.append(write_wav("ambient_void_caldera.wav", synth_biome_pad([110.0, 146.83, 164.81, 220.0], 4.0, 0.14)))
    manifest.append(write_wav("creature_happy.wav", synth_tone_seq([(0.0, 0.08, 784.0), (0.06, 0.09, 987.8), (0.12, 0.15, 1174.7)], "bell")))
    manifest.append(write_wav("creature_eat.wav", synth_tone_seq([(0.0, 0.06, 330.0), (0.07, 0.06, 440.0), (0.14, 0.09, 523.3)], "synth")))
    manifest.append(write_wav("creature_sleep.wav", synth_tone_seq([(0.0, 0.26, 329.6), (0.18, 0.34, 261.6)], "bell")))
    manifest.append(write_wav("creature_surprise.wav", synth_sweep(0.24, 480, 1320)))
    manifest.append(write_wav("rare_discovery_fanfare.wav", synth_tone_seq([(0.0, 0.22, 523.3), (0.09, 0.24, 659.3), (0.18, 0.28, 784.0), (0.28, 0.32, 1046.5), (0.38, 0.62, 1568.0)], "bell")))
    manifest.append(write_wav("evolution_cinematic.wav", synth_tone_seq([(0.0, 0.26, 261.6), (0.12, 0.26, 329.6), (0.24, 0.28, 392.0), (0.36, 0.32, 523.3), (0.48, 0.38, 659.3), (0.60, 0.68, 1046.5)], "synth")))
    manifest.append(write_wav("base_tier_upgrade.wav", synth_tone_seq([(0.0, 0.18, 392.0), (0.10, 0.20, 493.9), (0.20, 0.24, 587.3), (0.30, 0.48, 784.0)], "synth")))
    manifest.append(write_wav("event_victory_fanfare.wav", synth_tone_seq([(0.0, 0.18, 523.3), (0.10, 0.18, 659.3), (0.20, 0.18, 784.0), (0.30, 0.22, 1046.5), (0.44, 0.60, 1318.5)], "bell")))

    manifest_path = os.path.join(OUT_DIR, "MANIFEST.json")
    with open(manifest_path, "w", encoding="utf-8") as mf:
        json.dump(
            {
                "project": "STEAL & SURVIVE 2027",
                "license": "Original procedural audio — royalty-free / owned by project creator",
                "uploadInstructions": "Open Roblox Studio -> View -> Asset Manager -> Audio -> Bulk Import assets/audio/*.wav, then paste rbxassetid://<ID> into src/shared/Config/AudioConfig.luau.",
                "assets": manifest,
            },
            mf,
            indent=2,
        )
    print(f"[generate-audio] Generated {len(manifest)} original WAV files in {OUT_DIR}")


if __name__ == "__main__":
    main()
