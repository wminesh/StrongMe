import exercisesRaw from './exercises.v1.json';
import type { Exercise, ExerciseKind, WorkoutTemplate } from '../types/models';
import { createEmptySet } from '../utils/workoutLogic';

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
      isCustom: false,
      archived: false,
    };
  });
}

export function buildDefaultTemplates(exercises: Exercise[]): WorkoutTemplate[] {
  const pick = (keywords: string[], fallbackIndex: number): Exercise | undefined => {
    for (const kw of keywords) {
      const found = exercises.find(
        (e) => !e.archived && e.name.toLowerCase().includes(kw.toLowerCase())
      );
      if (found) return found;
    }
    return exercises[fallbackIndex];
  };

  const makeWEx = (keywords: string[], fallbackIdx: number, pos: number, setsCount = 3) => {
    const ex = pick(keywords, fallbackIdx);
    if (!ex) return null;
    return {
      id: crypto.randomUUID(),
      exerciseID: ex.id,
      position: pos,
      orderIndex: pos,
      plannedSets: setsCount,
      sets: Array.from({ length: setsCount }, (_, i) => createEmptySet(i, ex.kind)),
    };
  };

  const now = new Date().toISOString();
  const templates: WorkoutTemplate[] = [];

  const pushEx = [
    makeWEx(['Barbell Bench Press', 'Bench Press'], 0, 0),
    makeWEx(['Incline Dumbbell', 'Incline Bench'], 1, 1),
    makeWEx(['Triceps Pushdown', 'Tricep Pushdown', 'Tricep'], 2, 2),
  ].filter(Boolean) as WorkoutTemplate['exercises'];

  if (pushEx.length > 0) {
    templates.push({
      id: 'template-push-day',
      name: 'Push Day - Chest & Triceps',
      notes: 'Focus on controlled eccentrics and full range of motion.',
      exercises: pushEx,
      createdAt: now,
    });
  }

  const pullEx = [
    makeWEx(['Pull-Up', 'Lat Pulldown'], 3, 0),
    makeWEx(['Barbell Row', 'Bent Over Row', 'Row'], 4, 1),
    makeWEx(['Barbell Curl', 'Dumbbell Curl', 'Curl'], 5, 2),
  ].filter(Boolean) as WorkoutTemplate['exercises'];

  if (pullEx.length > 0) {
    templates.push({
      id: 'template-pull-day',
      name: 'Pull Day - Back & Biceps',
      notes: 'Drive elbows back and squeeze at peak contraction.',
      exercises: pullEx,
      createdAt: now,
    });
  }

  const legEx = [
    makeWEx(['Barbell Squat', 'Back Squat', 'Squat'], 6, 0),
    makeWEx(['Romanian Deadlift', 'Deadlift'], 7, 1),
    makeWEx(['Calf Raise'], 8, 2),
  ].filter(Boolean) as WorkoutTemplate['exercises'];

  if (legEx.length > 0) {
    templates.push({
      id: 'template-leg-day',
      name: 'Legs & Core Strength',
      notes: 'Brace core tightly on every working set.',
      exercises: legEx,
      createdAt: now,
    });
  }

  return templates;
}
