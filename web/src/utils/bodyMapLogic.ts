import {
  ALL_MUSCLE_REGIONS,
  type EquipmentFilter,
  type Exercise,
  type FatigueAnalysis,
  type MuscleRegion,
  type ReadinessLevel,
  type RecoveryState,
  type RegionRecovery,
  type Workout,
  type WorkoutExercise,
  type WorkoutSplitShortcut,
} from '../types/models';
import { createEmptySet, getLastSessionSets } from './workoutLogic';

export const REGION_BASELINE_HOURS: Record<MuscleRegion, number> = {
  Chest: 72,
  Quads: 72,
  Hamstrings: 72,
  Glutes: 72,
  Lats: 72,
  'Upper Back & Traps': 72,
  'Lower Back': 72,
  Shoulders: 48,
  Biceps: 48,
  Triceps: 48,
  Abs: 36,
  Obliques: 36,
  Calves: 36,
  Forearms: 36,
};

export const REGION_CAPACITY_THRESHOLD: Record<MuscleRegion, number> = {
  Chest: 8,
  Quads: 8,
  Hamstrings: 8,
  Glutes: 8,
  Lats: 8,
  'Upper Back & Traps': 8,
  'Lower Back': 8,
  Shoulders: 6,
  Biceps: 6,
  Triceps: 6,
  Abs: 5,
  Obliques: 5,
  Calves: 5,
  Forearms: 5,
};

export const RECOVERY_COLORS: Record<RecoveryState, string> = {
  Recovering: '#f54747',
  'Almost Ready': '#fab829',
  Ready: '#0dd966',
  Neglected: '#52a6eb',
};

export function slugToMuscleRegion(slug: string): MuscleRegion | null {
  switch (slug) {
    case 'chest':
    case 'upperChest':
    case 'lowerChest':
      return 'Chest';
    case 'upperBack':
    case 'trapezius':
    case 'upperTrapezius':
    case 'lowerTrapezius':
    case 'rhomboids':
    case 'rotatorCuff':
      return 'Upper Back & Traps';
    case 'lowerBack':
      return 'Lower Back';
    case 'deltoids':
    case 'frontDeltoid':
    case 'rearDeltoid':
      return 'Shoulders';
    case 'biceps':
      return 'Biceps';
    case 'triceps':
      return 'Triceps';
    case 'forearm':
      return 'Forearms';
    case 'abs':
    case 'upperAbs':
    case 'lowerAbs':
      return 'Abs';
    case 'obliques':
    case 'serratus':
      return 'Obliques';
    case 'quadriceps':
    case 'innerQuad':
    case 'outerQuad':
    case 'hipFlexors':
    case 'adductors':
      return 'Quads';
    case 'hamstring':
      return 'Hamstrings';
    case 'gluteal':
      return 'Glutes';
    case 'calves':
    case 'tibialis':
      return 'Calves';
    default:
      return null;
  }
}

export function isStructuralSlug(slug: string): boolean {
  return ['head', 'hair', 'neck', 'hands', 'feet', 'ankles', 'knees'].includes(slug);
}

