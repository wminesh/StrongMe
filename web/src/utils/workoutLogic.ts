import type {
  Exercise,
  ExerciseKind,
  LoggedSet,
  WeightUnit,
  Workout,
  WorkoutExercise,
} from '../types/models';

export const KG_TO_LB = 2.20462;

export function unitMultiplier(unit: WeightUnit): number {
  return unit === 'kg' ? 1.0 : KG_TO_LB;
}

export function convertToDisplay(kg: number | null | undefined, unit: WeightUnit): number | null {
  if (kg === null || kg === undefined) return null;
  const converted = kg * unitMultiplier(unit);
  return Math.round(converted * 10) / 10;
}

export function convertToKg(displayValue: number | null | undefined, unit: WeightUnit): number | null {
  if (displayValue === null || displayValue === undefined) return null;
  const inKg = displayValue / unitMultiplier(unit);
  return Math.round(inKg * 100) / 100;
}

export function formatWeight(kg: number | null | undefined, unit: WeightUnit): string {
  if (kg === null || kg === undefined) return '--';
  const display = kg * unitMultiplier(unit);
  if (Math.abs(Math.round(display) - display) < 0.05) {
    return `${Math.round(display)} ${unit}`;
  }
  return `${display.toFixed(1)} ${unit}`;
}

export function formatWeightNumber(kg: number | null | undefined, unit: WeightUnit): string {
  if (kg === null || kg === undefined) return '0';
  const display = kg * unitMultiplier(unit);
  if (Math.abs(Math.round(display) - display) < 0.05) {
    return `${Math.round(display)}`;
  }
  return display.toFixed(1);
}

export function defaultWeightStep(unit: WeightUnit): number {
  return unit === 'kg' ? 2.5 : 5.0;
}

export function chipValues(unit: WeightUnit): [number, number] {
  return unit === 'kg' ? [2.5, 5] : [5, 10];
}

export function stepWeight(
  currentKg: number | null | undefined,
  unit: WeightUnit,
  direction: number,
  multiplier = 1
): number {
  const step = defaultWeightStep(unit) * Math.max(1, multiplier);
  const currentDisplay = (currentKg ?? 0) * unitMultiplier(unit);
  const newDisplay = Math.max(0, currentDisplay + direction * step);
  const newKg = newDisplay / unitMultiplier(unit);
  return Math.round(newKg * 100) / 100;
}

export function stepReps(currentReps: number | null | undefined, direction: number, multiplier = 1): number {
  const step = Math.max(1, multiplier);
  return Math.max(0, (currentReps ?? 0) + direction * step);
}

export function stepDuration(
  currentSeconds: number | null | undefined,
  direction: number,
  stepSeconds = 15
): number {
  return Math.max(0, (currentSeconds ?? 0) + direction * stepSeconds);
}

export function stepDistance(
  currentKm: number | null | undefined,
  direction: number,
  stepKm = 0.5
): number {
  const next = Math.max(0, (currentKm ?? 0) + direction * stepKm);
  return Math.round(next * 100) / 100;
}

export interface ExerciseKindFieldConfig {
  hasWeight: boolean;
  hasReps: boolean;
  hasDistance: boolean;
  hasDuration: boolean;
  weightMode: 'standard' | 'added' | 'assisted';
}

export function getExerciseKindFields(kind: ExerciseKind = 'Weight & reps'): ExerciseKindFieldConfig {
  switch (kind) {
    case 'Bodyweight':
      return { hasWeight: true, hasReps: true, hasDistance: false, hasDuration: false, weightMode: 'added' };
    case 'Assisted bodyweight':
      return { hasWeight: true, hasReps: true, hasDistance: false, hasDuration: false, weightMode: 'assisted' };
    case 'Duration':
      return { hasWeight: false, hasReps: false, hasDistance: false, hasDuration: true, weightMode: 'standard' };
    case 'Distance & duration':
      return { hasWeight: false, hasReps: false, hasDistance: true, hasDuration: true, weightMode: 'standard' };
    case 'Weight & duration':
      return { hasWeight: true, hasReps: false, hasDistance: false, hasDuration: true, weightMode: 'standard' };
    case 'Weight & reps':
    default:
      return { hasWeight: true, hasReps: true, hasDistance: false, hasDuration: false, weightMode: 'standard' };
  }
}

