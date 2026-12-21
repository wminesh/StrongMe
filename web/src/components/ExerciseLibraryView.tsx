import React, { useEffect, useMemo, useState } from 'react';
import { Search, Plus, Info, Check, X, Star, Archive, Dumbbell } from 'lucide-react';
import type { Exercise, ExerciseKind } from '../types/models';
import { useWorkoutStore } from '../store/WorkoutContext';
import { formatSetFull, getLastSessionSets } from '../utils/workoutLogic';
import { matchesExerciseQuery } from '../utils/exerciseSearch';
import { ExerciseDetailModal } from './ExerciseDetailModal';

const EXERCISE_KINDS: ExerciseKind[] = [
  'Weight & reps',
  'Bodyweight',
  'Assisted bodyweight',
  'Duration',
  'Distance & duration',
  'Weight & duration',
];

export const ExerciseLibraryView: React.FC<{
  selectionMode?: boolean;
  initialMuscleFilter?: string;
  title?: string;
  onSelect?: (ex: Exercise) => void;
  onClose?: () => void;
}> = ({ selectionMode = false, initialMuscleFilter, title, onSelect, onClose }) => {
  const {
    exercises,
    workouts,
    weightUnit,
    favoriteExerciseIDs,
    toggleFavoriteExercise,
    addCustomExercise,
  } = useWorkoutStore();
  const [search, setSearch] = useState('');
  const [muscleFilter, setMuscleFilter] = useState(initialMuscleFilter ?? 'All');
  const [equipmentFilter, setEquipmentFilter] = useState('All');

  useEffect(() => {
    setMuscleFilter(initialMuscleFilter ?? 'All');
  }, [initialMuscleFilter]);
  const [starredOnly, setStarredOnly] = useState(false);
  const [showArchived, setShowArchived] = useState(false);
  const [detailEx, setDetailEx] = useState<Exercise | null>(null);
  const [showNewModal, setShowNewModal] = useState(false);

  // New custom exercise form
  const [newName, setNewName] = useState('');
  const [newMuscle, setNewMuscle] = useState('Chest');
  const [newEquip, setNewEquip] = useState('Barbell');
  const [newKind, setNewKind] = useState<ExerciseKind>('Weight & reps');

  const muscles = useMemo(() => {
    const s = new Set(exercises.map((e) => e.muscleGroup));
    return ['All', ...Array.from(s).sort()];
  }, [exercises]);

  const equipments = useMemo(() => {
    const s = new Set(exercises.map((e) => e.equipment));
    return ['All', ...Array.from(s).sort()];
  }, [exercises]);

  const favSet = useMemo(() => new Set(favoriteExerciseIDs), [favoriteExerciseIDs]);
  const archivedCount = useMemo(
    () => exercises.filter((e) => e.archived).length,
    [exercises]
  );

  const grouped = useMemo(() => {
    const filtered = exercises
      .filter((e) => (!selectionMode && showArchived ? !!e.archived : !e.archived))
      .filter((e) => !starredOnly || favSet.has(e.id))
      .filter((e) => muscleFilter === 'All' || e.muscleGroup === muscleFilter)
      .filter((e) => equipmentFilter === 'All' || e.equipment === equipmentFilter)
      .filter((e) => matchesExerciseQuery(e, search))
      .sort((a, b) => a.name.localeCompare(b.name));

    const map = new Map<string, Exercise[]>();
    for (const ex of filtered) {
      const letter = (ex.name[0] || '#').toUpperCase();
      const arr = map.get(letter) ?? [];
      arr.push(ex);
      map.set(letter, arr);
    }
    return Array.from(map.entries());
  }, [exercises, search, muscleFilter, equipmentFilter, starredOnly, showArchived, selectionMode, favSet]);

  const handleCreateCustom = (e: React.FormEvent) => {
    e.preventDefault();
    if (!newName.trim()) return;
    const created = addCustomExercise({
      name: newName.trim(),
      muscleGroup: newMuscle,
      equipment: newEquip,
      kind: newKind,
    });
    setNewName('');
    setShowNewModal(false);
    if (selectionMode && onSelect) {
      onSelect(created);
    }
  };

  return (
    <div className="space-y-5">
      {/* Header */}
      <div className="flex items-center justify-between">
        <h1 className="text-3xl font-extrabold tracking-tight">
          {title ?? (selectionMode ? 'Add Exercise' : 'Exercises')}
        </h1>
        <div className="flex items-center gap-2">
          <button
            onClick={() => setShowNewModal(true)}
            className="inline-flex items-center gap-1 rounded-full bg-[var(--card)] border border-[var(--card-border)] px-3 py-1.5 text-xs font-semibold hover:border-[#ff591f]"
          >
            <Plus className="h-4 w-4 text-[#ff591f]" />
            <span>New</span>
          </button>
          {selectionMode && onClose && (
            <button
              onClick={onClose}
              className="rounded-full bg-[var(--subtle)] p-2 text-[var(--secondary)] hover:text-[var(--text)]"
            >
              <X className="h-4 w-4" />
            </button>
          )}
        </div>
      </div>

      {/* Search */}
      <div className="relative">
        <Search className="pointer-events-none absolute left-4 top-1/2 h-4 w-4 -translate-y-1/2 text-[var(--secondary)]" />
        <input
          type="text"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          placeholder="Search exercises, muscles, equipment..."
          className="w-full rounded-2xl border border-[var(--card-border)] bg-[var(--card)] py-3 pl-11 pr-4 text-sm text-[var(--text)] placeholder:text-[var(--secondary)] focus:border-[#ff591f] focus:outline-none"
        />
      </div>

      {/* Filters */}
      <div className="flex gap-2.5 overflow-x-auto pb-1">
        <select
          value={muscleFilter}
          onChange={(e) => setMuscleFilter(e.target.value)}
          className="rounded-full border border-[var(--card-border)] bg-[var(--card)] px-4 py-2 text-xs font-semibold text-[var(--text)]"
        >
          {muscles.map((m) => (
            <option key={m} value={m}>
              {m === 'All' ? 'All Muscles' : m}
            </option>
          ))}
        </select>

        <select
          value={equipmentFilter}
          onChange={(e) => setEquipmentFilter(e.target.value)}
          className="rounded-full border border-[var(--card-border)] bg-[var(--card)] px-4 py-2 text-xs font-semibold text-[var(--text)]"
        >
          {equipments.map((eq) => (
            <option key={eq} value={eq}>
              {eq === 'All' ? 'All Equipment' : eq}
            </option>
          ))}
        </select>

        <button
          type="button"
          onClick={() => setStarredOnly((v) => !v)}
          className={`inline-flex shrink-0 items-center gap-1.5 rounded-full border px-4 py-2 text-xs font-semibold transition ${
            starredOnly
              ? 'border-[var(--record-gold-text)] bg-[#ffcc1a]/15 text-[var(--record-gold-text)]'
              : 'border-[var(--card-border)] bg-[var(--card)] text-[var(--secondary)]'
          }`}
        >
          <Star className={`h-3.5 w-3.5 ${starredOnly ? 'fill-[#ffcc1a]' : ''}`} />
          <span>Starred</span>
        </button>

        {!selectionMode && (archivedCount > 0 || showArchived) && (
          <button
            type="button"
            onClick={() => setShowArchived((v) => !v)}
            className={`inline-flex shrink-0 items-center gap-1.5 rounded-full border px-4 py-2 text-xs font-semibold transition ${
              showArchived
                ? 'border-[#ff591f] bg-[#ff591f]/15 text-[#ff591f]'
                : 'border-[var(--card-border)] bg-[var(--card)] text-[var(--secondary)]'
            }`}
          >
            <Archive className="h-3.5 w-3.5" />
            <span>Archived ({archivedCount})</span>
          </button>
        )}
      </div>

      {/* Grouped List */}
      {grouped.length === 0 ? (
        <div className="rounded-2xl border border-[var(--card-border)] bg-[var(--card)] p-8 text-center text-sm text-[var(--secondary)]">
          No matching exercises found.
        </div>
      ) : (
        <div className="space-y-6">
          {grouped.map(([letter, items]) => (
            <div key={letter}>
              <div className="mb-2 px-1 text-xs font-bold uppercase tracking-wider text-[var(--secondary)]">
                {letter}
              </div>
              <div className="divide-y divide-[var(--card-border)] rounded-2xl border border-[var(--card-border)] bg-[var(--card)]">
                {items.map((ex) => {
                  const lastSets = getLastSessionSets(ex.id, workouts);
                  const bestLast = lastSets?.find((s) => s.completed) ?? lastSets?.[0];
                  return (
                    <div
                      key={ex.id}
                      onClick={() => {
                        if (selectionMode && onSelect) onSelect(ex);
                        else setDetailEx(ex);
                      }}
                      className="flex cursor-pointer items-center justify-between gap-3 px-5 py-3.5 transition hover:bg-[var(--subtle)]/50"
                    >
                      <div className="flex min-w-0 items-center gap-3">
                        {ex.imageAsset ? (
                          <div className="h-11 w-11 shrink-0 overflow-hidden rounded-xl border border-[var(--card-border)] bg-white p-0.5">
                            <img
                              src={ex.imageAsset}
                              alt=""
                              className="h-full w-full object-contain"
                              loading="lazy"
                              onError={(e) => {
                                e.currentTarget.style.display = 'none';
                              }}
                            />
                          </div>
                        ) : (
                          <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl border border-[var(--card-border)] bg-[var(--subtle)] text-[var(--secondary)]">
                            <Dumbbell className="h-4 w-4" />
                          </div>
                        )}
                        <div className="min-w-0">
                          <div className="truncate font-semibold text-[var(--text)]">{ex.name}</div>
                          <div className="mt-0.5 text-xs text-[var(--secondary)]">
                            {ex.muscleGroup} · {ex.equipment}
                            {ex.isCustom && (
                              <span className="ml-2 rounded bg-[#ff591f]/15 px-1.5 py-0.5 text-[10px] font-semibold text-[#ff591f]">
                                Custom
                              </span>
                            )}
                          </div>
                          {bestLast && (
                            <div className="mt-1 tabular-nums text-xs font-medium text-[var(--cool-cyan)]">
                              Last: {formatSetFull(bestLast, weightUnit, ex.kind)}
                            </div>
                          )}
                        </div>
                      </div>

                      <div className="flex shrink-0 items-center gap-1.5">
                        <button
                          type="button"
                          onClick={(e) => {
                            e.stopPropagation();
                            toggleFavoriteExercise(ex.id);
                          }}
                          className={`rounded-full p-1.5 transition ${
                            favSet.has(ex.id)
                              ? 'text-[var(--record-gold-text)]'
                              : 'text-[var(--secondary)] hover:text-[var(--record-gold-text)]'
                          }`}
                          title={favSet.has(ex.id) ? 'Remove from Starred' : 'Star machine/exercise'}
                        >
                          <Star
                            className={`h-4 w-4 ${favSet.has(ex.id) ? 'fill-[#ffcc1a]' : ''}`}
                          />
                        </button>
                        <button
                          onClick={(e) => {
                            e.stopPropagation();
                            setDetailEx(ex);
                          }}
                          className="rounded-full p-1.5 text-[#ff591f] hover:bg-[#ff591f]/10"
                          title="Exercise Info"
                        >
                          <Info className="h-4 w-4" />
                        </button>
                        {selectionMode && (
                          <span className="rounded-full bg-[#ff591f]/15 p-1.5 text-[#ff591f]">
                            <Check className="h-4 w-4" />
                          </span>
                        )}
                      </div>
                    </div>
                  );
                })}
              </div>
            </div>
          ))}
        </div>
      )}

      {detailEx && (
        <ExerciseDetailModal exercise={detailEx} onClose={() => setDetailEx(null)} />
      )}

      {showNewModal && (
        <div className="fixed inset-0 z-50 flex items-end justify-center bg-black/70 p-0 pt-[env(safe-area-inset-top,0px)] sm:items-center sm:p-4">
          <form
            onSubmit={handleCreateCustom}
            className="w-full max-w-md rounded-t-3xl border border-[var(--card-border)] bg-[var(--card)] p-5 sm:rounded-3xl"
          >
            <div className="mb-4 flex items-center justify-between">
              <h2 className="text-lg font-bold">New Custom Exercise</h2>
              <button
                type="button"
                onClick={() => setShowNewModal(false)}
                className="rounded-full bg-[var(--subtle)] p-1.5 text-[var(--secondary)]"
              >
                <X className="h-4 w-4" />
              </button>
            </div>

            <div className="space-y-3">
              <div>
                <label className="mb-1 block text-xs font-semibold text-[var(--secondary)]">
                  Exercise Name
                </label>
                <input
                  required
                  value={newName}
                  onChange={(e) => setNewName(e.target.value)}
                  placeholder="e.g. Cable Lateral Raise"
                  className="w-full rounded-xl border border-[var(--card-border)] bg-[var(--input)] px-3 py-2.5 text-sm"
                />
              </div>

              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-[var(--secondary)]">
                    Muscle Group
                  </label>
                  <select
                    value={newMuscle}
                    onChange={(e) => setNewMuscle(e.target.value)}
                    className="w-full rounded-xl border border-[var(--card-border)] bg-[var(--input)] px-3 py-2.5 text-sm"
                  >
                    {[
                      'Chest',
                      'Back',
                      'Shoulders',
                      'Biceps',
                      'Triceps',
                      'Forearms',
                      'Abs',
                      'Quads',
                      'Hamstrings',
                      'Glutes',
                      'Calves',
                      'Full Body',
                      'Cardio',
                      'Other',
                    ].map((m) => (
                      <option key={m} value={m}>
                        {m}
                      </option>
                    ))}
                  </select>
                </div>

                <div>
                  <label className="mb-1 block text-xs font-semibold text-[var(--secondary)]">
                    Equipment
                  </label>
                  <select
                    value={newEquip}
                    onChange={(e) => setNewEquip(e.target.value)}
                    className="w-full rounded-xl border border-[var(--card-border)] bg-[var(--input)] px-3 py-2.5 text-sm"
                  >
                    {[
                      'Barbell',
                      'Dumbbell',
                      'Cable',
                      'Machine',
                      'Bodyweight',
                      'Kettlebell',
                      'Other',
                    ].map((eq) => (
                      <option key={eq} value={eq}>
                        {eq}
                      </option>
                    ))}
                  </select>
                </div>
              </div>

              <div>
                <label className="mb-1 block text-xs font-semibold text-[var(--secondary)]">
                  Tracking Type
                </label>
                <select
                  value={newKind}
                  onChange={(e) => setNewKind(e.target.value as ExerciseKind)}
                  className="w-full rounded-xl border border-[var(--card-border)] bg-[var(--input)] px-3 py-2.5 text-sm"
                >
                  {EXERCISE_KINDS.map((k) => (
                    <option key={k} value={k}>
                      {k}
                    </option>
                  ))}
                </select>
              </div>
            </div>

            <button
              type="submit"
              className="mt-5 w-full rounded-2xl bg-[#ff591f] py-3 text-sm font-bold text-white"
            >
              Create Exercise
            </button>
          </form>
        </div>
      )}
    </div>
  );
};