export function mapExerciseToRegions(exercise: Exercise): {
  primary: MuscleRegion | null;
  secondary: MuscleRegion[];
} {
  const nameLower = exercise.name.toLowerCase();
  const groupLower = exercise.muscleGroup.toLowerCase();

  let primary: MuscleRegion | null = null;
  const secondary: MuscleRegion[] = [];

  const addSec = (r: MuscleRegion) => {
    if (r !== primary && !secondary.includes(r)) secondary.push(r);
  };

  switch (groupLower) {
    case 'chest':
      primary = 'Chest';
      addSec('Triceps');
      addSec('Shoulders');
      break;
    case 'shoulders':
      primary = 'Shoulders';
      if (nameLower.includes('press')) addSec('Triceps');
      break;
    case 'biceps':
      primary = 'Biceps';
      addSec('Forearms');
      break;
    case 'triceps':
      primary = 'Triceps';
      if (nameLower.includes('dip') || nameLower.includes('press')) addSec('Chest');
      break;
    case 'forearms':
      primary = 'Forearms';
      addSec('Biceps');
      break;
    case 'abs':
      if (
        nameLower.includes('oblique') ||
        nameLower.includes('twist') ||
        nameLower.includes('side plank') ||
        nameLower.includes('woodchop') ||
        nameLower.includes('russian')
      ) {
        primary = 'Obliques';
        addSec('Abs');
      } else {
        primary = 'Abs';
        addSec('Obliques');
      }
      break;
    case 'glutes':
      primary = 'Glutes';
      addSec('Hamstrings');
      addSec('Quads');
      break;
    case 'quads':
      primary = 'Quads';
      addSec('Glutes');
      addSec('Calves');
      break;
    case 'hamstrings':
      primary = 'Hamstrings';
      addSec('Glutes');
      addSec('Lower Back');
      break;
    case 'calves':
      primary = 'Calves';
      break;
    case 'back':
      if (nameLower.includes('deadlift') || nameLower.includes('extension') || nameLower.includes('good morning')) {
        primary = 'Lower Back';
        addSec('Hamstrings');
        addSec('Glutes');
        addSec('Upper Back & Traps');
      } else if (
        nameLower.includes('lat') ||
        nameLower.includes('pull-up') ||
        nameLower.includes('chin-up') ||
        nameLower.includes('pulldown')
      ) {
        primary = 'Lats';
        addSec('Biceps');
        addSec('Upper Back & Traps');
      } else if (nameLower.includes('shrug')) {
        primary = 'Upper Back & Traps';
      } else if (nameLower.includes('row')) {
        primary = 'Upper Back & Traps';
        addSec('Lats');
        addSec('Biceps');
      } else {
        primary = 'Upper Back & Traps';
        addSec('Lats');
      }
      break;
    case 'full body':
      primary = 'Quads';
      addSec('Chest');
      addSec('Upper Back & Traps');
      addSec('Shoulders');
      addSec('Abs');
      break;
    case 'cardio':
      primary = 'Calves';
      addSec('Quads');
      addSec('Hamstrings');
      break;
    default:
      primary = null;
  }

  for (const sec of exercise.secondaryMuscles ?? []) {
    const s = sec.toLowerCase();
    if (s.includes('chest')) addSec('Chest');
    else if (s.includes('shoulder') || s.includes('delt')) addSec('Shoulders');
    else if (s.includes('bicep')) addSec('Biceps');
    else if (s.includes('tricep')) addSec('Triceps');
    else if (s.includes('forearm')) addSec('Forearms');
    else if (s.includes('abs') || s.includes('core')) addSec('Abs');
    else if (s.includes('oblique') || s.includes('side abs')) addSec('Obliques');
    else if (s.includes('glute')) addSec('Glutes');
    else if (s.includes('quad')) addSec('Quads');
    else if (s.includes('hamstring')) addSec('Hamstrings');
    else if (s.includes('calf') || s.includes('calves')) addSec('Calves');
    else if (s.includes('lat')) addSec('Lats');
    else if (s.includes('trap') || s.includes('upper back')) addSec('Upper Back & Traps');
    else if (s.includes('lower back')) addSec('Lower Back');
  }

  return { primary, secondary };
}

export function isCompoundExercise(exercise: Exercise): boolean {
  const name = exercise.name.toLowerCase();
  const keywords = [
    'bench press',
    'overhead press',
    'military press',
    'push press',
    'squat',
    'deadlift',
    'row',
    'pull-up',
    'chin-up',
    'lat pulldown',
    'dip',
    'push up',
    'pushup',
    'lunge',
    'leg press',
    'hack squat',
    'clean',
    'snatch',
    'rdl',
    'good morning',
    'chest press',
    'shoulder press',
    'arnold press',
    'thrust',
  ];
  if (keywords.some((k) => name.includes(k))) return true;
  return mapExerciseToRegions(exercise).secondary.length >= 2;
}

/** Weight completed sets by RPE intensity (default 1.0 when RPE is not logged). */
function computeEffectiveSetLoad(sets: WorkoutExercise['sets']): number {
  let total = 0;
  for (const s of sets) {
    if (!s.completed) continue;
    if (s.rpe == null) {
      total += 1.0;
    } else {
      const clampedRpe = Math.min(10, Math.max(5, s.rpe));
      total += 0.5 + (clampedRpe - 5) * 0.14;
    }
  }
  return total;
}

export interface WorkoutRegionImpact {
  region: MuscleRegion;
  sessionLoad: number;
  residualLoad: number;
  isPrimary: boolean;
  currentState: RecoveryState;
  currentReadinessPercent: number;
}

