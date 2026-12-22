export type ExerciseKind =
  | 'Weight & reps'
  | 'Bodyweight'
  | 'Assisted bodyweight'
  | 'Duration'
  | 'Distance & duration'
  | 'Weight & duration';

export type WeightUnit = 'kg' | 'lb';

export type AppThemeMode = 'Dark' | 'Light' | 'System';

export type AudioCueStyle = 'chime' | 'beep' | 'bell';

export interface Exercise {
  id: string;
  name: string;
  aliases?: string[];
  muscleGroup: string;
  secondaryMuscles?: string[];
  equipment: string;
  category?: string;
  kind: ExerciseKind;
  instructions?: string[];
  imageAsset?: string;
  isCustom?: boolean;
  archived?: boolean;
}

export interface LoggedSet {
  id: string;
  position: number;
  weight?: number | null; // stored internally in kg
  reps?: number | null;
  distance?: number | null;
  duration?: number | null; // seconds
  rpe?: number | null;
  completed: boolean;
  isUserEdited: boolean;
  isWarmup?: boolean;
}

export type WarmupFocus = 'General' | 'Push' | 'Pull' | 'Legs' | 'Upper' | 'Lower' | 'Full body';

export interface WarmupItem {
  id: string;
  name: string;
  mode: 'duration' | 'reps';
  durationSeconds?: number | null;
  reps?: number | null;
  cue?: string | null;
  completed: boolean;
}

export interface WorkoutExercise {
  id: string;
  exerciseID: string;
  position: number;
  orderIndex: number;
  supersetGroupID?: string | null;
  plannedSets: number;
  sets: LoggedSet[];
  cardUnit?: WeightUnit | null;
}

export interface Workout {
  id: string;
  name: string;
  startedAt: string; // ISO string
  endedAt?: string | null; // ISO string
  exercises: WorkoutExercise[];
  warmup?: WarmupItem[];
}

export interface WorkoutTemplate {
  id: string;
  name: string;
  notes?: string | null;
  exercises: WorkoutExercise[];
  warmup?: WarmupItem[];
  createdAt: string;
  lastUsedAt?: string | null;
}

// Body Map Types
export type MuscleRegion =
  | 'Chest'
  | 'Shoulders'
  | 'Biceps'
  | 'Triceps'
  | 'Forearms'
  | 'Abs'
  | 'Obliques'
  | 'Upper Back & Traps'
  | 'Lats'
  | 'Lower Back'
  | 'Glutes'
  | 'Quads'
  | 'Hamstrings'
  | 'Calves';

export const ALL_MUSCLE_REGIONS: MuscleRegion[] = [
  'Chest',
  'Shoulders',
  'Biceps',
  'Triceps',
  'Forearms',
  'Abs',
  'Obliques',
  'Upper Back & Traps',
  'Lats',
  'Lower Back',
  'Glutes',
  'Quads',
  'Hamstrings',
  'Calves',
];

export type RecoveryState = 'Recovering' | 'Almost Ready' | 'Ready' | 'Neglected';

export interface RegionRecovery {
  region: MuscleRegion;
  state: RecoveryState;
  readinessPercent: number;
  hoursSinceLastTrained: number | null;
  lastTrainedDate: string | null;
  accumulatedLoad: number;
}

export type ReadinessLevel = 'Wrecked' | 'Tired' | 'Okay' | 'Great';

export type WorkoutSplitShortcut = 'Push' | 'Pull' | 'Legs' | 'Upper' | 'Lower' | 'Full body';

export type EquipmentFilter = 'All' | 'Barbell' | 'Dumbbell' | 'Cable' | 'Machine' | 'Bodyweight';

export interface FatigueAnalysis {
  consecutiveTrainingDays: number;
  setsInLast72Hours: number;
  isHighFatigue: boolean;
  alertMessage: string | null;
  suggestRestOrCardio: boolean;
}

export interface StoreSnapshot {
  exercises: Exercise[];
  workouts: Workout[];
  templates: WorkoutTemplate[];
  activeWorkout: Workout | null;
  weightUnit: WeightUnit;
  rpeEnabled: boolean;
  defaultRestSeconds: number;
  audioCuesEnabled?: boolean;
  audioCueVolume?: number;
  audioCueStyle?: AudioCueStyle;
  restCountdownPips?: boolean;
  hapticsEnabled?: boolean;
  restEndsAt: string | null;
  themeMode: AppThemeMode;
  deletedExerciseIDs: string[];
  favoriteExerciseIDs?: string[];
  updatedAt?: string;
}
