import React, { useMemo, useState } from 'react';
import { Sparkles, AlertTriangle, Play, Check } from 'lucide-react';
import { MALE_BACK_PATHS, MALE_FRONT_PATHS } from '../data/bodyPaths';
import {
  ALL_MUSCLE_REGIONS,
  type EquipmentFilter,
  type MuscleRegion,
  type ReadinessLevel,
  type WorkoutSplitShortcut,
} from '../types/models';
import {
  RECOVERY_COLORS,
  analyzeSystemicFatigue,
  calculateRegionRecovery,
  generateRecommendedWorkout,
  isStructuralSlug,
  slugToMuscleRegion,
  splitRegions,
} from '../utils/bodyMapLogic';
import { useWorkoutStore } from '../store/WorkoutContext';

type Perspective = 'Dual View' | 'Anterior' | 'Posterior';

const VIEW_BOXES: Record<Perspective, string> = {
  'Dual View': '0 95 1445 1280',
  Anterior: '0 95 727 1280',
  Posterior: '718 95 727 1280',
};

const READINESS_LEVELS: { level: ReadinessLevel; desc: string }[] = [
  { level: 'Wrecked', desc: 'Minimal volume' },
  { level: 'Tired', desc: 'Reduced volume' },
  { level: 'Okay', desc: 'Standard volume' },
  { level: 'Great', desc: 'Peak intensity' },
];

const SPLITS: WorkoutSplitShortcut[] = ['Push', 'Pull', 'Legs', 'Upper', 'Lower', 'Full body'];
const EQUIPMENT: EquipmentFilter[] = ['All', 'Barbell', 'Dumbbell', 'Cable', 'Machine', 'Bodyweight'];

