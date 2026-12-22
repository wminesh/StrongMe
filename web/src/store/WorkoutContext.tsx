import React, { createContext, useContext, useEffect, useMemo, useRef, useState, useCallback } from 'react';
import type { User } from '@supabase/supabase-js';
import type {
  AppThemeMode,
  AudioCueStyle,
  Exercise,
  LoggedSet,
  StoreSnapshot,
  WarmupFocus,
  WarmupItem,
  WeightUnit,
  Workout,
  WorkoutExercise,
  WorkoutTemplate,
} from '../types/models';
import { createWarmupItemsFromPreset, resetWarmupItems } from '../data/warmupPresets';
import { buildDefaultTemplates, loadDefaultExercises, mergeDefaultTemplates } from '../data/defaultData';
import { buildSummaryRecaps, createEmptySet } from '../utils/workoutLogic';
import { type AudioCueType, playAudioCue, unlockAudioContext } from '../utils/audioCues';
import { getSupabaseClient } from '../lib/supabase';

const STORAGE_KEY = 'StrongMe.WebStore.v1';

export type SyncStatus = 'local' | 'syncing' | 'synced' | 'error';

interface WorkoutContextValue {
  exercises: Exercise[];
  workouts: Workout[];
  templates: WorkoutTemplate[];
  activeWorkout: Workout | null;
  isMinimized: boolean;
  themeMode: AppThemeMode;
  weightUnit: WeightUnit;
  rpeEnabled: boolean;
  defaultRestSeconds: number;
  audioCuesEnabled: boolean;
  audioCueVolume: number;
  audioCueStyle: AudioCueStyle;
  restCountdownPips: boolean;
  hapticsEnabled: boolean;
  restEndsAt: string | null;
  restIsPaused: boolean;
  restSecondsRemaining: number;
  showSavedSummary: Workout | null;
  lastDeletedExercise: WorkoutExercise | null;
  now: number;

  // Auth & Cloud Sync
  user: User | null;
  syncStatus: SyncStatus;
  syncError: string | null;
  lastSyncedAt: string | null;
  syncNow: () => Promise<void>;
  refreshAuth: () => void;

  // Actions
  setIsMinimized: (min: boolean) => void;
  setThemeMode: (mode: AppThemeMode) => void;
  setWeightUnit: (unit: WeightUnit) => void;
  setRpeEnabled: (enabled: boolean) => void;
  setDefaultRestSeconds: (sec: number) => void;
  setAudioCuesEnabled: (enabled: boolean) => void;
  setAudioCueVolume: (volume: number) => void;
  setAudioCueStyle: (style: AudioCueStyle) => void;
  setRestCountdownPips: (enabled: boolean) => void;
  setHapticsEnabled: (enabled: boolean) => void;
  setShowSavedSummary: (w: Workout | null) => void;

  startEmptyWorkout: (name?: string) => void;
  startWarmupWorkout: (focus?: WarmupFocus) => void;
  startWorkoutFromTemplate: (template: WorkoutTemplate) => void;
  copyWorkoutToNew: (workout: Workout) => void;
  startWorkoutWithExercises: (name: string, exercises: WorkoutExercise[], warmup?: WarmupItem[]) => void;
  renameActiveWorkout: (name: string) => void;
  finishActiveWorkout: () => void;
  discardActiveWorkout: () => void;

  // Warm-up actions
  applyWarmupPresetToActiveWorkout: (focus: WarmupFocus) => void;
  toggleWarmupItemComplete: (itemId: string) => void;
  addWarmupItemToActiveWorkout: (item: Omit<WarmupItem, 'id' | 'completed'>) => void;
  removeWarmupItemFromActiveWorkout: (itemId: string) => void;
  clearWarmupFromActiveWorkout: () => void;

  addExerciseToActiveWorkout: (exercise: Exercise) => void;
  swapExerciseInActiveWorkout: (workoutExerciseId: string, newExercise: Exercise) => void;
  removeExerciseFromActiveWorkout: (workoutExerciseId: string) => void;
  undoDeleteExercise: () => void;
  moveExerciseInActiveWorkout: (fromIndex: number, toIndex: number) => void;
  toggleExerciseCardUnit: (workoutExerciseId: string) => void;

  addSetToExercise: (workoutExerciseId: string) => void;
  removeSetFromExercise: (workoutExerciseId: string, setId: string) => void;
  updateSet: (workoutExerciseId: string, setId: string, patch: Partial<LoggedSet>) => void;
  toggleSetComplete: (workoutExerciseId: string, setId: string) => void;
  toggleSetWarmup: (workoutExerciseId: string, setId: string) => void;
  applyLastSessionToExercise: (workoutExerciseId: string) => void;

  // Rest timer
  startRestTimer: (seconds?: number) => void;
  addRestSeconds: (delta: number) => void;
  togglePauseRestTimer: () => void;
  skipRestTimer: () => void;

  // Library & Templates
  favoriteExerciseIDs: string[];
  toggleFavoriteExercise: (exerciseId: string) => void;
  addCustomExercise: (ex: Omit<Exercise, 'id' | 'isCustom' | 'archived'>) => Exercise;
  toggleArchiveExercise: (exerciseId: string) => void;
  saveTemplateFromWorkout: (workout: Workout, name?: string) => void;
  createTemplate: (data: {
    name: string;
    notes?: string | null;
    exercises: WorkoutExercise[];
    warmup?: WarmupItem[];
  }) => void;
  updateTemplate: (
    templateId: string,
    patch: { name: string; notes?: string | null; exercises: WorkoutExercise[]; warmup?: WarmupItem[] }
  ) => void;
  duplicateTemplate: (templateId: string) => void;
  deleteTemplate: (templateId: string) => void;
  restoreDefaultTemplates: () => void;
  deleteWorkoutFromHistory: (workoutId: string) => void;
  importSnapshotJSON: (json: string) => boolean;
}

const WorkoutContext = createContext<WorkoutContextValue | null>(null);