export function summarizeWorkoutMuscleImpact(
  workout: Workout,
  exercises: Exercise[],
  overallRecovery: Record<MuscleRegion, RegionRecovery>,
  now = new Date()
): WorkoutRegionImpact[] {
  const exMap = new Map(exercises.map((e) => [e.id, e]));
  const wDate = new Date(workout.startedAt);
  const nowMs = now.getTime();
  const withinWindow = wDate.getTime() >= nowMs - 14 * 86400 * 1000;
  const deltaHours = Math.max(0, (nowMs - wDate.getTime()) / 3600000);

  const acc = new Map<
    MuscleRegion,
    { sessionLoad: number; residualLoad: number; isPrimary: boolean }
  >();

  const addRegion = (region: MuscleRegion, weight: number, effectiveLoad: number, isPrimary: boolean) => {
    const load = effectiveLoad * weight;
    const decay = withinWindow ? Math.max(0, 1 - deltaHours / REGION_BASELINE_HOURS[region]) : 0;
    const prev = acc.get(region) ?? { sessionLoad: 0, residualLoad: 0, isPrimary: false };
    acc.set(region, {
      sessionLoad: prev.sessionLoad + load,
      residualLoad: prev.residualLoad + load * decay,
      isPrimary: prev.isPrimary || isPrimary,
    });
  };

  for (const wEx of workout.exercises) {
    const ex = exMap.get(wEx.exerciseID);
    if (!ex) continue;
    const effectiveLoad = computeEffectiveSetLoad(wEx.sets);
    if (effectiveLoad === 0) continue;

    const { primary, secondary } = mapExerciseToRegions(ex);
    if (primary) addRegion(primary, 1.0, effectiveLoad, true);
    for (const sec of secondary) addRegion(sec, 0.4, effectiveLoad, false);
  }

  return Array.from(acc.entries())
    .map(([region, data]) => ({
      region,
      sessionLoad: data.sessionLoad,
      residualLoad: data.residualLoad,
      isPrimary: data.isPrimary,
      currentState: overallRecovery[region].state,
      currentReadinessPercent: overallRecovery[region].readinessPercent,
    }))
    .sort((a, b) => {
      if (a.isPrimary !== b.isPrimary) return a.isPrimary ? -1 : 1;
      return b.sessionLoad - a.sessionLoad;
    });
}

export function calculateRegionRecovery(
  workouts: Workout[],
  exercises: Exercise[],
  now = new Date()
): Record<MuscleRegion, RegionRecovery> {
  const exMap = new Map(exercises.map((e) => [e.id, e]));
  const regionLoads: Partial<Record<MuscleRegion, number>> = {};
  const lastTrained: Partial<Record<MuscleRegion, Date>> = {};

  const nowMs = now.getTime();
  const cutoffMs = nowMs - 14 * 86400 * 1000;

  for (const w of workouts) {
    const wDate = new Date(w.startedAt);
    if (wDate.getTime() < cutoffMs) continue;
    const deltaHours = Math.max(0, (nowMs - wDate.getTime()) / 3600000);

    for (const wEx of w.exercises) {
      const ex = exMap.get(wEx.exerciseID);
      if (!ex) continue;
      const effectiveLoad = computeEffectiveSetLoad(wEx.sets);
      if (effectiveLoad === 0) continue;

      const { primary, secondary } = mapExerciseToRegions(ex);

      if (primary) {
        if (!lastTrained[primary] || wDate > lastTrained[primary]!) {
          lastTrained[primary] = wDate;
        }
        const decay = Math.max(0, 1 - deltaHours / REGION_BASELINE_HOURS[primary]);
        regionLoads[primary] = (regionLoads[primary] ?? 0) + effectiveLoad * 1.0 * decay;
      }

      for (const sec of secondary) {
        if (!lastTrained[sec] || wDate > lastTrained[sec]!) {
          lastTrained[sec] = wDate;
        }
        const decay = Math.max(0, 1 - deltaHours / REGION_BASELINE_HOURS[sec]);
        regionLoads[sec] = (regionLoads[sec] ?? 0) + effectiveLoad * 0.4 * decay;
      }
    }
  }

  const result = {} as Record<MuscleRegion, RegionRecovery>;

  for (const region of ALL_MUSCLE_REGIONS) {
    const lastDate = lastTrained[region] ?? null;
    const hoursSince = lastDate ? Math.max(0, (nowMs - lastDate.getTime()) / 3600000) : null;
    const residualLoad = regionLoads[region] ?? 0;
    const threshold = REGION_CAPACITY_THRESHOLD[region];

    let state: RecoveryState;
    let readinessPercent: number;

    if (hoursSince !== null) {
      if (hoursSince > 216) {
        state = 'Neglected';
        readinessPercent = 100;
      } else {
        const fatigueRatio = Math.min(1, residualLoad / threshold);
        const raw = Math.round((1 - fatigueRatio) * 100);
        readinessPercent = Math.max(10, Math.min(100, raw));
        if (readinessPercent < 55) state = 'Recovering';
        else if (readinessPercent < 85) state = 'Almost Ready';
        else state = 'Ready';
      }
    } else {
      state = 'Neglected';
      readinessPercent = 100;
    }

    result[region] = {
      region,
      state,
      readinessPercent,
      hoursSinceLastTrained: hoursSince,
      lastTrainedDate: lastDate ? lastDate.toISOString() : null,
      accumulatedLoad: residualLoad,
    };
  }

  return result;
}