export function applyWeightChip(
  currentKg: number | null | undefined,
  chipValueInUnit: number,
  isSubtract: boolean,
  unit: WeightUnit
): number {
  const currentDisplay = (currentKg ?? 0) * unitMultiplier(unit);
  const delta = isSubtract ? -chipValueInUnit : chipValueInUnit;
  const newDisplay = Math.max(0, currentDisplay + delta);
  const newKg = newDisplay / unitMultiplier(unit);
  return Math.round(newKg * 100) / 100;
}

export function createEmptySet(position: number, kind: ExerciseKind, seedFrom?: LoggedSet): LoggedSet {
  const set: LoggedSet = {
    id: crypto.randomUUID(),
    position,
    weight: seedFrom?.weight ?? (kind === 'Weight & reps' || kind === 'Weight & duration' ? 0 : null),
    reps: seedFrom?.reps ?? (kind === 'Weight & reps' || kind === 'Bodyweight' || kind === 'Assisted bodyweight' ? 0 : null),
    distance: seedFrom?.distance ?? (kind === 'Distance & duration' ? 0 : null),
    duration: seedFrom?.duration ?? (kind === 'Duration' || kind === 'Distance & duration' || kind === 'Weight & duration' ? 0 : null),
    rpe: null,
    completed: false,
    isUserEdited: false,
  };
  return set;
}

export interface WorkoutProgress {
  completedSets: number;
  totalSets: number;
  completedExercises: number;
  exercisesWithCompletedSets: number;
  totalExercises: number;
  fraction: number;
  ratioText: string;
  exercisesRatioText: string;
  finishSheetTitle: string;
}

export function calculateProgress(workout: Workout): WorkoutProgress {
  const allSets = workout.exercises.flatMap((e) => e.sets);
  const completedSets = allSets.filter((s) => s.completed).length;
  const totalSets = allSets.length;
  const totalExercises = workout.exercises.length;
  const completedExercises = workout.exercises.filter(
    (e) => e.sets.length > 0 && e.sets.every((s) => s.completed)
  ).length;
  const exercisesWithCompletedSets = workout.exercises.filter((e) =>
    e.sets.some((s) => s.completed)
  ).length;

  return {
    completedSets,
    totalSets,
    completedExercises,
    exercisesWithCompletedSets,
    totalExercises,
    fraction: totalSets > 0 ? completedSets / totalSets : 0,
    ratioText: `${completedSets}/${totalSets}`,
    exercisesRatioText: `${completedExercises} of ${totalExercises}`,
    finishSheetTitle: `Save ${completedSets} of ${totalSets} sets across ${exercisesWithCompletedSets} of ${totalExercises} exercises`,
  };
}

export function totalVolume(
  workout: Workout,
  unit: WeightUnit,
  exercises?: Exercise[]
): number {
  const exMap = exercises ? new Map(exercises.map((e) => [e.id, e])) : null;
  let total = 0;
  for (const ex of workout.exercises) {
    const kind = exMap?.get(ex.exerciseID)?.kind;
    if (kind === 'Assisted bodyweight') continue;
    for (const set of ex.sets) {
      if (set.completed && set.weight != null && set.weight > 0 && set.reps != null && set.reps > 0) {
        total += set.weight * unitMultiplier(unit) * set.reps;
      }
    }
  }
  return Math.round(total * 10) / 10;
}

export interface ExerciseSummaryRecap {
  id: string;
  exerciseName: string;
  completedSetsCount: number;
  plannedSetsCount: number;
  bestSetSummary: string;
  isRecord: boolean;
}