function mergeWithDefaultExercises(
  savedExercises: Exercise[] | undefined,
  deletedExerciseIDs: string[] | undefined
): Exercise[] {
  const defaultExercises = loadDefaultExercises();
  const deletedIDs = new Set(deletedExerciseIDs ?? []);
  const mergedExercises = defaultExercises.filter(
    (e) => !deletedIDs.has(e.id) && !deletedIDs.has(e.name.toLowerCase())
  );
  const builtInIds = new Set(mergedExercises.map((e) => e.id));
  const builtInNames = new Set(mergedExercises.map((e) => e.name.toLowerCase()));

  for (const savedEx of savedExercises ?? []) {
    if (deletedIDs.has(savedEx.id) || deletedIDs.has(savedEx.name.toLowerCase())) continue;
    if (savedEx.isCustom && !builtInIds.has(savedEx.id) && !builtInNames.has(savedEx.name.toLowerCase())) {
      mergedExercises.push(savedEx);
    } else {
      const match = mergedExercises.find(
        (m) => m.id === savedEx.id || m.name.toLowerCase() === savedEx.name.toLowerCase()
      );
      if (match && savedEx.archived) match.archived = true;
    }
  }

  return mergedExercises;
}

function loadInitialSnapshot(): StoreSnapshot {
  const defaultExercises = loadDefaultExercises();
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (raw) {
      const parsed = JSON.parse(raw) as Partial<StoreSnapshot>;
      const mergedExercises = mergeWithDefaultExercises(parsed.exercises, parsed.deletedExerciseIDs);

      return {
        exercises: mergedExercises,
        workouts: parsed.workouts ?? [],
        templates: mergeDefaultTemplates(parsed.templates, mergedExercises),
        activeWorkout: parsed.activeWorkout ?? null,
        weightUnit: parsed.weightUnit ?? 'kg',
        rpeEnabled: parsed.rpeEnabled ?? false,
        defaultRestSeconds: parsed.defaultRestSeconds ?? 90,
        audioCuesEnabled: parsed.audioCuesEnabled ?? true,
        audioCueVolume: parsed.audioCueVolume ?? 1,
        audioCueStyle: parsed.audioCueStyle ?? 'chime',
        restCountdownPips: parsed.restCountdownPips ?? true,
        hapticsEnabled: parsed.hapticsEnabled ?? true,
        restEndsAt: parsed.restEndsAt ?? null,
        themeMode: parsed.themeMode ?? 'Dark',
        deletedExerciseIDs: parsed.deletedExerciseIDs ?? [],
        favoriteExerciseIDs: parsed.favoriteExerciseIDs ?? [],
        updatedAt: parsed.updatedAt ?? new Date().toISOString(),
      };
    }
  } catch {
    // ignore parse error
  }

  return {
    exercises: defaultExercises,
    workouts: [],
    templates: buildDefaultTemplates(defaultExercises),
    activeWorkout: null,
    weightUnit: 'kg',
    rpeEnabled: false,
    defaultRestSeconds: 90,
    audioCuesEnabled: true,
    audioCueVolume: 1,
    audioCueStyle: 'chime',
    restCountdownPips: true,
    hapticsEnabled: true,
    restEndsAt: null,
    themeMode: 'Dark',
    deletedExerciseIDs: [],
    favoriteExerciseIDs: [],
    // Epoch 0 so an empty/fresh local store (e.g. newly added Home Screen PWA)
    // never appears newer than an existing cloud snapshot on first sign-in.
    updatedAt: new Date(0).toISOString(),
  };
}

function hasUserData(snap: Pick<StoreSnapshot, 'workouts' | 'activeWorkout'>): boolean {
  return (snap.workouts?.length ?? 0) > 0 || snap.activeWorkout !== null;
}

function mergeWorkouts(primary: Workout[], secondary: Workout[]): Workout[] {
  const byId = new Map<string, Workout>();
  for (const w of secondary) byId.set(w.id, w);
  for (const w of primary) byId.set(w.id, w);
  return Array.from(byId.values()).sort(
    (a, b) => new Date(b.startedAt).getTime() - new Date(a.startedAt).getTime()
  );
}

