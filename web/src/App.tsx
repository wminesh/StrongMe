import React, { useEffect, useState } from 'react';
import { Dumbbell, History, List, User, ChevronUp } from 'lucide-react';
import { WorkoutProvider, useWorkoutStore } from './store/WorkoutContext';
import { unlockAudioContext } from './utils/audioCues';
import { TrainHomeView } from './components/TrainHomeView';
import { HistoryView } from './components/HistoryView';
import { ExerciseLibraryView } from './components/ExerciseLibraryView';
import { ProfileView } from './components/ProfileView';
import { ActiveWorkoutView } from './components/ActiveWorkoutView';
import { WorkoutSummaryModal } from './components/WorkoutSummaryModal';
import { calculateProgress, formatDurationClock } from './utils/workoutLogic';

type Tab = 'workout' | 'history' | 'exercises' | 'profile';

const AppShell: React.FC = () => {
  const [tab, setTab] = useState<Tab>('workout');
  const { activeWorkout, isMinimized, setIsMinimized, now, audioCuesEnabled } = useWorkoutStore();

  useEffect(() => {
    if (!audioCuesEnabled) return;
    const handleGesture = () => unlockAudioContext();
    window.addEventListener('touchstart', handleGesture, { capture: true, passive: true });
    window.addEventListener('click', handleGesture, { capture: true, passive: true });
    return () => {
      window.removeEventListener('touchstart', handleGesture, { capture: true });
      window.removeEventListener('click', handleGesture, { capture: true });
    };
  }, [audioCuesEnabled]);

  const progress = activeWorkout ? calculateProgress(activeWorkout) : null;
  const elapsedSec = activeWorkout
    ? Math.max(0, Math.floor((now - new Date(activeWorkout.startedAt).getTime()) / 1000))
    : 0;

  return (
    <div className="min-h-screen bg-[var(--bg)] text-[var(--text)] pb-[calc(env(safe-area-inset-bottom,0px)+7.5rem)]">
      <div className="mx-auto max-w-2xl px-5 pt-safe-5 sm:px-6">
        {tab === 'workout' && <TrainHomeView onOpenHistory={() => setTab('history')} />}
        {tab === 'history' && <HistoryView />}
        {tab === 'exercises' && <ExerciseLibraryView />}
        {tab === 'profile' && <ProfileView />}
      </div>

      {/* Minimized Active Workout Mini-Bar */}
      {activeWorkout && isMinimized && progress && (
        <div className="fixed inset-x-0 bottom-[calc(env(safe-area-inset-bottom,0px)+5.25rem)] z-30 px-5 sm:px-6">
          <button
            onClick={() => setIsMinimized(false)}
            className="mx-auto flex w-full max-w-2xl items-center justify-between rounded-2xl border border-[#ff591f]/40 bg-[var(--card)] px-4 py-3.5 shadow-xl"
          >
            <div className="flex items-center gap-3 min-w-0">
              <span className="h-2.5 w-2.5 shrink-0 animate-pulse rounded-full bg-[#ff591f]" />
              <div className="truncate text-left">
                <div className="truncate text-sm font-extrabold">
                  {activeWorkout.name || 'Active Workout'}
                </div>
                <div className="tabular-nums text-xs text-[var(--secondary)]">
                  {progress.completedSets}/{progress.totalSets} sets ·{' '}
                  {formatDurationClock(elapsedSec)}
                </div>
              </div>
            </div>
            <div className="inline-flex items-center gap-1 rounded-full bg-[#ff591f] px-3 py-1.5 text-xs font-bold text-white">
              <span>Resume</span>
              <ChevronUp className="h-3.5 w-3.5" />
            </div>
          </button>
        </div>
      )}

      {/* Bottom Tab Bar */}
      <nav className="fixed inset-x-0 bottom-[max(0.875rem,env(safe-area-inset-bottom,0px))] z-20 px-5 sm:px-6">
        <div className="mx-auto grid max-w-md grid-cols-4 rounded-full border border-[var(--card-border)] bg-[var(--card)]/95 p-1.5 shadow-2xl backdrop-blur-md">
          {(
            [
              { id: 'workout', label: 'Workout', Icon: Dumbbell },
              { id: 'history', label: 'History', Icon: History },
              { id: 'exercises', label: 'Exercises', Icon: List },
              { id: 'profile', label: 'Profile', Icon: User },
            ] as const
          ).map(({ id, label, Icon }) => {
            const active = tab === id;
            return (
              <button
                key={id}
                onClick={() => setTab(id)}
                className={`flex flex-col items-center justify-center gap-1 rounded-full py-2 transition ${
                  active ? 'bg-[var(--subtle)] text-[var(--cool-cyan)]' : 'text-[var(--secondary)]'
                }`}
              >
                <Icon className="h-5 w-5" />
                <span className="text-[10px] font-semibold">{label}</span>
              </button>
            );
          })}
        </div>
      </nav>

      {/* Full-screen Active Workout */}
      {activeWorkout && !isMinimized && <ActiveWorkoutView />}

      {/* Celebration Summary */}
      <WorkoutSummaryModal />
    </div>
  );
};

export function App() {
  return (
    <WorkoutProvider>
      <AppShell />
    </WorkoutProvider>
  );
}

export default App;
