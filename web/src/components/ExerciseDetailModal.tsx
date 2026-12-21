import React from 'react';
import { X, Archive, RotateCcw, Star } from 'lucide-react';
import type { Exercise } from '../types/models';
import { useWorkoutStore } from '../store/WorkoutContext';
import { formatSetFull } from '../utils/workoutLogic';

export const ExerciseDetailModal: React.FC<{
  exercise: Exercise;
  onClose: () => void;
}> = ({ exercise, onClose }) => {
  const {
    exercises,
    workouts,
    weightUnit,
    favoriteExerciseIDs,
    toggleFavoriteExercise,
    toggleArchiveExercise,
  } = useWorkoutStore();
  const currentExercise = exercises.find((e) => e.id === exercise.id) ?? exercise;
  const isFav = favoriteExerciseIDs.includes(currentExercise.id);

  const history = workouts
    .map((w) => {
      const match = w.exercises.find((e) => e.exerciseID === currentExercise.id);
      if (!match) return null;
      return { workout: w, sets: match.sets.filter((s) => s.completed) };
    })
    .filter((x): x is NonNullable<typeof x> => x !== null && x.sets.length > 0)
    .slice(0, 8);

  return (
    <div className="fixed inset-0 z-[70] flex items-end justify-center bg-black/70 p-0 pt-[env(safe-area-inset-top,0px)] sm:items-center sm:p-4">
      <div className="max-h-[88vh] w-full max-w-lg overflow-y-auto rounded-t-3xl border border-[var(--card-border)] bg-[var(--card)] p-5 sm:rounded-3xl">
        <div className="flex items-start justify-between gap-3">
          <div>
            <div className="flex items-center gap-2">
              <h2 className="text-xl font-bold text-[var(--text)]">{currentExercise.name}</h2>
              {currentExercise.archived && (
                <span className="rounded-full bg-[var(--subtle)] px-2 py-0.5 text-[10px] font-bold uppercase tracking-wider text-[var(--secondary)]">
                  Archived
                </span>
              )}
            </div>
            <p className="mt-0.5 text-sm text-[var(--secondary)]">
              {currentExercise.muscleGroup} · {currentExercise.equipment} · {currentExercise.kind}
            </p>
          </div>
          <div className="flex items-center gap-1.5">
            <button
              onClick={() => toggleFavoriteExercise(currentExercise.id)}
              className={`rounded-full bg-[var(--subtle)] p-2 transition ${
                isFav ? 'text-[var(--record-gold-text)]' : 'text-[var(--secondary)] hover:text-[var(--record-gold-text)]'
              }`}
              title={isFav ? 'Remove from Starred' : 'Star machine/exercise'}
            >
              <Star className={`h-5 w-5 ${isFav ? 'fill-[#ffcc1a]' : ''}`} />
            </button>
            <button
              onClick={onClose}
              className="rounded-full bg-[var(--subtle)] p-2 text-[var(--secondary)] hover:text-[var(--text)]"
            >
              <X className="h-5 w-5" />
            </button>
          </div>
        </div>

        {currentExercise.secondaryMuscles && currentExercise.secondaryMuscles.length > 0 && (
          <div className="mt-3 flex flex-wrap gap-1.5">
            {currentExercise.secondaryMuscles.map((m) => (
              <span
                key={m}
                className="rounded-full bg-[var(--subtle)] px-2.5 py-0.5 text-xs text-[var(--secondary)]"
              >
                {m}
              </span>
            ))}
          </div>
        )}

        {currentExercise.imageAsset && (
          <div className="mt-4 flex justify-center overflow-hidden rounded-2xl border border-[var(--card-border)] bg-white p-3">
            <img
              src={currentExercise.imageAsset}
              alt={`${currentExercise.name} demonstration`}
              className="h-44 w-44 object-contain"
              loading="lazy"
              onError={(e) => {
                (e.currentTarget.parentElement as HTMLElement | null)?.classList.add('hidden');
              }}
            />
          </div>
        )}

        {currentExercise.instructions && currentExercise.instructions.length > 0 && (
          <div className="mt-5">
            <h3 className="mb-2 text-xs font-semibold uppercase tracking-wider text-[var(--secondary)]">
              Instructions
            </h3>
            <ol className="space-y-2 text-sm text-[var(--text)]">
              {currentExercise.instructions.map((step, i) => (
                <li key={i} className="flex gap-2.5">
                  <span className="tabular-nums font-bold text-[#ff591f]">{i + 1}.</span>
                  <span>{step}</span>
                </li>
              ))}
            </ol>
          </div>
        )}

        <div className="mt-5">
          <h3 className="mb-2 text-xs font-semibold uppercase tracking-wider text-[var(--secondary)]">
            Recent History
          </h3>
          {history.length === 0 ? (
            <p className="rounded-xl bg-[var(--subtle)] p-3 text-xs text-[var(--secondary)]">
              No completed sets logged for this exercise yet.
            </p>
          ) : (
            <div className="space-y-2">
              {history.map(({ workout, sets }) => (
                <div
                  key={workout.id}
                  className="rounded-xl border border-[var(--card-border)] bg-[var(--subtle)] p-3"
                >
                  <div className="flex justify-between text-xs font-semibold">
                    <span>{workout.name || 'Workout'}</span>
                    <span className="text-[var(--secondary)]">
                      {new Date(workout.startedAt).toLocaleDateString()}
                    </span>
                  </div>
                  <div className="mt-1.5 flex flex-wrap gap-1.5">
                    {sets.map((s, idx) => (
                      <span
                        key={s.id}
                        className="tabular-nums rounded-md bg-[var(--card)] px-2 py-0.5 text-xs text-[var(--cool-cyan)]"
                      >
                        #{idx + 1}: {formatSetFull(s, weightUnit, currentExercise.kind)}
                      </span>
                    ))}
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>

        <div className="mt-5 flex justify-end">
          <button
            onClick={() => toggleArchiveExercise(currentExercise.id)}
            className="inline-flex items-center gap-1.5 rounded-xl bg-[var(--subtle)] px-3.5 py-2 text-xs font-semibold text-[var(--secondary)] hover:text-[var(--text)]"
          >
            {currentExercise.archived ? (
              <>
                <RotateCcw className="h-3.5 w-3.5" /> Restore Exercise
              </>
            ) : (
              <>
                <Archive className="h-3.5 w-3.5" /> Archive Exercise
              </>
            )}
          </button>
        </div>
      </div>
    </div>
  );
};
