import type { Exercise, MuscleRegion, WarmupFocus, WarmupItem } from '../types/models';

export interface WarmupPreset {
  id: string;
  name: string;
  focus: WarmupFocus;
  estimatedMinutes: number;
  description: string;
  items: Omit<WarmupItem, 'id' | 'completed'>[];
}

export const WARMUP_PRESETS: WarmupPreset[] = [
  {
    id: 'general-dynamic',
    name: 'Quick Dynamic Warm-Up',
    focus: 'General',
    estimatedMinutes: 5,
    description: 'Pulse raiser & full-joint mobility before any session',
    items: [
      {
        name: 'Brisk Walk / Jumping Jacks',
        mode: 'duration',
        durationSeconds: 90,
        cue: 'Light pace to elevate heart rate and warm core temp',
      },
      {
        name: "World's Greatest Stretch",
        mode: 'duration',
        durationSeconds: 60,
        cue: 'Alternate sides with a thoracic reach at the top',
      },
      {
        name: 'Cat-Cow Spine Flow',
        mode: 'reps',
        reps: 10,
        cue: 'Smoothly articulate upper and lower back with breath',
      },
      {
        name: 'Arm Circles & Shoulder Rolls',
        mode: 'duration',
        durationSeconds: 40,
        cue: '20s forward, 20s backward with relaxed traps',
      },
      {
        name: 'Bodyweight Squats',
        mode: 'reps',
        reps: 12,
        cue: 'Controlled depth, knees tracking over toes',
      },
    ],
  },
  {
    id: 'push-upper',
    name: 'Push & Shoulder Prep',
    focus: 'Push',
    estimatedMinutes: 5,
    description: 'Rotator cuff, scapular stability & chest/triceps activation',
    items: [
      {
        name: 'Light Cardio Ramp (Row / Bike)',
        mode: 'duration',
        durationSeconds: 90,
        cue: 'Easy conversational pace to get blood flowing',
      },
      {
        name: 'Arm Circles & Cross-Body Swings',
        mode: 'duration',
        durationSeconds: 45,
        cue: 'Gradually widen range of motion without shrugging',
      },
      {
        name: 'Band Pull-Aparts (or Wall Slides)',
        mode: 'reps',
        reps: 15,
        cue: 'Squeeze shoulder blades together, keep ribs down',
      },
      {
        name: 'Scapular Push-Ups',
        mode: 'reps',
        reps: 12,
        cue: 'Arms locked straight; protract and retract shoulder blades',
      },
      {
        name: 'Incline / Knee Push-Ups',
        mode: 'reps',
        reps: 10,
        cue: '2-second lowering tempo to prime chest and triceps',
      },
    ],
  },
  {
    id: 'pull-upper',
    name: 'Pull & Back Prep',
    focus: 'Pull',
    estimatedMinutes: 5,
    description: 'Thoracic rotation, lat lengthening & scapular retraction',
    items: [
      {
        name: 'Light Row / Ski / Bike',
        mode: 'duration',
        durationSeconds: 90,
        cue: 'Steady rhythm to warm upper back and grip',
      },
      {
        name: 'Thoracic Open-Book Rotations',
        mode: 'reps',
        reps: 10,
        cue: '5 per side; follow hand with your eyes',
      },
      {
        name: 'Band Pull-Aparts / Face Pulls',
        mode: 'reps',
        reps: 15,
        cue: 'Lead with elbows, externally rotate at the end',
      },
      {
        name: 'Dead Hang (or Lat Stretch)',
        mode: 'duration',
        durationSeconds: 30,
        cue: 'Relax shoulders up toward ears, breathe into lats',
      },
      {
        name: 'Scapular Pull-Ups',
        mode: 'reps',
        reps: 10,
        cue: 'Pull shoulder blades down and back without bending elbows',
      },
    ],
  },
  {
    id: 'legs-lower',
    name: 'Lower Body & Hip Prep',
    focus: 'Legs',
    estimatedMinutes: 6,
    description: 'Hip mobility, glute activation & knee/ankle prep',
    items: [
      {
        name: 'Light Bike / Treadmill Walk',
        mode: 'duration',
        durationSeconds: 120,
        cue: 'Easy cadence to warm knees, hips, and ankles',
      },
      {
        name: 'Leg Swings (Front & Side)',
        mode: 'reps',
        reps: 12,
        cue: '12 each direction per leg; stay tall through torso',
      },
      {
        name: '90/90 Hip Switches',
        mode: 'reps',
        reps: 10,
        cue: 'Controlled internal and external hip rotation',
      },
      {
        name: 'Glute Bridges',
        mode: 'reps',
        reps: 15,
        cue: 'Pause 1s at top, drive through heels without arching low back',
      },
      {
        name: 'Bodyweight Squats + Calf Raises',
        mode: 'reps',
        reps: 12,
        cue: 'Sit into bottom for 1s to open ankles and hips',
      },
    ],
  },
  {
    id: 'upper-combined',
    name: 'Upper Body Prep',
    focus: 'Upper',
    estimatedMinutes: 5,
    description: 'Balanced shoulder, thoracic & scapular warm-up',
    items: [
      {
        name: 'Light Cardio / Jumping Jacks',
        mode: 'duration',
        durationSeconds: 90,
        cue: 'Elevate heart rate and warm upper torso',
      },
      {
        name: 'Shoulder Dislocates / Arm Circles',
        mode: 'reps',
        reps: 12,
        cue: 'Wide grip with band or towel, slow overhead arc',
      },
      {
        name: 'Band Pull-Aparts',
        mode: 'reps',
        reps: 15,
        cue: 'Engage rear delts and mid-back',
      },
      {
        name: 'Thoracic Rotations',
        mode: 'reps',
        reps: 10,
        cue: '5 per side with controlled breathing',
      },
      {
        name: 'Scapular Push-Ups',
        mode: 'reps',
        reps: 12,
        cue: 'Prime serratus and shoulder stability',
      },
    ],
  },
  {
    id: 'lower-combined',
    name: 'Lower Body Prep',
    focus: 'Lower',
    estimatedMinutes: 6,
    description: 'Hips, glutes, hamstrings & ankle mobility',
    items: [
      {
        name: 'Light Bike / Incline Walk',
        mode: 'duration',
        durationSeconds: 120,
        cue: 'Warm lower-body joints before loading',
      },
      {
        name: "World's Greatest Stretch",
        mode: 'duration',
        durationSeconds: 60,
        cue: 'Deep lunge with hamstring floss and twist',
      },
      {
        name: 'Glute Bridges',
        mode: 'reps',
        reps: 15,
        cue: 'Activate glutes before squats or hinges',
      },
      {
        name: 'Bodyweight Good Mornings',
        mode: 'reps',
        reps: 12,
        cue: 'Soft knees, push hips back to wake hamstrings',
      },
      {
        name: 'Ankle Knee-to-Wall Rocks',
        mode: 'reps',
        reps: 10,
        cue: 'Keep heel planted, drive knee over toes',
      },
    ],
  },
  {
    id: 'full-body',
    name: 'Full Body Activation',
    focus: 'Full body',
    estimatedMinutes: 6,
    description: 'Head-to-toe mobility, core bracing & pulse raiser',
    items: [
      {
        name: 'Light Cardio Ramp',
        mode: 'duration',
        durationSeconds: 120,
        cue: 'Bike, row, or brisk incline walk',
      },
      {
        name: "World's Greatest Stretch",
        mode: 'duration',
        durationSeconds: 60,
        cue: 'Alternate sides, open hips and thoracic spine',
      },
      {
        name: 'Band Pull-Aparts',
        mode: 'reps',
        reps: 15,
        cue: 'Prime upper back and posture',
      },
      {
        name: 'Glute Bridges',
        mode: 'reps',
        reps: 12,
        cue: 'Activate posterior chain',
      },
      {
        name: 'Dead Bug / Plank Brace',
        mode: 'duration',
        durationSeconds: 40,
        cue: 'Engage deep core without holding breath',
      },
    ],
  },
];

