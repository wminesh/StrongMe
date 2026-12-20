import React, { useState } from 'react';
import {
  Play,
  Copy,
  Clock,
  Dumbbell,
  ChevronRight,
  Sparkles,
  Trash2,
  X,
  Cloud,
  CloudOff,
  Loader2,
} from 'lucide-react';
import { useWorkoutStore } from '../store/WorkoutContext';
import { formatDurationClock } from '../utils/workoutLogic';
import { BodyMapView } from './BodyMapView';

export const TrainHomeView: React.FC<{ onOpenHistory: () => void }> = ({ onOpenHistory }) => {
  const {
    workouts,
    exercises,
    templates,
    startEmptyWorkout,
    startWorkoutFromTemplate,
    copyWorkoutToNew,
    deleteTemplate,
    user,
    syncStatus,
  } = useWorkoutStore();

  const [showBodyMapModal, setShowBodyMapModal] = useState(false);

  const exMap = new Map(exercises.map((e) => [e.id, e.name]));
  const lastWorkout = workouts[0] ?? null;
  const recentWorkouts = workouts.slice(0, 4);

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <h1 className="text-3xl font-extrabold tracking-tight">Workout</h1>
        <div
          className="inline-flex items-center gap-1.5 rounded-full border border-[var(--card-border)] bg-[var(--card)] px-3 py-1 text-xs font-medium text-[var(--secondary)]"
          title={user ? `Signed in as ${user.email}` : 'Local browser storage'}
        >
          {syncStatus === 'syncing' ? (
            <>
              <Loader2 className="h-3.5 w-3.5 animate-spin text-[#00e0f2]" />
              <span>Syncing</span>
            </>
          ) : user && syncStatus === 'synced' ? (
            <>
              <Cloud className="h-3.5 w-3.5 text-[#0dd966]" />
              <span>Cloud Synced</span>
            </>
          ) : (
            <>
              <CloudOff className="h-3.5 w-3.5 text-[var(--secondary)]" />
              <span>Local</span>
            </>
          )}
        </div>
      </div>

      {/* Primary CTA */}
      <div className="space-y-2.5">
        <button
          onClick={() => startEmptyWorkout('New Workout')}
          className="flex w-full items-center justify-center gap-2.5 rounded-2xl bg-[#ff591f] py-4 text-base font-extrabold text-white shadow-lg shadow-[#ff591f]/25 transition hover:brightness-110 active:scale-[0.99]"
        >
          <Play className="h-5 w-5 fill-current" />
          <span>Start Workout</span>
        </button>

        <button
          onClick={() => setShowBodyMapModal(true)}
          className="flex w-full items-center justify-between rounded-2xl border border-[var(--card-border)] bg-[var(--card)] px-4 py-3 text-left transition hover:border-[#00e0f2]"
        >
          <div className="flex items-center gap-3">
            <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-[#00e0f2]/15 text-[#00e0f2]">
              <Sparkles className="h-5 w-5" />
            </div>
            <div>
              <div className="text-sm font-bold">Body Map & Smart Coach</div>
              <div className="text-xs text-[var(--secondary)]">
                Check muscle recovery & generate a tailored session
              </div>
            </div>
          </div>
          <ChevronRight className="h-4 w-4 text-[var(--secondary)]" />
        </button>
      </div>

      {/* Last Workout Card */}
      {lastWorkout && (
        <div className="rounded-2xl border border-[var(--card-border)] bg-[var(--card)] p-4">
          <div className="flex items-center justify-between text-[11px] font-bold uppercase tracking-wider text-[var(--secondary)]">
            <span>Last Workout</span>
            <span>
              {new Date(lastWorkout.startedAt).toLocaleDateString(undefined, {
                weekday: 'short',
                day: 'numeric',
                month: 'short',
              })}
            </span>
          </div>
          <div className="mt-1.5 text-lg font-extrabold">{lastWorkout.name || 'Workout'}</div>
          <div className="mt-0.5 truncate text-xs text-[var(--secondary)]">
            {lastWorkout.exercises
              .map((e) => exMap.get(e.exerciseID) ?? 'Exercise')
              .join(', ') || 'No exercises'}
          </div>
          <div className="mt-3.5 flex items-center justify-between gap-2">
            <div className="flex items-center gap-3 text-xs text-[var(--secondary)] tabular-nums">
              {lastWorkout.endedAt && (
                <span className="inline-flex items-center gap-1">
                  <Clock className="h-3.5 w-3.5" />
                  {formatDurationClock(
                    (new Date(lastWorkout.endedAt).getTime() -
                      new Date(lastWorkout.startedAt).getTime()) /
                      1000
                  )}
                </span>
              )}
              <span className="inline-flex items-center gap-1">
                <Dumbbell className="h-3.5 w-3.5" />
                {lastWorkout.exercises.reduce(
                  (acc, ex) => acc + ex.sets.filter((s) => s.completed).length,
                  0
                )}{' '}
                sets
              </span>
            </div>

            <button
              onClick={() => copyWorkoutToNew(lastWorkout)}
              className="inline-flex items-center gap-1.5 rounded-full bg-[var(--pill)] px-3.5 py-2 text-xs font-bold transition hover:bg-[#ff591f] hover:text-white"
            >
              <Copy className="h-3.5 w-3.5" />
              <span>Copy to new workout</span>
            </button>
          </div>
        </div>
      )}

      {/* Templates / Routines */}
      <div>
        <div className="mb-2 text-xs font-bold uppercase tracking-wider text-[var(--secondary)]">
          Routines
        </div>
        <div className="grid grid-cols-1 gap-2.5 sm:grid-cols-2">
          {templates.map((tpl) => (
            <div
              key={tpl.id}
              onClick={() => startWorkoutFromTemplate(tpl)}
              className="group relative cursor-pointer rounded-2xl border border-[var(--card-border)] bg-[var(--card)] p-3.5 transition hover:border-[#ff591f]"
            >
              <div className="flex items-start justify-between gap-2">
                <div className="font-bold text-sm">{tpl.name}</div>
                <button
                  onClick={(e) => {
                    e.stopPropagation();
                    deleteTemplate(tpl.id);
                  }}
                  className="rounded-lg p-1 text-[var(--secondary)] opacity-0 transition hover:bg-red-500/15 hover:text-red-400 group-hover:opacity-100"
                  title="Delete Routine"
                >
                  <Trash2 className="h-3.5 w-3.5" />
                </button>
              </div>
              <div className="mt-1 truncate text-xs text-[var(--secondary)]">
                {tpl.exercises.map((e) => exMap.get(e.exerciseID) ?? 'Exercise').join(', ')}
              </div>
              <div className="mt-2.5 inline-flex items-center gap-1 text-[11px] font-bold text-[#ff591f]">
                <Play className="h-3 w-3 fill-current" />
                <span>Start Routine ({tpl.exercises.length} exercises)</span>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* Recent Workouts */}
      {recentWorkouts.length > 0 && (
        <div>
          <div className="mb-2 flex items-center justify-between">
            <span className="text-xs font-bold uppercase tracking-wider text-[var(--secondary)]">
              Recent Workouts
            </span>
            <button
              onClick={onOpenHistory}
              className="text-xs font-semibold text-[#ff591f]"
            >
              See all
            </button>
          </div>
          <div className="divide-y divide-[var(--card-border)] rounded-2xl border border-[var(--card-border)] bg-[var(--card)]">
            {recentWorkouts.map((w) => {
              const d = new Date(w.startedAt);
              const setsCount = w.exercises.reduce(
                (acc, ex) => acc + ex.sets.filter((s) => s.completed).length,
                0
              );
              return (
                <div
                  key={w.id}
                  onClick={onOpenHistory}
                  className="flex cursor-pointer items-center justify-between gap-3 px-4 py-3 hover:bg-[var(--subtle)]/50"
                >
                  <div className="flex items-center gap-3 min-w-0">
                    <div className="w-9 shrink-0 text-center leading-tight">
                      <div className="tabular-nums text-xs font-bold">{d.getDate()}</div>
                      <div className="text-[10px] uppercase text-[var(--secondary)]">
                        {d.toLocaleDateString(undefined, { month: 'short' })}
                      </div>
                    </div>
                    <div className="truncate font-semibold text-sm">{w.name || 'Workout'}</div>
                  </div>
                  <div className="flex shrink-0 items-center gap-2 text-xs text-[var(--secondary)] tabular-nums">
                    <span>{setsCount} sets</span>
                    <ChevronRight className="h-4 w-4" />
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      )}

      {/* Body Map Modal */}
      {showBodyMapModal && (
        <div className="fixed inset-0 z-50 flex items-end justify-center bg-black/75 p-0 sm:items-center sm:p-4">
          <div className="max-h-[92vh] w-full max-w-xl overflow-y-auto rounded-t-3xl border border-[var(--card-border)] bg-[var(--bg)] p-5 sm:rounded-3xl">
            <div className="mb-4 flex items-center justify-between">
              <div>
                <h2 className="text-xl font-extrabold">Body Map & Coach</h2>
                <p className="text-xs text-[var(--secondary)]">
                  Tap muscle groups to target or choose a split
                </p>
              </div>
              <button
                onClick={() => setShowBodyMapModal(false)}
                className="rounded-full bg-[var(--subtle)] p-2 text-[var(--secondary)]"
              >
                <X className="h-5 w-5" />
              </button>
            </div>
            <BodyMapView onStarted={() => setShowBodyMapModal(false)} />
          </div>
        </div>
      )}
    </div>
  );
};
