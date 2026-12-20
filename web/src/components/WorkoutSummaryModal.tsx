import React, { useMemo, useState } from 'react';
import { Trophy, BookmarkPlus, Check, X, Info } from 'lucide-react';
import type { Exercise } from '../types/models';
import { useWorkoutStore } from '../store/WorkoutContext';
import { buildSummaryRecaps, formatDurationClock, totalVolume } from '../utils/workoutLogic';
import { ExerciseDetailModal } from './ExerciseDetailModal';

export const WorkoutSummaryModal: React.FC = () => {
  const {
    showSavedSummary,
    setShowSavedSummary,
    exercises,
    workouts,
    weightUnit,
    saveTemplateFromWorkout,
  } = useWorkoutStore();
  const [savedRoutine, setSavedRoutine] = useState(false);
  const [infoExercise, setInfoExercise] = useState<Exercise | null>(null);

  const recaps = useMemo(() => {
    if (!showSavedSummary) return [];
    return buildSummaryRecaps(showSavedSummary, exercises, workouts, weightUnit);
  }, [showSavedSummary, exercises, workouts, weightUnit]);

  if (!showSavedSummary) return null;

  const vol = totalVolume(showSavedSummary, weightUnit, exercises);
  const durationSec = showSavedSummary.endedAt
    ? Math.max(
        0,
        (new Date(showSavedSummary.endedAt).getTime() -
          new Date(showSavedSummary.startedAt).getTime()) /
          1000
      )
    : 0;
  const completedSets = showSavedSummary.exercises.reduce(
    (acc, ex) => acc + ex.sets.filter((s) => s.completed).length,
    0
  );

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/80 p-4">
      <div className="max-h-[90vh] w-full max-w-md overflow-y-auto rounded-3xl border border-[var(--card-border)] bg-[var(--card)] p-6 text-center shadow-2xl">
        <div className="mx-auto flex h-16 w-16 items-center justify-center rounded-full bg-[#ffcc1a]/15 text-[var(--record-gold-text)]">
          <Trophy className="h-8 w-8" />
        </div>

        <h2 className="mt-3 text-2xl font-extrabold">Workout Complete!</h2>
        <p className="mt-1 text-sm text-[var(--secondary)]">{showSavedSummary.name}</p>

        <div className="mt-5 grid grid-cols-3 gap-2 rounded-2xl bg-[var(--subtle)] p-3">
          <div>
            <div className="text-[10px] font-bold uppercase text-[var(--secondary)]">Duration</div>
            <div className="mt-0.5 tabular-nums text-base font-extrabold">
              {formatDurationClock(durationSec)}
            </div>
          </div>
          <div>
            <div className="text-[10px] font-bold uppercase text-[var(--secondary)]">Volume</div>
            <div className="mt-0.5 tabular-nums text-base font-extrabold">
              {Math.round(vol).toLocaleString()} {weightUnit}
            </div>
          </div>
          <div>
            <div className="text-[10px] font-bold uppercase text-[var(--secondary)]">Sets</div>
            <div className="mt-0.5 tabular-nums text-base font-extrabold">{completedSets}</div>
          </div>
        </div>

        {showSavedSummary.warmup && showSavedSummary.warmup.length > 0 && (
          <div className="mt-3 rounded-xl border border-amber-500/30 bg-amber-500/10 px-3 py-2 text-xs font-semibold text-[var(--warmup-amber)]">
            Warm-Up: {showSavedSummary.warmup.filter((w) => w.completed).length} of{' '}
            {showSavedSummary.warmup.length} drills completed
          </div>
        )}

        {recaps.length > 0 && (
          <div className="mt-4 space-y-2 text-left">
            {recaps.map((r) => {
              const wEx = showSavedSummary.exercises.find((e) => e.id === r.id);
              const exDef = wEx ? exercises.find((e) => e.id === wEx.exerciseID) : undefined;
              return (
                <div
                  key={r.id}
                  className="flex items-center justify-between rounded-xl border border-[var(--card-border)] bg-[var(--bg)] px-3.5 py-2.5"
                >
                  <div className="min-w-0">
                    <div className="flex items-center gap-1.5">
                      <span className="truncate text-sm font-bold">{r.exerciseName}</span>
                      {exDef && (
                        <button
                          type="button"
                          onClick={() => setInfoExercise(exDef)}
                          className="rounded-full p-0.5 text-[#ff591f] hover:bg-[#ff591f]/10"
                          title="Exercise info"
                        >
                          <Info className="h-3.5 w-3.5" />
                        </button>
                      )}
                      {r.isRecord && (
                        <span className="rounded bg-[#ffcc1a]/20 px-1.5 py-0.5 text-[10px] font-extrabold text-[var(--record-gold-text)]">
                          PR
                        </span>
                      )}
                    </div>
                    <div className="text-xs text-[var(--secondary)]">
                      {r.completedSetsCount} of {r.plannedSetsCount} sets
                    </div>
                  </div>
                  <span className="shrink-0 tabular-nums text-xs font-bold text-[var(--cool-cyan)]">
                    {r.bestSetSummary}
                  </span>
                </div>
              );
            })}
          </div>
        )}

        <div className="mt-5 flex flex-col gap-2.5">
          <button
            disabled={savedRoutine}
            onClick={() => {
              saveTemplateFromWorkout(showSavedSummary);
              setSavedRoutine(true);
            }}
            className="flex w-full items-center justify-center gap-2 rounded-2xl bg-[var(--subtle)] py-3 text-sm font-bold disabled:text-[var(--signal-green-text)]"
          >
            {savedRoutine ? (
              <>
                <Check className="h-4 w-4" /> Saved as Routine
              </>
            ) : (
              <>
                <BookmarkPlus className="h-4 w-4 text-[var(--cool-cyan)]" /> Save as Routine
              </>
            )}
          </button>

          <button
            onClick={() => {
              setSavedRoutine(false);
              setShowSavedSummary(null);
            }}
            className="flex w-full items-center justify-center gap-2 rounded-2xl bg-[#ff591f] py-3.5 text-sm font-extrabold text-white"
          >
            <X className="h-4 w-4" /> Done
          </button>
        </div>
      </div>

      {infoExercise && (
        <ExerciseDetailModal exercise={infoExercise} onClose={() => setInfoExercise(null)} />
      )}
    </div>
  );
};
