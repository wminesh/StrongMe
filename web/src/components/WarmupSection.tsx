import React, { useEffect, useMemo, useState } from 'react';
import {
  Flame,
  Check,
  ChevronDown,
  ChevronUp,
  Play,
  Pause,
  Plus,
  Trash2,
  Sparkles,
  X,
} from 'lucide-react';
import type { WarmupFocus } from '../types/models';
import { useWorkoutStore } from '../store/WorkoutContext';
import {
  WARMUP_PRESETS,
  inferWarmupFocusFromExercises,
} from '../data/warmupPresets';
import { formatDurationClock } from '../utils/workoutLogic';

const FOCUS_OPTIONS: WarmupFocus[] = [
  'General',
  'Push',
  'Pull',
  'Legs',
  'Upper',
  'Lower',
  'Full body',
];

export const WarmupSection: React.FC = () => {
  const {
    activeWorkout,
    exercises,
    applyWarmupPresetToActiveWorkout,
    toggleWarmupItemComplete,
    addWarmupItemToActiveWorkout,
    removeWarmupItemFromActiveWorkout,
    clearWarmupFromActiveWorkout,
  } = useWorkoutStore();

  const [collapsed, setCollapsed] = useState(false);
  const [showPresetPicker, setShowPresetPicker] = useState(false);
  const [showAddCustom, setShowAddCustom] = useState(false);
  const [customName, setCustomName] = useState('');
  const [customMode, setCustomMode] = useState<'duration' | 'reps'>('duration');
  const [customValue, setCustomValue] = useState('45');

  // Active drill countdown timer state
  const [runningTimer, setRunningTimer] = useState<{
    itemId: string;
    remainingSec: number;
    paused: boolean;
  } | null>(null);

  const warmup = activeWorkout?.warmup ?? [];
  const completedCount = warmup.filter((w) => w.completed).length;
  const allCompleted = warmup.length > 0 && completedCount === warmup.length;

  const suggestedFocus = useMemo(() => {
    if (!activeWorkout || activeWorkout.exercises.length === 0) return 'General' as WarmupFocus;
    const exMap = new Map(exercises.map((e) => [e.id, e]));
    const activeDefs = activeWorkout.exercises
      .map((w) => exMap.get(w.exerciseID))
      .filter((e): e is NonNullable<typeof e> => Boolean(e));
    return inferWarmupFocusFromExercises(activeDefs);
  }, [activeWorkout, exercises]);

  useEffect(() => {
    if (!runningTimer || runningTimer.paused) return;
    const id = window.setInterval(() => {
      setRunningTimer((prev) => {
        if (!prev || prev.paused) return prev;
        if (prev.remainingSec <= 1) {
          return { ...prev, remainingSec: 0, paused: true };
        }
        return { ...prev, remainingSec: prev.remainingSec - 1 };
      });
    }, 1000);
    return () => window.clearInterval(id);
  }, [runningTimer?.itemId, runningTimer?.paused]);

  // Auto-mark drill complete when countdown hits 0
  useEffect(() => {
    if (runningTimer && runningTimer.remainingSec === 0) {
      const target = warmup.find((w) => w.id === runningTimer.itemId);
      if (target && !target.completed) {
        toggleWarmupItemComplete(target.id);
      }
      setRunningTimer(null);
    }
  }, [runningTimer, warmup, toggleWarmupItemComplete]);

  if (!activeWorkout) return null;

  // Wait until the user has added at least one exercise for the day before suggesting a warm-up
  if (activeWorkout.exercises.length === 0 && warmup.length === 0) {
    return null;
  }

  const handleStartOrToggleTimer = (itemId: string, seconds: number) => {
    if (runningTimer?.itemId === itemId) {
      setRunningTimer((prev) => (prev ? { ...prev, paused: !prev.paused } : null));
    } else {
      setRunningTimer({ itemId, remainingSec: Math.max(1, seconds), paused: false });
    }
  };

  const handleAddCustom = (e: React.FormEvent) => {
    e.preventDefault();
    const trimmed = customName.trim();
    const parsed = Number(customValue);
    if (!trimmed || !Number.isFinite(parsed) || parsed <= 0) return;

    addWarmupItemToActiveWorkout({
      name: trimmed,
      mode: customMode,
      durationSeconds: customMode === 'duration' ? Math.round(parsed) : null,
      reps: customMode === 'reps' ? Math.round(parsed) : null,
      cue: null,
    });
    setCustomName('');
    setCustomValue(customMode === 'duration' ? '45' : '12');
    setShowAddCustom(false);
  };

  // Empty state: compact invitation to structure a warm-up
  if (warmup.length === 0) {
    return (
      <div className="rounded-2xl border border-[var(--card-border)] bg-[var(--card)] p-3.5">
        <div className="flex items-center justify-between gap-3">
          <div className="flex items-center gap-2.5 min-w-0">
            <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-xl bg-amber-500/15 text-[var(--warmup-amber)]">
              <Flame className="h-4 w-4" />
            </div>
            <div className="min-w-0">
              <div className="text-sm font-bold">Warm-Up</div>
              <div className="truncate text-xs text-[var(--secondary)]">
                {suggestedFocus === 'General'
                  ? '5-min mobility & activation before lifting'
                  : `Tailored ${suggestedFocus} prep for your exercises`}
              </div>
            </div>
          </div>

          <div className="flex shrink-0 items-center gap-1.5">
            <button
              type="button"
              onClick={() => applyWarmupPresetToActiveWorkout(suggestedFocus)}
              className="inline-flex items-center gap-1 rounded-full bg-amber-500/15 px-3 py-1.5 text-xs font-bold text-[var(--warmup-amber)] transition hover:bg-amber-500/25"
            >
              <Sparkles className="h-3.5 w-3.5" />
              <span>
                {suggestedFocus === 'General' ? 'Add Warm-Up' : `Add ${suggestedFocus}`}
              </span>
            </button>
            <button
              type="button"
              onClick={() => setShowPresetPicker((v) => !v)}
              className="rounded-full bg-[var(--subtle)] px-2.5 py-1.5 text-xs font-semibold text-[var(--secondary)] hover:text-[var(--text)]"
              title="Choose warm-up focus"
            >
              Presets
            </button>
          </div>
        </div>

        {showPresetPicker && (
          <div className="mt-3 flex flex-wrap gap-1.5 border-t border-[var(--card-border)] pt-3">
            {FOCUS_OPTIONS.map((focus) => (
              <button
                key={focus}
                type="button"
                onClick={() => {
                  applyWarmupPresetToActiveWorkout(focus);
                  setShowPresetPicker(false);
                }}
                className="rounded-full bg-[var(--subtle)] px-3 py-1 text-xs font-semibold text-[var(--text)] transition hover:bg-amber-500 hover:text-black"
              >
                {focus}
              </button>
            ))}
          </div>
        )}
      </div>
    );
  }

  return (
    <div
      className={`rounded-2xl border p-4 transition ${
        allCompleted
          ? 'border-[#0dd966]/40 bg-[#0dd966]/5'
          : 'border-amber-500/30 bg-[var(--card)]'
      }`}
    >
      {/* Header */}
      <div className="flex items-center justify-between gap-2">
        <button
          type="button"
          onClick={() => setCollapsed((v) => !v)}
          className="flex min-w-0 flex-1 items-center gap-2.5 text-left"
        >
          <div
            className={`flex h-8 w-8 shrink-0 items-center justify-center rounded-xl ${
              allCompleted
                ? 'bg-[#0dd966]/20 text-[var(--signal-green-text)]'
                : 'bg-amber-500/15 text-[var(--warmup-amber)]'
            }`}
          >
            {allCompleted ? <Check className="h-4 w-4 stroke-[3]" /> : <Flame className="h-4 w-4" />}
          </div>
          <div className="min-w-0">
            <div className="flex items-center gap-2">
              <span className="text-sm font-extrabold">Warm-Up</span>
              <span
                className={`rounded-full px-2 py-0.5 text-[11px] font-bold tabular-nums ${
                  allCompleted
                    ? 'bg-[#0dd966]/20 text-[var(--signal-green-text)]'
                    : 'bg-amber-500/15 text-[var(--warmup-amber)]'
                }`}
              >
                {completedCount}/{warmup.length}
              </span>
            </div>
            <div className="text-xs text-[var(--secondary)]">
              {allCompleted
                ? 'Warm-up complete — ready for working sets'
                : 'Complete drills or run timers before lifting'}
            </div>
          </div>
        </button>

        <div className="flex shrink-0 items-center gap-1">
          <button
            type="button"
            onClick={() => setShowPresetPicker((v) => !v)}
            className="rounded-lg bg-[var(--subtle)] px-2.5 py-1 text-[11px] font-bold text-[var(--secondary)] hover:text-[var(--text)]"
          >
            Switch
          </button>
          <button
            type="button"
            onClick={() => setCollapsed((v) => !v)}
            className="rounded-lg p-1.5 text-[var(--secondary)] hover:bg-[var(--subtle)]"
            aria-label={collapsed ? 'Expand warm-up' : 'Collapse warm-up'}
          >
            {collapsed ? <ChevronDown className="h-4 w-4" /> : <ChevronUp className="h-4 w-4" />}
          </button>
        </div>
      </div>

      {/* Preset Switcher */}
      {showPresetPicker && (
        <div className="mt-3 flex flex-wrap gap-1.5 border-t border-[var(--card-border)] pt-3">
          {WARMUP_PRESETS.map((preset) => (
            <button
              key={preset.id}
              type="button"
              onClick={() => {
                setRunningTimer(null);
                applyWarmupPresetToActiveWorkout(preset.focus);
                setShowPresetPicker(false);
                setCollapsed(false);
              }}
              className="rounded-full bg-[var(--subtle)] px-3 py-1 text-xs font-semibold text-[var(--text)] transition hover:bg-amber-500 hover:text-black"
              title={preset.description}
            >
              {preset.focus} ({preset.estimatedMinutes}m)
            </button>
          ))}
        </div>
      )}

      {/* Drill List */}
      {!collapsed && (
        <div className="mt-3 space-y-2 border-t border-[var(--card-border)] pt-3">
          {warmup.map((item) => {
            const isTimed = item.mode === 'duration' && (item.durationSeconds ?? 0) > 0;
            const isTimerActive = runningTimer?.itemId === item.id;
            const displaySec = isTimerActive
              ? runningTimer.remainingSec
              : item.durationSeconds ?? 0;

            return (
              <div
                key={item.id}
                className={`flex items-center justify-between gap-2.5 rounded-xl px-2.5 py-2 transition ${
                  item.completed ? 'bg-[#0dd966]/10' : 'bg-[var(--bg)]/60'
                }`}
              >
                <button
                  type="button"
                  onClick={() => {
                    if (isTimerActive && !item.completed) setRunningTimer(null);
                    toggleWarmupItemComplete(item.id);
                  }}
                  aria-label={item.completed ? `Mark ${item.name} incomplete` : `Mark ${item.name} complete`}
                  className={`flex h-7 w-7 shrink-0 items-center justify-center rounded-lg border transition ${
                    item.completed
                      ? 'border-[#0dd966] bg-[#0dd966] text-black'
                      : 'border-[var(--card-border)] bg-[var(--input)] text-transparent hover:border-amber-400'
                  }`}
                >
                  <Check className="h-3.5 w-3.5 stroke-[3]" />
                </button>

                <div className="min-w-0 flex-1">
                  <div
                    className={`text-sm font-bold leading-snug ${
                      item.completed ? 'line-through text-[var(--secondary)]' : ''
                    }`}
                  >
                    {item.name}
                  </div>
                  {item.cue && (
                    <div className="mt-0.5 text-[11px] text-[var(--secondary)] leading-snug">
                      {item.cue}
                    </div>
                  )}
                </div>

                <div className="flex shrink-0 items-center gap-1.5">
                  {isTimed ? (
                    <button
                      type="button"
                      onClick={() => handleStartOrToggleTimer(item.id, item.durationSeconds ?? 45)}
                      disabled={item.completed}
                      className={`inline-flex items-center gap-1 rounded-lg px-2.5 py-1 font-mono text-xs font-bold tabular-nums transition ${
                        isTimerActive
                          ? 'bg-amber-500 text-black'
                          : 'bg-[var(--subtle)] text-[var(--text)] hover:bg-amber-500/20 disabled:opacity-50'
                      }`}
                      title={isTimerActive && !runningTimer.paused ? 'Pause timer' : 'Start timer'}
                    >
                      {isTimerActive && !runningTimer.paused ? (
                        <Pause className="h-3 w-3" />
                      ) : (
                        <Play className="h-3 w-3 fill-current" />
                      )}
                      <span>{formatDurationClock(displaySec)}</span>
                    </button>
                  ) : (
                    <span className="rounded-lg bg-[var(--subtle)] px-2.5 py-1 text-xs font-bold tabular-nums text-[var(--secondary)]">
                      {item.reps ?? 10} reps
                    </span>
                  )}

                  <button
                    type="button"
                    onClick={() => {
                      if (isTimerActive) setRunningTimer(null);
                      removeWarmupItemFromActiveWorkout(item.id);
                    }}
                    className="rounded-lg p-1 text-[var(--secondary)] hover:bg-red-500/10 hover:text-red-400"
                    aria-label={`Remove ${item.name}`}
                  >
                    <Trash2 className="h-3.5 w-3.5" />
                  </button>
                </div>
              </div>
            );
          })}

          {/* Add Custom Drill */}
          {showAddCustom ? (
            <form
              onSubmit={handleAddCustom}
              className="mt-2 flex flex-wrap items-center gap-2 rounded-xl border border-[var(--card-border)] bg-[var(--bg)] p-2.5"
            >
              <input
                type="text"
                value={customName}
                onChange={(e) => setCustomName(e.target.value)}
                placeholder="Drill name (e.g. Foam Roll Quads)"
                className="min-w-[160px] flex-1 rounded-lg bg-[var(--input)] px-2.5 py-1.5 text-xs font-semibold focus:outline-none focus:ring-1 focus:ring-amber-400"
                autoFocus
              />
              <select
                value={customMode}
                onChange={(e) => {
                  const next = e.target.value as 'duration' | 'reps';
                  setCustomMode(next);
                  setCustomValue(next === 'duration' ? '45' : '12');
                }}
                className="rounded-lg bg-[var(--input)] px-2 py-1.5 text-xs font-semibold"
              >
                <option value="duration">Sec</option>
                <option value="reps">Reps</option>
              </select>
              <input
                type="number"
                min={1}
                value={customValue}
                onChange={(e) => setCustomValue(e.target.value)}
                className="w-16 rounded-lg bg-[var(--input)] px-2 py-1.5 text-center text-xs font-bold tabular-nums"
              />
              <button
                type="submit"
                className="rounded-lg bg-amber-500 px-3 py-1.5 text-xs font-bold text-black"
              >
                Add
              </button>
              <button
                type="button"
                onClick={() => setShowAddCustom(false)}
                className="rounded-lg p-1.5 text-[var(--secondary)] hover:bg-[var(--subtle)]"
              >
                <X className="h-3.5 w-3.5" />
              </button>
            </form>
          ) : (
            <div className="flex items-center justify-between pt-1">
              <button
                type="button"
                onClick={() => setShowAddCustom(true)}
                className="inline-flex items-center gap-1 text-xs font-bold text-[var(--warmup-amber)] hover:underline"
              >
                <Plus className="h-3.5 w-3.5" />
                <span>Add drill</span>
              </button>
              <button
                type="button"
                onClick={() => {
                  setRunningTimer(null);
                  clearWarmupFromActiveWorkout();
                }}
                className="text-xs font-medium text-[var(--secondary)] hover:text-red-400"
              >
                Clear warm-up
              </button>
            </div>
          )}
        </div>
      )}
    </div>
  );
};