function compareSetsForKind(a: LoggedSet, b: LoggedSet, kind: ExerciseKind): number {
  switch (kind) {
    case 'Duration':
      return (a.duration ?? 0) - (b.duration ?? 0);
    case 'Distance & duration':
      return (a.distance ?? 0) - (b.distance ?? 0) || (a.duration ?? 0) - (b.duration ?? 0);
    case 'Weight & duration':
      return (a.weight ?? 0) - (b.weight ?? 0) || (a.duration ?? 0) - (b.duration ?? 0);
    case 'Assisted bodyweight':
      return (b.weight ?? 0) - (a.weight ?? 0) || (a.reps ?? 0) - (b.reps ?? 0);
    case 'Bodyweight':
    case 'Weight & reps':
    default:
      return (a.weight ?? 0) - (b.weight ?? 0) || (a.reps ?? 0) - (b.reps ?? 0);
  }
}

function hasNonZeroEffort(set: LoggedSet, kind: ExerciseKind): boolean {
  switch (kind) {
    case 'Duration':
      return (set.duration ?? 0) > 0;
    case 'Distance & duration':
      return (set.distance ?? 0) > 0 || (set.duration ?? 0) > 0;
    case 'Weight & duration':
      return (set.weight ?? 0) > 0 || (set.duration ?? 0) > 0;
    case 'Bodyweight':
    case 'Assisted bodyweight':
    case 'Weight & reps':
    default:
      return (set.weight ?? 0) > 0 || (set.reps ?? 0) > 0;
  }
}

export function buildSummaryRecaps(
  workout: Workout,
  exercises: Exercise[],
  pastWorkouts: Workout[],
  unit: WeightUnit
): ExerciseSummaryRecap[] {
  const recaps: ExerciseSummaryRecap[] = [];

  for (const wEx of workout.exercises) {
    const ex = exercises.find((e) => e.id === wEx.exerciseID);
    const exerciseName = ex?.name ?? 'Exercise';
    const kind: ExerciseKind = ex?.kind ?? 'Weight & reps';
    const completedSets = wEx.sets.filter((s) => s.completed);
    if (completedSets.length === 0) continue;

    let bestSet: LoggedSet = completedSets[0];
    for (let i = 1; i < completedSets.length; i++) {
      if (compareSetsForKind(completedSets[i], bestSet, kind) > 0) {
        bestSet = completedSets[i];
      }
    }

    const bestSummary = formatSetFull(bestSet, unit, kind);

    let pastBestSet: LoggedSet | null = null;
    for (const past of pastWorkouts) {
      if (past.id === workout.id) continue;
      for (const pEx of past.exercises) {
        if (pEx.exerciseID !== wEx.exerciseID) continue;
        for (const pSet of pEx.sets) {
          if (!pSet.completed) continue;
          if (!pastBestSet || compareSetsForKind(pSet, pastBestSet, kind) > 0) {
            pastBestSet = pSet;
          }
        }
      }
    }

    const isRecord = pastBestSet
      ? compareSetsForKind(bestSet, pastBestSet, kind) > 0
      : hasNonZeroEffort(bestSet, kind);

    recaps.push({
      id: wEx.id,
      exerciseName,
      completedSetsCount: completedSets.length,
      plannedSetsCount: wEx.sets.length,
      bestSetSummary: bestSummary,
      isRecord,
    });
  }

  return recaps;
}

export function getLastSessionSets(
  exerciseID: string,
  workouts: Workout[]
): LoggedSet[] | null {
  for (const w of workouts) {
    const match = w.exercises.find((e) => e.exerciseID === exerciseID);
    if (match && match.sets.some((s) => s.completed)) {
      return match.sets;
    }
  }
  return null;
}

