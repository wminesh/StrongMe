import React, { useMemo, useState } from 'react';
import {
  CalendarDays,
  ChevronLeft,
  ChevronRight,
  Clock,
  Copy,
  Dumbbell,
} from 'lucide-react';
import type { Exercise, WeightUnit, Workout } from '../types/models';
import {
  buildSummaryRecaps,
  formatDurationClock,
  totalVolume,
} from '../utils/workoutLogic';

interface WorkoutCalendarCardProps {
  workouts: Workout[];
  exercises: Exercise[];
  weightUnit: WeightUnit;
  onCopyWorkout: (workout: Workout) => void;
  onOpenHistory: () => void;
}

const WEEKDAY_LABELS = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

function toLocalDateKey(date: Date): string {
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, '0');
  const d = String(date.getDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

function parseDateKey(key: string): Date {
  const [y, m, d] = key.split('-').map(Number);
  return new Date(y, (m || 1) - 1, d || 1);
}

function startOfWeekMonday(date: Date): Date {
  const copy = new Date(date.getFullYear(), date.getMonth(), date.getDate());
  const day = copy.getDay(); // 0 = Sun, 1 = Mon, ...
  const diff = day === 0 ? -6 : 1 - day;
  copy.setDate(copy.getDate() + diff);
  return copy;
}

function addDays(date: Date, days: number): Date {
  const copy = new Date(date.getFullYear(), date.getMonth(), date.getDate());
  copy.setDate(copy.getDate() + days);
  return copy;
}

export const WorkoutCalendarCard: React.FC<WorkoutCalendarCardProps> = ({
  workouts,
  exercises,
  weightUnit,
  onCopyWorkout,
  onOpenHistory,
}) => {
  const todayKey = useMemo(() => toLocalDateKey(new Date()), []);

  const workoutsByDay = useMemo(() => {
    const map = new Map<string, Workout[]>();
    for (const w of workouts) {
      const key = toLocalDateKey(new Date(w.startedAt));
      const existing = map.get(key);
      if (existing) {
        existing.push(w);
      } else {
        map.set(key, [w]);
      }
    }
    return map;
  }, [workouts]);

  const initialSelectedKey = useMemo(() => {
    if (workoutsByDay.has(todayKey)) return todayKey;
    if (workouts.length > 0) return toLocalDateKey(new Date(workouts[0].startedAt));
    return todayKey;
  }, [todayKey, workouts, workoutsByDay]);

  const [viewMode, setViewMode] = useState<'week' | 'month'>('week');
  const [selectedKey, setSelectedKey] = useState<string>(initialSelectedKey);
  const [cursorDate, setCursorDate] = useState<Date>(() => parseDateKey(initialSelectedKey));

  const exMap = useMemo(() => new Map(exercises.map((e) => [e.id, e.name])), [exercises]);

  // Days to display in the current week strip
  const weekDays = useMemo(() => {
    const monday = startOfWeekMonday(cursorDate);
    return Array.from({ length: 7 }, (_, i) => addDays(monday, i));
  }, [cursorDate]);

  const weekWorkoutCount = useMemo(() => {
    return weekDays.reduce((sum, d) => {
      const list = workoutsByDay.get(toLocalDateKey(d));
      return sum + (list ? list.length : 0);
    }, 0);
  }, [weekDays, workoutsByDay]);

  // Days to display in the current month grid (Monday-aligned)
  const monthGridDays = useMemo(() => {
    const year = cursorDate.getFullYear();
    const month = cursorDate.getMonth();
    const firstOfMonth = new Date(year, month, 1);
    const lastOfMonth = new Date(year, month + 1, 0);

    const start = startOfWeekMonday(firstOfMonth);
    const cells: Date[] = [];
    let cur = start;
    while (cur <= lastOfMonth || cells.length % 7 !== 0) {
      cells.push(cur);
      cur = addDays(cur, 1);
    }
    return cells;
  }, [cursorDate]);

  const selectedWorkouts = workoutsByDay.get(selectedKey) ?? [];
  const selectedDate = parseDateKey(selectedKey);
  const isSelectedToday = selectedKey === todayKey;

  const headerLabel = useMemo(() => {
    if (viewMode === 'month') {
      return cursorDate.toLocaleDateString(undefined, {
        month: 'long',
        year: 'numeric',
      });
    }
    const first = weekDays[0];
    const last = weekDays[6];
    const sameMonth = first.getMonth() === last.getMonth();
    if (sameMonth) {
      return `${first.toLocaleDateString(undefined, { month: 'short' })} ${first.getDate()}–${last.getDate()}`;
    }
    return `${first.toLocaleDateString(undefined, { month: 'short', day: 'numeric' })} – ${last.toLocaleDateString(undefined, { month: 'short', day: 'numeric' })}`;
  }, [viewMode, cursorDate, weekDays]);

  const handlePrev = () => {
    if (viewMode === 'week') {
      setCursorDate((d) => addDays(d, -7));
    } else {
      setCursorDate((d) => new Date(d.getFullYear(), d.getMonth() - 1, 1));
    }
  };

  const handleNext = () => {
    if (viewMode === 'week') {
      setCursorDate((d) => addDays(d, 7));
    } else {
      setCursorDate((d) => new Date(d.getFullYear(), d.getMonth() + 1, 1));
    }
  };

  const handleJumpToday = () => {
    const now = new Date();
    setCursorDate(now);
    setSelectedKey(todayKey);
  };

  const showTodayButton =
    viewMode === 'week'
      ? !weekDays.some((d) => toLocalDateKey(d) === todayKey)
      : cursorDate.getMonth() !== new Date().getMonth() ||
        cursorDate.getFullYear() !== new Date().getFullYear();

  return (
    <div className="rounded-2xl border border-[var(--card-border)] bg-[var(--card)] p-4">
      {/* Header */}
      <div className="flex items-center justify-between gap-2">
        <div className="flex items-center gap-2 min-w-0">
          <span className="text-xs font-bold uppercase tracking-wider text-[var(--secondary)]">
            Activity
          </span>
          {viewMode === 'week' && (
            <span className="rounded-full bg-[var(--subtle)] px-2 py-0.5 text-[11px] font-semibold text-[var(--cool-cyan)] tabular-nums">
              {weekWorkoutCount} {weekWorkoutCount === 1 ? 'workout' : 'workouts'}
            </span>
          )}
        </div>

        <div className="flex items-center gap-1.5">
          {showTodayButton && (
            <button
              type="button"
              onClick={handleJumpToday}
              className="rounded-full border border-[var(--card-border)] bg-[var(--subtle)] px-2.5 py-1 text-[11px] font-semibold text-[var(--text)] transition hover:border-[var(--cool-cyan)]"
            >
              Today
            </button>
          )}
          <button
            type="button"
            onClick={() => setViewMode((m) => (m === 'week' ? 'month' : 'week'))}
            className="inline-flex items-center gap-1 rounded-full border border-[var(--card-border)] bg-[var(--subtle)] px-2.5 py-1 text-[11px] font-semibold text-[var(--secondary)] transition hover:border-[var(--cool-cyan)] hover:text-[var(--text)]"
          >
            <CalendarDays className="h-3 w-3" />
            <span>{viewMode === 'week' ? 'Month' : 'Week'}</span>
          </button>
        </div>
      </div>

      {/* Period Navigation */}
      <div className="mt-3 flex items-center justify-between">
        <button
          type="button"
          onClick={handlePrev}
          aria-label={viewMode === 'week' ? 'Previous week' : 'Previous month'}
          className="rounded-lg p-1.5 text-[var(--secondary)] transition hover:bg-[var(--subtle)] hover:text-[var(--text)]"
        >
          <ChevronLeft className="h-4 w-4" />
        </button>
        <span className="text-xs font-bold text-[var(--text)]">{headerLabel}</span>
        <button
          type="button"
          onClick={handleNext}
          aria-label={viewMode === 'week' ? 'Next week' : 'Next month'}
          className="rounded-lg p-1.5 text-[var(--secondary)] transition hover:bg-[var(--subtle)] hover:text-[var(--text)]"
        >
          <ChevronRight className="h-4 w-4" />
        </button>
      </div>

      {/* Weekday Labels */}
      <div className="mt-2 grid grid-cols-7 gap-1 text-center">
        {WEEKDAY_LABELS.map((label) => (
          <div
            key={label}
            className="py-1 text-[10px] font-semibold uppercase tracking-wide text-[var(--secondary)]"
          >
            {label}
          </div>
        ))}
      </div>

      {/* Calendar Grid (Week or Month) */}
      <div className="grid grid-cols-7 gap-1">
        {(viewMode === 'week' ? weekDays : monthGridDays).map((day) => {
          const key = toLocalDateKey(day);
          const dayWorkouts = workoutsByDay.get(key) ?? [];
          const hasWorkouts = dayWorkouts.length > 0;
          const isSelected = key === selectedKey;
          const isToday = key === todayKey;
          const isOutsideMonth =
            viewMode === 'month' && day.getMonth() !== cursorDate.getMonth();

          return (
            <button
              key={key}
              type="button"
              onClick={() => {
                setSelectedKey(key);
                if (isOutsideMonth) {
                  setCursorDate(new Date(day.getFullYear(), day.getMonth(), 1));
                }
              }}
              className={`relative flex flex-col items-center justify-center rounded-xl py-2 transition ${
                isSelected
                  ? 'bg-[#ff591f] text-white shadow-sm'
                  : isToday
                    ? 'border border-[var(--cool-cyan)]/60 bg-[var(--subtle)]/70 text-[var(--text)]'
                    : hasWorkouts
                      ? 'bg-[var(--subtle)]/60 text-[var(--text)] hover:bg-[var(--subtle)]'
                      : 'text-[var(--secondary)] hover:bg-[var(--subtle)]/40'
              } ${isOutsideMonth && !isSelected ? 'opacity-40' : ''}`}
            >
              <span className="tabular-nums text-xs font-bold leading-none">
                {day.getDate()}
              </span>
              <div className="mt-1.5 flex h-1.5 items-center gap-0.5">
                {hasWorkouts &&
                  dayWorkouts.slice(0, 3).map((w) => (
                    <span
                      key={w.id}
                      className={`h-1.5 w-1.5 rounded-full ${
                        isSelected ? 'bg-white' : 'bg-[#ff591f]'
                      }`}
                    />
                  ))}
              </div>
            </button>
          );
        })}
      </div>

      {/* Selected Day Exercise Summary */}
      <div className="mt-3.5 border-t border-[var(--card-border)] pt-3">
        <div className="flex items-center justify-between gap-2">
          <div className="text-xs font-bold text-[var(--text)]">
            {isSelectedToday ? 'Today · ' : ''}
            {selectedDate.toLocaleDateString(undefined, {
              weekday: 'short',
              day: 'numeric',
              month: 'short',
            })}
          </div>
          {workouts.length > 0 && (
            <button
              type="button"
              onClick={onOpenHistory}
              className="text-[11px] font-semibold text-[#ff591f] hover:underline"
            >
              All history
            </button>
          )}
        </div>

        {selectedWorkouts.length === 0 ? (
          <p className="mt-2 text-xs text-[var(--secondary)]">
            No workouts logged on this day.
          </p>
        ) : (
          <div className="mt-2.5 space-y-2.5">
            {selectedWorkouts.map((w) => {
              const recaps = buildSummaryRecaps(w, exercises, workouts, weightUnit);
              const vol = Math.round(totalVolume(w, weightUnit));
              const durationSec = w.endedAt
                ? Math.max(
                    0,
                    (new Date(w.endedAt).getTime() - new Date(w.startedAt).getTime()) / 1000
                  )
                : null;

              return (
                <div
                  key={w.id}
                  className="rounded-xl border border-[var(--card-border)] bg-[var(--subtle)]/60 p-3"
                >
                  <div className="flex items-start justify-between gap-2">
                    <div className="min-w-0">
                      <div className="truncate text-sm font-extrabold text-[var(--text)]">
                        {w.name || 'Workout'}
                      </div>
                      <div className="mt-0.5 flex flex-wrap items-center gap-2.5 text-[11px] text-[var(--secondary)] tabular-nums">
                        {durationSec !== null && (
                          <span className="inline-flex items-center gap-1">
                            <Clock className="h-3 w-3" />
                            {formatDurationClock(durationSec)}
                          </span>
                        )}
                        <span className="inline-flex items-center gap-1">
                          <Dumbbell className="h-3 w-3" />
                          {w.exercises.length} exercises
                        </span>
                        {vol > 0 && (
                          <span>
                            {vol.toLocaleString()} {weightUnit}
                          </span>
                        )}
                      </div>
                    </div>

                    <button
                      type="button"
                      onClick={() => onCopyWorkout(w)}
                      className="inline-flex shrink-0 items-center gap-1 rounded-full bg-[var(--pill)] px-2.5 py-1 text-[11px] font-bold transition hover:bg-[#ff591f] hover:text-white"
                      title="Copy to New Workout"
                    >
                      <Copy className="h-3 w-3" />
                      <span>Repeat</span>
                    </button>
                  </div>

                  {recaps.length > 0 ? (
                    <ul className="mt-2.5 divide-y divide-[var(--card-border)]/60">
                      {recaps.map((recap) => (
                        <li
                          key={recap.id}
                          className="flex items-center justify-between gap-2 py-1.5 text-xs first:pt-0 last:pb-0"
                        >
                          <span className="truncate font-semibold text-[var(--text)]">
                            {recap.exerciseName}
                          </span>
                          <span className="shrink-0 tabular-nums text-[11px] text-[var(--secondary)]">
                            {recap.completedSetsCount} sets · {recap.bestSetSummary}
                          </span>
                        </li>
                      ))}
                    </ul>
                  ) : w.exercises.length > 0 ? (
                    <ul className="mt-2 space-y-1">
                      {w.exercises.map((wEx) => (
                        <li
                          key={wEx.id}
                          className="flex items-center justify-between gap-2 text-xs text-[var(--secondary)]"
                        >
                          <span className="truncate font-medium text-[var(--text)]">
                            {exMap.get(wEx.exerciseID) ?? 'Exercise'}
                          </span>
                          <span className="shrink-0 tabular-nums text-[11px]">
                            {wEx.sets.length} planned sets
                          </span>
                        </li>
                      ))}
                    </ul>
                  ) : null}
                </div>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
};
