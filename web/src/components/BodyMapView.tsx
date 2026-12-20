import React, { useMemo, useState } from 'react';
import {
  Sparkles,
  AlertTriangle,
  Play,
  Check,
  ArrowLeft,
  RefreshCw,
  ArrowLeftRight,
  BookmarkPlus,
  Minus,
  Plus,
  Trash2,
  Star,
  Info,
  Flame,
} from 'lucide-react';
import { MALE_BACK_PATHS, MALE_FRONT_PATHS } from '../data/bodyPaths';
import {
  ALL_MUSCLE_REGIONS,
  type Exercise,
  type MuscleRegion,
  type ReadinessLevel,
  type WarmupItem,
  type WorkoutExercise,
  type WorkoutSplitShortcut,
} from '../types/models';
import {
  createWarmupItemsFromPreset,
  inferWarmupFocusFromRegions,
} from '../data/warmupPresets';
import {
  RECOVERY_COLORS,
  analyzeSystemicFatigue,
  calculateRegionRecovery,
  generateRecommendedWorkout,
  isStructuralSlug,
  slugToMuscleRegion,
  splitRegions,
} from '../utils/bodyMapLogic';
import { createEmptySet } from '../utils/workoutLogic';
import { useWorkoutStore } from '../store/WorkoutContext';
import { ExerciseLibraryView } from './ExerciseLibraryView';
import { ExerciseDetailModal } from './ExerciseDetailModal';

type Perspective = 'Dual View' | 'Anterior' | 'Posterior';

const VIEW_BOXES: Record<Perspective, string> = {
  'Dual View': '0 95 1445 1280',
  Anterior: '0 95 727 1280',
  Posterior: '718 95 727 1280',
};

const READINESS_LEVELS: { level: ReadinessLevel; desc: string }[] = [
  { level: 'Wrecked', desc: 'Minimal volume' },
  { level: 'Tired', desc: 'Reduced volume' },
  { level: 'Okay', desc: 'Standard volume' },
  { level: 'Great', desc: 'Peak intensity' },
];

const SPLITS: WorkoutSplitShortcut[] = ['Push', 'Pull', 'Legs', 'Upper', 'Lower', 'Full body'];
const GYM_EQUIPMENT_OPTIONS = [
  'Barbell',
  'Dumbbell',
  'Cable',
  'Machine',
  'Bodyweight',
  'Kettlebell',
  'Other',
];