export function formatSetCompact(
  set: LoggedSet | undefined,
  unit: WeightUnit,
  kind?: ExerciseKind
): string {
  if (!set) return '–';
  if (set.distance != null && set.duration != null) {
    return `${set.distance.toFixed(1)}km·${formatDurationClock(set.duration)}`;
  }
  if (set.weight != null && set.duration != null && set.reps == null) {
    return `${formatWeightNumber(set.weight, unit)}×${formatDurationClock(set.duration)}`;
  }
  if (set.duration != null && set.reps == null) {
    return formatDurationClock(set.duration);
  }
  if (set.weight != null && set.weight > 0 && set.reps != null) {
    const prefix = kind === 'Assisted bodyweight' ? '-' : kind === 'Bodyweight' ? '+' : '';
    return `${prefix}${formatWeightNumber(set.weight, unit)}×${set.reps}`;
  }
  if (kind === 'Bodyweight' && set.reps != null) {
    return `${set.reps} reps`;
  }
  if (set.weight != null && set.reps != null) {
    return `${formatWeightNumber(set.weight, unit)}×${set.reps}`;
  }
  if (set.reps != null) return `${set.reps} reps`;
  if (set.weight != null) return formatWeightNumber(set.weight, unit);
  if (set.distance != null) return `${set.distance.toFixed(1)}km`;
  return '–';
}

export function formatSetFull(
  set: LoggedSet | undefined,
  unit: WeightUnit,
  kind?: ExerciseKind
): string {
  if (!set) return '–';
  if (set.distance != null && set.duration != null) {
    return `${set.distance.toFixed(1)} km · ${formatDurationClock(set.duration)}`;
  }
  if (set.weight != null && set.duration != null && set.reps == null) {
    return `${formatWeight(set.weight, unit)} × ${formatDurationClock(set.duration)}`;
  }
  if (set.duration != null && set.reps == null) {
    return formatDurationClock(set.duration);
  }
  if (set.weight != null && set.weight > 0 && set.reps != null) {
    const prefix = kind === 'Assisted bodyweight' ? '-' : kind === 'Bodyweight' ? '+' : '';
    return `${prefix}${formatWeight(set.weight, unit)} × ${set.reps} reps`;
  }
  if (kind === 'Bodyweight' && set.reps != null) {
    return `${set.reps} reps`;
  }
  if (set.weight != null && set.reps != null) {
    return `${formatWeight(set.weight, unit)} × ${set.reps} reps`;
  }
  if (set.reps != null) return `${set.reps} reps`;
  if (set.weight != null) return formatWeight(set.weight, unit);
  if (set.distance != null) return `${set.distance.toFixed(1)} km`;
  return '–';
}

export function formatDurationClock(totalSeconds: number): string {
  const s = Math.max(0, Math.floor(totalSeconds));
  const hrs = Math.floor(s / 3600);
  const mins = Math.floor((s % 3600) / 60);
  const secs = s % 60;
  if (hrs > 0) {
    return `${hrs}:${String(mins).padStart(2, '0')}:${String(secs).padStart(2, '0')}`;
  }
  return `${mins}:${String(secs).padStart(2, '0')}`;
}

export function exportWorkoutsCSV(workouts: Workout[], exercises: Exercise[]): string {
  const rows = [
    ['Workout ID', 'Workout Name', 'Date', 'Exercise', 'Set', 'Weight (kg)', 'Reps', 'Distance', 'Duration (s)', 'RPE', 'Completed'].join(','),
  ];

  const exMap = new Map(exercises.map((e) => [e.id, e.name]));

  for (const w of workouts) {
    for (const ex of w.exercises) {
      const exName = (exMap.get(ex.exerciseID) ?? 'Unknown').replace(/"/g, '""');
      const wName = (w.name || 'Workout').replace(/"/g, '""');
      for (let i = 0; i < ex.sets.length; i++) {
        const s = ex.sets[i];
        rows.push(
          [
            w.id,
            `"${wName}"`,
            w.startedAt,
            `"${exName}"`,
            i + 1,
            s.weight ?? '',
            s.reps ?? '',
            s.distance ?? '',
            s.duration ?? '',
            s.rpe ?? '',
            s.completed ? 'true' : 'false',
          ].join(',')
        );
      }
    }
  }

  return rows.join('\n');
}
