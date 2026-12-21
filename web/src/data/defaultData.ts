import exercisesRaw from './exercises.v1.json';
import type { Exercise, ExerciseKind, WarmupFocus, WorkoutTemplate } from '../types/models';
import { createEmptySet } from '../utils/workoutLogic';
import { createWarmupItemsFromPreset } from './warmupPresets';

const VALID_KINDS: Set<string> = new Set([
  'Weight & reps',
  'Bodyweight',
  'Assisted bodyweight',
  'Duration',
  'Distance & duration',
  'Weight & duration',
]);

export function loadDefaultExercises(): Exercise[] {
  const list = exercisesRaw as Array<Record<string, unknown>>;
  return list.map((raw) => {
    const kindStr = typeof raw.kind === 'string' && VALID_KINDS.has(raw.kind)
      ? (raw.kind as ExerciseKind)
      : 'Weight & reps';

    return {
      id: String(raw.id ?? crypto.randomUUID()),
      name: String(raw.name ?? 'Exercise'),
      aliases: Array.isArray(raw.aliases) ? raw.aliases.map(String) : [],
      muscleGroup: String(raw.muscleGroup ?? 'Other'),
      secondaryMuscles: Array.isArray(raw.secondaryMuscles) ? raw.secondaryMuscles.map(String) : [],
      equipment: String(raw.equipment ?? 'Other'),
      category: raw.category ? String(raw.category) : String(raw.equipment ?? 'Other'),
      kind: kindStr,
      instructions: Array.isArray(raw.instructions) ? raw.instructions.map(String) : [],
      imageAsset: typeof raw.imageAsset === 'string' && raw.imageAsset ? raw.imageAsset : undefined,
      isCustom: false,
      archived: false,
    };
  });
}

interface DefaultRoutineItem {
  id: string;
  keywords: string[];
  sets?: number;
}

interface DefaultRoutineSpec {
  id: string;
  name: string;
  notes: string;
  warmupFocus: WarmupFocus;
  items: DefaultRoutineItem[];
}

