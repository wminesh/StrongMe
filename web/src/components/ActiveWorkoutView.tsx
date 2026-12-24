import React, { useEffect, useMemo, useRef, useState } from 'react';
import {
  ChevronLeft,
  Plus,
  Check,
  Info,
  Trash2,
  GripVertical,
  Pause,
  Play,
  Hourglass,
  RotateCcw,
  MoreHorizontal,
  ArrowLeftRight,
} from 'lucide-react';
import { useWorkoutStore } from '../store/WorkoutContext';
import {
  calculateProgress,
  convertToDisplay,
  convertToKg,
  formatDurationClock,
  formatSetCompact,
  formatSetFull,
  getExerciseKindFields,
  getLastSessionSets,
} from '../utils/workoutLogic';
import type { Exercise } from '../types/models';
import { ExerciseLibraryView } from './ExerciseLibraryView';
import { ExerciseDetailModal } from './ExerciseDetailModal';
import { WarmupSection } from './WarmupSection';

export const ActiveWorkoutView: React.FC = () => {
  const {
    activeWorkout,
    exercises,
    workouts,
    weightUnit,
    rpeEnabled,
    hapticsEnabled,
    now,
    restSecondsRemaining,
    restIsPaused,
    defaultRestSeconds,
    lastDeletedExercise,
    setIsMinimized,
    setWeightUnit,
    renameActiveWorkout,
    finishActiveWorkout,
    discardActiveWorkout,
    addExerciseToActiveWorkout,
    swapExerciseInActiveWorkout,
    removeExerciseFromActiveWorkout,
    undoDeleteExercise,
    moveExerciseInActiveWorkout,
    toggleExerciseCardUnit,
    addSetToExercise,
    removeSetFromExercise,
    updateSet,
    toggleSetComplete,
    toggleSetWarmup,
    applyLastSessionToExercise,
    startRestTimer,
    addRestSeconds,
    togglePauseRestTimer,
    skipRestTimer,
  } = useWorkoutStore();

  const [showAddPicker, setShowAddPicker] = useState(false);
  const [swapTargetId, setSwapTargetId] = useState<string | null>(null);
  const [showFinishSheet, setShowFinishSheet] = useState(false);
  const [confirmDiscard, setConfirmDiscard] = useState(false);
  const [infoExercise, setInfoExercise] = useState<Exercise | null>(null);
  const [confirmDeleteSetId, setConfirmDeleteSetId] = useState<string | null>(null);
  const [openMenuId, setOpenMenuId] = useState<string | null>(null);

  const mainRef = useRef<HTMLElement | null>(null);
  const cardRefs = useRef<Map<string, HTMLDivElement>>(new Map());
  const dragMetaRef = useRef<{
    fromIndex: number;
    startY: number;
    startScrollTop: number;
    gap: number;
    cardRects: { id: string; top: number; height: number; mid: number }[];
    lastTargetIndex: number;
  } | null>(null);
  const [dragState, setDragState] = useState<{
    fromIndex: number;
    targetIndex: number;
    offsetY: number;
    shiftAmount: number;
  } | null>(null);

  useEffect(() => {
    if (!dragState) return;
    const preventScroll = (e: TouchEvent) => {
      e.preventDefault();
    };
    window.addEventListener('touchmove', preventScroll, { passive: false });
    return () => window.removeEventListener('touchmove', preventScroll);
  }, [dragState !== null]);

  const handleDragTouchStart = (e: React.TouchEvent, fromIndex: number) => {
    if (!activeWorkout || activeWorkout.exercises.length < 2) return;
    const touch = e.touches[0];
    if (!touch) return;

    const cardRects = activeWorkout.exercises.map((item) => {
      const el = cardRefs.current.get(item.id);
      const rect = el?.getBoundingClientRect();
      return {
        id: item.id,
        top: rect?.top ?? 0,
        height: rect?.height ?? 0,
        mid: rect ? rect.top + rect.height / 2 : 0,
      };
    });

    const gap =
      cardRects.length > 1
        ? Math.max(0, cardRects[1].top - (cardRects[0].top + cardRects[0].height))
        : 20;

    setOpenMenuId(null);
    dragMetaRef.current = {
      fromIndex,
      startY: touch.clientY,
      startScrollTop: mainRef.current?.scrollTop ?? 0,
      gap,
      cardRects,
      lastTargetIndex: fromIndex,
    };

    if (hapticsEnabled && typeof navigator !== 'undefined' && 'vibrate' in navigator) {
      navigator.vibrate(10);
    }

    setDragState({
      fromIndex,
      targetIndex: fromIndex,
      offsetY: 0,
      shiftAmount: cardRects[fromIndex].height + gap,
    });
  };

  const handleDragTouchMove = (e: React.TouchEvent) => {
    const meta = dragMetaRef.current;
    const touch = e.touches[0];
    if (!meta || !touch) return;

    const mainEl = mainRef.current;
    if (mainEl) {
      const mainRect = mainEl.getBoundingClientRect();
      if (touch.clientY < mainRect.top + 72) {
        mainEl.scrollTop -= 8;
      } else if (touch.clientY > mainRect.bottom - 72) {
        mainEl.scrollTop += 8;
      }
    }

    const scrollDelta = (mainEl?.scrollTop ?? 0) - meta.startScrollTop;
    const pointerDelta = touch.clientY - meta.startY;
    const draggedMid = meta.cardRects[meta.fromIndex].mid + pointerDelta;

    let targetIndex = meta.fromIndex;
    for (let i = 0; i < meta.cardRects.length; i++) {
      if (i === meta.fromIndex) continue;
      const sibMid = meta.cardRects[i].mid - scrollDelta;
      if (i < meta.fromIndex && draggedMid < sibMid) {
        targetIndex = Math.min(targetIndex, i);
      } else if (i > meta.fromIndex && draggedMid > sibMid) {
        targetIndex = Math.max(targetIndex, i);
      }
    }

    if (targetIndex !== meta.lastTargetIndex) {
      meta.lastTargetIndex = targetIndex;
      if (hapticsEnabled && typeof navigator !== 'undefined' && 'vibrate' in navigator) {
        navigator.vibrate(8);
      }
    }

    setDragState({
      fromIndex: meta.fromIndex,
      targetIndex,
      offsetY: pointerDelta + scrollDelta,
      shiftAmount: meta.cardRects[meta.fromIndex].height + meta.gap,
    });
  };

  const handleDragTouchEnd = () => {
    const meta = dragMetaRef.current;
    if (meta && dragState && dragState.targetIndex !== meta.fromIndex) {
      moveExerciseInActiveWorkout(meta.fromIndex, dragState.targetIndex);
    }
    dragMetaRef.current = null;
    setDragState(null);
  };

  const handleRequestDeleteSet = (workoutExerciseId: string, setId: string, isCompleted: boolean) => {
    if (isCompleted && confirmDeleteSetId !== setId) {
      setConfirmDeleteSetId(setId);
      window.setTimeout(() => {
        setConfirmDeleteSetId((prev) => (prev === setId ? null : prev));
      }, 2500);
      return;
    }
    setConfirmDeleteSetId(null);
    removeSetFromExercise(workoutExerciseId, setId);
  };

  const exMap = useMemo(() => new Map(exercises.map((e) => [e.id, e])), [exercises]);

  const swapTargetExercise =
    swapTargetId && activeWorkout
      ? exMap.get(activeWorkout.exercises.find((e) => e.id === swapTargetId)?.exerciseID ?? '')
      : undefined;

  if (!activeWorkout) return null;

  const progress = calculateProgress(activeWorkout);
  const elapsedSec = Math.max(
    0,
    Math.floor((now - new Date(activeWorkout.startedAt).getTime()) / 1000)
  );

  return (
    <div className="fixed inset-0 z-40 flex flex-col bg-[var(--bg)] text-[var(--text)]">
      {/* Top Bar */}
      <header className="border-b border-[var(--card-border)] bg-[var(--bg)] px-5 pt-safe-4 pb-3 sm:px-6">
        <div className="mx-auto flex max-w-2xl items-center justify-between gap-2">
          <button
            onClick={() => setIsMinimized(true)}
            className="inline-flex items-center gap-0.5 text-sm font-semibold text-[#ff591f]"
          >
            <ChevronLeft className="h-5 w-5" />
            <span>Home</span>
          </button>

          <span className="text-xs font-extrabold uppercase tracking-wider text-[var(--secondary)]">
            Active Workout
          </span>

          <button
            onClick={() => setShowFinishSheet(true)}
            className="rounded-full bg-[#ff591f] px-4 py-1.5 text-xs font-extrabold text-white shadow-md shadow-[#ff591f]/25"
          >
            Finish
          </button>
        </div>

        {/* Status Strip */}
        <div className="mx-auto mt-3 flex max-w-2xl items-center justify-between text-xs">
          <div className="flex items-center gap-2 tabular-nums">
            <span className="h-2 w-2 rounded-full bg-[#ff591f]" />
            <span className="font-bold">{progress.exercisesRatioText} exercises</span>
            <span className="text-[var(--secondary)]">·</span>
            <span className="font-mono text-[var(--secondary)]">
              {formatDurationClock(elapsedSec)}
            </span>
          </div>

          <div className="flex items-center gap-1.5">
            <button
              onClick={() => startRestTimer(defaultRestSeconds)}
              className={`inline-flex items-center gap-1 rounded-md px-2 py-0.5 text-[11px] font-bold transition ${
                restSecondsRemaining > 0 || restIsPaused
                  ? 'bg-[var(--cool-cyan)]/15 text-[var(--cool-cyan)]'
                  : 'bg-[var(--subtle)] text-[var(--secondary)] hover:text-[var(--text)]'
              }`}
              title="Start rest timer"
            >
              <Hourglass className="h-3 w-3" />
              <span className="tabular-nums">
                {restSecondsRemaining > 0 || restIsPaused
                  ? formatDurationClock(restSecondsRemaining)
                  : `${defaultRestSeconds}s`}
              </span>
            </button>

            <button
              onClick={() => setWeightUnit(weightUnit === 'kg' ? 'lb' : 'kg')}
              className="rounded-md bg-[var(--subtle)] px-2 py-0.5 text-[11px] font-bold uppercase text-[var(--text)]"
            >
              {weightUnit}
            </button>
          </div>
        </div>

        {/* Progress Bar */}
        <div className="mx-auto mt-2.5 h-1 max-w-2xl overflow-hidden rounded-full bg-[var(--subtle)]">
          <div
            className="h-full bg-[#0dd966] transition-all duration-300"
            style={{ width: `${Math.round(progress.fraction * 100)}%` }}
          />
        </div>
      </header>

      {/* Main Content */}
      <main ref={mainRef} className="flex-1 overflow-y-auto px-5 py-5 sm:px-6">
        <div className="mx-auto max-w-2xl">
          <div className="space-y-5 pb-24">
              <input
                type="text"
                value={activeWorkout.name}
                onChange={(e) => renameActiveWorkout(e.target.value)}
                placeholder="Workout Name"
                className="w-full rounded-2xl border border-[var(--card-border)] bg-[var(--card)] px-4 py-3.5 text-lg font-extrabold focus:border-[#ff591f] focus:outline-none"
              />

              <WarmupSection />

              {activeWorkout.exercises.map((wEx, idx) => {
                const def = exMap.get(wEx.exerciseID);
                const kind = def?.kind ?? 'Weight & reps';
                const fields = getExerciseKindFields(kind);
                const cardUnit = wEx.cardUnit ?? weightUnit;
                const lastSets = getLastSessionSets(wEx.exerciseID, workouts);
                const bestLast = lastSets?.find((s) => s.completed) ?? lastSets?.[0];
                const isSingleInput =
                  !fields.hasWeight && !fields.hasReps && !fields.hasDistance && fields.hasDuration;
                const setGridCols = rpeEnabled
                  ? isSingleInput
                    ? 'grid-cols-[28px_52px_1fr_54px_68px]'
                    : 'grid-cols-[28px_52px_1fr_1fr_54px_68px]'
                  : isSingleInput
                    ? 'grid-cols-[28px_60px_1fr_72px]'
                    : 'grid-cols-[28px_60px_1fr_1fr_72px]';
                const weightColLabel =
                  fields.weightMode === 'added'
                    ? `+${cardUnit}`
                    : fields.weightMode === 'assisted'
                      ? `-${cardUnit}`
                      : cardUnit;

                const isDragged = dragState?.fromIndex === idx;
                let siblingShiftY = 0;
                if (dragState && !isDragged) {
                  if (
                    dragState.fromIndex < dragState.targetIndex &&
                    idx > dragState.fromIndex &&
                    idx <= dragState.targetIndex
                  ) {
                    siblingShiftY = -dragState.shiftAmount;
                  } else if (
                    dragState.fromIndex > dragState.targetIndex &&
                    idx >= dragState.targetIndex &&
                    idx < dragState.fromIndex
                  ) {
                    siblingShiftY = dragState.shiftAmount;
                  }
                }

                return (
                  <div
                    key={wEx.id}
                    ref={(el) => {
                      if (el) cardRefs.current.set(wEx.id, el);
                      else cardRefs.current.delete(wEx.id);
                    }}
                    style={{
                      transform: isDragged
                        ? `translateY(${dragState.offsetY}px) scale(1.01)`
                        : siblingShiftY !== 0
                          ? `translateY(${siblingShiftY}px)`
                          : undefined,
                    }}
                    className={`relative rounded-2xl border bg-[var(--card)] p-5 ${
                      isDragged
                        ? 'z-30 border-[#ff591f]/70 shadow-2xl'
                        : dragState
                          ? 'border-[var(--card-border)] transition-transform duration-150 ease-out'
                          : 'border-[var(--card-border)]'
                    }`}
                  >
                    <div className="flex items-start justify-between gap-2">
                      <div className="flex min-w-0 items-start gap-1.5">
                        {activeWorkout.exercises.length > 1 && (
                          <button
                            type="button"
                            onTouchStart={(e) => handleDragTouchStart(e, idx)}
                            onTouchMove={handleDragTouchMove}
                            onTouchEnd={handleDragTouchEnd}
                            onTouchCancel={handleDragTouchEnd}
                            aria-label={`Drag to reorder ${def?.name ?? 'Exercise'}`}
                            className={`-ml-2 mt-0.5 shrink-0 touch-none rounded-lg p-2 transition ${
                              isDragged
                                ? 'bg-[#ff591f]/15 text-[#ff591f]'
                                : 'text-[var(--secondary)] active:bg-[var(--subtle)] active:text-[var(--text)]'
                            }`}
                          >
                            <GripVertical className="h-4 w-4" />
                          </button>
                        )}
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
                          <p className="mt-0.5 text-xs text-[var(--secondary)]">
                            {def?.muscleGroup ?? 'Muscle'} · {def?.equipment ?? 'Equipment'}
                          </p>
                        </div>
                      </div>

                      <div className="relative flex shrink-0 items-center gap-1.5">
                        {fields.hasWeight && (
                          <button
                            onClick={() => toggleExerciseCardUnit(wEx.id)}
                            className="rounded-lg bg-[var(--subtle)] px-2.5 py-1 text-[11px] font-bold uppercase"
                          >
                            {cardUnit}
                          </button>
                        )}
                        <button
                          type="button"
                          onClick={() => setOpenMenuId(openMenuId === wEx.id ? null : wEx.id)}
                          className="rounded-lg p-1.5 text-[var(--secondary)] transition hover:bg-[var(--subtle)] hover:text-[var(--text)]"
                          title="Exercise actions"
                          aria-label={`Actions for ${def?.name ?? 'Exercise'}`}
                        >
                          <MoreHorizontal className="h-4 w-4" />
                        </button>

                        {openMenuId === wEx.id && (
                          <div className="absolute right-0 top-9 z-20 w-40 overflow-hidden rounded-xl border border-[var(--card-border)] bg-[var(--card)] py-1 shadow-xl">
                            <button
                              type="button"
                              onClick={() => {
                                setSwapTargetId(wEx.id);
                                setOpenMenuId(null);
                              }}
                              className="flex w-full items-center gap-2 px-3 py-2 text-left text-xs font-semibold text-[var(--cool-cyan)] hover:bg-[var(--subtle)]"
                            >
                              <ArrowLeftRight className="h-3.5 w-3.5" />
                              <span>Swap Exercise</span>
                            </button>
                            <button
                              type="button"
                              onClick={() => {
                                removeExerciseFromActiveWorkout(wEx.id);
                                setOpenMenuId(null);
                              }}
                              className="flex w-full items-center gap-2 px-3 py-2 text-left text-xs font-semibold text-red-400 hover:bg-red-500/10"
                            >
                              <Trash2 className="h-3.5 w-3.5" />
                              <span>Remove Exercise</span>
                            </button>
                          </div>
                        )}
                      </div>
                    </div>

                    {bestLast && (
                      <div className="mt-3 flex items-center justify-between text-xs">
                        <span className="text-[var(--secondary)]">
                          Last time: {formatSetFull(bestLast, cardUnit, kind)}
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
                    <div
                      className={`mt-4 grid ${setGridCols} items-center gap-2 text-[10px] font-bold uppercase tracking-wider text-[var(--secondary)]`}
                    >
                      <span className="text-center">Set</span>
                      <span>Prev</span>
                      {fields.hasWeight && (
                        <span className="text-center uppercase">{weightColLabel}</span>
                      )}
                      {fields.hasDistance && <span className="text-center">km</span>}
                      {fields.hasReps && <span className="text-center">Reps</span>}
                      {fields.hasDuration && <span className="text-center">Sec</span>}
                      {rpeEnabled && <span className="text-center">RPE</span>}
                      <span />
                    </div>

                    <div className="mt-2 space-y-2">
                      {wEx.sets.map((s, sIdx) => {
                        const prevSet = lastSets?.[sIdx];
                        const displayW = convertToDisplay(s.weight, cardUnit);
                        const workingIndex = wEx.sets
                          .slice(0, sIdx + 1)
                          .filter((item) => !item.isWarmup).length;

                        return (
                          <div
                            key={s.id}
                            className={`grid ${setGridCols} items-center gap-2 rounded-xl px-1 py-1.5 transition ${
                              s.completed ? 'bg-[#0dd966]/15' : ''
                            }`}
                          >
                            <button
                              type="button"
                              onClick={() => toggleSetWarmup(wEx.id, s.id)}
                              title={s.isWarmup ? 'Warm-up set (tap for working set)' : 'Tap to mark as warm-up set'}
                              className={`tabular-nums text-center text-xs font-extrabold rounded-md py-1 transition ${
                                s.isWarmup
                                  ? 'bg-amber-500/20 text-[var(--warmup-amber)]'
                                  : s.completed
                                    ? 'text-[var(--signal-green-text)]'
                                    : 'text-[var(--secondary)] hover:bg-[var(--subtle)]'
                              }`}
                            >
                              {s.isWarmup ? 'W' : workingIndex}
                            </button>

                            <span className="truncate tabular-nums text-xs text-[var(--secondary)]">
                              {formatSetCompact(prevSet, cardUnit, kind)}
                            </span>

                            {fields.hasWeight && (
                              <input
                                type="number"
                                step="0.5"
                                inputMode="decimal"
                                placeholder="0"
                                value={displayW ?? ''}
                                onChange={(e) => {
                                  const val = e.target.value === '' ? null : Number(e.target.value);
                                  updateSet(wEx.id, s.id, {
                                    weight: convertToKg(val, cardUnit),
                                  });
                                }}
                                className="w-full rounded-lg bg-[var(--input)] py-2 text-center tabular-nums text-sm font-bold text-[var(--text)] focus:outline-none focus:ring-1 focus:ring-[#ff591f]"
                              />
                            )}

                            {fields.hasDistance && (
                              <input
                                type="number"
                                step="0.1"
                                inputMode="decimal"
                                placeholder="0"
                                value={s.distance ?? ''}
                                onChange={(e) => {
                                  const val = e.target.value === '' ? null : Number(e.target.value);
                                  updateSet(wEx.id, s.id, { distance: val });
                                }}
                                className="w-full rounded-lg bg-[var(--input)] py-2 text-center tabular-nums text-sm font-bold text-[var(--text)] focus:outline-none focus:ring-1 focus:ring-[#ff591f]"
                              />
                            )}

                            {fields.hasReps && (
                              <input
                                type="number"
                                inputMode="numeric"
                                placeholder="0"
                                value={s.reps ?? ''}
                                onChange={(e) => {
                                  const val = e.target.value === '' ? null : Number(e.target.value);
                                  updateSet(wEx.id, s.id, { reps: val });
                                }}
                                className="w-full rounded-lg bg-[var(--input)] py-2 text-center tabular-nums text-sm font-bold text-[var(--text)] focus:outline-none focus:ring-1 focus:ring-[#ff591f]"
                              />
                            )}

                            {fields.hasDuration && (
                              <input
                                type="number"
                                inputMode="numeric"
                                placeholder="0"
                                value={s.duration ?? ''}
                                onChange={(e) => {
                                  const val = e.target.value === '' ? null : Number(e.target.value);
                                  updateSet(wEx.id, s.id, { duration: val });
                                }}
                                className="w-full rounded-lg bg-[var(--input)] py-2 text-center tabular-nums text-sm font-bold text-[var(--text)] focus:outline-none focus:ring-1 focus:ring-[#ff591f]"
                              />
                            )}

                            {rpeEnabled && (
                              <select
                                aria-label="RPE"
                                value={s.rpe ?? ''}
                                onChange={(e) => {
                                  const val = e.target.value === '' ? null : Number(e.target.value);
                                  updateSet(wEx.id, s.id, { rpe: val });
                                }}
                                className="w-full rounded-lg bg-[var(--input)] py-2 text-center tabular-nums text-sm font-bold text-[var(--text)] focus:outline-none focus:ring-1 focus:ring-[#ff591f]"
                              >
                                <option value="">—</option>
                                {[5, 5.5, 6, 6.5, 7, 7.5, 8, 8.5, 9, 9.5, 10].map((val) => (
                                  <option key={val} value={val}>
                                    {val}
                                  </option>
                                ))}
                              </select>
                            )}

                            <div className="flex items-center justify-end gap-1">
                              <button
                                onClick={() => toggleSetComplete(wEx.id, s.id)}
                                aria-label={s.completed ? 'Mark set incomplete' : 'Mark set complete'}
                                className={`flex h-9 w-9 items-center justify-center rounded-xl border transition ${
                                  s.completed
                                    ? 'border-[#0dd966] bg-[#0dd966] text-black'
                                    : 'border-[var(--card-border)] bg-[var(--input)] text-transparent hover:border-[#0dd966]/50'
                                }`}
                              >
                                <Check className="h-4 w-4 stroke-[3]" />
                              </button>
                              {wEx.sets.length > 1 && (
                                <button
                                  type="button"
                                  onClick={() => handleRequestDeleteSet(wEx.id, s.id, s.completed)}
                                  title={
                                    confirmDeleteSetId === s.id
                                      ? 'Tap again to remove completed set'
                                      : 'Remove set'
                                  }
                                  aria-label={
                                    confirmDeleteSetId === s.id
                                      ? 'Confirm remove set'
                                      : 'Remove set'
                                  }
                                  className={`flex h-9 w-7 items-center justify-center rounded-xl transition ${
                                    confirmDeleteSetId === s.id
                                      ? 'bg-red-500 text-white'
                                      : 'text-[var(--secondary)] hover:bg-red-500/10 hover:text-red-400'
                                  }`}
                                >
                                  <Trash2 className="h-3.5 w-3.5" />
                                </button>
                              )}
                            </div>
                          </div>
                        );
                      })}
                    </div>

                    <button
                      onClick={() => addSetToExercise(wEx.id)}
                      className="mt-4 flex w-full items-center justify-center gap-1 rounded-xl bg-[var(--subtle)] py-2.5 text-xs font-bold text-[var(--text)] hover:bg-[var(--pill)]"
                    >
                      <Plus className="h-3.5 w-3.5" /> Add set
                    </button>
                  </div>
                );
              })}

              <button
                onClick={() => setShowAddPicker(true)}
                className="flex w-full items-center justify-center gap-1.5 rounded-2xl bg-[#ff591f]/15 py-3 text-sm font-bold text-[#ff591f] transition hover:bg-[#ff591f]/25"
              >
                <Plus className="h-4 w-4" />
                <span>Add exercise</span>
              </button>
          </div>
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
        <div className="border-t border-[var(--cool-cyan)]/30 bg-[var(--card)] px-4 py-2.5">
          <div className="mx-auto flex max-w-2xl items-center justify-between">
            <div className="flex items-center gap-2 text-[var(--cool-cyan)]">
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
                className="rounded-full bg-[var(--cool-cyan)]/15 px-3.5 py-1.5 text-xs font-bold text-[var(--cool-cyan)]"
              >
                Skip
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Add Exercise Picker Modal */}
      {showAddPicker && (
        <div className="fixed inset-0 z-50 overflow-y-auto bg-[var(--bg)] p-4 pt-safe-4 pb-safe-4">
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

      {/* Swap Exercise Picker Modal */}
      {swapTargetId && (
        <div className="fixed inset-0 z-50 overflow-y-auto bg-[var(--bg)] p-4 pt-safe-4 pb-safe-4">
          <div className="mx-auto max-w-2xl">
            <ExerciseLibraryView
              selectionMode
              title="Swap Exercise"
              initialMuscleFilter={swapTargetExercise?.muscleGroup}
              onSelect={(ex) => {
                swapExerciseInActiveWorkout(swapTargetId, ex);
                setSwapTargetId(null);
              }}
              onClose={() => setSwapTargetId(null)}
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
