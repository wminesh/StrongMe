import React, { useState } from 'react';
import { ChevronRight, Copy, Trash2, BookmarkPlus, X, Clock, Dumbbell, Info } from 'lucide-react';
import type { Exercise, Workout } from '../types/models';
import { useWorkoutStore } from '../store/WorkoutContext';
import { formatDurationClock, formatSetFull, totalVolume } from '../utils/workoutLogic';
import { ExerciseDetailModal } from './ExerciseDetailModal';

export const HistoryView: React.FC = () => {
  const {
    workouts,
    exercises,
    weightUnit,
    copyWorkoutToNew,
    saveTemplateFromWorkout,
    deleteWorkoutFromHistory,
  } = useWorkoutStore();
  const [selected, setSelected] = useState<Workout | null>(null);
  const [savedToast, setSavedToast] = useState(false);
  const [infoExercise, setInfoExercise] = useState<Exercise | null>(null);

  const exMap = new Map(exercises.map((e) => [e.id, e]));

  return (
    <div className="space-y-4">
      <h1 className="text-3xl font-extrabold tracking-tight">History</h1>

      {workouts.length === 0 ? (
        <div className="rounded-2xl border border-[var(--card-border)] bg-[var(--card)] p-8 text-center">
          <Dumbbell className="mx-auto h-10 w-10 text-[var(--secondary)] opacity-50" />
          <p className="mt-3 font-semibold">No workouts logged yet</p>
          <p className="mt-1 text-sm text-[var(--secondary)]">
            Start a workout from the Train tab to build your history.
          </p>
        </div>
      ) : (
        <div className="divide-y divide-[var(--card-border)] rounded-2xl border border-[var(--card-border)] bg-[var(--card)]">
          {workouts.map((w) => {
            const vol = totalVolume(w, weightUnit);
            const completedSets = w.exercises.reduce(
              (acc, ex) => acc + ex.sets.filter((s) => s.completed).length,
              0
            );
            const dateStr = new Date(w.startedAt).toLocaleDateString(undefined, {
              day: 'numeric',
              month: 'short',
              year: 'numeric',
            });

            return (
              <div
                key={w.id}
                onClick={() => setSelected(w)}
                className="flex cursor-pointer items-center justify-between gap-3 px-4 py-3.5 transition hover:bg-[var(--subtle)]/50"
              >
                <div className="min-w-0">
                  <div className="truncate font-bold text-[var(--text)]">
                    {w.name || 'Workout'}
                  </div>
                  <div className="mt-0.5 tabular-nums text-xs text-[var(--secondary)]">
                    {w.exercises.length} exercises · {completedSets} sets ·{' '}
                    {Math.round(vol).toLocaleString()} {weightUnit}
                  </div>
                </div>
                <div className="flex shrink-0 items-center gap-2 text-xs text-[var(--secondary)]">
                  <span className="tabular-nums">{dateStr}</span>
                  <ChevronRight className="h-4 w-4" />
                </div>
              </div>
            );
          })}
        </div>
      )}

      {selected && (
        <div className="fixed inset-0 z-50 flex items-end justify-center bg-black/70 p-0 pt-[env(safe-area-inset-top,0px)] sm:items-center sm:p-4">
          <div className="max-h-[88vh] w-full max-w-lg overflow-y-auto rounded-t-3xl border border-[var(--card-border)] bg-[var(--card)] p-5 sm:rounded-3xl">
            <div className="flex items-start justify-between gap-3">
              <div>
                <h2 className="text-xl font-bold">{selected.name || 'Workout'}</h2>
                <div className="mt-1 flex items-center gap-3 text-xs text-[var(--secondary)]">
                  <span>{new Date(selected.startedAt).toLocaleString()}</span>
                  {selected.endedAt && (
                    <span className="inline-flex items-center gap-1 tabular-nums">
                      <Clock className="h-3.5 w-3.5" />
                      {formatDurationClock(
                        (new Date(selected.endedAt).getTime() -
                          new Date(selected.startedAt).getTime()) /
                          1000
                      )}
                    </span>
                  )}
                </div>
              </div>
              <button
                onClick={() => setSelected(null)}
                className="rounded-full bg-[var(--subtle)] p-2 text-[var(--secondary)]"
              >
                <X className="h-4 w-4" />
              </button>
            </div>

            <div className="mt-4 flex flex-wrap gap-2">
              <button
                onClick={() => {
                  copyWorkoutToNew(selected);
                  setSelected(null);
                }}
                className="inline-flex items-center gap-1.5 rounded-xl bg-[#ff591f] px-3.5 py-2 text-xs font-bold text-white"
              >
                <Copy className="h-3.5 w-3.5" />
                Copy to New Workout
              </button>
              <button
                onClick={() => {
                  saveTemplateFromWorkout(selected);
                  setSavedToast(true);
                  setTimeout(() => setSavedToast(false), 2000);
                }}
                className="inline-flex items-center gap-1.5 rounded-xl bg-[var(--subtle)] px-3.5 py-2 text-xs font-semibold"
              >
                <BookmarkPlus className="h-3.5 w-3.5 text-[var(--cool-cyan)]" />
                {savedToast ? 'Saved to Routines!' : 'Save as Routine'}
              </button>
              <button
                onClick={() => {
                  deleteWorkoutFromHistory(selected.id);
                  setSelected(null);
                }}
                className="inline-flex items-center gap-1.5 rounded-xl bg-red-500/10 px-3.5 py-2 text-xs font-semibold text-red-400"
              >
                <Trash2 className="h-3.5 w-3.5" />
                Delete
              </button>
            </div>

            <div className="mt-5 space-y-3">
              {selected.exercises.map((wEx) => {
                const ex = exMap.get(wEx.exerciseID);
                const doneSets = wEx.sets.filter((s) => s.completed);
                return (
                  <div
                    key={wEx.id}
                    className="rounded-2xl border border-[var(--card-border)] bg-[var(--subtle)] p-3.5"
                  >
                    <div className="flex items-center gap-2">
                      <div className="font-semibold">{ex?.name ?? 'Exercise'}</div>
                      {ex && (
                        <button
                          type="button"
                          onClick={() => setInfoExercise(ex)}
                          className="rounded-full p-1 text-[#ff591f] hover:bg-[#ff591f]/10"
                          title="Exercise info"
                        >
                          <Info className="h-4 w-4" />
                        </button>
                      )}
                    </div>
                    <div className="text-xs text-[var(--secondary)]">
                      {ex?.muscleGroup} · {ex?.equipment}
                    </div>
                    <div className="mt-2 space-y-1">
                      {doneSets.map((s, idx) => (
                        <div
                          key={s.id}
                          className="flex items-center justify-between text-xs tabular-nums"
                        >
                          <span className="text-[var(--secondary)]">Set {idx + 1}</span>
                          <span className="font-medium text-[var(--text)]">
                            {formatSetFull(s, weightUnit, ex?.kind)}
                            {s.rpe ? ` · RPE ${s.rpe}` : ''}
                          </span>
                        </div>
                      ))}
                    </div>
                  </div>
                );
              })}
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
