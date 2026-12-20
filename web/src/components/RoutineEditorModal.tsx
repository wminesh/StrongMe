import React, { useEffect, useMemo, useState } from 'react';
import { X, Plus, Trash2, ArrowUp, ArrowDown, ArrowLeftRight, Minus, Dumbbell, Info, Flame } from 'lucide-react';
import type { Exercise, WarmupFocus, WarmupItem, WorkoutExercise, WorkoutTemplate } from '../types/models';
import { useWorkoutStore } from '../store/WorkoutContext';
import { createEmptySet } from '../utils/workoutLogic';
import { WARMUP_PRESETS, createWarmupItemsFromPreset } from '../data/warmupPresets';
import { ExerciseLibraryView } from './ExerciseLibraryView';
import { ExerciseDetailModal } from './ExerciseDetailModal';

interface RoutineEditorModalProps {
  initialTemplate?: WorkoutTemplate | null;
  onClose: () => void;
}

export const RoutineEditorModal: React.FC<RoutineEditorModalProps> = ({
  initialTemplate,
  onClose,
}) => {
  const { exercises, createTemplate, updateTemplate } = useWorkoutStore();
  const isEditing = Boolean(initialTemplate);

  const [name, setName] = useState(initialTemplate?.name ?? '');
  const [notes, setNotes] = useState(initialTemplate?.notes ?? '');
  const [warmupItems, setWarmupItems] = useState<WarmupItem[]>(
    () => initialTemplate?.warmup ?? []
  );
  const [routineExercises, setRoutineExercises] = useState<WorkoutExercise[]>(() =>
    initialTemplate
      ? initialTemplate.exercises.map((ex, idx) => ({
          ...ex,
          position: idx,
          orderIndex: idx,
          sets: ex.sets.map((s) => ({ ...s })),
        }))
      : []
  );
  const [showPicker, setShowPicker] = useState(false);
  const [swapTargetId, setSwapTargetId] = useState<string | null>(null);
  const [infoExercise, setInfoExercise] = useState<Exercise | null>(null);

  const exMap = useMemo(() => new Map(exercises.map((e) => [e.id, e])), [exercises]);

  const swapTargetExercise = swapTargetId
    ? exMap.get(routineExercises.find((e) => e.id === swapTargetId)?.exerciseID ?? '')
    : undefined;

  useEffect(() => {
    const handleKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        if (swapTargetId) setSwapTargetId(null);
        else if (showPicker) setShowPicker(false);
        else onClose();
      }
    };
    window.addEventListener('keydown', handleKey);
    return () => window.removeEventListener('keydown', handleKey);
  }, [onClose, showPicker, swapTargetId]);

  const handleAddExercise = (ex: Exercise) => {
    const pos = routineExercises.length;
    const defaultSetsCount = 3;
    const sets = Array.from({ length: defaultSetsCount }, (_, i) =>
      createEmptySet(i, ex.kind)
    );
    const newEx: WorkoutExercise = {
      id: crypto.randomUUID(),
      exerciseID: ex.id,
      position: pos,
      orderIndex: pos,
      plannedSets: defaultSetsCount,
      sets,
    };
    setRoutineExercises((prev) => [...prev, newEx]);
    setShowPicker(false);
  };

  const handleSwapExercise = (newEx: Exercise) => {
    if (!swapTargetId) return;
    setRoutineExercises((prev) =>
      prev.map((wEx) => {
        if (wEx.id !== swapTargetId) return wEx;
        const count = Math.max(1, wEx.sets.length);
        return {
          ...wEx,
          exerciseID: newEx.id,
          plannedSets: count,
          sets: Array.from({ length: count }, (_, idx) => createEmptySet(idx, newEx.kind)),
        };
      })
    );
    setSwapTargetId(null);
  };

  const handleMove = (fromIndex: number, toIndex: number) => {
    if (toIndex < 0 || toIndex >= routineExercises.length) return;
    setRoutineExercises((prev) => {
      const next = [...prev];
      const [moved] = next.splice(fromIndex, 1);
      next.splice(toIndex, 0, moved);
      return next.map((e, i) => ({ ...e, position: i, orderIndex: i }));
    });
  };

  const handleRemove = (id: string) => {
    setRoutineExercises((prev) =>
      prev
        .filter((e) => e.id !== id)
        .map((e, i) => ({ ...e, position: i, orderIndex: i }))
    );
  };

  const handleSetCount = (id: string, delta: number) => {
    setRoutineExercises((prev) =>
      prev.map((wEx) => {
        if (wEx.id !== id) return wEx;
        const targetCount = Math.min(10, Math.max(1, wEx.sets.length + delta));
        if (targetCount === wEx.sets.length) return wEx;

        if (targetCount < wEx.sets.length) {
          const nextSets = wEx.sets
            .slice(0, targetCount)
            .map((s, idx) => ({ ...s, position: idx }));
          return { ...wEx, plannedSets: targetCount, sets: nextSets };
        }

        const def = exMap.get(wEx.exerciseID);
        const kind = def?.kind ?? 'Weight & reps';
        const nextSets = [...wEx.sets];
        while (nextSets.length < targetCount) {
          nextSets.push(createEmptySet(nextSets.length, kind, wEx.sets[0]));
        }
        return { ...wEx, plannedSets: targetCount, sets: nextSets };
      })
    );
  };

  const handleSave = (e: React.FormEvent) => {
    e.preventDefault();
    if (!name.trim() || routineExercises.length === 0) return;
    if (isEditing && initialTemplate) {
      updateTemplate(initialTemplate.id, {
        name: name.trim(),
        notes: notes.trim() || null,
        exercises: routineExercises,
        warmup: warmupItems.length > 0 ? warmupItems : undefined,
      });
    } else {
      createTemplate({
        name: name.trim(),
        notes: notes.trim() || null,
        exercises: routineExercises,
        warmup: warmupItems.length > 0 ? warmupItems : undefined,
      });
    }
    onClose();
  };

  return (
    <div
      className="fixed inset-0 z-50 flex items-end justify-center bg-black/75 p-0 pt-[env(safe-area-inset-top,0px)] sm:items-center sm:p-4"
      onClick={onClose}
    >
      <form
        onSubmit={handleSave}
        onClick={(e) => e.stopPropagation()}
        className="flex max-h-[92vh] w-full max-w-lg flex-col rounded-t-3xl border border-[var(--card-border)] bg-[var(--bg)] sm:rounded-3xl"
      >
        {/* Header */}
        <div className="flex items-center justify-between border-b border-[var(--card-border)] px-5 py-4">
          <h2 className="text-lg font-extrabold">
            {isEditing ? 'Edit Routine' : 'New Routine'}
          </h2>
          <button
            type="button"
            onClick={onClose}
            className="rounded-full bg-[var(--subtle)] p-2 text-[var(--secondary)] hover:text-[var(--text)]"
          >
            <X className="h-4 w-4" />
          </button>
        </div>

        {/* Body */}
        <div className="flex-1 space-y-4 overflow-y-auto p-5">
          <div>
            <label className="mb-1 block text-xs font-bold uppercase tracking-wider text-[var(--secondary)]">
              Routine Name
            </label>
            <input
              required
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder="e.g. Upper Body Power"
              className="w-full rounded-xl border border-[var(--card-border)] bg-[var(--card)] px-3.5 py-2.5 text-sm font-semibold text-[var(--text)] placeholder:text-[var(--secondary)] focus:border-[#ff591f] focus:outline-none"
            />
          </div>

          <div>
            <label className="mb-1 block text-xs font-bold uppercase tracking-wider text-[var(--secondary)]">
              Notes (Optional)
            </label>
            <input
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
              placeholder="Focus, rep targets, or cues..."
              className="w-full rounded-xl border border-[var(--card-border)] bg-[var(--card)] px-3.5 py-2 text-sm text-[var(--text)] placeholder:text-[var(--secondary)] focus:border-[#ff591f] focus:outline-none"
            />
          </div>

          {/* Optional Warm-Up Preset */}
          <div className="rounded-2xl border border-[var(--card-border)] bg-[var(--card)] p-3">
            <div className="flex items-center justify-between gap-2">
              <div className="flex items-center gap-2 text-xs font-bold">
                <Flame className="h-4 w-4 text-[var(--warmup-amber)]" />
                <span>Warm-Up ({warmupItems.length > 0 ? `${warmupItems.length} drills` : 'None'})</span>
              </div>
              {warmupItems.length > 0 && (
                <button
                  type="button"
                  onClick={() => setWarmupItems([])}
                  className="text-[11px] font-semibold text-[var(--secondary)] hover:text-red-400"
                >
                  Clear
                </button>
              )}
            </div>
            <div className="mt-2 flex flex-wrap gap-1.5">
              {WARMUP_PRESETS.map((preset) => (
                <button
                  key={preset.id}
                  type="button"
                  onClick={() =>
                    setWarmupItems(createWarmupItemsFromPreset(preset.focus as WarmupFocus))
                  }
                  className="rounded-full bg-[var(--subtle)] px-2.5 py-1 text-[11px] font-semibold text-[var(--text)] transition hover:bg-amber-500 hover:text-black"
                >
                  {preset.focus}
                </button>
              ))}
            </div>
          </div>

          <div>
            <div className="mb-2 flex items-center justify-between">
              <span className="text-xs font-bold uppercase tracking-wider text-[var(--secondary)]">
                Exercises ({routineExercises.length})
              </span>
              <button
                type="button"
                onClick={() => setShowPicker(true)}
                className="inline-flex items-center gap-1 rounded-full bg-[#ff591f]/15 px-3 py-1 text-xs font-bold text-[#ff591f] hover:bg-[#ff591f]/25"
              >
                <Plus className="h-3.5 w-3.5" />
                Add Exercise
              </button>
            </div>

            {routineExercises.length === 0 ? (
              <button
                type="button"
                onClick={() => setShowPicker(true)}
                className="flex w-full flex-col items-center justify-center rounded-2xl border border-dashed border-[var(--card-border)] bg-[var(--card)]/50 py-8 text-center transition hover:border-[#ff591f]"
              >
                <Dumbbell className="h-7 w-7 text-[var(--secondary)] opacity-60" />
                <span className="mt-2 text-sm font-semibold">Add exercises to your routine</span>
                <span className="mt-0.5 text-xs text-[var(--secondary)]">
                  Tap to browse the exercise library
                </span>
              </button>
            ) : (
              <div className="space-y-2">
                {routineExercises.map((wEx, idx) => {
                  const def = exMap.get(wEx.exerciseID);
                  return (
                    <div
                      key={wEx.id}
                      className="flex items-center justify-between gap-2 rounded-2xl border border-[var(--card-border)] bg-[var(--card)] p-3"
                    >
                      <div className="min-w-0 flex-1">
                        <div className="flex items-center gap-1.5">
                          <div className="truncate text-sm font-bold">
                            {def?.name ?? 'Exercise'}
                          </div>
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

                      {/* Set count stepper */}
                      <div className="flex items-center gap-1 rounded-xl bg-[var(--subtle)] px-1.5 py-1">
                        <button
                          type="button"
                          disabled={wEx.sets.length <= 1}
                          onClick={() => handleSetCount(wEx.id, -1)}
                          className="rounded-lg p-1 text-[var(--secondary)] hover:text-[var(--text)] disabled:opacity-30"
                          title="Decrease sets"
                        >
                          <Minus className="h-3.5 w-3.5" />
                        </button>
                        <span className="min-w-[44px] text-center tabular-nums text-xs font-bold">
                          {wEx.sets.length} {wEx.sets.length === 1 ? 'set' : 'sets'}
                        </span>
                        <button
                          type="button"
                          disabled={wEx.sets.length >= 10}
                          onClick={() => handleSetCount(wEx.id, 1)}
                          className="rounded-lg p-1 text-[var(--secondary)] hover:text-[var(--text)] disabled:opacity-30"
                          title="Increase sets"
                        >
                          <Plus className="h-3.5 w-3.5" />
                        </button>
                      </div>

                      {/* Reorder, Swap & Remove */}
                      <div className="flex shrink-0 items-center gap-0.5">
                        <button
                          type="button"
                          onClick={() => setSwapTargetId(wEx.id)}
                          className="rounded-lg p-1.5 text-[var(--cool-cyan)] hover:bg-[var(--cool-cyan)]/15"
                          title="Swap exercise"
                        >
                          <ArrowLeftRight className="h-3.5 w-3.5" />
                        </button>
                        <button
                          type="button"
                          disabled={idx === 0}
                          onClick={() => handleMove(idx, idx - 1)}
                          className="rounded-lg p-1.5 text-[var(--secondary)] disabled:opacity-30"
                          title="Move up"
                        >
                          <ArrowUp className="h-3.5 w-3.5" />
                        </button>
                        <button
                          type="button"
                          disabled={idx === routineExercises.length - 1}
                          onClick={() => handleMove(idx, idx + 1)}
                          className="rounded-lg p-1.5 text-[var(--secondary)] disabled:opacity-30"
                          title="Move down"
                        >
                          <ArrowDown className="h-3.5 w-3.5" />
                        </button>
                        <button
                          type="button"
                          onClick={() => handleRemove(wEx.id)}
                          className="rounded-lg p-1.5 text-red-400 hover:bg-red-500/10"
                          title="Remove exercise"
                        >
                          <Trash2 className="h-3.5 w-3.5" />
                        </button>
                      </div>
                    </div>
                  );
                })}
              </div>
            )}
          </div>
        </div>

        {/* Footer */}
        <div className="flex items-center gap-2.5 border-t border-[var(--card-border)] px-5 py-4">
          <button
            type="button"
            onClick={onClose}
            className="flex-1 rounded-2xl bg-[var(--subtle)] py-3 text-sm font-semibold"
          >
            Cancel
          </button>
          <button
            type="submit"
            disabled={!name.trim() || routineExercises.length === 0}
            className="flex-1 rounded-2xl bg-[#ff591f] py-3 text-sm font-extrabold text-white shadow-lg shadow-[#ff591f]/20 disabled:opacity-40"
          >
            {isEditing ? 'Save Changes' : 'Create Routine'}
          </button>
        </div>
      </form>

      {/* Exercise Picker */}
      {showPicker && (
        <div
          className="fixed inset-0 z-[60] overflow-y-auto bg-[var(--bg)] p-4 pt-safe-4 pb-safe-4"
          onClick={(e) => e.stopPropagation()}
        >
          <div className="mx-auto max-w-2xl">
            <ExerciseLibraryView
              selectionMode
              onSelect={handleAddExercise}
              onClose={() => setShowPicker(false)}
            />
          </div>
        </div>
      )}

      {/* Swap Exercise Picker */}
      {swapTargetId && (
        <div
          className="fixed inset-0 z-[60] overflow-y-auto bg-[var(--bg)] p-4 pt-safe-4 pb-safe-4"
          onClick={(e) => e.stopPropagation()}
        >
          <div className="mx-auto max-w-2xl">
            <ExerciseLibraryView
              selectionMode
              title="Swap Exercise"
              initialMuscleFilter={swapTargetExercise?.muscleGroup}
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
};
