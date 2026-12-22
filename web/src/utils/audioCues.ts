export type AudioCueType = 'workoutStart' | 'workoutFinish' | 'restComplete';

interface ToneStep {
  frequency: number;
  startOffsetSec: number;
  durationSec: number;
  gain: number;
  type?: OscillatorType;
}

const CUE_SEQUENCES: Record<AudioCueType, ToneStep[]> = {
  workoutStart: [
    { frequency: 523.25, startOffsetSec: 0, durationSec: 0.14, gain: 0.16, type: 'triangle' }, // C5
    { frequency: 659.25, startOffsetSec: 0.11, durationSec: 0.22, gain: 0.18, type: 'triangle' }, // E5
  ],
  workoutFinish: [
    { frequency: 523.25, startOffsetSec: 0, durationSec: 0.15, gain: 0.16, type: 'triangle' }, // C5
    { frequency: 659.25, startOffsetSec: 0.11, durationSec: 0.15, gain: 0.17, type: 'triangle' }, // E5
    { frequency: 783.99, startOffsetSec: 0.22, durationSec: 0.32, gain: 0.2, type: 'triangle' }, // G5
  ],
  restComplete: [
    { frequency: 880, startOffsetSec: 0, durationSec: 0.14, gain: 0.2, type: 'sine' }, // A5
    { frequency: 880, startOffsetSec: 0.19, durationSec: 0.22, gain: 0.22, type: 'sine' }, // A5
  ],
};

let sharedCtx: AudioContext | null = null;

function getAudioContext(): AudioContext | null {
  if (typeof window === 'undefined') return null;
  const Ctor =
    window.AudioContext ??
    (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext;
  if (!Ctor) return null;
  if (!sharedCtx) {
    sharedCtx = new Ctor();
  }
  return sharedCtx;
}

/** Resumes the shared AudioContext during a user gesture so later timer cues can play. */
export function unlockAudioContext(): void {
  try {
    const ctx = getAudioContext();
    if (ctx && ctx.state === 'suspended') {
      void ctx.resume();
    }
  } catch {
    // Ignore audio context errors on restricted environments
  }
}

/** Plays a short synthesized audio cue using the Web Audio API. */
export function playAudioCue(cue: AudioCueType, enabled = true): void {
  if (!enabled) return;
  try {
    const ctx = getAudioContext();
    if (!ctx) return;

    const scheduleNotes = () => {
      const baseTime = ctx.currentTime + 0.01;
      for (const step of CUE_SEQUENCES[cue]) {
        const osc = ctx.createOscillator();
        const gainNode = ctx.createGain();
        const start = baseTime + step.startOffsetSec;
        const end = start + step.durationSec;

        osc.type = step.type ?? 'sine';
        osc.frequency.setValueAtTime(step.frequency, start);

        gainNode.gain.setValueAtTime(0.0001, start);
        gainNode.gain.exponentialRampToValueAtTime(step.gain, start + 0.015);
        gainNode.gain.exponentialRampToValueAtTime(0.0001, end);

        osc.connect(gainNode);
        gainNode.connect(ctx.destination);

        osc.start(start);
        osc.stop(end + 0.02);
      }
    };

    if (ctx.state === 'suspended') {
      void ctx.resume().then(scheduleNotes).catch(() => {});
    } else {
      scheduleNotes();
    }
  } catch {
    // Ignore audio playback errors
  }
}