const DEFAULT_ROUTINE_SPECS: DefaultRoutineSpec[] = [
  {
    id: 'template-push-day',
    name: 'Push Day - Chest, Shoulders & Triceps',
    notes: 'Heavy compound presses followed by shoulder and tricep isolation.',
    warmupFocus: 'Push',
    items: [
      { id: 'bench-press-barbell', keywords: ['Bench Press (Barbell)', 'Bench Press'], sets: 4 },
      { id: 'incline-bench-press-dumbbell', keywords: ['Incline Bench Press (Dumbbell)', 'Incline Dumbbell'], sets: 3 },
      { id: 'overhead-press-barbell', keywords: ['Overhead Press (Barbell)', 'Overhead Press'], sets: 3 },
      { id: 'pec-deck-machine', keywords: ['Pec Deck (Machine)', 'Chest Fly'], sets: 3 },
      { id: 'lateral-raise-dumbbell', keywords: ['Lateral Raise (Dumbbell)', 'Lateral Raise'], sets: 3 },
      { id: 'tricep-pushdown-cable', keywords: ['Tricep Pushdown (Cable)', 'Tricep Pushdown'], sets: 3 },
    ],
  },
  {
    id: 'template-pull-day',
    name: 'Pull Day - Back & Biceps',
    notes: 'Vertical and horizontal pulls for width and thickness, finished with rear delts and arms.',
    warmupFocus: 'Pull',
    items: [
      { id: 'lat-pulldown-cable', keywords: ['Lat Pulldown (Cable)', 'Lat Pulldown', 'Pull-Up'], sets: 4 },
      { id: 'bent-over-row-barbell', keywords: ['Bent Over Row (Barbell)', 'Barbell Row'], sets: 4 },
      { id: 'seated-cable-row', keywords: ['Seated Cable Row', 'Cable Row'], sets: 3 },
      { id: 'face-pull-cable', keywords: ['Face Pull (Cable)', 'Face Pull'], sets: 3 },
      { id: 'bicep-curl-dumbbell', keywords: ['Bicep Curl (Dumbbell)', 'Dumbbell Curl'], sets: 3 },
      { id: 'hammer-curl-dumbbell', keywords: ['Hammer Curl (Dumbbell)', 'Hammer Curl'], sets: 3 },
    ],
  },
  {
    id: 'template-leg-day',
    name: 'Leg Day - Quads, Posterior & Calves',
    notes: 'Balanced lower-body strength across squats, hip hinges, and isolation.',
    warmupFocus: 'Legs',
    items: [
      { id: 'barbell-back-squat', keywords: ['Barbell Back Squat', 'Back Squat', 'Squat'], sets: 4 },
      { id: 'romanian-deadlift-barbell', keywords: ['Romanian Deadlift (Barbell)', 'Romanian Deadlift'], sets: 4 },
      { id: 'leg-press-machine', keywords: ['Leg Press (Machine)', 'Leg Press'], sets: 3 },
      { id: 'lying-leg-curl-machine', keywords: ['Lying Leg Curl (Machine)', 'Leg Curl'], sets: 3 },
      { id: 'leg-extension-machine', keywords: ['Leg Extension (Machine)', 'Leg Extension'], sets: 3 },
      { id: 'calf-raise-standing', keywords: ['Calf Raise (Standing)', 'Calf Raise'], sets: 4 },
    ],
  },
  {
    id: 'template-upper-body',
    name: 'Upper Body Strength',
    notes: 'Push-pull pairing for chest, back, shoulders, and arms in one session.',
    warmupFocus: 'Upper',
    items: [
      { id: 'bench-press-barbell', keywords: ['Bench Press (Barbell)', 'Bench Press'], sets: 4 },
      { id: 'bent-over-row-barbell', keywords: ['Bent Over Row (Barbell)', 'Barbell Row'], sets: 4 },
      { id: 'shoulder-press-dumbbell', keywords: ['Shoulder Press (Dumbbell)', 'Shoulder Press'], sets: 3 },
      { id: 'pull-up', keywords: ['Pull-Up', 'Lat Pulldown (Cable)'], sets: 3 },
      { id: 'ez-bar-bicep-curl', keywords: ['EZ Bar Bicep Curl', 'Bicep Curl (Barbell)'], sets: 3 },
      { id: 'overhead-tricep-extension-cable', keywords: ['Overhead Tricep Extension (Cable)', 'Skull Crusher'], sets: 3 },
    ],
  },
  {
    id: 'template-lower-core',
    name: 'Lower Body & Core',
    notes: 'Posterior-chain focus with unilateral leg work and core stability.',
    warmupFocus: 'Lower',
    items: [
      { id: 'deadlift-barbell', keywords: ['Deadlift (Barbell)', 'Deadlift'], sets: 3 },
      { id: 'bulgarian-split-squat-dumbbell', keywords: ['Bulgarian Split Squat (Dumbbell)', 'Bulgarian Split Squat'], sets: 3 },
      { id: 'hip-thrust-barbell', keywords: ['Hip Thrust (Barbell)', 'Hip Thrust'], sets: 3 },
      { id: 'leg-extension-machine', keywords: ['Leg Extension (Machine)', 'Leg Extension'], sets: 3 },
      { id: 'calf-raise-seated', keywords: ['Calf Raise (Seated)', 'Calf Raise'], sets: 3 },
      { id: 'hanging-leg-raise', keywords: ['Hanging Leg Raise', 'Cable Crunch', 'Plank'], sets: 3 },
    ],
  },
  {
    id: 'template-full-body',
    name: 'Full Body Essentials',
    notes: 'Complete head-to-toe compound session ideal for 3-day-a-week training.',
    warmupFocus: 'Full body',
    items: [
      { id: 'barbell-back-squat', keywords: ['Barbell Back Squat', 'Squat'], sets: 3 },
      { id: 'bench-press-dumbbell', keywords: ['Bench Press (Dumbbell)', 'Bench Press'], sets: 3 },
      { id: 'lat-pulldown-cable', keywords: ['Lat Pulldown (Cable)', 'Lat Pulldown'], sets: 3 },
      { id: 'romanian-deadlift-dumbbell', keywords: ['Romanian Deadlift (Dumbbell)', 'Romanian Deadlift'], sets: 3 },
      { id: 'lateral-raise-dumbbell', keywords: ['Lateral Raise (Dumbbell)', 'Lateral Raise'], sets: 3 },
      { id: 'cable-crunch', keywords: ['Cable Crunch', 'Plank'], sets: 3 },
    ],
  },
  {
    id: 'template-arms-shoulders',
    name: 'Shoulders & Arms Hypertrophy',
    notes: 'High-volume isolation work for delts, biceps, and triceps.',
    warmupFocus: 'Upper',
    items: [
      { id: 'arnold-press-dumbbell', keywords: ['Arnold Press (Dumbbell)', 'Shoulder Press'], sets: 3 },
      { id: 'lateral-raise-cable', keywords: ['Lateral Raise (Cable)', 'Lateral Raise'], sets: 3 },
      { id: 'rear-delt-fly-dumbbell', keywords: ['Rear Delt Fly (Dumbbell)', 'Face Pull'], sets: 3 },
      { id: 'incline-bicep-curl-dumbbell', keywords: ['Incline Bicep Curl (Dumbbell)', 'Bicep Curl'], sets: 3 },
      { id: 'skull-crusher-barbell', keywords: ['Skull Crusher (Barbell)', 'Skull Crusher'], sets: 3 },
      { id: 'hammer-curl-cable', keywords: ['Hammer Curl (Cable)', 'Hammer Curl'], sets: 3 },
    ],
  },
];