export function analyzeSystemicFatigue(workouts: Workout[], now = new Date()): FatigueAnalysis {
  if (workouts.length === 0) {
    return {
      consecutiveTrainingDays: 0,
      setsInLast72Hours: 0,
      isHighFatigue: false,
      alertMessage: null,
      suggestRestOrCardio: false,
    };
  }

  const dayKeys = new Set<string>();
  const cutoff72h = now.getTime() - 72 * 3600 * 1000;
  let setsInLast72Hours = 0;

  const toDayKey = (d: Date) => `${d.getFullYear()}-${d.getMonth()}-${d.getDate()}`;

  for (const w of workouts) {
    const d = new Date(w.startedAt);
    dayKeys.add(toDayKey(d));
    if (d.getTime() >= cutoff72h) {
      setsInLast72Hours += w.exercises.reduce(
        (acc, ex) => acc + ex.sets.filter((s) => s.completed).length,
        0
      );
    }
  }

  let consecutiveDays = 0;
  const cursor = new Date(now);
  if (!dayKeys.has(toDayKey(cursor))) {
    cursor.setDate(cursor.getDate() - 1);
  }

  for (let i = 0; i < 14; i++) {
    if (dayKeys.has(toDayKey(cursor))) {
      consecutiveDays++;
      cursor.setDate(cursor.getDate() - 1);
    } else {
      break;
    }
  }

  if (consecutiveDays >= 4) {
    return {
      consecutiveTrainingDays: consecutiveDays,
      setsInLast72Hours,
      isHighFatigue: true,
      suggestRestOrCardio: true,
      alertMessage: `You have trained ${consecutiveDays} consecutive days. Cumulative fatigue is high. A rest day or light cardio session is recommended today.`,
    };
  }

  if (setsInLast72Hours >= 55) {
    return {
      consecutiveTrainingDays: consecutiveDays,
      setsInLast72Hours,
      isHighFatigue: true,
      suggestRestOrCardio: true,
      alertMessage: `You've logged ${setsInLast72Hours} sets in the last 72 hours. Consider a recovery or light mobility session today.`,
    };
  }

  return {
    consecutiveTrainingDays: consecutiveDays,
    setsInLast72Hours,
    isHighFatigue: false,
    alertMessage: null,
    suggestRestOrCardio: false,
  };
}

export function splitRegions(split: WorkoutSplitShortcut): MuscleRegion[] {
  switch (split) {
    case 'Push':
      return ['Chest', 'Shoulders', 'Triceps'];
    case 'Pull':
      return ['Upper Back & Traps', 'Lats', 'Biceps', 'Forearms'];
    case 'Legs':
      return ['Quads', 'Hamstrings', 'Glutes', 'Calves'];
    case 'Upper':
      return ['Chest', 'Upper Back & Traps', 'Lats', 'Shoulders', 'Biceps', 'Triceps'];
    case 'Lower':
      return ['Quads', 'Hamstrings', 'Glutes', 'Calves', 'Abs'];
    case 'Full body':
      return ['Chest', 'Lats', 'Quads', 'Hamstrings', 'Shoulders', 'Abs'];
  }
}

