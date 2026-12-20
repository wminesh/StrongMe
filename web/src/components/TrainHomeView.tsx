import React, { useMemo, useState } from 'react';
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
  Plus,
  MoreHorizontal,
  Pencil,
  Sun,
  Moon,
  RotateCcw,
} from 'lucide-react';
import type { WorkoutTemplate } from '../types/models';
import { useWorkoutStore } from '../store/WorkoutContext';
import { formatDurationClock } from '../utils/workoutLogic';
import { calculateRegionRecovery, splitRegions } from '../utils/bodyMapLogic';
import { BodyMapView } from './BodyMapView';
import { RoutineEditorModal } from './RoutineEditorModal';
import { WorkoutCalendarCard } from './WorkoutCalendarCard';

export const TrainHomeView: React.FC<{ onOpenHistory: () => void }> = ({ onOpenHistory }) => {
  const {
    workouts,
    exercises,
    templates,
    weightUnit,
    startEmptyWorkout,
    startWorkoutFromTemplate,
    copyWorkoutToNew,
    duplicateTemplate,
    deleteTemplate,
    restoreDefaultTemplates,
    user,
    syncStatus,
    themeMode,
    setThemeMode,
  } = useWorkoutStore();

  const prefersDark =
    typeof window !== 'undefined' && window.matchMedia('(prefers-color-scheme: dark)').matches;
  const isDark = themeMode === 'Dark' || (themeMode === 'System' && prefersDark);

  const [showBodyMapModal, setShowBodyMapModal] = useState(false);
  const [routineEditorOpen, setRoutineEditorOpen] = useState(false);
  const [editingTemplate, setEditingTemplate] = useState<WorkoutTemplate | null>(null);
  const [openMenuId, setOpenMenuId] = useState<string | null>(null);
  const [confirmDeleteTpl, setConfirmDeleteTpl] = useState<WorkoutTemplate | null>(null);

  const exMap = new Map(exercises.map((e) => [e.id, e.name]));
  const lastWorkout = workouts[0] ?? null;
  const recentWorkouts = workouts.slice(0, 4);

  const recoverySummaryText = useMemo(() => {
    if (workouts.length === 0) return null;
    const recovery = calculateRegionRecovery(workouts, exercises);
    const regions = Object.values(recovery);
    const readyCount = regions.filter(
      (r) => r.state === 'Ready' || r.state === 'Neglected'
    ).length;
    const recoveringCount = regions.filter((r) => r.state === 'Recovering').length;

    const candidateSplits = ['Push', 'Pull', 'Legs'] as const;
    let bestSplit: (typeof candidateSplits)[number] = 'Push';
    let bestScore = -1;
    for (const sp of candidateSplits) {
      const spRegions = splitRegions(sp);
      const avg =
        spRegions.reduce((sum, r) => sum + recovery[r].readinessPercent, 0) /
        spRegions.length;
      if (avg > bestScore) {
        bestScore = avg;
        bestSplit = sp;
      }
    }

    const parts = [`${readyCount} Ready`];
    if (recoveringCount > 0) parts.push(`${recoveringCount} Recovering`);
    parts.push(`Suggested: ${bestSplit}`);
    return parts.join(' · ');
  }, [workouts, exercises]);

  return (
    <div className="space-y-7">
      {/* Header */}
      <div className="flex items-center justify-between">
        <h1 className="text-3xl font-extrabold tracking-tight">Workout</h1>
        <div className="flex items-center gap-2">
          <button
            type="button"
            onClick={() => setThemeMode(isDark ? 'Light' : 'Dark')}
            className="inline-flex h-8 w-8 items-center justify-center rounded-full border border-[var(--card-border)] bg-[var(--card)] text-[var(--secondary)] transition hover:text-[var(--text)]"
            title={isDark ? 'Switch to Light mode' : 'Switch to Dark mode'}
            aria-label={isDark ? 'Switch to Light mode' : 'Switch to Dark mode'}
          >
            {isDark ? <Sun className="h-4 w-4" /> : <Moon className="h-4 w-4" />}
          </button>
          <div
            className="inline-flex items-center gap-1.5 rounded-full border border-[var(--card-border)] bg-[var(--card)] px-3 py-1 text-xs font-medium text-[var(--secondary)]"
            title={user ? `Signed in as ${user.email}` : 'Local browser storage'}
          >
            {syncStatus === 'syncing' ? (
              <>
                <Loader2 className="h-3.5 w-3.5 animate-spin text-[var(--cool-cyan)]" />
                <span>Syncing</span>
              </>
            ) : user && syncStatus === 'synced' ? (
              <>
                <Cloud className="h-3.5 w-3.5 text-[var(--signal-green-text)]" />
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
      </div>

      {/* Primary CTA */}
      <div className="space-y-3">
        <button
          onClick={() => startEmptyWorkout('New Workout')}
          className="flex w-full items-center justify-center gap-2.5 rounded-2xl bg-[#ff591f] py-4 text-base font-extrabold text-white shadow-lg shadow-[#ff591f]/25 transition hover:brightness-110 active:scale-[0.99]"
        >
          <Play className="h-5 w-5 fill-current" />
          <span>Start Workout</span>
        </button>

        <button
          onClick={() => setShowBodyMapModal(true)}
          className="flex w-full items-center justify-between rounded-2xl border border-[var(--card-border)] bg-[var(--card)] px-4 py-3.5 text-left transition hover:border-[var(--cool-cyan)]"
        >
          <div className="flex items-center gap-3">
            <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-[var(--cool-cyan)]/15 text-[var(--cool-cyan)]">
              <Sparkles className="h-5 w-5" />
            </div>
            <div>
              <div className="text-sm font-bold">Body Map & Smart Coach</div>
              <div className="text-xs text-[var(--secondary)]">
                {recoverySummaryText ?? 'Check muscle recovery & generate a tailored session'}
              </div>
            </div>
          </div>
          <ChevronRight className="h-4 w-4 text-[var(--secondary)]" />
        </button>
      </div>

      {/* Activity Calendar Strip & Day Summary */}
      <WorkoutCalendarCard
        workouts={workouts}
        exercises={exercises}
        weightUnit={weightUnit}
        onCopyWorkout={copyWorkoutToNew}
        onOpenHistory={onOpenHistory}
      />

      {/* Last Workout Card */}
      {lastWorkout && (
        <div className="rounded-2xl border border-[var(--card-border)] bg-[var(--card)] p-5">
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
          <div className="mt-2 text-lg font-extrabold">{lastWorkout.name || 'Workout'}</div>
          <div className="mt-1 truncate text-xs text-[var(--secondary)]">
            {lastWorkout.exercises
              .map((e) => exMap.get(e.exerciseID) ?? 'Exercise')
              .join(', ') || 'No exercises'}
          </div>
          <div className="mt-4 flex items-center justify-between gap-2">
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
        <div className="mb-3 flex items-center justify-between">
          <span className="text-xs font-bold uppercase tracking-wider text-[var(--secondary)]">
            Routines
          </span>
          <div className="flex items-center gap-2">
            <button
              onClick={restoreDefaultTemplates}
              title="Restore or refresh pre-determined routines"
              className="inline-flex items-center gap-1 rounded-full border border-[var(--card-border)] bg-[var(--card)] px-2.5 py-1 text-xs font-semibold text-[var(--secondary)] transition hover:border-[var(--cool-cyan)] hover:text-[var(--text)]"
            >
              <RotateCcw className="h-3 w-3" />
              <span>Restore Defaults</span>
            </button>
            <button
              onClick={() => {
                setEditingTemplate(null);
                setRoutineEditorOpen(true);
              }}
              className="inline-flex items-center gap-1 rounded-full bg-[#ff591f]/15 px-3 py-1 text-xs font-bold text-[#ff591f] transition hover:bg-[#ff591f]/25"
            >
              <Plus className="h-3.5 w-3.5" />
              <span>New Routine</span>
            </button>
          </div>
        </div>

        {templates.length === 0 ? (
          <button
            onClick={() => {
              setEditingTemplate(null);
              setRoutineEditorOpen(true);
            }}
            className="flex w-full flex-col items-center justify-center rounded-2xl border border-dashed border-[var(--card-border)] bg-[var(--card)]/50 py-8 text-center transition hover:border-[#ff591f]"
          >
            <Plus className="h-6 w-6 text-[#ff591f]" />
            <span className="mt-2 text-sm font-bold">Create your first routine</span>
            <span className="mt-0.5 text-xs text-[var(--secondary)]">
              Save exercise lists for one-tap workout starts
            </span>
          </button>
        ) : (
          <div className="grid grid-cols-1 gap-3.5 sm:grid-cols-2">
            {templates.map((tpl) => {
              const menuOpen = openMenuId === tpl.id;
              const previewNames = tpl.exercises
                .slice(0, 3)
                .map((e) => exMap.get(e.exerciseID) ?? 'Exercise');
              const extraExercises = tpl.exercises.length - previewNames.length;
              return (
                <div
                  key={tpl.id}
                  onClick={() => {
                    if (menuOpen) {
                      setOpenMenuId(null);
                      return;
                    }
                    startWorkoutFromTemplate(tpl);
                  }}
                  className="relative cursor-pointer rounded-2xl border border-[var(--card-border)] bg-[var(--card)] p-5 transition hover:border-[#ff591f]"
                >
                  <div className="flex items-start justify-between gap-2">
                    <div className="min-w-0 font-bold text-sm truncate">{tpl.name}</div>
                    <div className="relative shrink-0">
                      <button
                        onClick={(e) => {
                          e.stopPropagation();
                          setOpenMenuId(menuOpen ? null : tpl.id);
                        }}
                        className="rounded-lg p-1 text-[var(--secondary)] transition hover:bg-[var(--subtle)] hover:text-[var(--text)]"
                        title="Routine options"
                        aria-label={`Options for ${tpl.name}`}
                      >
                        <MoreHorizontal className="h-4 w-4" />
                      </button>

                      {menuOpen && (
                        <div
                          onClick={(e) => e.stopPropagation()}
                          className="absolute right-0 top-8 z-20 w-40 overflow-hidden rounded-xl border border-[var(--card-border)] bg-[var(--card)] py-1 shadow-xl"
                        >
                          <button
                            onClick={() => {
                              setOpenMenuId(null);
                              setEditingTemplate(tpl);
                              setRoutineEditorOpen(true);
                            }}
                            className="flex w-full items-center gap-2 px-3 py-2 text-left text-xs font-semibold hover:bg-[var(--subtle)]"
                          >
                            <Pencil className="h-3.5 w-3.5 text-[var(--cool-cyan)]" />
                            <span>Edit Routine</span>
                          </button>
                          <button
                            onClick={() => {
                              setOpenMenuId(null);
                              duplicateTemplate(tpl.id);
                            }}
                            className="flex w-full items-center gap-2 px-3 py-2 text-left text-xs font-semibold hover:bg-[var(--subtle)]"
                          >
                            <Copy className="h-3.5 w-3.5 text-[var(--secondary)]" />
                            <span>Duplicate</span>
                          </button>
                          <button
                            onClick={() => {
                              setOpenMenuId(null);
                              setConfirmDeleteTpl(tpl);
                            }}
                            className="flex w-full items-center gap-2 px-3 py-2 text-left text-xs font-semibold text-red-400 hover:bg-red-500/10"
                          >
                            <Trash2 className="h-3.5 w-3.5" />
                            <span>Delete</span>
                          </button>
                        </div>
                      )}
                    </div>
                  </div>
                  {tpl.notes && (
                    <div className="mt-1 truncate text-xs text-[var(--secondary)] italic">
                      {tpl.notes}
                    </div>
                  )}
                  <div className="mt-1.5 line-clamp-2 text-xs leading-relaxed text-[var(--secondary)]">
                    {previewNames.join(', ')}
                    {extraExercises > 0 ? ` +${extraExercises} more` : ''}
                  </div>
                  <div className="mt-3.5 inline-flex items-center gap-1.5 text-xs font-bold text-[#ff591f]">
                    <Play className="h-3 w-3 fill-current" />
                    <span>Start Routine ({tpl.exercises.length} exercises)</span>
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </div>

      {/* Recent Workouts */}
      {recentWorkouts.length > 0 && (
        <div>
          <div className="mb-3 flex items-center justify-between">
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
                  className="flex cursor-pointer items-center justify-between gap-3 px-5 py-4 hover:bg-[var(--subtle)]/50"
                >
                  <div className="flex items-center gap-4 min-w-0">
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
        <div
          className="fixed inset-0 z-50 flex items-end justify-center bg-black/75 p-0 pt-[env(safe-area-inset-top,0px)] sm:items-center sm:p-4"
          onClick={() => setShowBodyMapModal(false)}
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="flex max-h-[90dvh] w-full max-w-xl flex-col overflow-hidden rounded-t-3xl border border-[var(--card-border)] bg-[var(--bg)] sm:rounded-3xl"
          >
            <div className="flex shrink-0 items-center justify-between border-b border-[var(--card-border)] px-5 py-4">
              <div>
                <h2 className="text-xl font-extrabold">Body Map & Coach</h2>
                <p className="text-xs text-[var(--secondary)]">
                  Tap muscle groups to target or choose a split
                </p>
              </div>
              <button
                type="button"
                onClick={() => setShowBodyMapModal(false)}
                aria-label="Close Body Map & Coach"
                className="rounded-full bg-[var(--subtle)] p-2 text-[var(--secondary)] transition hover:text-[var(--text)]"
              >
                <X className="h-5 w-5" />
              </button>
            </div>
            <div className="min-h-0 flex-1 overflow-y-auto overscroll-contain p-5">
              <BodyMapView onStarted={() => setShowBodyMapModal(false)} />
            </div>
          </div>
        </div>
      )}

      {/* Routine Create / Edit Modal */}
      {routineEditorOpen && (
        <RoutineEditorModal
          initialTemplate={editingTemplate}
          onClose={() => {
            setRoutineEditorOpen(false);
            setEditingTemplate(null);
          }}
        />
      )}

      {/* Delete Routine Confirmation Modal */}
      {confirmDeleteTpl && (
        <div
          className="fixed inset-0 z-50 flex items-end justify-center bg-black/75 p-0 sm:items-center sm:p-4"
          onClick={() => setConfirmDeleteTpl(null)}
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="w-full max-w-sm rounded-t-3xl border border-[var(--card-border)] bg-[var(--card)] p-5 sm:rounded-3xl"
          >
            <h3 className="text-lg font-extrabold">Delete Routine?</h3>
            <p className="mt-1 text-sm text-[var(--secondary)]">
              &ldquo;{confirmDeleteTpl.name}&rdquo; will be permanently removed from your routines.
            </p>
            <div className="mt-5 flex gap-2.5">
              <button
                onClick={() => setConfirmDeleteTpl(null)}
                className="flex-1 rounded-2xl bg-[var(--subtle)] py-2.5 text-sm font-semibold"
              >
                Cancel
              </button>
              <button
                onClick={() => {
                  deleteTemplate(confirmDeleteTpl.id);
                  setConfirmDeleteTpl(null);
                }}
                className="flex-1 rounded-2xl bg-red-600 py-2.5 text-sm font-bold text-white"
              >
                Delete
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