export const BodyMapView: React.FC<{ onStarted?: () => void }> = ({ onStarted }) => {
  const {
    workouts,
    exercises,
    availableEquipment,
    favoriteExerciseIDs,
    setAvailableEquipment,
    toggleAvailableEquipment,
    startWorkoutWithExercises,
    createTemplate,
  } = useWorkoutStore();
  const [perspective, setPerspective] = useState<Perspective>('Dual View');
  const [selectedRegions, setSelectedRegions] = useState<MuscleRegion[]>([]);
  const [inspectedRegion, setInspectedRegion] = useState<MuscleRegion | null>(null);
  const [readiness, setReadiness] = useState<ReadinessLevel>('Okay');
  const [favoritesOnly, setFavoritesOnly] = useState(false);
  const [includeWarmup, setIncludeWarmup] = useState(true);
  const [duration, setDuration] = useState<number>(45);

  const [previewPlan, setPreviewPlan] = useState<{
    title: string;
    exercises: WorkoutExercise[];
    warmup?: WarmupItem[];
  } | null>(null);
  const [swapTargetId, setSwapTargetId] = useState<string | null>(null);
  const [savedAsRoutine, setSavedAsRoutine] = useState(false);
  const [infoExercise, setInfoExercise] = useState<Exercise | null>(null);

  const exMap = useMemo(() => new Map(exercises.map((e) => [e.id, e])), [exercises]);

  const recovery = useMemo(
    () => calculateRegionRecovery(workouts, exercises),
    [workouts, exercises]
  );

  const fatigue = useMemo(() => analyzeSystemicFatigue(workouts), [workouts]);

  const pathGroups = useMemo(() => {
    if (perspective === 'Anterior') return MALE_FRONT_PATHS;
    if (perspective === 'Posterior') return MALE_BACK_PATHS;
    return [...MALE_FRONT_PATHS, ...MALE_BACK_PATHS];
  }, [perspective]);

  const toggleRegion = (region: MuscleRegion) => {
    setInspectedRegion(region);
    setSelectedRegions((prev) =>
      prev.includes(region) ? prev.filter((r) => r !== region) : [...prev, region]
    );
  };

  const applySplit = (split: WorkoutSplitShortcut) => {
    setSelectedRegions(splitRegions(split));
  };

  const handleGeneratePreview = () => {
    const plan = generateRecommendedWorkout({
      targetRegions: selectedRegions,
      readiness,
      availableEquipment,
      favoriteExerciseIDs,
      favoritesOnly,
      recovery,
      workouts,
      excludeExerciseIDs: previewPlan?.exercises.map((e) => e.exerciseID) ?? [],
      exercises,
      durationMinutes: duration,
    });
    setSavedAsRoutine(false);
    const warmupFocus = inferWarmupFocusFromRegions(selectedRegions);
    setPreviewPlan({
      ...plan,
      warmup: includeWarmup ? createWarmupItemsFromPreset(warmupFocus) : undefined,
    });
  };

  const handlePreviewSetCount = (wExId: string, delta: number) => {
    setPreviewPlan((prev) => {
      if (!prev) return prev;
      return {
        ...prev,
        exercises: prev.exercises.map((wEx) => {
          if (wEx.id !== wExId) return wEx;
          const target = Math.min(10, Math.max(1, wEx.sets.length + delta));
          if (target === wEx.sets.length) return wEx;
          if (target < wEx.sets.length) {
            const nextSets = wEx.sets.slice(0, target).map((s, idx) => ({ ...s, position: idx }));
            return { ...wEx, plannedSets: target, sets: nextSets };
          }
          const def = exMap.get(wEx.exerciseID);
          const kind = def?.kind ?? 'Weight & reps';
          const nextSets = [...wEx.sets];
          while (nextSets.length < target) {
            nextSets.push(createEmptySet(nextSets.length, kind, wEx.sets[0]));
          }
          return { ...wEx, plannedSets: target, sets: nextSets };
        }),
      };
    });
  };

  const handleSwapExercise = (newEx: Exercise) => {
    if (!swapTargetId) return;
    setPreviewPlan((prev) => {
      if (!prev) return prev;
      return {
        ...prev,
        exercises: prev.exercises.map((wEx) => {
          if (wEx.id !== swapTargetId) return wEx;
          const count = Math.max(1, wEx.sets.length);
          return {
            ...wEx,
            exerciseID: newEx.id,
            sets: Array.from({ length: count }, (_, idx) => createEmptySet(idx, newEx.kind)),
          };
        }),
      };
    });
    setSwapTargetId(null);
  };

  const handleRemoveFromPreview = (wExId: string) => {
    setPreviewPlan((prev) => {
      if (!prev || prev.exercises.length <= 1) return prev;
      return {
        ...prev,
        exercises: prev.exercises
          .filter((e) => e.id !== wExId)
          .map((e, idx) => ({ ...e, position: idx, orderIndex: idx })),
      };
    });
  };

  const handleStartFromPreview = () => {
    if (!previewPlan) return;
    startWorkoutWithExercises(previewPlan.title, previewPlan.exercises, previewPlan.warmup);
    onStarted?.();
  };

  const handleSavePreviewAsRoutine = () => {
    if (!previewPlan || savedAsRoutine) return;
    createTemplate({
      name: previewPlan.title,
      exercises: previewPlan.exercises,
      warmup: previewPlan.warmup,
    });
    setSavedAsRoutine(true);
  };

  const inspectedInfo = inspectedRegion ? recovery[inspectedRegion] : null;
  const inspectedIsTargeted = inspectedRegion ? selectedRegions.includes(inspectedRegion) : false;
  const recoveringTargets = selectedRegions
    .map((r) => recovery[r])
    .filter((info) => info.state === 'Recovering');

  if (previewPlan) {
    return (
      <div className="space-y-4">
        <div className="flex items-center justify-between">
          <button
            onClick={() => setPreviewPlan(null)}
            className="inline-flex items-center gap-1.5 text-xs font-bold text-[var(--secondary)] hover:text-[var(--text)]"
          >
            <ArrowLeft className="h-4 w-4" />
            <span>Back to Coach</span>
          </button>

          <button
            onClick={handleGeneratePreview}
            className="inline-flex items-center gap-1.5 rounded-full bg-[var(--subtle)] px-3 py-1.5 text-xs font-semibold hover:text-[#ff591f]"
          >
            <RefreshCw className="h-3.5 w-3.5" />
            <span>Regenerate</span>
          </button>
        </div>

        <div>
          <label className="mb-1 block text-[11px] font-bold uppercase tracking-wider text-[var(--secondary)]">
            Workout Title
          </label>
          <input
            type="text"
            value={previewPlan.title}
            onChange={(e) =>
              setPreviewPlan((prev) => (prev ? { ...prev, title: e.target.value } : prev))
            }
            className="w-full rounded-xl border border-[var(--card-border)] bg-[var(--card)] px-3.5 py-2.5 text-base font-extrabold text-[var(--text)] focus:border-[#ff591f] focus:outline-none"
          />
        </div>

        {previewPlan.warmup && previewPlan.warmup.length > 0 && (
          <div className="rounded-2xl border border-amber-500/30 bg-amber-500/5 p-3">
            <div className="flex items-center justify-between gap-2">
              <div className="flex items-center gap-2 text-xs font-bold text-[var(--warmup-amber)]">
                <Flame className="h-4 w-4" />
                <span>Warm-Up Included ({previewPlan.warmup.length} drills)</span>
              </div>
              <button
                type="button"
                onClick={() =>
                  setPreviewPlan((prev) => (prev ? { ...prev, warmup: undefined } : prev))
                }
                className="text-[11px] font-semibold text-[var(--secondary)] hover:text-red-400"
              >
                Remove
              </button>
            </div>
            <div className="mt-1.5 text-xs text-[var(--secondary)]">
              {previewPlan.warmup.map((w) => w.name).join(' · ')}
            </div>
          </div>
        )}

        <div className="space-y-2.5">
          {previewPlan.exercises.map((wEx) => {
            const def = exMap.get(wEx.exerciseID);
            return (
              <div
                key={wEx.id}
                className="flex items-center justify-between gap-2 rounded-2xl border border-[var(--card-border)] bg-[var(--card)] p-3.5"
              >
                <div className="min-w-0 flex-1">
                  <div className="flex items-center gap-1.5">
                    <div className="truncate text-sm font-bold">{def?.name ?? 'Exercise'}</div>
                    {def && (
                      <button
                        type="button"
                        onClick={() => setInfoExercise(def)}
                        className="shrink-0 rounded-full p-0.5 text-[#ff591f] hover:bg-[#ff591f]/10"
                        title="Exercise info"
                      >
                        <Info className="h-3.5 w-3.5" />
                      </button>
                    )}
                  </div>
                  <div className="text-xs text-[var(--secondary)]">
                    {def?.muscleGroup ?? 'Muscle'} · {def?.equipment ?? 'Equipment'}
                  </div>
                </div>

                <div className="flex items-center gap-1 rounded-xl bg-[var(--subtle)] px-1.5 py-1">
                  <button
                    type="button"
                    disabled={wEx.sets.length <= 1}
                    onClick={() => handlePreviewSetCount(wEx.id, -1)}
                    className="rounded-lg p-1 text-[var(--secondary)] hover:text-[var(--text)] disabled:opacity-30"
                  >
                    <Minus className="h-3.5 w-3.5" />
                  </button>
                  <span className="min-w-[44px] text-center tabular-nums text-xs font-bold">
                    {wEx.sets.length} {wEx.sets.length === 1 ? 'set' : 'sets'}
                  </span>
                  <button
                    type="button"
                    disabled={wEx.sets.length >= 10}
                    onClick={() => handlePreviewSetCount(wEx.id, 1)}
                    className="rounded-lg p-1 text-[var(--secondary)] hover:text-[var(--text)] disabled:opacity-30"
                  >
                    <Plus className="h-3.5 w-3.5" />
                  </button>
                </div>

                <button
                  type="button"
                  onClick={() => setSwapTargetId(wEx.id)}
                  className="rounded-xl bg-[var(--subtle)] p-2 text-[var(--cool-cyan)] hover:bg-[var(--cool-cyan)]/15"
                  title="Swap exercise"
                >
                  <ArrowLeftRight className="h-3.5 w-3.5" />
                </button>

                {previewPlan.exercises.length > 1 && (
                  <button
                    type="button"
                    onClick={() => handleRemoveFromPreview(wEx.id)}
                    className="rounded-xl p-2 text-red-400 hover:bg-red-500/10"
                    title="Remove exercise"
                  >
                    <Trash2 className="h-3.5 w-3.5" />
                  </button>
                )}
              </div>
            );
          })}
        </div>

        <div className="flex flex-col gap-2.5 pt-1 sm:flex-row">
          <button
            type="button"
            disabled={savedAsRoutine}
            onClick={handleSavePreviewAsRoutine}
            className="flex flex-1 items-center justify-center gap-2 rounded-2xl bg-[var(--subtle)] py-3 text-sm font-bold disabled:text-[var(--signal-green-text)]"
          >
            {savedAsRoutine ? (
              <>
                <Check className="h-4 w-4" />
                <span>Saved as Routine</span>
              </>
            ) : (
              <>
                <BookmarkPlus className="h-4 w-4 text-[var(--cool-cyan)]" />
                <span>Save as Routine</span>
              </>
            )}
          </button>

          <button
            type="button"
            onClick={handleStartFromPreview}
            className="flex flex-1 items-center justify-center gap-2 rounded-2xl bg-[#ff591f] py-3.5 text-sm font-extrabold text-white shadow-lg shadow-[#ff591f]/25 transition hover:brightness-110"
          >
            <Play className="h-4 w-4 fill-current" />
            <span>Start Workout</span>
          </button>
        </div>

        {swapTargetId && (
          <div className="fixed inset-0 z-[60] overflow-y-auto bg-[var(--bg)] p-4">
            <div className="mx-auto max-w-2xl">
              <ExerciseLibraryView
                selectionMode
                onSelect={handleSwapExercise}
                onClose={() => setSwapTargetId(null)}
              />
            </div>
          </div>
        )}

        {infoExercise && (
          <ExerciseDetailModal exercise={infoExercise} onClose={() => setInfoExercise(null)} />
        )}
      </div>
    );
  }

  return (
    <div className="space-y-4">
      {fatigue.isHighFatigue && fatigue.alertMessage && (
        <div className="flex items-start gap-3 rounded-xl border border-amber-500/40 bg-amber-500/10 p-3 text-sm text-[var(--warmup-amber)]">
          <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0 text-[var(--warmup-amber)]" />
          <span>{fatigue.alertMessage}</span>
        </div>
      )}

      {/* Perspective & Legend */}
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="inline-flex rounded-xl bg-[var(--subtle)] p-1">
          {(['Dual View', 'Anterior', 'Posterior'] as Perspective[]).map((p) => (
            <button
              key={p}
              onClick={() => setPerspective(p)}
              className={`rounded-lg px-3 py-1.5 text-xs font-semibold transition ${
                perspective === p
                  ? 'bg-[var(--card)] text-[var(--text)] shadow-sm'
                  : 'text-[var(--secondary)] hover:text-[var(--text)]'
              }`}
            >
              {p}
            </button>
          ))}
        </div>

        <div className="flex flex-wrap items-center gap-3 text-[11px] text-[var(--secondary)]">
          {(['Ready', 'Almost Ready', 'Recovering', 'Neglected'] as const).map((st) => (
            <span key={st} className="inline-flex items-center gap-1.5">
              <span
                className="h-2.5 w-2.5 rounded-full"
                style={{ backgroundColor: RECOVERY_COLORS[st] }}
              />
              {st}
            </span>
          ))}
        </div>
      </div>

      {/* SVG Anatomical Map */}
      <div className="relative flex flex-col items-center rounded-2xl border border-[var(--card-border)] bg-[var(--card)] p-4">
        <svg
          viewBox={VIEW_BOXES[perspective]}
          className="h-[320px] w-full max-w-[440px] select-none"
        >
          {pathGroups.map((group, gIdx) => {
            const structural = isStructuralSlug(group.slug);
            const region = slugToMuscleRegion(group.slug);
            const isSelected = region ? selectedRegions.includes(region) : false;
            const isInspected = region ? inspectedRegion === region : false;
            const rec = region ? recovery[region] : null;
            const fill = structural
              ? 'rgba(130, 138, 148, 0.25)'
              : rec
                ? RECOVERY_COLORS[rec.state]
                : 'rgba(150, 150, 150, 0.35)';

            const allPaths = [...group.common, ...group.left, ...group.right];
            return (
              <g
                key={`${group.slug}-${gIdx}`}
                onClick={() => region && setInspectedRegion(region)}
                className={region ? 'cursor-pointer transition-opacity hover:opacity-90' : ''}
              >
                {allPaths.map((d, pIdx) => (
                  <path
                    key={pIdx}
                    d={d}
                    fill={fill}
                    fillOpacity={structural ? 0.5 : isSelected ? 0.95 : 0.62}
                    stroke={
                      isSelected
                        ? 'var(--text)'
                        : isInspected
                          ? 'var(--cool-cyan)'
                          : 'rgba(18,20,23,0.55)'
                    }
                    strokeWidth={isSelected ? 4 : isInspected ? 3 : 1.5}
                  />
                ))}
              </g>
            );
          })}
        </svg>

        {inspectedInfo ? (
          <div className="mt-2 flex w-full items-center justify-between gap-2 rounded-xl border border-[var(--card-border)] bg-[var(--subtle)] px-3.5 py-2 text-xs">
            <div className="min-w-0">
              <div className="flex items-center gap-2">
                <span className="font-semibold text-[var(--text)]">{inspectedInfo.region}</span>
                <span className="tabular-nums text-[var(--secondary)]">
                  {inspectedInfo.hoursSinceLastTrained !== null
                    ? inspectedInfo.hoursSinceLastTrained < 24
                      ? `${Math.round(inspectedInfo.hoursSinceLastTrained)}h ago`
                      : `${Math.round(inspectedInfo.hoursSinceLastTrained / 24)}d ago`
                    : 'Not logged'}
                </span>
              </div>
              <div className="text-[var(--secondary)]">
                {inspectedInfo.state} · {inspectedInfo.readinessPercent}% ready
              </div>
            </div>

            <button
              type="button"
              onClick={() => toggleRegion(inspectedInfo.region)}
              className={`inline-flex shrink-0 items-center gap-1 rounded-full px-3 py-1 text-[11px] font-bold transition ${
                inspectedIsTargeted
                  ? 'bg-[#ff591f] text-white'
                  : 'bg-[#ff591f]/15 text-[#ff591f] hover:bg-[#ff591f]/25'
              }`}
            >
              {inspectedIsTargeted ? (
                <>
                  <Check className="h-3 w-3" />
                  <span>Targeted</span>
                </>
              ) : (
                <>
                  <Plus className="h-3 w-3" />
                  <span>Target</span>
                </>
              )}
            </button>
          </div>
        ) : (
          <div className="mt-2 text-center text-[11px] text-[var(--secondary)]">
            Tap any muscle on the map to inspect its recovery status
          </div>
        )}
      </div>

      {/* Quick Split Shortcuts */}
      <div>
        <div className="mb-1.5 flex items-center justify-between">
          <span className="text-xs font-semibold uppercase tracking-wider text-[var(--secondary)]">
            Target Muscles ({selectedRegions.length || 'Auto'})
          </span>
          {selectedRegions.length > 0 && (
            <button
              onClick={() => setSelectedRegions([])}
              className="text-xs font-medium text-[#ff591f]"
            >
              Clear
            </button>
          )}
        </div>
        <div className="flex flex-wrap gap-1.5">
          {SPLITS.map((sp) => (
            <button
              key={sp}
              onClick={() => applySplit(sp)}
              className="rounded-full border border-[var(--card-border)] bg-[var(--card)] px-3 py-1 text-xs font-medium hover:border-[#ff591f]"
            >
              {sp}
            </button>
          ))}
        </div>
        <div className="mt-2 flex flex-wrap gap-1.5">
          {ALL_MUSCLE_REGIONS.map((r) => {
            const active = selectedRegions.includes(r);
            return (
              <button
                key={r}
                onClick={() => toggleRegion(r)}
                className={`inline-flex items-center gap-1 rounded-lg px-2.5 py-1 text-[11px] font-medium transition ${
                  active
                    ? 'bg-[#ff591f] text-white'
                    : 'bg-[var(--subtle)] text-[var(--secondary)] hover:text-[var(--text)]'
                }`}
              >
                {active && <Check className="h-3 w-3" />}
                {r}
              </button>
            );
          })}
        </div>

        {recoveringTargets.length > 0 && (
          <div className="mt-2.5 flex items-start gap-2 rounded-xl border border-amber-500/35 bg-amber-500/10 px-3 py-2 text-xs text-[var(--warmup-amber)]">
            <AlertTriangle className="mt-0.5 h-3.5 w-3.5 shrink-0 text-[var(--warmup-amber)]" />
            <span>
              {recoveringTargets.length === 1
                ? `${recoveringTargets[0].region} is ${recoveringTargets[0].readinessPercent}% recovered — consider lighter volume or swapping.`
                : `${recoveringTargets
                    .map((r) => `${r.region} (${r.readinessPercent}%)`)
                    .join(', ')} are still recovering — consider lighter volume or swapping.`}
            </span>
          </div>
        )}
      </div>

      {/* Readiness */}
      <div>
        <label className="mb-1 block text-xs font-semibold uppercase tracking-wider text-[var(--secondary)]">
          Readiness
        </label>
        <select
          value={readiness}
          onChange={(e) => setReadiness(e.target.value as ReadinessLevel)}
          className="w-full rounded-xl border border-[var(--card-border)] bg-[var(--card)] px-3 py-2 text-sm text-[var(--text)]"
        >
          {READINESS_LEVELS.map((r) => (
            <option key={r.level} value={r.level}>
              {r.level} ({r.desc})
            </option>
          ))}
        </select>
      </div>

      {/* My Gym Equipment (Saved) */}
      <div>
        <div className="mb-1.5 flex items-center justify-between">
          <span className="text-xs font-semibold uppercase tracking-wider text-[var(--secondary)]">
            My Gym Equipment ({availableEquipment.length === 0 ? 'All' : availableEquipment.length})
          </span>
          {availableEquipment.length > 0 && (
            <button
              type="button"
              onClick={() => setAvailableEquipment([])}
              className="text-xs font-medium text-[#ff591f]"
            >
              Use All
            </button>
          )}
        </div>
        <div className="flex flex-wrap gap-1.5">
          <button
            type="button"
            onClick={() => setAvailableEquipment([])}
            className={`rounded-lg px-2.5 py-1 text-[11px] font-medium transition ${
              availableEquipment.length === 0
                ? 'bg-[#00e0f2] text-black font-bold'
                : 'bg-[var(--subtle)] text-[var(--secondary)] hover:text-[var(--text)]'
            }`}
          >
            All
          </button>
          {GYM_EQUIPMENT_OPTIONS.map((eq) => {
            const active = availableEquipment.includes(eq);
            return (
              <button
                key={eq}
                type="button"
                onClick={() => toggleAvailableEquipment(eq)}
                className={`inline-flex items-center gap-1 rounded-lg px-2.5 py-1 text-[11px] font-medium transition ${
                  active
                    ? 'bg-[#00e0f2] text-black font-bold'
                    : 'bg-[var(--subtle)] text-[var(--secondary)] hover:text-[var(--text)]'
                }`}
              >
                {active && <Check className="h-3 w-3" />}
                {eq}
              </button>
            );
          })}
        </div>

        {/* Favorite / Starred Machines Preference */}
        <div className="mt-2.5 flex items-center justify-between rounded-xl border border-[var(--card-border)] bg-[var(--card)] px-3 py-2">
          <div className="flex items-center gap-2 text-xs">
            <Star className="h-3.5 w-3.5 fill-[#ffcc1a] text-[var(--record-gold-text)]" />
            <span>
              {favoriteExerciseIDs.length > 0
                ? `Prioritizing ${favoriteExerciseIDs.length} starred ${
                    favoriteExerciseIDs.length === 1 ? 'exercise' : 'exercises'
                  }`
                : 'Star your gym machines in Exercises to prioritize them'}
            </span>
          </div>
          {favoriteExerciseIDs.length > 0 && (
            <button
              type="button"
              onClick={() => setFavoritesOnly((v) => !v)}
              className={`rounded-full px-2.5 py-1 text-[11px] font-bold transition ${
                favoritesOnly
                  ? 'bg-[#ffcc1a] text-black'
                  : 'bg-[var(--subtle)] text-[var(--secondary)]'
              }`}
            >
              {favoritesOnly ? 'Starred Only' : 'Prioritize'}
            </button>
          )}
        </div>
      </div>

      {/* Include Warm-Up toggle */}
      <div className="flex items-center justify-between rounded-xl border border-[var(--card-border)] bg-[var(--card)] px-3 py-2.5">
        <div className="flex items-center gap-2 text-xs">
          <Flame className="h-4 w-4 text-[var(--warmup-amber)]" />
          <div>
            <div className="font-bold">Include 5-min Warm-Up</div>
            <div className="text-[11px] text-[var(--secondary)]">
              Tailored mobility &amp; activation drills before lifting
            </div>
          </div>
        </div>
        <button
          type="button"
          onClick={() => setIncludeWarmup((v) => !v)}
          className={`rounded-full px-3 py-1 text-[11px] font-bold transition ${
            includeWarmup
              ? 'bg-amber-500 text-black'
              : 'bg-[var(--subtle)] text-[var(--secondary)]'
          }`}
        >
          {includeWarmup ? 'Included' : 'Off'}
        </button>
      </div>

      {/* Duration slider */}
      <div>
        <div className="mb-1 flex justify-between text-xs">
          <span className="font-semibold uppercase tracking-wider text-[var(--secondary)]">
            Target Duration
          </span>
          <span className="tabular-nums font-bold text-[var(--text)]">{duration} min</span>
        </div>
        <input
          type="range"
          min={20}
          max={75}
          step={5}
          value={duration}
          onChange={(e) => setDuration(Number(e.target.value))}
          className="w-full accent-[#ff591f]"
        />
      </div>

      <button
        onClick={handleGeneratePreview}
        className="flex w-full items-center justify-center gap-2 rounded-2xl bg-[#ff591f] py-3.5 text-sm font-bold text-white shadow-lg shadow-[#ff591f]/20 transition hover:brightness-110 active:scale-[0.99]"
      >
        <Sparkles className="h-4 w-4" />
        <span>Preview Recommended Workout</span>
      </button>
    </div>
  );
};