export function generateRecommendedWorkout(params: {
  targetRegions: MuscleRegion[];
  readiness: ReadinessLevel;
  equipmentFilter?: EquipmentFilter;
  favoriteExerciseIDs?: string[];
  favoritesOnly?: boolean;
  recovery?: Record<MuscleRegion, RegionRecovery>;
  workouts?: Workout[];
  excludeExerciseIDs?: string[];
  exercises: Exercise[];
  durationMinutes: number;
}): { title: string; exercises: WorkoutExercise[] } {
  const {
    targetRegions,
    readiness,
    equipmentFilter = 'All',
    favoriteExerciseIDs = [],
    favoritesOnly = false,
    recovery,
    workouts = [],
    excludeExerciseIDs = [],
    exercises,
    durationMinutes,
  } = params;

  const maxExercises = Math.max(3, Math.min(7, Math.round(durationMinutes / 10)));
  const setsPerExercise =
    readiness === 'Wrecked' ? 2 : readiness === 'Tired' ? 3 : readiness === 'Okay' ? 3 : 4;

  // Recovery-aware Auto region selection when no target muscles are chosen
  let regions: MuscleRegion[] = targetRegions;
  if (regions.length === 0) {
    if (recovery) {
      const ranked = ALL_MUSCLE_REGIONS.map((r) => recovery[r])
        .filter((info) => info.state !== 'Recovering')
        .sort((a, b) => {
          // Prefer Neglected (trained longest ago / never) and Ready over Almost Ready
          const stateScore = (s: RecoveryState) =>
            s === 'Neglected' ? 3 : s === 'Ready' ? 2 : s === 'Almost Ready' ? 1 : 0;
          const sDiff = stateScore(b.state) - stateScore(a.state);
          if (sDiff !== 0) return sDiff;
          if (b.readinessPercent !== a.readinessPercent) {
            return b.readinessPercent - a.readinessPercent;
          }
          return (b.hoursSinceLastTrained ?? 9999) - (a.hoursSinceLastTrained ?? 9999);
        });
      regions =
        ranked.length > 0
          ? ranked.slice(0, Math.min(4, maxExercises)).map((r) => r.region)
          : ['Chest', 'Upper Back & Traps', 'Quads'];
    } else {
      regions = ['Chest', 'Upper Back & Traps', 'Quads'];
    }
  }

  const favSet = new Set(favoriteExerciseIDs);
  const excludeSet = new Set(excludeExerciseIDs);
  const recentSet = new Set(
    workouts
      .slice(0, 2)
      .flatMap((w) => w.exercises.map((e) => e.exerciseID))
  );

  const activePool = exercises.filter((e) => {
    if (e.archived) return false;
    if (favoritesOnly && favSet.size > 0 && !favSet.has(e.id)) return false;
    if (equipmentFilter !== 'All') {
      return e.equipment.toLowerCase() === equipmentFilter.toLowerCase();
    }
    return true;
  });

  const pickCandidate = (list: Exercise[]): Exercise | undefined => {
    if (list.length === 0) return undefined;
    const score = (ex: Exercise) =>
      (favSet.has(ex.id) ? 8 : 0) +
      (!excludeSet.has(ex.id) ? 4 : 0) +
      (!recentSet.has(ex.id) ? 2 : 0) +
      (isCompoundExercise(ex) ? 1 : 0);

    const scored = list.map((ex) => ({ ex, s: score(ex) })).sort((a, b) => b.s - a.s);
    const bestScore = scored[0].s;
    const topTier = scored.filter((item) => item.s === bestScore).map((item) => item.ex);
    // Pick randomly within the top-scoring tier for variety on Regenerate
    const pool = topTier.length > 1 ? topTier : scored.slice(0, Math.min(3, scored.length)).map((i) => i.ex);
    return pool[Math.floor(Math.random() * pool.length)];
  };

  const picked: Exercise[] = [];
  const pickedIds = new Set<string>();

  for (const region of regions) {
    if (picked.length >= maxExercises) break;
    const candidates = activePool.filter((ex) => {
      if (pickedIds.has(ex.id)) return false;
      const { primary } = mapExerciseToRegions(ex);
      return primary === region;
    });

    const chosen = pickCandidate(candidates);
    if (chosen) {
      picked.push(chosen);
      pickedIds.add(chosen.id);
    }
  }

  // Fill remaining slots if needed
  for (const region of regions) {
    if (picked.length >= maxExercises) break;
    const candidates = activePool.filter((ex) => {
      if (pickedIds.has(ex.id)) return false;
      const { primary, secondary } = mapExerciseToRegions(ex);
      return primary === region || secondary.includes(region);
    });
    const chosen = pickCandidate(candidates);
    if (chosen) {
      picked.push(chosen);
      pickedIds.add(chosen.id);
    }
  }

  const repScale = readiness === 'Wrecked' ? 0.8 : readiness === 'Tired' ? 0.9 : 1.0;

  const workoutExercises: WorkoutExercise[] = picked.map((ex, idx) => {
    const lastSets = getLastSessionSets(ex.id, workouts);
    return {
      id: crypto.randomUUID(),
      exerciseID: ex.id,
      position: idx,
      orderIndex: idx,
      plannedSets: setsPerExercise,
      sets: Array.from({ length: setsPerExercise }, (_, sIdx) => {
        const seed = lastSets?.[Math.min(sIdx, (lastSets?.length ?? 1) - 1)];
        const base = createEmptySet(sIdx, ex.kind, seed);
        if (seed && base.reps != null && base.reps > 0 && repScale < 1.0) {
          base.reps = Math.max(1, Math.round(base.reps * repScale));
        }
        return base;
      }),
    };
  });

  const label = regions.slice(0, 2).join(' & ');
  return {
    title: `${label} Focus`,
    exercises: workoutExercises,
  };
}