export const BodyMapView: React.FC<{ onStarted?: () => void }> = ({ onStarted }) => {
  const { workouts, exercises, startWorkoutWithExercises } = useWorkoutStore();
  const [perspective, setPerspective] = useState<Perspective>('Dual View');
  const [selectedRegions, setSelectedRegions] = useState<MuscleRegion[]>([]);
  const [inspectedRegion, setInspectedRegion] = useState<MuscleRegion | null>(null);
  const [readiness, setReadiness] = useState<ReadinessLevel>('Okay');
  const [equipment, setEquipment] = useState<EquipmentFilter>('All');
  const [duration, setDuration] = useState<number>(45);

  const recovery = useMemo(
    () => calculateRegionRecovery(workouts, exercises),
    [workouts, exercises]
  );

  const fatigue = useMemo(() => analyzeSystemicFatigue(workouts), [workouts]);

  const pathGroups = useMemo(() => {
    if (perspective === 'Anterior') return MALE_FRONT_PATHS;
    if (perspective === 'Posterior') return MALE_BACK_PATHS;
    return [...MALE_FRONT_PATHS, ...MALE_BACK_PATHS];
  }, [perspective]);

  const toggleRegion = (region: MuscleRegion) => {
    setInspectedRegion(region);
    setSelectedRegions((prev) =>
      prev.includes(region) ? prev.filter((r) => r !== region) : [...prev, region]
    );
  };

  const applySplit = (split: WorkoutSplitShortcut) => {
    setSelectedRegions(splitRegions(split));
  };

  const handleGenerate = () => {
    const plan = generateRecommendedWorkout({
      targetRegions: selectedRegions,
      readiness,
      equipmentFilter: equipment,
      exercises,
      durationMinutes: duration,
    });
    startWorkoutWithExercises(plan.title, plan.exercises);
    onStarted?.();
  };

  const inspectedInfo = inspectedRegion ? recovery[inspectedRegion] : null;

  return (
    <div className="space-y-4">
      {fatigue.isHighFatigue && fatigue.alertMessage && (
        <div className="flex items-start gap-3 rounded-xl border border-amber-500/40 bg-amber-500/10 p-3 text-sm text-amber-300">
          <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0 text-amber-400" />
          <span>{fatigue.alertMessage}</span>
        </div>
      )}

      {/* Perspective & Legend */}
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="inline-flex rounded-xl bg-[var(--subtle)] p-1">
          {(['Dual View', 'Anterior', 'Posterior'] as Perspective[]).map((p) => (
            <button
              key={p}
              onClick={() => setPerspective(p)}
              className={`rounded-lg px-3 py-1.5 text-xs font-semibold transition ${
                perspective === p
                  ? 'bg-[var(--card)] text-[var(--text)] shadow-sm'
                  : 'text-[var(--secondary)] hover:text-[var(--text)]'
              }`}
            >
              {p}
            </button>
          ))}
        </div>

        <div className="flex flex-wrap items-center gap-3 text-[11px] text-[var(--secondary)]">
          {(['Ready', 'Almost Ready', 'Recovering', 'Neglected'] as const).map((st) => (
            <span key={st} className="inline-flex items-center gap-1.5">
              <span
                className="h-2.5 w-2.5 rounded-full"
                style={{ backgroundColor: RECOVERY_COLORS[st] }}
              />
              {st}
            </span>
          ))}
        </div>
      </div>

      {/* SVG Anatomical Map */}
      <div className="relative flex flex-col items-center rounded-2xl border border-[var(--card-border)] bg-[var(--card)] p-4">
        <svg
          viewBox={VIEW_BOXES[perspective]}
          className="h-[320px] w-full max-w-[440px] select-none"
        >
          {pathGroups.map((group, gIdx) => {
            const structural = isStructuralSlug(group.slug);
            const region = slugToMuscleRegion(group.slug);
            const isSelected = region ? selectedRegions.includes(region) : false;
            const rec = region ? recovery[region] : null;
            const fill = structural
              ? 'rgba(130, 138, 148, 0.25)'
              : rec
                ? RECOVERY_COLORS[rec.state]
                : 'rgba(150, 150, 150, 0.35)';

            const allPaths = [...group.common, ...group.left, ...group.right];
            return (
              <g
                key={`${group.slug}-${gIdx}`}
                onClick={() => region && toggleRegion(region)}
                className={region ? 'cursor-pointer transition-opacity hover:opacity-90' : ''}
              >
                {allPaths.map((d, pIdx) => (
                  <path
                    key={pIdx}
                    d={d}
                    fill={fill}
                    fillOpacity={structural ? 0.5 : isSelected ? 0.95 : 0.62}
                    stroke={isSelected ? '#ffffff' : 'rgba(18,20,23,0.6)'}
                    strokeWidth={isSelected ? 4 : 1.5}
                  />
                ))}
              </g>
            );
          })}
        </svg>

        {inspectedInfo && (
          <div className="mt-2 flex w-full items-center justify-between rounded-xl border border-[var(--card-border)] bg-[var(--subtle)] px-3.5 py-2 text-xs">
            <div>
              <span className="font-semibold text-[var(--text)]">{inspectedInfo.region}</span>
              <span className="ml-2 text-[var(--secondary)]">
                {inspectedInfo.state} · {inspectedInfo.readinessPercent}% ready
              </span>
            </div>
            <span className="tabular-nums text-[var(--secondary)]">
              {inspectedInfo.hoursSinceLastTrained !== null
                ? inspectedInfo.hoursSinceLastTrained < 24
                  ? `${Math.round(inspectedInfo.hoursSinceLastTrained)}h ago`
                  : `${Math.round(inspectedInfo.hoursSinceLastTrained / 24)}d ago`
                : 'Not logged'}
            </span>
          </div>
        )}
      </div>

      {/* Quick Split Shortcuts */}
      <div>
        <div className="mb-1.5 flex items-center justify-between">
          <span className="text-xs font-semibold uppercase tracking-wider text-[var(--secondary)]">
            Target Muscles ({selectedRegions.length || 'Auto'})
          </span>
          {selectedRegions.length > 0 && (
            <button
              onClick={() => setSelectedRegions([])}
              className="text-xs font-medium text-[#ff591f]"
            >
              Clear
            </button>
          )}
        </div>
        <div className="flex flex-wrap gap-1.5">
          {SPLITS.map((sp) => (
            <button
              key={sp}
              onClick={() => applySplit(sp)}
              className="rounded-full border border-[var(--card-border)] bg-[var(--card)] px-3 py-1 text-xs font-medium hover:border-[#ff591f]"
            >
              {sp}
            </button>
          ))}
        </div>
        <div className="mt-2 flex flex-wrap gap-1.5">
          {ALL_MUSCLE_REGIONS.map((r) => {
            const active = selectedRegions.includes(r);
            return (
              <button
                key={r}
                onClick={() => toggleRegion(r)}
                className={`inline-flex items-center gap-1 rounded-lg px-2.5 py-1 text-[11px] font-medium transition ${
                  active
                    ? 'bg-[#ff591f] text-white'
                    : 'bg-[var(--subtle)] text-[var(--secondary)] hover:text-[var(--text)]'
                }`}
              >
                {active && <Check className="h-3 w-3" />}
                {r}
              </button>
            );
          })}
        </div>
      </div>

      {/* Readiness & Equipment */}
      <div className="grid grid-cols-2 gap-3">
        <div>
          <label className="mb-1 block text-xs font-semibold uppercase tracking-wider text-[var(--secondary)]">
            Readiness
          </label>
          <select
            value={readiness}
            onChange={(e) => setReadiness(e.target.value as ReadinessLevel)}
            className="w-full rounded-xl border border-[var(--card-border)] bg-[var(--card)] px-3 py-2 text-sm text-[var(--text)]"
          >
            {READINESS_LEVELS.map((r) => (
              <option key={r.level} value={r.level}>
                {r.level} ({r.desc})
              </option>
            ))}
          </select>
        </div>

        <div>
          <label className="mb-1 block text-xs font-semibold uppercase tracking-wider text-[var(--secondary)]">
            Equipment
          </label>
          <select
            value={equipment}
            onChange={(e) => setEquipment(e.target.value as EquipmentFilter)}
            className="w-full rounded-xl border border-[var(--card-border)] bg-[var(--card)] px-3 py-2 text-sm text-[var(--text)]"
          >
            {EQUIPMENT.map((eq) => (
              <option key={eq} value={eq}>
                {eq}
              </option>
            ))}
          </select>
        </div>
      </div>

      {/* Duration slider */}
      <div>
        <div className="mb-1 flex justify-between text-xs">
          <span className="font-semibold uppercase tracking-wider text-[var(--secondary)]">
            Target Duration
          </span>
          <span className="tabular-nums font-bold text-[var(--text)]">{duration} min</span>
        </div>
        <input
          type="range"
          min={20}
          max={75}
          step={5}
          value={duration}
          onChange={(e) => setDuration(Number(e.target.value))}
          className="w-full accent-[#ff591f]"
        />
      </div>

      <button
        onClick={handleGenerate}
        className="flex w-full items-center justify-center gap-2 rounded-2xl bg-[#ff591f] py-3.5 text-sm font-bold text-white shadow-lg shadow-[#ff591f]/20 transition hover:brightness-110 active:scale-[0.99]"
      >
        <Sparkles className="h-4 w-4" />
        <span>Generate & Start Workout</span>
        <Play className="h-3.5 w-3.5 fill-current" />
      </button>
    </div>
  );
};
