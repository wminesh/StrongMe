import React, { useMemo, useState } from 'react';
import { ChevronRight, Copy, Trash2, BookmarkPlus, X, Clock, Dumbbell, Info } from 'lucide-react';
import type { Exercise, Workout } from '../types/models';
import { useWorkoutStore } from '../store/WorkoutContext';
import { formatDurationClock, formatSetFull, totalVolume } from '../utils/workoutLogic';
import {
  calculateRegionRecovery,
  mapExerciseToRegions,
  RECOVERY_COLORS,
  summarizeWorkoutMuscleImpact,
} from '../utils/bodyMapLogic';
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

  const exMap = useMemo(() => new Map(exercises.map((e) => [e.id, e])), [exercises]);
  const overallRecovery = useMemo(
    () => calculateRegionRecovery(workouts, exercises),
    [workouts, exercises]
  );
  const selectedImpacts = useMemo(
    () => (selected ? summarizeWorkoutMuscleImpact(selected, exercises, overallRecovery) : []),
    [selected, exercises, overallRecovery]
  );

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

            const impacts = summarizeWorkoutMuscleImpact(w, exercises, overallRecovery);
            const visibleImpacts = impacts.slice(0, 3);
            const extraCount = impacts.length - visibleImpacts.length;

            return (
              <div
                key={w.id}
                onClick={() => setSelected(w)}
                className="flex cursor-pointer items-start justify-between gap-3 px-4 py-3.5 transition hover:bg-[var(--subtle)]/50"
              >
                <div className="min-w-0">
                  <div className="truncate font-bold text-[var(--text)]">
                    {w.name || 'Workout'}
                  </div>
                  <div className="mt-0.5 tabular-nums text-xs text-[var(--secondary)]">
                    {w.exercises.length} exercises · {completedSets} sets ·{' '}
                    {Math.round(vol).toLocaleString()} {weightUnit}
                  </div>
                  {visibleImpacts.length > 0 && (
                    <div className="mt-2 flex flex-wrap items-center gap-1.5">
                      {visibleImpacts.map((imp) => {
                        const color = RECOVERY_COLORS[imp.currentState];
                        return (
                          <span
                            key={imp.region}
                            className="inline-flex items-center gap-1 rounded-full border px-2 py-0.5 text-[11px] font-medium"
                            style={{
                              borderColor: `${color}66`,
                              backgroundColor: `${color}1a`,
                              color,
                            }}
                          >
                            <span
                              className="h-1.5 w-1.5 rounded-full"
                              style={{ backgroundColor: color }}
                            />
                            {imp.region} · {imp.currentReadinessPercent}%
                          </span>
                        );
                      })}
                      {extraCount > 0 && (
                        <span className="rounded-full border border-[var(--card-border)] bg-[var(--subtle)] px-2 py-0.5 text-[11px] text-[var(--secondary)]">
                          +{extraCount} more
                        </span>
                      )}
                    </div>
                  )}
                </div>
                <div className="flex shrink-0 items-center gap-2 pt-0.5 text-xs text-[var(--secondary)]">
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

            {selectedImpacts.length > 0 && (
              <div className="mt-4 space-y-2 rounded-2xl border border-[var(--card-border)] bg-[var(--subtle)] p-3.5">
                <div className="flex flex-wrap items-center justify-between gap-1">
                  <span className="text-[11px] font-bold uppercase tracking-wider text-[var(--secondary)]">
                    Body Map Impact
                  </span>
                  <span className="text-[11px] text-[var(--secondary)]">
                    Primary 1.0× · Secondary 0.4×
                  </span>
                </div>
                <div className="grid grid-cols-1 gap-1.5 text-xs sm:grid-cols-2">
                  {selectedImpacts.map((imp) => {
                    const color = RECOVERY_COLORS[imp.currentState];
                    const setsLabel = Number(imp.sessionLoad.toFixed(1));
                    return (
                      <div
                        key={imp.region}
                        className="flex items-center justify-between rounded-xl border border-[var(--card-border)] bg-[var(--card)] px-2.5 py-1.5"
                      >
                        <span className="inline-flex items-center gap-1.5 font-semibold text-[var(--text)]">
                          <span
                            className="h-2 w-2 rounded-full"
                            style={{ backgroundColor: color }}
                          />
                          {imp.region}
                        </span>
                        <span className="tabular-nums text-[var(--secondary)]">
                          +{setsLabel} sets →{' '}
                          <strong style={{ color }}>{imp.currentReadinessPercent}%</strong>
                        </span>
                      </div>
                    );
                  })}
                </div>
              </div>
            )}

            <div className="mt-5 space-y-3">
              {selected.exercises.map((wEx) => {
                const ex = exMap.get(wEx.exerciseID);
                const doneSets = wEx.sets.filter((s) => s.completed);
                const mapped = ex ? mapExerciseToRegions(ex) : { primary: null, secondary: [] };
                const primaryColor = mapped.primary
                  ? RECOVERY_COLORS[overallRecovery[mapped.primary].state]
                  : null;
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
                    <div className="mt-0.5 flex flex-wrap items-center gap-1.5 text-xs text-[var(--secondary)]">
                      <span>
                        {ex?.muscleGroup} · {ex?.equipment}
                      </span>
                      {mapped.primary && primaryColor && (
                        <span
                          className="rounded-full px-2 py-0.5 text-[11px] font-medium"
                          style={{
                            backgroundColor: `${primaryColor}22`,
                            color: primaryColor,
                          }}
                        >
                          Primary: {mapped.primary}
                        </span>
                      )}
                      {mapped.secondary.length > 0 && (
                        <span className="rounded-full border border-[var(--card-border)] bg-[var(--card)] px-2 py-0.5 text-[11px] text-[var(--secondary)]">
                          Secondary: {mapped.secondary.join(', ')}
                        </span>
                      )}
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
