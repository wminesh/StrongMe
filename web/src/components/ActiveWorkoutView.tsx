import React, { useMemo, useState } from 'react';
import {
  ChevronLeft,
  ChevronRight,
  Plus,
  Minus,
  Check,
  Info,
  Trash2,
  ArrowUp,
  ArrowDown,
  Pause,
  Play,
  Hourglass,
  RotateCcw,
} from 'lucide-react';
import { useWorkoutStore } from '../store/WorkoutContext';
import {
  applyWeightChip,
  calculateProgress,
  chipValues,
  convertToDisplay,
  convertToKg,
  formatDurationClock,
  formatSetCompact,
  formatSetFull,
  getLastSessionSets,
  stepReps,
  stepWeight,
} from '../utils/workoutLogic';
import type { Exercise, LoggedSet, WorkoutExercise } from '../types/models';
import { ExerciseLibraryView } from './ExerciseLibraryView';
import { ExerciseDetailModal } from './ExerciseDetailModal';

interface FlatDeckItem {
  workoutExercise: WorkoutExercise;
  exercise?: Exercise;
  set: LoggedSet;
  setIndex: number;
  totalSetsForEx: number;
}

export const ActiveWorkoutView: React.FC = () => {
  const {
    activeWorkout,
    exercises,
    workouts,
    viewMode,
    weightUnit,
    rpeEnabled,
    now,
    restSecondsRemaining,
    restIsPaused,
    deckCurrentIndex,
    lastDeletedExercise,
    setViewMode,
    setIsMinimized,
    setWeightUnit,
    setDeckCurrentIndex,
    renameActiveWorkout,
    finishActiveWorkout,
    discardActiveWorkout,
    addExerciseToActiveWorkout,
    removeExerciseFromActiveWorkout,
    undoDeleteExercise,
    moveExerciseInActiveWorkout,
    toggleExerciseCardUnit,
    addSetToExercise,
    removeSetFromExercise,
    updateSet,
    toggleSetComplete,
    applyLastSessionToExercise,
    addRestSeconds,
    togglePauseRestTimer,
    skipRestTimer,
  } = useWorkoutStore();

  const [showAddPicker, setShowAddPicker] = useState(false);
  const [showFinishSheet, setShowFinishSheet] = useState(false);
  const [confirmDiscard, setConfirmDiscard] = useState(false);
  const [infoExercise, setInfoExercise] = useState<Exercise | null>(null);

  const exMap = useMemo(() => new Map(exercises.map((e) => [e.id, e])), [exercises]);

  const deckItems: FlatDeckItem[] = useMemo(() => {
    if (!activeWorkout) return [];
    const items: FlatDeckItem[] = [];
    for (const wEx of activeWorkout.exercises) {
      const def = exMap.get(wEx.exerciseID);
      wEx.sets.forEach((s, idx) => {
        items.push({
          workoutExercise: wEx,
          exercise: def,
          set: s,
          setIndex: idx,
          totalSetsForEx: wEx.sets.length,
        });
      });
    }
    return items;
  }, [activeWorkout, exMap]);

  if (!activeWorkout) return null;

  const progress = calculateProgress(activeWorkout);
  const elapsedSec = Math.max(
    0,
    Math.floor((now - new Date(activeWorkout.startedAt).getTime()) / 1000)
  );

  const clampedDeckIndex = Math.min(deckCurrentIndex, Math.max(0, deckItems.length - 1));
  const currentDeckItem = deckItems[clampedDeckIndex];

  return (
    <div className="fixed inset-0 z-40 flex flex-col bg-[var(--bg)] text-[var(--text)]">
      {/* Top Bar */}
      <header className="border-b border-[var(--card-border)] bg-[var(--bg)] px-4 pt-3 pb-2">
        <div className="mx-auto flex max-w-2xl items-center justify-between gap-2">
          <button
            onClick={() => setIsMinimized(true)}
            className="inline-flex items-center gap-0.5 text-sm font-semibold text-[#ff591f]"
          >
            <ChevronLeft className="h-5 w-5" />
            <span>Home</span>
          </button>

          {/* Deck | List Toggle */}
          <div className="inline-flex rounded-full bg-[var(--subtle)] p-1">
            {(['Deck', 'List'] as const).map((m) => (
              <button
                key={m}
                onClick={() => setViewMode(m)}
                className={`rounded-full px-4 py-1 text-xs font-bold transition ${
                  viewMode === m
                    ? 'bg-[var(--pill)] text-[var(--text)] shadow-sm'
                    : 'text-[var(--secondary)]'
                }`}
              >
                {m}
              </button>
            ))}
          </div>

          <button
            onClick={() => setShowFinishSheet(true)}
            className="rounded-full bg-[#ff591f] px-4 py-1.5 text-xs font-extrabold text-white shadow-md shadow-[#ff591f]/25"
          >
            Finish
          </button>
        </div>

        {/* Status Strip */}
        <div className="mx-auto mt-2.5 flex max-w-2xl items-center justify-between text-xs">
          <div className="flex items-center gap-2 tabular-nums">
            <span className="h-2 w-2 rounded-full bg-[#ff591f]" />
            <span className="font-bold">
              {viewMode === 'Deck'
                ? `${progress.completedSets} of ${progress.totalSets} sets`
                : `${progress.exercisesRatioText} exercises`}
            </span>
            <span className="text-[var(--secondary)]">·</span>
            <span className="font-mono text-[var(--secondary)]">
              {formatDurationClock(elapsedSec)}
            </span>
          </div>

          <button
            onClick={() => setWeightUnit(weightUnit === 'kg' ? 'lb' : 'kg')}
            className="rounded-md bg-[var(--subtle)] px-2 py-0.5 text-[11px] font-bold uppercase text-[var(--text)]"
          >
            {weightUnit}
          </button>
        </div>

        {/* Progress Bar */}
        <div className="mx-auto mt-2 h-1 max-w-2xl overflow-hidden rounded-full bg-[var(--subtle)]">
          <div
            className="h-full bg-[#0dd966] transition-all duration-300"
            style={{ width: `${Math.round(progress.fraction * 100)}%` }}
          />
        </div>
      </header>

      {/* Main Content */}
      <main className="flex-1 overflow-y-auto px-4 py-4">
        <div className="mx-auto max-w-2xl">
          {viewMode === 'Deck' ? (
            deckItems.length === 0 ? (
              <div className="rounded-3xl border border-[var(--card-border)] bg-[var(--card)] p-8 text-center">
                <p className="font-bold">No exercises in this workout yet</p>
                <p className="mt-1 text-sm text-[var(--secondary)]">
                  Add an exercise to start logging sets in Deck mode.
                </p>
                <button
                  onClick={() => setShowAddPicker(true)}
                  className="mt-4 inline-flex items-center gap-1.5 rounded-2xl bg-[#ff591f] px-5 py-3 text-sm font-bold text-white"
                >
                  <Plus className="h-4 w-4" /> Add Exercise
                </button>
              </div>
            ) : currentDeckItem ? (
              <DeckSetCard
                item={currentDeckItem}
                unit={currentDeckItem.workoutExercise.cardUnit ?? weightUnit}
                workouts={workouts}
                rpeEnabled={rpeEnabled}
                onShowInfo={() => currentDeckItem.exercise && setInfoExercise(currentDeckItem.exercise)}
                onToggleUnit={() => toggleExerciseCardUnit(currentDeckItem.workoutExercise.id)}
                onUpdateSet={(patch) =>
                  updateSet(currentDeckItem.workoutExercise.id, currentDeckItem.set.id, patch)
                }
                onToggleCompleteAndAdvance={() => {
                  if (!currentDeckItem.set.completed) {
                    toggleSetComplete(currentDeckItem.workoutExercise.id, currentDeckItem.set.id);
                  }
                  if (clampedDeckIndex < deckItems.length - 1) {
                    setDeckCurrentIndex(clampedDeckIndex + 1);
                  }
                }}
                onToggleCompleteOnly={() =>
                  toggleSetComplete(currentDeckItem.workoutExercise.id, currentDeckItem.set.id)
                }
              />
            ) : null
          ) : (
            /* LIST MODE */
            <div className="space-y-4 pb-20">
              <input
                type="text"
                value={activeWorkout.name}
                onChange={(e) => renameActiveWorkout(e.target.value)}
                placeholder="Workout Name"
                className="w-full rounded-2xl border border-[var(--card-border)] bg-[var(--card)] px-4 py-3 text-lg font-extrabold focus:border-[#ff591f] focus:outline-none"
              />

              <button
                onClick={() => setShowAddPicker(true)}
                className="flex w-full items-center justify-center gap-1.5 rounded-2xl bg-[#ff591f]/15 py-3 text-sm font-bold text-[#ff591f] transition hover:bg-[#ff591f]/25"
              >
                <Plus className="h-4 w-4" />
                <span>Add exercise</span>
              </button>

              {activeWorkout.exercises.map((wEx, idx) => {
                const def = exMap.get(wEx.exerciseID);
                const cardUnit = wEx.cardUnit ?? weightUnit;
                const lastSets = getLastSessionSets(wEx.exerciseID, workouts);
                const bestLast = lastSets?.find((s) => s.completed) ?? lastSets?.[0];

                return (
                  <div
                    key={wEx.id}
                    className="rounded-2xl border border-[var(--card-border)] bg-[var(--card)] p-4"
                  >
                    <div className="flex items-start justify-between gap-2">
                      <div className="min-w-0">
                        <div className="flex items-center gap-2">
                          <h3 className="truncate text-base font-extrabold">
                            {def?.name ?? 'Exercise'}
                          </h3>
                          {def && (
                            <button
                              onClick={() => setInfoExercise(def)}
                              className="text-[#ff591f]"
                              title="Exercise info"
                            >
                              <Info className="h-4 w-4" />
                            </button>
                          )}
                        </div>
                        <p className="text-xs text-[var(--secondary)]">
                          {def?.muscleGroup ?? 'Muscle'} · {def?.equipment ?? 'Equipment'}
                        </p>
                      </div>

                      <div className="flex shrink-0 items-center gap-1">
                        <button
                          onClick={() => toggleExerciseCardUnit(wEx.id)}
                          className="rounded-md bg-[var(--subtle)] px-2 py-1 text-[10px] font-bold uppercase"
                        >
                          {cardUnit}
                        </button>
                        <button
                          disabled={idx === 0}
                          onClick={() => moveExerciseInActiveWorkout(idx, idx - 1)}
                          className="rounded-lg p-1.5 text-[var(--secondary)] disabled:opacity-30"
                        >
                          <ArrowUp className="h-3.5 w-3.5" />
                        </button>
                        <button
                          disabled={idx === activeWorkout.exercises.length - 1}
                          onClick={() => moveExerciseInActiveWorkout(idx, idx + 1)}
                          className="rounded-lg p-1.5 text-[var(--secondary)] disabled:opacity-30"
                        >
                          <ArrowDown className="h-3.5 w-3.5" />
                        </button>
                        <button
                          onClick={() => removeExerciseFromActiveWorkout(wEx.id)}
                          className="rounded-lg p-1.5 text-red-400 hover:bg-red-500/10"
                        >
                          <Trash2 className="h-3.5 w-3.5" />
                        </button>
                      </div>
                    </div>

                    {bestLast && (
                      <div className="mt-2.5 flex items-center justify-between text-xs">
                        <span className="text-[var(--secondary)]">
                          Last time: {formatSetFull(bestLast, cardUnit)}
                        </span>
                        <button
                          onClick={() => applyLastSessionToExercise(wEx.id)}
                          className="rounded-full bg-[#ff591f]/15 px-3 py-1 text-[11px] font-bold text-[#ff591f]"
                        >
                          Use last time
                        </button>
                      </div>
                    )}

                    {/* Set Table Header */}
                    <div className="mt-3 grid grid-cols-[36px_64px_1fr_1fr_40px] items-center gap-2 text-[10px] font-bold uppercase tracking-wider text-[var(--secondary)]">
                      <span className="text-center">Set</span>
                      <span>Prev</span>
                      <span className="text-center uppercase">{cardUnit}</span>
                      <span className="text-center">Reps</span>
                      <span />
                    </div>

                    <div className="mt-1.5 space-y-1.5">
                      {wEx.sets.map((s, sIdx) => {
                        const prevSet = lastSets?.[sIdx];
                        const displayW = convertToDisplay(s.weight, cardUnit);

                        return (
                          <div
                            key={s.id}
                            className={`grid grid-cols-[36px_64px_1fr_1fr_40px] items-center gap-2 rounded-xl px-1 py-1 transition ${
                              s.completed ? 'bg-[#0dd966]/15' : ''
                            }`}
                          >
                            <button
                              onClick={() =>
                                wEx.sets.length > 1 && removeSetFromExercise(wEx.id, s.id)
                              }
                              title={wEx.sets.length > 1 ? 'Remove set' : ''}
                              className={`tabular-nums text-center text-xs font-extrabold ${
                                s.completed ? 'text-[#0dd966]' : 'text-[var(--secondary)]'
                              }`}
                            >
                              {sIdx + 1}
                            </button>

                            <span className="truncate tabular-nums text-xs text-[var(--secondary)]">
                              {formatSetCompact(prevSet, cardUnit)}
                            </span>

                            <input
                              type="number"
                              step="0.5"
                              value={displayW ?? ''}
                              onChange={(e) => {
                                const val = e.target.value === '' ? null : Number(e.target.value);
                                updateSet(wEx.id, s.id, {
                                  weight: convertToKg(val, cardUnit),
                                });
                              }}
                              className="w-full rounded-lg bg-[var(--input)] py-2 text-center tabular-nums text-sm font-bold text-[var(--text)] focus:outline-none focus:ring-1 focus:ring-[#ff591f]"
                            />

                            <input
                              type="number"
                              value={s.reps ?? ''}
                              onChange={(e) => {
                                const val = e.target.value === '' ? null : Number(e.target.value);
                                updateSet(wEx.id, s.id, { reps: val });
                              }}
                              className="w-full rounded-lg bg-[var(--input)] py-2 text-center tabular-nums text-sm font-bold text-[var(--text)] focus:outline-none focus:ring-1 focus:ring-[#ff591f]"
                            />

                            <button
                              onClick={() => toggleSetComplete(wEx.id, s.id)}
                              className={`flex h-9 w-9 items-center justify-center rounded-xl border transition ${
                                s.completed
                                  ? 'border-[#0dd966] bg-[#0dd966] text-black'
                                  : 'border-[var(--card-border)] bg-[var(--input)] text-transparent hover:border-[#0dd966]/50'
                              }`}
                            >
                              <Check className="h-4 w-4 stroke-[3]" />
                            </button>
                          </div>
                        );
                      })}
                    </div>

                    <button
                      onClick={() => addSetToExercise(wEx.id)}
                      className="mt-3 flex w-full items-center justify-center gap-1 rounded-xl bg-[var(--subtle)] py-2 text-xs font-bold text-[var(--text)] hover:bg-[var(--pill)]"
                    >
                      <Plus className="h-3.5 w-3.5" /> Add set
                    </button>
                  </div>
                );
              })}
            </div>
          )}
        </div>
      </main>

      {/* Undo Delete Toast */}
      {lastDeletedExercise && (
        <div className="mx-auto mb-2 flex items-center gap-3 rounded-full border border-[var(--card-border)] bg-[var(--card)] px-4 py-2 text-xs shadow-lg">
          <span>Exercise removed</span>
          <button
            onClick={undoDeleteExercise}
            className="inline-flex items-center gap-1 font-bold text-[#ff591f]"
          >
            <RotateCcw className="h-3.5 w-3.5" /> Undo
          </button>
        </div>
      )}

      {/* Rest Timer Bar */}
      {(restSecondsRemaining > 0 || restIsPaused) && (
        <div className="border-t border-[#00e0f2]/30 bg-[var(--card)] px-4 py-2.5">
          <div className="mx-auto flex max-w-2xl items-center justify-between">
            <div className="flex items-center gap-2 text-[#00e0f2]">
              <Hourglass className="h-4 w-4" />
              <span className="font-mono text-xl font-extrabold tabular-nums">
                {formatDurationClock(restSecondsRemaining)}
              </span>
            </div>
            <div className="flex items-center gap-2">
              <button
                onClick={() => addRestSeconds(30)}
                className="rounded-full bg-[var(--subtle)] px-3 py-1.5 text-xs font-bold"
              >
                +30s
              </button>
              <button
                onClick={togglePauseRestTimer}
                className="rounded-full bg-[var(--subtle)] p-2"
              >
                {restIsPaused ? <Play className="h-4 w-4" /> : <Pause className="h-4 w-4" />}
              </button>
              <button
                onClick={skipRestTimer}
                className="rounded-full bg-[#00e0f2]/15 px-3.5 py-1.5 text-xs font-bold text-[#00e0f2]"
              >
                Skip
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Deck Bottom Navigation */}
      {viewMode === 'Deck' && deckItems.length > 0 && (
        <footer className="border-t border-[var(--card-border)] bg-[var(--bg)] px-4 py-3">
          <div className="mx-auto flex max-w-2xl items-center justify-between">
            <button
              disabled={clampedDeckIndex === 0}
              onClick={() => setDeckCurrentIndex(Math.max(0, clampedDeckIndex - 1))}
              className="inline-flex items-center gap-1 rounded-full bg-[var(--card)] border border-[var(--card-border)] px-4 py-2 text-xs font-bold disabled:opacity-35"
            >
              <ChevronLeft className="h-4 w-4" /> Back
            </button>

            <span className="tabular-nums text-xs font-bold text-[var(--secondary)]">
              {clampedDeckIndex + 1} / {deckItems.length}
            </span>

            <button
              disabled={clampedDeckIndex >= deckItems.length - 1}
              onClick={() =>
                setDeckCurrentIndex(Math.min(deckItems.length - 1, clampedDeckIndex + 1))
              }
              className="inline-flex items-center gap-1 rounded-full bg-[var(--card)] border border-[var(--card-border)] px-4 py-2 text-xs font-bold disabled:opacity-35"
            >
              Next <ChevronRight className="h-4 w-4" />
            </button>
          </div>
        </footer>
      )}

      {/* Add Exercise Picker Modal */}
      {showAddPicker && (
        <div className="fixed inset-0 z-50 overflow-y-auto bg-[var(--bg)] p-4">
          <div className="mx-auto max-w-2xl">
            <ExerciseLibraryView
              selectionMode
              onSelect={(ex) => {
                addExerciseToActiveWorkout(ex);
                setShowAddPicker(false);
              }}
              onClose={() => setShowAddPicker(false)}
            />
          </div>
        </div>
      )}

      {/* Finish / Discard Sheet */}
      {showFinishSheet && (
        <div className="fixed inset-0 z-50 flex items-end justify-center bg-black/75 p-0 sm:items-center sm:p-4">
          <div className="w-full max-w-md rounded-t-3xl border border-[var(--card-border)] bg-[var(--card)] p-5 sm:rounded-3xl">
            <h2 className="text-xl font-extrabold">Finish Workout?</h2>
            <p className="mt-1 text-sm text-[var(--secondary)]">{progress.finishSheetTitle}</p>

            <div className="mt-5 space-y-2.5">
              <button
                onClick={() => {
                  setShowFinishSheet(false);
                  finishActiveWorkout();
                }}
                className="w-full rounded-2xl bg-[#0dd966] py-3.5 text-sm font-extrabold text-black"
              >
                Save Workout
              </button>

              {!confirmDiscard ? (
                <button
                  onClick={() => setConfirmDiscard(true)}
                  className="w-full rounded-2xl bg-red-500/15 py-3 text-sm font-bold text-red-400"
                >
                  Discard Workout
                </button>
              ) : (
                <button
                  onClick={() => {
                    setShowFinishSheet(false);
                    discardActiveWorkout();
                  }}
                  className="w-full rounded-2xl bg-red-600 py-3 text-sm font-bold text-white"
                >
                  Confirm Permanent Discard
                </button>
              )}

              <button
                onClick={() => {
                  setConfirmDiscard(false);
                  setShowFinishSheet(false);
                }}
                className="w-full rounded-2xl bg-[var(--subtle)] py-3 text-sm font-semibold"
              >
                Resume Workout
              </button>
            </div>
          </div>
        </div>
      )}

      {infoExercise && (
        <ExerciseDetailModal exercise={infoExercise} onClose={() => setInfoExercise(null)} />
      )}
    </div>
  );
};

// MARK: - Deck Mode Single-Set Card
const DeckSetCard: React.FC<{
  item: FlatDeckItem;
  unit: 'kg' | 'lb';
  workouts: ReturnType<typeof useWorkoutStore>['workouts'];
  rpeEnabled: boolean;
  onShowInfo: () => void;
  onToggleUnit: () => void;
  onUpdateSet: (patch: Partial<LoggedSet>) => void;
  onToggleCompleteAndAdvance: () => void;
  onToggleCompleteOnly: () => void;
}> = ({
  item,
  unit,
  workouts,
  onShowInfo,
  onToggleUnit,
  onUpdateSet,
  onToggleCompleteAndAdvance,
  onToggleCompleteOnly,
}) => {
  const { workoutExercise, exercise, set, setIndex, totalSetsForEx } = item;
  const todaysPrev = setIndex > 0 ? workoutExercise.sets[setIndex - 1] : undefined;
  const lastSessionSets = getLastSessionSets(workoutExercise.exerciseID, workouts);
  const lastSessionSet = lastSessionSets?.[setIndex] ?? lastSessionSets?.[0];

  const displayW = convertToDisplay(set.weight, unit) ?? 0;
  const [chip1, chip2] = chipValues(unit);

  return (
    <div className="rounded-3xl border border-[var(--card-border)] bg-[var(--card)] p-5 shadow-xl">
      {/* Header */}
      <div className="flex items-start justify-between gap-3">
        <div>
          <div className="text-xs font-extrabold uppercase tracking-wider text-[#ff591f]">
            SET {setIndex + 1} OF {totalSetsForEx}
          </div>
          <h2 className="mt-0.5 text-2xl font-extrabold leading-tight">
            {exercise?.name ?? 'Exercise'}
          </h2>
          <p className="mt-0.5 text-xs text-[var(--secondary)]">
            {exercise?.muscleGroup ?? 'Muscle'} · {exercise?.equipment ?? 'Equipment'}
          </p>
        </div>

        <div className="flex items-center gap-2">
          <button
            onClick={onShowInfo}
            className="rounded-full p-1.5 text-[#ff591f] hover:bg-[#ff591f]/10"
          >
            <Info className="h-5 w-5" />
          </button>
          <button
            onClick={onToggleCompleteOnly}
            className={`flex h-9 w-9 items-center justify-center rounded-full transition ${
              set.completed
                ? 'bg-[#0dd966] text-black'
                : 'bg-[var(--subtle)] text-[var(--secondary)]'
            }`}
          >
            <Check className="h-5 w-5 stroke-[3]" />
          </button>
        </div>
      </div>

      {/* Reference Boxes */}
      <div className="mt-4 grid grid-cols-2 gap-3">
        <div className="dashed-reference-box p-3">
          <div className="text-[10px] font-bold uppercase tracking-wider text-[var(--secondary)]">
            Today&apos;s Prev
          </div>
          <div className="mt-1 tabular-nums text-xs font-bold">
            {todaysPrev ? formatSetFull(todaysPrev, unit) : '–'}
          </div>
          <button
            disabled={!todaysPrev}
            onClick={() =>
              todaysPrev &&
              onUpdateSet({
                weight: todaysPrev.weight ?? null,
                reps: todaysPrev.reps ?? null,
              })
            }
            className="mt-2 rounded-full bg-[#ff591f]/15 px-3 py-1 text-[11px] font-bold text-[#ff591f] disabled:opacity-30"
          >
            Use
          </button>
        </div>

        <div className="dashed-reference-box p-3">
          <div className="text-[10px] font-bold uppercase tracking-wider text-[var(--secondary)]">
            Last Session
          </div>
          <div className="mt-1 tabular-nums text-xs font-bold">
            {lastSessionSet ? formatSetFull(lastSessionSet, unit) : '–'}
          </div>
          <button
            disabled={!lastSessionSet}
            onClick={() =>
              lastSessionSet &&
              onUpdateSet({
                weight: lastSessionSet.weight ?? null,
                reps: lastSessionSet.reps ?? null,
              })
            }
            className="mt-2 rounded-full bg-[#ff591f]/15 px-3 py-1 text-[11px] font-bold text-[#ff591f] disabled:opacity-30"
          >
            Use
          </button>
        </div>
      </div>

      <div className="my-4 h-px bg-[var(--card-border)]" />

      {/* Weight Stepper */}
      <div>
        <div className="mb-1.5 flex items-center justify-between">
          <span className="text-[11px] font-bold uppercase tracking-wider text-[var(--secondary)]">
            Weight ({unit})
          </span>
          <button
            onClick={onToggleUnit}
            className="rounded-md bg-[var(--subtle)] px-2 py-0.5 text-[10px] font-bold uppercase"
          >
            {unit}
          </button>
        </div>

        <div className="grid grid-cols-[64px_1fr_64px] items-center gap-2.5">
          <button
            onClick={() => onUpdateSet({ weight: stepWeight(set.weight, unit, -1) })}
            className="flex h-16 items-center justify-center rounded-2xl bg-[var(--input)] text-[var(--text)] active:scale-95"
          >
            <Minus className="h-6 w-6" />
          </button>

          <div className="flex h-16 flex-col items-center justify-center rounded-2xl bg-[var(--input)]">
            <span className="tabular-nums text-3xl font-extrabold leading-none">{displayW}</span>
            <span className="mt-0.5 text-[11px] text-[var(--secondary)]">
              ±{unit === 'kg' ? '2.5' : '5'}
            </span>
          </div>

          <button
            onClick={() => onUpdateSet({ weight: stepWeight(set.weight, unit, 1) })}
            className="flex h-16 items-center justify-center rounded-2xl bg-[var(--input)] text-[var(--text)] active:scale-95"
          >
            <Plus className="h-6 w-6" />
          </button>
        </div>

        {/* Quick Chips */}
        <div className="mt-2.5 flex items-center gap-2">
          <button
            onClick={() => onUpdateSet({ weight: applyWeightChip(set.weight, chip1, false, unit) })}
            className="rounded-full bg-[#ff591f]/15 px-3 py-1 text-xs font-bold text-[#ff591f]"
          >
            +{chip1}
          </button>
          <button
            onClick={() => onUpdateSet({ weight: applyWeightChip(set.weight, chip2, false, unit) })}
            className="rounded-full bg-[#ff591f]/15 px-3 py-1 text-xs font-bold text-[#ff591f]"
          >
            +{chip2}
          </button>
        </div>
      </div>

      {/* Reps Stepper */}
      <div className="mt-4">
        <div className="mb-1.5 text-[11px] font-bold uppercase tracking-wider text-[var(--secondary)]">
          Reps
        </div>
        <div className="grid grid-cols-[64px_1fr_64px] items-center gap-2.5">
          <button
            onClick={() => onUpdateSet({ reps: stepReps(set.reps, -1) })}
            className="flex h-14 items-center justify-center rounded-2xl bg-[var(--input)] text-[var(--text)] active:scale-95"
          >
            <Minus className="h-5 w-5" />
          </button>
          <div className="flex h-14 items-center justify-center rounded-2xl bg-[var(--input)] tabular-nums text-2xl font-extrabold">
            {set.reps ?? 0}
          </div>
          <button
            onClick={() => onUpdateSet({ reps: stepReps(set.reps, 1) })}
            className="flex h-14 items-center justify-center rounded-2xl bg-[var(--input)] text-[var(--text)] active:scale-95"
          >
            <Plus className="h-5 w-5" />
          </button>
        </div>
      </div>

      {/* Primary Action */}
      <button
        onClick={onToggleCompleteAndAdvance}
        className="mt-5 flex w-full items-center justify-center gap-2 rounded-2xl bg-[#ff591f] py-4 text-base font-extrabold text-white shadow-lg shadow-[#ff591f]/25 transition hover:brightness-110 active:scale-[0.99]"
      >
        <Check className="h-5 w-5 stroke-[3]" />
        <span>{set.completed ? 'Next Set' : 'Update & Advance'}</span>
      </button>
    </div>
  );
};