export function getWarmupPreset(focus: WarmupFocus): WarmupPreset {
  return WARMUP_PRESETS.find((p) => p.focus === focus) ?? WARMUP_PRESETS[0];
}

export function createWarmupItemsFromPreset(focus: WarmupFocus): WarmupItem[] {
  const preset = getWarmupPreset(focus);
  return preset.items.map((item) => ({
    ...item,
    id: crypto.randomUUID(),
    completed: false,
  }));
}

export function resetWarmupItems(items?: WarmupItem[]): WarmupItem[] | undefined {
  if (!items || items.length === 0) return undefined;
  return items.map((item) => ({
    ...item,
    id: crypto.randomUUID(),
    completed: false,
  }));
}

export function inferWarmupFocusFromRegions(regions: MuscleRegion[]): WarmupFocus {
  if (regions.length === 0) return 'General';
  const set = new Set(regions);
  const pushSet: MuscleRegion[] = ['Chest', 'Shoulders', 'Triceps'];
  const pullSet: MuscleRegion[] = ['Upper Back & Traps', 'Lats', 'Biceps', 'Forearms', 'Lower Back'];
  const legSet: MuscleRegion[] = ['Glutes', 'Quads', 'Hamstrings', 'Calves'];

  const hasPush = pushSet.some((r) => set.has(r));
  const hasPull = pullSet.some((r) => set.has(r));
  const hasLegs = legSet.some((r) => set.has(r));

  if ((hasPush || hasPull) && hasLegs) return 'Full body';
  if (hasLegs) return 'Legs';
  if (hasPush && hasPull) return 'Upper';
  if (hasPush) return 'Push';
  if (hasPull) return 'Pull';
  return 'General';
}

export function inferWarmupFocusFromExercises(exercises: Exercise[]): WarmupFocus {
  if (exercises.length === 0) return 'General';
  const groups = exercises.map((e) => e.muscleGroup.toLowerCase());
  const hasPush = groups.some((g) => g.includes('chest') || g.includes('shoulder') || g.includes('tricep'));
  const hasPull = groups.some((g) => g.includes('back') || g.includes('lat') || g.includes('bicep') || g.includes('trap'));
  const hasLegs = groups.some(
    (g) => g.includes('quad') || g.includes('hamstring') || g.includes('glute') || g.includes('calf') || g.includes('leg')
  );

  if ((hasPush || hasPull) && hasLegs) return 'Full body';
  if (hasLegs) return 'Legs';
  if (hasPush && hasPull) return 'Upper';
  if (hasPush) return 'Push';
  if (hasPull) return 'Pull';
  return 'General';
}
