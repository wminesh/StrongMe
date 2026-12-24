import type { AudioCueStyle } from '../types/models';

export type AudioCueType =
  | 'workoutStart'
  | 'workoutFinish'
  | 'prFanfare'
  | 'exerciseComplete'
  | 'restComplete'
  | 'restTick';

export interface AudioCueOptions {
  enabled?: boolean;
  volume?: number;
  style?: AudioCueStyle;
  haptics?: boolean;
}

interface ToneStep {
  frequency: number;
  startOffsetSec: number;
  durationSec: number;
  gain: number;
}

const CUE_SEQUENCES: Record<AudioCueType, ToneStep[]> = {
  workoutStart: [
    { frequency: 523.25, startOffsetSec: 0, durationSec: 0.16, gain: 0.72 }, // C5
    { frequency: 659.25, startOffsetSec: 0.11, durationSec: 0.24, gain: 0.82 }, // E5
  ],
  workoutFinish: [
    { frequency: 523.25, startOffsetSec: 0, durationSec: 0.16, gain: 0.72 }, // C5
    { frequency: 659.25, startOffsetSec: 0.11, durationSec: 0.16, gain: 0.78 }, // E5
    { frequency: 783.99, startOffsetSec: 0.22, durationSec: 0.34, gain: 0.88 }, // G5
  ],
  prFanfare: [
    { frequency: 523.25, startOffsetSec: 0, durationSec: 0.14, gain: 0.74 }, // C5
    { frequency: 659.25, startOffsetSec: 0.1, durationSec: 0.14, gain: 0.78 }, // E5
    { frequency: 783.99, startOffsetSec: 0.2, durationSec: 0.16, gain: 0.84 }, // G5
    { frequency: 1046.5, startOffsetSec: 0.32, durationSec: 0.42, gain: 0.92 }, // C6
  ],
  exerciseComplete: [
    { frequency: 587.33, startOffsetSec: 0, durationSec: 0.12, gain: 0.58 }, // D5
    { frequency: 880, startOffsetSec: 0.09, durationSec: 0.2, gain: 0.68 }, // A5
  ],
  restComplete: [
    { frequency: 880, startOffsetSec: 0, durationSec: 0.16, gain: 0.82 }, // A5
    { frequency: 880, startOffsetSec: 0.19, durationSec: 0.24, gain: 0.88 }, // A5
  ],
  restTick: [
    { frequency: 659.25, startOffsetSec: 0, durationSec: 0.07, gain: 0.42 }, // E5 soft pip
  ],
};

const HAPTIC_PATTERNS: Record<AudioCueType, number | number[]> = {
  workoutStart: [60, 40, 80],
  workoutFinish: [90, 60, 120],
  prFanfare: [80, 50, 80, 50, 180],
  exerciseComplete: 50,
  restComplete: [120, 80, 180],
  restTick: 20,
};

let sharedCtx: AudioContext | null = null;
let sharedCompressor: DynamicsCompressorNode | null = null;