export const LEGACY_DEFAULT_TEMPLATE_IDS = new Set([
  'template-push-day',
  'template-pull-day',
  'template-leg-day',
]);

export function buildDefaultTemplates(exercises: Exercise[]): WorkoutTemplate[] {
  const activeExercises = exercises.filter((e) => !e.archived);
  const byId = new Map(activeExercises.map((e) => [e.id, e]));

  const pick = (item: DefaultRoutineItem): Exercise | undefined => {
    const exact = byId.get(item.id);
    if (exact) return exact;
    for (const kw of item.keywords) {
      const found = activeExercises.find((e) =>
        e.name.toLowerCase().includes(kw.toLowerCase())
      );
      if (found) return found;
    }
    return undefined;
  };

  const now = new Date().toISOString();
  const templates: WorkoutTemplate[] = [];

  for (const spec of DEFAULT_ROUTINE_SPECS) {
    const routineExercises = spec.items
      .map((item, pos) => {
        const ex = pick(item);
        if (!ex) return null;
        const setsCount = item.sets ?? 3;
        return {
          id: crypto.randomUUID(),
          exerciseID: ex.id,
          position: pos,
          orderIndex: pos,
          plannedSets: setsCount,
          sets: Array.from({ length: setsCount }, (_, i) => createEmptySet(i, ex.kind)),
        };
      })
      .filter(Boolean) as WorkoutTemplate['exercises'];

    if (routineExercises.length > 0) {
      templates.push({
        id: spec.id,
        name: spec.name,
        notes: spec.notes,
        exercises: routineExercises,
        warmup: createWarmupItemsFromPreset(spec.warmupFocus),
        createdAt: now,
      });
    }
  }

  return templates;
}

export function mergeDefaultTemplates(
  existing: WorkoutTemplate[] | undefined,
  exercises: Exercise[],
  forceRestore = false
): WorkoutTemplate[] {
  const defaults = buildDefaultTemplates(exercises);
  if (!existing) return defaults;

  const defaultById = new Map(defaults.map((t) => [t.id, t]));

  if (forceRestore) {
    const customTemplates = existing.filter((t) => !defaultById.has(t.id));
    return [...defaults, ...customTemplates];
  }

  const hasAnyNewDefault = existing.some(
    (t) => defaultById.has(t.id) && !LEGACY_DEFAULT_TEMPLATE_IDS.has(t.id)
  );
  const hasUntouchedLegacyDefault = existing.some(
    (t) =>
      LEGACY_DEFAULT_TEMPLATE_IDS.has(t.id) &&
      t.exercises.length <= 3 &&
      !t.lastUsedAt
  );

  if (hasAnyNewDefault || !hasUntouchedLegacyDefault) {
    return existing;
  }

  const updated = existing.map((t) => {
    if (
      LEGACY_DEFAULT_TEMPLATE_IDS.has(t.id) &&
      t.exercises.length <= 3 &&
      !t.lastUsedAt
    ) {
      return defaultById.get(t.id) ?? t;
    }
    return t;
  });

  const existingIds = new Set(updated.map((t) => t.id));
  for (const def of defaults) {
    if (!existingIds.has(def.id)) {
      updated.push(def);
    }
  }

  return updated;
}