export const WorkoutProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [snapshot, setSnapshot] = useState<StoreSnapshot>(() => loadInitialSnapshot());
  const [isMinimized, setIsMinimized] = useState(false);
  const [restIsPaused, setRestIsPaused] = useState(false);
  const [restPausedRemaining, setRestPausedRemaining] = useState(0);
  const [showSavedSummary, setShowSavedSummary] = useState<Workout | null>(null);
  const [lastDeletedExercise, setLastDeletedExercise] = useState<WorkoutExercise | null>(null);
  const [now, setNow] = useState(() => Date.now());

  const [user, setUser] = useState<User | null>(null);
  const [syncStatus, setSyncStatus] = useState<SyncStatus>('local');
  const [syncError, setSyncError] = useState<string | null>(null);
  const [lastSyncedAt, setLastSyncedAt] = useState<string | null>(null);
  const [authVersion, setAuthVersion] = useState(0);

  const cloudSyncTimer = useRef<number | null>(null);
  const skipNextCloudPush = useRef(false);
  const snapshotRef = useRef(snapshot);
  snapshotRef.current = snapshot;
  const pulledUserIdRef = useRef<string | null>(null);

  // 1-second ticker for workout clock & rest timer (+ immediate catch-up on tab/app resume)
  useEffect(() => {
    const id = window.setInterval(() => setNow(Date.now()), 1000);
    const onVisibility = () => {
      if (document.visibilityState === 'visible') {
        setNow(Date.now());
      }
    };
    document.addEventListener('visibilitychange', onVisibility);
    return () => {
      window.clearInterval(id);
      document.removeEventListener('visibilitychange', onVisibility);
    };
  }, []);

  // Apply theme class to <html> and listen for OS theme changes in System mode
  useEffect(() => {
    const root = document.documentElement;
    const mq = window.matchMedia('(prefers-color-scheme: dark)');

    const applyTheme = () => {
      const isDark =
        snapshot.themeMode === 'Dark' || (snapshot.themeMode === 'System' && mq.matches);
      root.classList.toggle('dark', isDark);
      const meta = document.querySelector('meta[name="theme-color"]');
      if (meta) meta.setAttribute('content', isDark ? '#121417' : '#f5f5f0');
    };

    applyTheme();
    if (snapshot.themeMode === 'System') {
      mq.addEventListener('change', applyTheme);
      return () => mq.removeEventListener('change', applyTheme);
    }
  }, [snapshot.themeMode]);

  // Persist to localStorage
  useEffect(() => {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(snapshot));
    } catch {
      // ignore quota error
    }
  }, [snapshot]);

  const pushToCloud = useCallback(async (currentUser: User, snap: StoreSnapshot) => {
    const client = getSupabaseClient();
    if (!client) return;
    setSyncStatus('syncing');
    setSyncError(null);
    try {
      const { error } = await client.from('user_store').upsert({
        user_id: currentUser.id,
        snapshot: snap,
        updated_at: snap.updatedAt ?? new Date().toISOString(),
      });
      if (error) throw error;
      setSyncStatus('synced');
      setLastSyncedAt(new Date().toISOString());
    } catch (err) {
      setSyncStatus('error');
      setSyncError(err instanceof Error ? err.message : 'Failed to push to Supabase');
    }
  }, []);

  const pullFromCloud = useCallback(async (currentUser: User) => {
    const client = getSupabaseClient();
    if (!client) return;
    if (cloudSyncTimer.current) {
      window.clearTimeout(cloudSyncTimer.current);
      cloudSyncTimer.current = null;
    }
    setSyncStatus('syncing');
    setSyncError(null);
    try {
      const { data, error } = await client
        .from('user_store')
        .select('snapshot, updated_at')
        .eq('user_id', currentUser.id)
        .maybeSingle();

      if (error) throw error;

      const localSnap = snapshotRef.current;
      const localTime = new Date(localSnap.updatedAt ?? 0).getTime();

      if (data?.snapshot) {
        const cloudSnap = data.snapshot as StoreSnapshot;
        const cloudTime = new Date(cloudSnap.updatedAt ?? data.updated_at ?? 0).getTime();

        if (!hasUserData(cloudSnap) && hasUserData(localSnap)) {
          // Never overwrite non-empty local workouts/activeWorkout with an empty cloud snapshot
          await pushToCloud(currentUser, localSnap);
          pulledUserIdRef.current = currentUser.id;
          return;
        }

        if (!hasUserData(localSnap) || cloudTime >= localTime) {
          skipNextCloudPush.current = true;
          setSnapshot((prev) => {
            const mergedExercises = mergeWithDefaultExercises(
              cloudSnap.exercises,
              cloudSnap.deletedExerciseIDs ?? prev.deletedExerciseIDs
            );
            return {
              ...prev,
              ...cloudSnap,
              exercises: mergedExercises,
              workouts: mergeWorkouts(cloudSnap.workouts ?? [], prev.workouts ?? []),
              activeWorkout: cloudSnap.activeWorkout ?? prev.activeWorkout ?? null,
              templates: mergeDefaultTemplates(cloudSnap.templates, mergedExercises),
            };
          });
        } else if (hasUserData(localSnap)) {
          await pushToCloud(currentUser, localSnap);
          pulledUserIdRef.current = currentUser.id;
          return;
        }
      } else if (hasUserData(localSnap)) {
        await pushToCloud(currentUser, localSnap);
        pulledUserIdRef.current = currentUser.id;
        return;
      }
      pulledUserIdRef.current = currentUser.id;
      setSyncStatus('synced');
      setLastSyncedAt(new Date().toISOString());
    } catch (err) {
      setSyncStatus('error');
      setSyncError(err instanceof Error ? err.message : 'Failed to sync with Supabase');
    }
  }, [pushToCloud]);

  // Auth listener
  useEffect(() => {
    const client = getSupabaseClient();
    if (!client) {
      setUser(null);
      setSyncStatus('local');
      return;
    }

    client.auth.getSession().then(({ data }) => {
      const u = data.session?.user ?? null;
      setUser(u);
      if (u) pullFromCloud(u);
      else {
        pulledUserIdRef.current = null;
        setSyncStatus('local');
      }
    });

    const { data: sub } = client.auth.onAuthStateChange((_event, session) => {
      const u = session?.user ?? null;
      setUser(u);
      if (u) pullFromCloud(u);
      else {
        pulledUserIdRef.current = null;
        setSyncStatus('local');
      }
    });

    return () => sub.subscription.unsubscribe();
  }, [authVersion, pullFromCloud]);

  // Debounced cloud push when snapshot changes
  useEffect(() => {
    if (!user) return;
    if (pulledUserIdRef.current !== user.id) return;
    if (skipNextCloudPush.current) {
      skipNextCloudPush.current = false;
      return;
    }
    if (cloudSyncTimer.current) window.clearTimeout(cloudSyncTimer.current);
    cloudSyncTimer.current = window.setTimeout(() => {
      pushToCloud(user, snapshot);
    }, 1200);
    return () => {
      if (cloudSyncTimer.current) window.clearTimeout(cloudSyncTimer.current);
    };
  }, [snapshot, user, pushToCloud]);

  const updateSnapshot = useCallback((updater: (prev: StoreSnapshot) => StoreSnapshot) => {
    setSnapshot((prev) => ({
      ...updater(prev),
      updatedAt: new Date().toISOString(),
    }));
  }, []);

  const restSecondsRemaining = useMemo(() => {
    if (restIsPaused) return restPausedRemaining;
    if (!snapshot.restEndsAt) return 0;
    const diff = Math.ceil((new Date(snapshot.restEndsAt).getTime() - now) / 1000);
    return Math.max(0, diff);
  }, [snapshot.restEndsAt, restIsPaused, restPausedRemaining, now]);

  const audioCuesEnabled = snapshot.audioCuesEnabled ?? true;
  const audioCueVolume = snapshot.audioCueVolume ?? 1;
  const audioCueStyle: AudioCueStyle = snapshot.audioCueStyle ?? 'chime';
  const restCountdownPips = snapshot.restCountdownPips ?? true;
  const hapticsEnabled = snapshot.hapticsEnabled ?? true;

  const fireCue = useCallback(
    (cue: AudioCueType) => {
      playAudioCue(cue, {
        enabled: audioCuesEnabled,
        volume: audioCueVolume,
        style: audioCueStyle,
        haptics: hapticsEnabled,
      });
    },
    [audioCuesEnabled, audioCueVolume, audioCueStyle, hapticsEnabled]
  );

  const restCueFiredForRef = useRef<string | null>(
    snapshot.restEndsAt && new Date(snapshot.restEndsAt).getTime() <= Date.now()
      ? snapshot.restEndsAt
      : null
  );
  const restPipFiredForRef = useRef<string | null>(null);

  useEffect(() => {
    if (!snapshot.restEndsAt || restIsPaused) return;
    if (
      restCountdownPips &&
      restSecondsRemaining >= 1 &&
      restSecondsRemaining <= 3
    ) {
      const pipKey = `${snapshot.restEndsAt}:${restSecondsRemaining}`;
      if (restPipFiredForRef.current !== pipKey) {
        restPipFiredForRef.current = pipKey;
        fireCue('restTick');
      }
    }
    if (restSecondsRemaining === 0 && restCueFiredForRef.current !== snapshot.restEndsAt) {
      restCueFiredForRef.current = snapshot.restEndsAt;
      fireCue('restComplete');
    }
  }, [snapshot.restEndsAt, restIsPaused, restSecondsRemaining, restCountdownPips, fireCue]);

  const startRestTimer = useCallback(
    (seconds?: number) => {
      if (audioCuesEnabled) unlockAudioContext();
      const dur = seconds ?? snapshot.defaultRestSeconds;
      setRestIsPaused(false);
      updateSnapshot((prev) => ({
        ...prev,
        restEndsAt: new Date(Date.now() + dur * 1000).toISOString(),
      }));
    },
    [audioCuesEnabled, snapshot.defaultRestSeconds, updateSnapshot]
  );

  const addRestSeconds = useCallback(
    (delta: number) => {
      if (audioCuesEnabled) unlockAudioContext();
      if (restIsPaused) {
        setRestPausedRemaining((r) => Math.max(0, r + delta));
        return;
      }
      updateSnapshot((prev) => {
        const base = prev.restEndsAt ? Math.max(Date.now(), new Date(prev.restEndsAt).getTime()) : Date.now();
        return {
          ...prev,
          restEndsAt: new Date(base + delta * 1000).toISOString(),
        };
      });
    },
    [audioCuesEnabled, restIsPaused, updateSnapshot]
  );

  const togglePauseRestTimer = useCallback(() => {
    if (audioCuesEnabled) unlockAudioContext();
    if (restIsPaused) {
      setRestIsPaused(false);
      updateSnapshot((prev) => ({
        ...prev,
        restEndsAt: new Date(Date.now() + restPausedRemaining * 1000).toISOString(),
      }));
    } else {
      const rem = snapshot.restEndsAt
        ? Math.max(0, Math.ceil((new Date(snapshot.restEndsAt).getTime() - Date.now()) / 1000))
        : 0;
      setRestPausedRemaining(rem);
      setRestIsPaused(true);
    }
  }, [audioCuesEnabled, restIsPaused, restPausedRemaining, snapshot.restEndsAt, updateSnapshot]);

  const skipRestTimer = useCallback(() => {
    setRestIsPaused(false);
    setRestPausedRemaining(0);
    updateSnapshot((prev) => ({ ...prev, restEndsAt: null }));
  }, [updateSnapshot]);

  const startEmptyWorkout = useCallback(
    (name = 'New Workout') => {
      setIsMinimized(false);
      fireCue('workoutStart');
      updateSnapshot((prev) => ({
        ...prev,
        activeWorkout: {
          id: crypto.randomUUID(),
          name,
          startedAt: new Date().toISOString(),
          endedAt: null,
          exercises: [],
        },
      }));
    },
    [fireCue, updateSnapshot]
  );

  const startWarmupWorkout = useCallback(
    (focus: WarmupFocus = 'General') => {
      setIsMinimized(false);
      fireCue('workoutStart');
      const warmupItems = createWarmupItemsFromPreset(focus);
      const workoutName = focus === 'General' ? 'Warm-Up & Workout' : `${focus} Workout`;
      updateSnapshot((prev) => ({
        ...prev,
        activeWorkout: {
          id: crypto.randomUUID(),
          name: workoutName,
          startedAt: new Date().toISOString(),
          endedAt: null,
          exercises: [],
          warmup: warmupItems,
        },
      }));
    },
    [fireCue, updateSnapshot]
  );

  const applyWarmupPresetToActiveWorkout = useCallback(
    (focus: WarmupFocus) => {
      const warmupItems = createWarmupItemsFromPreset(focus);
      updateSnapshot((prev) => {
        if (!prev.activeWorkout) return prev;
        return {
          ...prev,
          activeWorkout: {
            ...prev.activeWorkout,
            warmup: warmupItems,
          },
        };
      });
    },
    [updateSnapshot]
  );

  const toggleWarmupItemComplete = useCallback(
    (itemId: string) => {
      updateSnapshot((prev) => {
        if (!prev.activeWorkout?.warmup) return prev;
        return {
          ...prev,
          activeWorkout: {
            ...prev.activeWorkout,
            warmup: prev.activeWorkout.warmup.map((item) =>
              item.id === itemId ? { ...item, completed: !item.completed } : item
            ),
          },
        };
      });
    },
    [updateSnapshot]
  );

  const addWarmupItemToActiveWorkout = useCallback(
    (item: Omit<WarmupItem, 'id' | 'completed'>) => {
      const newItem: WarmupItem = {
        ...item,
        id: crypto.randomUUID(),
        completed: false,
      };
      updateSnapshot((prev) => {
        if (!prev.activeWorkout) return prev;
        return {
          ...prev,
          activeWorkout: {
            ...prev.activeWorkout,
            warmup: [...(prev.activeWorkout.warmup ?? []), newItem],
          },
        };
      });
    },
    [updateSnapshot]
  );

  const removeWarmupItemFromActiveWorkout = useCallback(
    (itemId: string) => {
      updateSnapshot((prev) => {
        if (!prev.activeWorkout?.warmup) return prev;
        return {
          ...prev,
          activeWorkout: {
            ...prev.activeWorkout,
            warmup: prev.activeWorkout.warmup.filter((item) => item.id !== itemId),
          },
        };
      });
    },
    [updateSnapshot]
  );

  const clearWarmupFromActiveWorkout = useCallback(() => {
    updateSnapshot((prev) => {
      if (!prev.activeWorkout) return prev;
      return {
        ...prev,
        activeWorkout: {
          ...prev.activeWorkout,
          warmup: [],
        },
      };
    });
  }, [updateSnapshot]);

  const startWorkoutFromTemplate = useCallback(
    (template: WorkoutTemplate) => {
      setIsMinimized(false);
      fireCue('workoutStart');
      const clonedExercises: WorkoutExercise[] = template.exercises.map((ex, idx) => ({
        ...ex,
        id: crypto.randomUUID(),
        position: idx,
        orderIndex: idx,
        sets: ex.sets.map((s, sIdx) => ({
          ...s,
          id: crypto.randomUUID(),
          position: sIdx,
          completed: false,
          isUserEdited: false,
        })),
      }));
      updateSnapshot((prev) => ({
        ...prev,
        activeWorkout: {
          id: crypto.randomUUID(),
          name: template.name,
          startedAt: new Date().toISOString(),
          endedAt: null,
          exercises: clonedExercises,
          warmup: resetWarmupItems(template.warmup),
        },
        templates: prev.templates.map((t) =>
          t.id === template.id ? { ...t, lastUsedAt: new Date().toISOString() } : t
        ),
      }));
    },
    [fireCue, updateSnapshot]
  );

  const copyWorkoutToNew = useCallback(
    (workout: Workout) => {
      setIsMinimized(false);
      fireCue('workoutStart');
      const clonedExercises: WorkoutExercise[] = workout.exercises.map((ex, idx) => ({
        ...ex,
        id: crypto.randomUUID(),
        position: idx,
        orderIndex: idx,
        sets: ex.sets.map((s, sIdx) => ({
          ...s,
          id: crypto.randomUUID(),
          position: sIdx,
          completed: false,
          isUserEdited: false,
        })),
      }));
      updateSnapshot((prev) => ({
        ...prev,
        activeWorkout: {
          id: crypto.randomUUID(),
          name: workout.name || 'Copied Workout',
          startedAt: new Date().toISOString(),
          endedAt: null,
          exercises: clonedExercises,
          warmup: resetWarmupItems(workout.warmup),
        },
      }));
    },
    [fireCue, updateSnapshot]
  );

  const startWorkoutWithExercises = useCallback(
    (name: string, exercises: WorkoutExercise[], warmup?: WarmupItem[]) => {
      setIsMinimized(false);
      fireCue('workoutStart');
      updateSnapshot((prev) => ({
        ...prev,
        activeWorkout: {
          id: crypto.randomUUID(),
          name,
          startedAt: new Date().toISOString(),
          endedAt: null,
          exercises,
          warmup: resetWarmupItems(warmup),
        },
      }));
    },
    [fireCue, updateSnapshot]
  );

  const renameActiveWorkout = useCallback(
    (name: string) => {
      updateSnapshot((prev) =>
        prev.activeWorkout
          ? { ...prev, activeWorkout: { ...prev.activeWorkout, name } }
          : prev
      );
    },
    [updateSnapshot]
  );

  const finishActiveWorkout = useCallback(() => {
    setRestIsPaused(false);
    setIsMinimized(false);
    let finished: Workout | null = null;
    let hasPR = false;
    updateSnapshot((prev) => {
      if (!prev.activeWorkout) return prev;
      finished = {
        ...prev.activeWorkout,
        name: prev.activeWorkout.name.trim() || 'Workout',
        endedAt: new Date().toISOString(),
      };
      hasPR = buildSummaryRecaps(
        finished,
        prev.exercises,
        prev.workouts,
        prev.weightUnit
      ).some((r) => r.isRecord);
      return {
        ...prev,
        activeWorkout: null,
        restEndsAt: null,
        workouts: [finished, ...prev.workouts],
      };
    });
    if (finished) {
      fireCue(hasPR ? 'prFanfare' : 'workoutFinish');
      setShowSavedSummary(finished);
    }
  }, [fireCue, updateSnapshot]);

  const discardActiveWorkout = useCallback(() => {
    setRestIsPaused(false);
    setIsMinimized(false);
    updateSnapshot((prev) => ({
      ...prev,
      activeWorkout: null,
      restEndsAt: null,
    }));
  }, [updateSnapshot]);

  const buildSeededSetsForExercise = useCallback(
    (workouts: Workout[], exercise: Exercise, fallbackCount: number): LoggedSet[] => {
      for (const past of workouts) {
        const match = past.exercises.find((e) => e.exerciseID === exercise.id);
        if (match && match.sets.some((s) => s.completed)) {
          return match.sets.map((s, idx) => ({
            ...s,
            id: crypto.randomUUID(),
            position: idx,
            completed: false,
            isUserEdited: false,
          }));
        }
      }
      return Array.from({ length: Math.max(1, fallbackCount) }, (_, idx) =>
        createEmptySet(idx, exercise.kind)
      );
    },
    []
  );

  const addExerciseToActiveWorkout = useCallback(
    (exercise: Exercise) => {
      updateSnapshot((prev) => {
        if (!prev.activeWorkout) return prev;
        const pos = prev.activeWorkout.exercises.length;
        const sets = buildSeededSetsForExercise(prev.workouts, exercise, 3);
        const newEx: WorkoutExercise = {
          id: crypto.randomUUID(),
          exerciseID: exercise.id,
          position: pos,
          orderIndex: pos,
          plannedSets: sets.length,
          sets,
        };
        return {
          ...prev,
          activeWorkout: {
            ...prev.activeWorkout,
            exercises: [...prev.activeWorkout.exercises, newEx],
          },
        };
      });
    },
    [buildSeededSetsForExercise, updateSnapshot]
  );

  const swapExerciseInActiveWorkout = useCallback(
    (workoutExerciseId: string, newExercise: Exercise) => {
      updateSnapshot((prev) => {
        if (!prev.activeWorkout) return prev;
        return {
          ...prev,
          activeWorkout: {
            ...prev.activeWorkout,
            exercises: prev.activeWorkout.exercises.map((wEx) => {
              if (wEx.id !== workoutExerciseId) return wEx;
              const sets = buildSeededSetsForExercise(
                prev.workouts,
                newExercise,
                Math.max(1, wEx.sets.length)
              );
              return {
                ...wEx,
                exerciseID: newExercise.id,
                plannedSets: sets.length,
                sets,
                cardUnit: null,
              };
            }),
          },
        };
      });
    },
    [buildSeededSetsForExercise, updateSnapshot]
  );

  const removeExerciseFromActiveWorkout = useCallback(
    (workoutExerciseId: string) => {
      updateSnapshot((prev) => {
        if (!prev.activeWorkout) return prev;
        const removed = prev.activeWorkout.exercises.find((e) => e.id === workoutExerciseId);
        if (removed) setLastDeletedExercise(removed);
        const remaining = prev.activeWorkout.exercises
          .filter((e) => e.id !== workoutExerciseId)
          .map((e, i) => ({ ...e, position: i, orderIndex: i }));
        return {
          ...prev,
          activeWorkout: { ...prev.activeWorkout, exercises: remaining },
        };
      });
    },
    [updateSnapshot]
  );

  const undoDeleteExercise = useCallback(() => {
    if (!lastDeletedExercise) return;
    const toRestore = lastDeletedExercise;
    setLastDeletedExercise(null);
    updateSnapshot((prev) => {
      if (!prev.activeWorkout) return prev;
      const list = [...prev.activeWorkout.exercises];
      const idx = Math.min(toRestore.position, list.length);
      list.splice(idx, 0, toRestore);
      return {
        ...prev,
        activeWorkout: {
          ...prev.activeWorkout,
          exercises: list.map((e, i) => ({ ...e, position: i, orderIndex: i })),
        },
      };
    });
  }, [lastDeletedExercise, updateSnapshot]);

  const moveExerciseInActiveWorkout = useCallback(
    (fromIndex: number, toIndex: number) => {
      updateSnapshot((prev) => {
        if (!prev.activeWorkout) return prev;
        const list = [...prev.activeWorkout.exercises];
        if (
          fromIndex < 0 ||
          fromIndex >= list.length ||
          toIndex < 0 ||
          toIndex >= list.length
        ) {
          return prev;
        }
        const [moved] = list.splice(fromIndex, 1);
        list.splice(toIndex, 0, moved);
        return {
          ...prev,
          activeWorkout: {
            ...prev.activeWorkout,
            exercises: list.map((e, i) => ({ ...e, position: i, orderIndex: i })),
          },
        };
      });
    },
    [updateSnapshot]
  );

  const toggleExerciseCardUnit = useCallback(
    (workoutExerciseId: string) => {
      updateSnapshot((prev) => {
        if (!prev.activeWorkout) return prev;
        return {
          ...prev,
          activeWorkout: {
            ...prev.activeWorkout,
            exercises: prev.activeWorkout.exercises.map((ex) => {
              if (ex.id !== workoutExerciseId) return ex;
              const current = ex.cardUnit ?? prev.weightUnit;
              return { ...ex, cardUnit: current === 'kg' ? 'lb' : 'kg' };
            }),
          },
        };
      });
    },
    [updateSnapshot]
  );

  const addSetToExercise = useCallback(
    (workoutExerciseId: string) => {
      updateSnapshot((prev) => {
        if (!prev.activeWorkout) return prev;
        return {
          ...prev,
          activeWorkout: {
            ...prev.activeWorkout,
            exercises: prev.activeWorkout.exercises.map((wEx) => {
              if (wEx.id !== workoutExerciseId) return wEx;
              const defEx = prev.exercises.find((e) => e.id === wEx.exerciseID);
              const kind = defEx?.kind ?? 'Weight & reps';
              const newSet = createEmptySet(wEx.sets.length, kind, wEx.sets[0]);
              const nextSets = [...wEx.sets, newSet];
              return {
                ...wEx,
                plannedSets: Math.max(wEx.plannedSets, nextSets.length),
                sets: nextSets,
              };
            }),
          },
        };
      });
    },
    [updateSnapshot]
  );

  const removeSetFromExercise = useCallback(
    (workoutExerciseId: string, setId: string) => {
      updateSnapshot((prev) => {
        if (!prev.activeWorkout) return prev;
        return {
          ...prev,
          activeWorkout: {
            ...prev.activeWorkout,
            exercises: prev.activeWorkout.exercises.map((wEx) => {
              if (wEx.id !== workoutExerciseId) return wEx;
              const nextSets = wEx.sets
                .filter((s) => s.id !== setId)
                .map((s, idx) => ({ ...s, position: idx }));
              return {
                ...wEx,
                plannedSets: Math.max(1, nextSets.length),
                sets: nextSets,
              };
            }),
          },
        };
      });
    },
    [updateSnapshot]
  );

  const updateSet = useCallback(
    (workoutExerciseId: string, setId: string, patch: Partial<LoggedSet>) => {
      updateSnapshot((prev) => {
        if (!prev.activeWorkout) return prev;
        return {
          ...prev,
          activeWorkout: {
            ...prev.activeWorkout,
            exercises: prev.activeWorkout.exercises.map((wEx) => {
              if (wEx.id !== workoutExerciseId) return wEx;
              const idx = wEx.sets.findIndex((s) => s.id === setId);
              if (idx === -1) return wEx;
              const nextSets = wEx.sets.map((s, i) =>
                i === idx ? { ...s, ...patch, isUserEdited: true } : s
              );
              // Propagate first set values to unedited subsequent sets
              if (idx === 0) {
                const first = nextSets[0];
                for (let i = 1; i < nextSets.length; i++) {
                  if (!nextSets[i].isUserEdited) {
                    nextSets[i] = {
                      ...nextSets[i],
                      weight: first.weight,
                      reps: first.reps,
                      distance: first.distance,
                      duration: first.duration,
                    };
                  }
                }
              }
              return { ...wEx, sets: nextSets };
            }),
          },
        };
      });
    },
    [updateSnapshot]
  );

  const toggleSetComplete = useCallback(
    (workoutExerciseId: string, setId: string) => {
      const targetEx = snapshot.activeWorkout?.exercises.find((e) => e.id === workoutExerciseId);
      const targetSet = targetEx?.sets.find((s) => s.id === setId);
      const completing = Boolean(targetSet && !targetSet.completed);
      const shouldStartRest = Boolean(completing && !targetSet?.isWarmup);
      const finishesExercise = Boolean(
        completing &&
          targetEx &&
          targetEx.sets.length > 0 &&
          targetEx.sets.every((s) => s.id === setId || s.completed)
      );

      updateSnapshot((prev) => {
        if (!prev.activeWorkout) return prev;
        return {
          ...prev,
          activeWorkout: {
            ...prev.activeWorkout,
            exercises: prev.activeWorkout.exercises.map((wEx) => {
              if (wEx.id !== workoutExerciseId) return wEx;
              return {
                ...wEx,
                sets: wEx.sets.map((s) =>
                  s.id === setId ? { ...s, completed: !s.completed } : s
                ),
              };
            }),
          },
        };
      });
      if (finishesExercise) fireCue('exerciseComplete');
      if (shouldStartRest) startRestTimer();
    },
    [snapshot.activeWorkout, updateSnapshot, fireCue, startRestTimer]
  );

  const toggleSetWarmup = useCallback(
    (workoutExerciseId: string, setId: string) => {
      updateSnapshot((prev) => {
        if (!prev.activeWorkout) return prev;
        return {
          ...prev,
          activeWorkout: {
            ...prev.activeWorkout,
            exercises: prev.activeWorkout.exercises.map((wEx) => {
              if (wEx.id !== workoutExerciseId) return wEx;
              return {
                ...wEx,
                sets: wEx.sets.map((s) =>
                  s.id === setId ? { ...s, isWarmup: !s.isWarmup } : s
                ),
              };
            }),
          },
        };
      });
    },
    [updateSnapshot]
  );

  const applyLastSessionToExercise = useCallback(
    (workoutExerciseId: string) => {
      updateSnapshot((prev) => {
        if (!prev.activeWorkout) return prev;
        const wEx = prev.activeWorkout.exercises.find((e) => e.id === workoutExerciseId);
        if (!wEx) return prev;

        let lastSets: LoggedSet[] | null = null;
        for (const w of prev.workouts) {
          const m = w.exercises.find((e) => e.exerciseID === wEx.exerciseID);
          if (m && m.sets.some((s) => s.completed)) {
            lastSets = m.sets;
            break;
          }
        }
        if (!lastSets) return prev;

        const nextSets = wEx.sets.map((s, idx) => {
          const ref = lastSets![Math.min(idx, lastSets!.length - 1)];
          return {
            ...s,
            weight: ref.weight ?? s.weight,
            reps: ref.reps ?? s.reps,
            distance: ref.distance ?? s.distance,
            duration: ref.duration ?? s.duration,
            rpe: ref.rpe ?? s.rpe,
            isUserEdited: true,
          };
        });

        return {
          ...prev,
          activeWorkout: {
            ...prev.activeWorkout,
            exercises: prev.activeWorkout.exercises.map((e) =>
              e.id === workoutExerciseId ? { ...e, sets: nextSets } : e
            ),
          },
        };
      });
    },
    [updateSnapshot]
  );

  const toggleFavoriteExercise = useCallback(
    (exerciseId: string) => {
      updateSnapshot((prev) => {
        const current = prev.favoriteExerciseIDs ?? [];
        const exists = current.includes(exerciseId);
        const next = exists
          ? current.filter((id) => id !== exerciseId)
          : [...current, exerciseId];
        return { ...prev, favoriteExerciseIDs: next };
      });
    },
    [updateSnapshot]
  );

  const addCustomExercise = useCallback(
    (ex: Omit<Exercise, 'id' | 'isCustom' | 'archived'>): Exercise => {
      const created: Exercise = {
        ...ex,
        id: crypto.randomUUID(),
        isCustom: true,
        archived: false,
      };
      updateSnapshot((prev) => ({
        ...prev,
        exercises: [created, ...prev.exercises],
      }));
      return created;
    },
    [updateSnapshot]
  );

  const toggleArchiveExercise = useCallback(
    (exerciseId: string) => {
      updateSnapshot((prev) => ({
        ...prev,
        exercises: prev.exercises.map((e) =>
          e.id === exerciseId ? { ...e, archived: !e.archived } : e
        ),
      }));
    },
    [updateSnapshot]
  );

  const saveTemplateFromWorkout = useCallback(
    (workout: Workout, name?: string) => {
      const tpl: WorkoutTemplate = {
        id: crypto.randomUUID(),
        name: name?.trim() || workout.name || 'Saved Routine',
        exercises: workout.exercises.map((ex, idx) => ({
          ...ex,
          id: crypto.randomUUID(),
          position: idx,
          orderIndex: idx,
          sets: ex.sets.map((s, sIdx) => ({
            ...s,
            id: crypto.randomUUID(),
            position: sIdx,
            completed: false,
            isUserEdited: false,
          })),
        })),
        warmup: resetWarmupItems(workout.warmup),
        createdAt: new Date().toISOString(),
      };
      updateSnapshot((prev) => ({
        ...prev,
        templates: [tpl, ...prev.templates],
      }));
    },
    [updateSnapshot]
  );

  const createTemplate = useCallback(
    (data: {
      name: string;
      notes?: string | null;
      exercises: WorkoutExercise[];
      warmup?: WarmupItem[];
    }) => {
      const tpl: WorkoutTemplate = {
        id: crypto.randomUUID(),
        name: data.name.trim() || 'New Routine',
        notes: data.notes?.trim() || null,
        exercises: data.exercises.map((ex, idx) => ({
          ...ex,
          id: crypto.randomUUID(),
          position: idx,
          orderIndex: idx,
          plannedSets: ex.sets.length,
        })),
        warmup: resetWarmupItems(data.warmup),
        createdAt: new Date().toISOString(),
      };
      updateSnapshot((prev) => ({
        ...prev,
        templates: [tpl, ...prev.templates],
      }));
    },
    [updateSnapshot]
  );

  const updateTemplate = useCallback(
    (
      templateId: string,
      patch: {
        name: string;
        notes?: string | null;
        exercises: WorkoutExercise[];
        warmup?: WarmupItem[];
      }
    ) => {
      updateSnapshot((prev) => ({
        ...prev,
        templates: prev.templates.map((t) => {
          if (t.id !== templateId) return t;
          return {
            ...t,
            name: patch.name.trim() || t.name,
            notes: patch.notes?.trim() || null,
            exercises: patch.exercises.map((ex, idx) => ({
              ...ex,
              position: idx,
              orderIndex: idx,
              plannedSets: ex.sets.length,
            })),
            warmup: resetWarmupItems(patch.warmup),
          };
        }),
      }));
    },
    [updateSnapshot]
  );

  const duplicateTemplate = useCallback(
    (templateId: string) => {
      updateSnapshot((prev) => {
        const src = prev.templates.find((t) => t.id === templateId);
        if (!src) return prev;
        const copy: WorkoutTemplate = {
          ...src,
          id: crypto.randomUUID(),
          name: `${src.name} (Copy)`,
          createdAt: new Date().toISOString(),
          lastUsedAt: null,
          exercises: src.exercises.map((ex, idx) => ({
            ...ex,
            id: crypto.randomUUID(),
            position: idx,
            orderIndex: idx,
            sets: ex.sets.map((s, sIdx) => ({
              ...s,
              id: crypto.randomUUID(),
              position: sIdx,
              completed: false,
            })),
          })),
        };
        return {
          ...prev,
          templates: [copy, ...prev.templates],
        };
      });
    },
    [updateSnapshot]
  );

  const deleteTemplate = useCallback(
    (templateId: string) => {
      updateSnapshot((prev) => ({
        ...prev,
        templates: prev.templates.filter((t) => t.id !== templateId),
      }));
    },
    [updateSnapshot]
  );

  const restoreDefaultTemplates = useCallback(() => {
    updateSnapshot((prev) => ({
      ...prev,
      templates: mergeDefaultTemplates(prev.templates, prev.exercises, true),
    }));
  }, [updateSnapshot]);

  const deleteWorkoutFromHistory = useCallback(
    (workoutId: string) => {
      updateSnapshot((prev) => ({
        ...prev,
        workouts: prev.workouts.filter((w) => w.id !== workoutId),
      }));
    },
    [updateSnapshot]
  );

  const importSnapshotJSON = useCallback(
    (json: string): boolean => {
      try {
        const parsed = JSON.parse(json) as Partial<StoreSnapshot>;
        if (!Array.isArray(parsed.workouts)) return false;
        updateSnapshot((prev) => ({
          ...prev,
          workouts: parsed.workouts ?? prev.workouts,
          templates: parsed.templates ?? prev.templates,
          exercises: parsed.exercises?.length ? parsed.exercises : prev.exercises,
          weightUnit: parsed.weightUnit ?? prev.weightUnit,
        }));
        return true;
      } catch {
        return false;
      }
    },
    [updateSnapshot]
  );

  const value: WorkoutContextValue = {
    exercises: snapshot.exercises,
    workouts: snapshot.workouts,
    templates: snapshot.templates,
    activeWorkout: snapshot.activeWorkout,
    isMinimized,
    themeMode: snapshot.themeMode,
    weightUnit: snapshot.weightUnit,
    rpeEnabled: snapshot.rpeEnabled,
    defaultRestSeconds: snapshot.defaultRestSeconds,
    audioCuesEnabled,
    audioCueVolume,
    audioCueStyle,
    restCountdownPips,
    hapticsEnabled,
    restEndsAt: snapshot.restEndsAt,
    restIsPaused,
    restSecondsRemaining,
    showSavedSummary,
    lastDeletedExercise,
    now,
    user,
    syncStatus,
    syncError,
    lastSyncedAt,
    syncNow: async () => {
      if (user) {
        await pullFromCloud(user);
      }
    },
    refreshAuth: () => setAuthVersion((v) => v + 1),
    setIsMinimized,
    setThemeMode: (themeMode) => updateSnapshot((p) => ({ ...p, themeMode })),
    setWeightUnit: (weightUnit) => updateSnapshot((p) => ({ ...p, weightUnit })),
    setRpeEnabled: (rpeEnabled) => updateSnapshot((p) => ({ ...p, rpeEnabled })),
    setDefaultRestSeconds: (defaultRestSeconds) =>
      updateSnapshot((p) => ({ ...p, defaultRestSeconds })),
    setAudioCuesEnabled: (audioCuesEnabled) =>
      updateSnapshot((p) => ({ ...p, audioCuesEnabled })),
    setAudioCueVolume: (audioCueVolume) =>
      updateSnapshot((p) => ({ ...p, audioCueVolume: Math.max(0, Math.min(1, audioCueVolume)) })),
    setAudioCueStyle: (audioCueStyle) =>
      updateSnapshot((p) => ({ ...p, audioCueStyle })),
    setRestCountdownPips: (restCountdownPips) =>
      updateSnapshot((p) => ({ ...p, restCountdownPips })),
    setHapticsEnabled: (hapticsEnabled) =>
      updateSnapshot((p) => ({ ...p, hapticsEnabled })),
    setShowSavedSummary,
    startEmptyWorkout,
    startWarmupWorkout,
    startWorkoutFromTemplate,
    copyWorkoutToNew,
    startWorkoutWithExercises,
    renameActiveWorkout,
    finishActiveWorkout,
    discardActiveWorkout,
    applyWarmupPresetToActiveWorkout,
    toggleWarmupItemComplete,
    addWarmupItemToActiveWorkout,
    removeWarmupItemFromActiveWorkout,
    clearWarmupFromActiveWorkout,
    addExerciseToActiveWorkout,
    swapExerciseInActiveWorkout,
    removeExerciseFromActiveWorkout,
    undoDeleteExercise,
    moveExerciseInActiveWorkout,
    toggleExerciseCardUnit,
    addSetToExercise,
    removeSetFromExercise,
    updateSet,
    toggleSetComplete,
    toggleSetWarmup,
    applyLastSessionToExercise,
    startRestTimer,
    addRestSeconds,
    togglePauseRestTimer,
    skipRestTimer,
    favoriteExerciseIDs: snapshot.favoriteExerciseIDs ?? [],
    toggleFavoriteExercise,
    addCustomExercise,
    toggleArchiveExercise,
    saveTemplateFromWorkout,
    createTemplate,
    updateTemplate,
    duplicateTemplate,
    deleteTemplate,
    restoreDefaultTemplates,
    deleteWorkoutFromHistory,
    importSnapshotJSON,
  };

  return <WorkoutContext.Provider value={value}>{children}</WorkoutContext.Provider>;
};

export function useWorkoutStore(): WorkoutContextValue {
  const ctx = useContext(WorkoutContext);
  if (!ctx) throw new Error('useWorkoutStore must be used inside WorkoutProvider');
  return ctx;
}