function getAudioContext(): AudioContext | null {
  if (typeof window === 'undefined') return null;
  const Ctor =
    window.AudioContext ??
    (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext;
  if (!Ctor) return null;
  if (!sharedCtx) {
    sharedCtx = new Ctor();
    sharedCompressor = sharedCtx.createDynamicsCompressor();
    sharedCompressor.threshold.setValueAtTime(-10, sharedCtx.currentTime);
    sharedCompressor.knee.setValueAtTime(12, sharedCtx.currentTime);
    sharedCompressor.ratio.setValueAtTime(6, sharedCtx.currentTime);
    sharedCompressor.attack.setValueAtTime(0.003, sharedCtx.currentTime);
    sharedCompressor.release.setValueAtTime(0.15, sharedCtx.currentTime);
    sharedCompressor.connect(sharedCtx.destination);
  }
  return sharedCtx;
}

/** Resumes and primes the shared AudioContext during a user gesture (required for iOS standalone PWAs). */
export function unlockAudioContext(): void {
  try {
    const ctx = getAudioContext();
    if (!ctx) return;
    if (ctx.state !== 'running') {
      void ctx.resume();
    }
    const buf = ctx.createBuffer(1, 1, 22050);
    const src = ctx.createBufferSource();
    src.buffer = buf;
    src.connect(ctx.destination);
    src.start(0);
  } catch {
    // Ignore audio context errors on restricted environments
  }
}

/** Triggers a short haptic pulse on supported mobile browsers. */
export function triggerHaptic(cue: AudioCueType): void {
  try {
    if (typeof navigator !== 'undefined' && typeof navigator.vibrate === 'function') {
      navigator.vibrate(HAPTIC_PATTERNS[cue]);
    }
  } catch {
    // Ignore vibration errors
  }
}

function scheduleToneStep(
  ctx: AudioContext,
  target: AudioNode,
  step: ToneStep,
  baseTime: number,
  clampedVol: number,
  style: AudioCueStyle
): void {
  const start = baseTime + step.startOffsetSec;
  const duration = style === 'bell' ? step.durationSec * 1.35 : step.durationSec;
  const end = start + duration;
  const peakGain = Math.max(0.001, step.gain * clampedVol);

  const primaryType: OscillatorType =
    style === 'beep' ? 'square' : style === 'bell' ? 'sine' : 'triangle';

  const osc = ctx.createOscillator();
  const gainNode = ctx.createGain();
  osc.type = primaryType;
  osc.frequency.setValueAtTime(step.frequency, start);

  // Keep square-wave 'beep' slightly softer so it doesn't sound harsh
  const primaryPeak = style === 'beep' ? peakGain * 0.45 : peakGain;
  gainNode.gain.setValueAtTime(0.0001, start);
  gainNode.gain.exponentialRampToValueAtTime(Math.max(0.001, primaryPeak), start + 0.01);
  gainNode.gain.exponentialRampToValueAtTime(0.0001, end);

  osc.connect(gainNode);
  gainNode.connect(target);
  osc.start(start);
  osc.stop(end + 0.02);

  // Add harmonic overtone for 'chime' (2x octave) and 'bell' (2x + 3x harmonics)
  if (style === 'chime' || style === 'bell') {
    const overtone = ctx.createOscillator();
    const overtoneGain = ctx.createGain();
    overtone.type = 'sine';
    overtone.frequency.setValueAtTime(step.frequency * 2, start);

    const harmonicRatio = style === 'bell' ? 0.35 : 0.22;
    overtoneGain.gain.setValueAtTime(0.0001, start);
    overtoneGain.gain.exponentialRampToValueAtTime(
      Math.max(0.001, peakGain * harmonicRatio),
      start + 0.01
    );
    overtoneGain.gain.exponentialRampToValueAtTime(0.0001, end);

    overtone.connect(overtoneGain);
    overtoneGain.connect(target);
    overtone.start(start);
    overtone.stop(end + 0.02);
  }
}

/** Plays a synthesized audio cue and optional haptic pulse. */
export function playAudioCue(cue: AudioCueType, options: AudioCueOptions = {}): void {
  const { enabled = true, volume = 1, style = 'chime', haptics = false } = options;
  if (haptics) {
    triggerHaptic(cue);
  }
  if (!enabled) return;

  const clampedVol = Math.max(0, Math.min(1, volume));
  if (clampedVol <= 0) return;

  try {
    const ctx = getAudioContext();
    if (!ctx) return;

    const scheduleNotes = () => {
      const baseTime = ctx.currentTime + 0.01;
      const target = sharedCompressor ?? ctx.destination;
      for (const step of CUE_SEQUENCES[cue]) {
        scheduleToneStep(ctx, target, step, baseTime, clampedVol, style);
      }
    };

    if (ctx.state !== 'running') {
      void ctx.resume().then(scheduleNotes).catch(() => {});
    } else {
      scheduleNotes();
    }
  } catch {
    // Ignore audio playback errors
  }
}
