import React, { useRef, useState } from 'react';
import {
  Download,
  Upload,
  Cloud,
  RefreshCw,
  LogOut,
  Check,
  Copy,
  Minus,
  Plus,
  ChevronDown,
  ChevronUp,
} from 'lucide-react';
import { useWorkoutStore } from '../store/WorkoutContext';
import type { AppThemeMode, AudioCueStyle, WeightUnit } from '../types/models';
import { exportWorkoutsCSV } from '../utils/workoutLogic';
import { type AudioCueType, playAudioCue } from '../utils/audioCues';
import {
  SUPABASE_SCHEMA_SQL,
  getSupabaseClient,
  getSupabaseConfig,
  saveSupabaseConfig,
} from '../lib/supabase';

export const ProfileView: React.FC = () => {
  const {
    workouts,
    exercises,
    templates,
    weightUnit,
    rpeEnabled,
    defaultRestSeconds,
    audioCuesEnabled,
    audioCueVolume,
    audioCueStyle,
    restCountdownPips,
    hapticsEnabled,
    themeMode,
    user,
    syncStatus,
    syncError,
    lastSyncedAt,
    setWeightUnit,
    setRpeEnabled,
    setDefaultRestSeconds,
    setAudioCuesEnabled,
    setAudioCueVolume,
    setAudioCueStyle,
    setRestCountdownPips,
    setHapticsEnabled,
    setThemeMode,
    syncNow,
    refreshAuth,
    importSnapshotJSON,
  } = useWorkoutStore();

  const existingCfg = getSupabaseConfig();
  const [sbUrl, setSbUrl] = useState(existingCfg?.url ?? '');
  const [sbKey, setSbKey] = useState(existingCfg?.anonKey ?? '');
  const [showSetup, setShowSetup] = useState(!existingCfg);
  const [copiedSql, setCopiedSql] = useState(false);

  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [authMode, setAuthMode] = useState<'signin' | 'signup'>('signin');
  const [authMsg, setAuthMsg] = useState<string | null>(null);
  const [authLoading, setAuthLoading] = useState(false);
  const fileRef = useRef<HTMLInputElement>(null);

  const totalSetsLogged = workouts.reduce(
    (acc, w) =>
      acc + w.exercises.reduce((a, ex) => a + ex.sets.filter((s) => s.completed).length, 0),
    0
  );

  const handleExportCSV = () => {
    const csv = exportWorkoutsCSV(workouts, exercises);
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `strongme-workouts-${new Date().toISOString().slice(0, 10)}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  };

  const handleExportJSON = () => {
    const payload = { workouts, templates, exercises, weightUnit };
    const blob = new Blob([JSON.stringify(payload, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `strongme-backup-${new Date().toISOString().slice(0, 10)}.json`;
    a.click();
    URL.revokeObjectURL(url);
  };

  const handleImportJSON = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      if (typeof reader.result === 'string') {
        const ok = importSnapshotJSON(reader.result);
        setAuthMsg(ok ? 'Backup imported successfully!' : 'Invalid backup JSON file.');
      }
    };
    reader.readAsText(file);
  };

  const handleSaveSupabaseConfig = (e: React.FormEvent) => {
    e.preventDefault();
    saveSupabaseConfig({ url: sbUrl.trim(), anonKey: sbKey.trim() });
    refreshAuth();
    setShowSetup(false);
    setAuthMsg('Supabase project connected. Sign in below to sync.');
  };

  const handleAuthSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    const client = getSupabaseClient();
    if (!client) {
      setAuthMsg('Configure your Supabase URL and Anon Key first.');
      return;
    }
    setAuthLoading(true);
    setAuthMsg(null);
    try {
      if (authMode === 'signup') {
        const redirectUrl = `${window.location.origin}${window.location.pathname}`;
        const { error } = await client.auth.signUp({
          email,
          password,
          options: { emailRedirectTo: redirectUrl },
        });
        if (error) throw error;
        setAuthMsg('Account created! Check your email if confirmation is enabled.');
      } else {
        const { error } = await client.auth.signInWithPassword({ email, password });
        if (error) throw error;
        setAuthMsg('Signed in and synced!');
      }
    } catch (err) {
      setAuthMsg(err instanceof Error ? err.message : 'Authentication failed');
    } finally {
      setAuthLoading(false);
    }
  };

  const handleSignOut = async () => {
    const client = getSupabaseClient();
    if (client) await client.auth.signOut();
    setAuthMsg('Signed out.');
  };

  const clientReady = Boolean(getSupabaseClient());

  return (
    <div className="space-y-7 pb-8">
      <h1 className="text-3xl font-extrabold tracking-tight">Profile</h1>

      {/* Stats */}
      <section>
        <div className="mb-2.5 text-xs font-bold uppercase tracking-wider text-[var(--secondary)]">
          Stats
        </div>
        <div className="divide-y divide-[var(--card-border)] rounded-2xl border border-[var(--card-border)] bg-[var(--card)]">
          <div className="flex items-center justify-between px-5 py-4 text-sm">
            <span>Workouts completed</span>
            <span className="tabular-nums font-bold text-[var(--secondary)]">{workouts.length}</span>
          </div>
          <div className="flex items-center justify-between px-5 py-4 text-sm">
            <span>Sets logged</span>
            <span className="tabular-nums font-bold text-[var(--secondary)]">
              {totalSetsLogged}
            </span>
          </div>
        </div>
      </section>

      {/* Logging Preferences */}
      <section>
        <div className="mb-2.5 text-xs font-bold uppercase tracking-wider text-[var(--secondary)]">
          Logging Preferences
        </div>
        <div className="divide-y divide-[var(--card-border)] rounded-2xl border border-[var(--card-border)] bg-[var(--card)]">
          <div className="flex items-center justify-between px-5 py-4 text-sm">
            <span>Default Weight Unit</span>
            <select
              value={weightUnit}
              onChange={(e) => setWeightUnit(e.target.value as WeightUnit)}
              className="rounded-lg bg-[var(--subtle)] px-3 py-1.5 text-xs font-bold uppercase"
            >
              <option value="kg">KG</option>
              <option value="lb">LB</option>
            </select>
          </div>

          <div className="flex items-center justify-between px-5 py-4 text-sm">
            <span>Show RPE (Rate of Perceived Exertion)</span>
            <button
              onClick={() => setRpeEnabled(!rpeEnabled)}
              className={`relative h-7 w-12 rounded-full transition ${
                rpeEnabled ? 'bg-[#0dd966]' : 'bg-[var(--pill)]'
              }`}
            >
              <span
                className={`absolute top-0.5 h-6 w-6 rounded-full bg-white shadow transition ${
                  rpeEnabled ? 'left-5.5' : 'left-0.5'
                }`}
              />
            </button>
          </div>

          <div className="flex items-center justify-between px-5 py-4 text-sm">
            <span className="tabular-nums">Default Rest Timer: {defaultRestSeconds}s</span>
            <div className="flex items-center gap-1 rounded-xl bg-[var(--subtle)] p-1">
              <button
                onClick={() => setDefaultRestSeconds(Math.max(15, defaultRestSeconds - 15))}
                className="rounded-lg p-1.5 hover:bg-[var(--pill)]"
              >
                <Minus className="h-3.5 w-3.5" />
              </button>
              <button
                onClick={() => setDefaultRestSeconds(Math.min(300, defaultRestSeconds + 15))}
                className="rounded-lg p-1.5 hover:bg-[var(--pill)]"
              >
                <Plus className="h-3.5 w-3.5" />
              </button>
            </div>
          </div>

          <div className="flex items-center justify-between px-5 py-4 text-sm">
            <span>Audio Cues (Workout &amp; Rest Timer)</span>
            <button
              onClick={() => setAudioCuesEnabled(!audioCuesEnabled)}
              className={`relative h-7 w-12 rounded-full transition ${
                audioCuesEnabled ? 'bg-[#0dd966]' : 'bg-[var(--pill)]'
              }`}
            >
              <span
                className={`absolute top-0.5 h-6 w-6 rounded-full bg-white shadow transition ${
                  audioCuesEnabled ? 'left-5.5' : 'left-0.5'
                }`}
              />
            </button>
          </div>

          {audioCuesEnabled && (
            <>
              <div className="flex items-center justify-between gap-4 px-5 py-4 text-sm">
                <span className="shrink-0 tabular-nums">
                  Cue Volume: {Math.round(audioCueVolume * 100)}%
                </span>
                <div className="flex flex-1 items-center justify-end gap-2">
                  <input
                    type="range"
                    min={0.1}
                    max={1}
                    step={0.1}
                    value={audioCueVolume}
                    onChange={(e) => setAudioCueVolume(Number(e.target.value))}
                    className="w-28 accent-[#0dd966]"
                  />
                </div>
              </div>

              <div className="flex items-center justify-between px-5 py-4 text-sm">
                <span>Sound Style</span>
                <select
                  value={audioCueStyle}
                  onChange={(e) => setAudioCueStyle(e.target.value as AudioCueStyle)}
                  className="rounded-lg bg-[var(--subtle)] px-3 py-1.5 text-xs font-bold"
                >
                  <option value="chime">Chime</option>
                  <option value="beep">Beep</option>
                  <option value="bell">Bell</option>
                </select>
              </div>

              <div className="flex items-center justify-between px-5 py-3.5 text-sm">
                <span className="text-[var(--secondary)]">Preview Cues</span>
                <div className="flex flex-wrap justify-end gap-1.5">
                  {(
                    [
                      ['workoutStart', 'Start'],
                      ['restComplete', 'Rest'],
                      ['exerciseComplete', 'Exercise'],
                      ['prFanfare', 'PR'],
                    ] as [AudioCueType, string][]
                  ).map(([cue, label]) => (
                    <button
                      key={cue}
                      type="button"
                      onClick={() =>
                        playAudioCue(cue, {
                          enabled: true,
                          volume: audioCueVolume,
                          style: audioCueStyle,
                          haptics: hapticsEnabled,
                        })
                      }
                      className="rounded-lg bg-[var(--subtle)] px-2.5 py-1 text-xs font-bold hover:bg-[var(--pill)]"
                    >
                      {label}
                    </button>
                  ))}
                </div>
              </div>

              <div className="flex items-center justify-between px-5 py-4 text-sm">
                <span>3-2-1 Rest Countdown Pips</span>
                <button
                  onClick={() => setRestCountdownPips(!restCountdownPips)}
                  className={`relative h-7 w-12 rounded-full transition ${
                    restCountdownPips ? 'bg-[#0dd966]' : 'bg-[var(--pill)]'
                  }`}
                >
                  <span
                    className={`absolute top-0.5 h-6 w-6 rounded-full bg-white shadow transition ${
                      restCountdownPips ? 'left-5.5' : 'left-0.5'
                    }`}
                  />
                </button>
              </div>
            </>
          )}

          <div className="flex items-center justify-between px-5 py-4 text-sm">
            <span>Vibration Feedback (Mobile)</span>
            <button
              onClick={() => setHapticsEnabled(!hapticsEnabled)}
              className={`relative h-7 w-12 rounded-full transition ${
                hapticsEnabled ? 'bg-[#0dd966]' : 'bg-[var(--pill)]'
              }`}
            >
              <span
                className={`absolute top-0.5 h-6 w-6 rounded-full bg-white shadow transition ${
                  hapticsEnabled ? 'left-5.5' : 'left-0.5'
                }`}
              />
            </button>
          </div>

          <div className="flex items-center justify-between px-5 py-4 text-sm">
            <span>Theme</span>
            <select
              value={themeMode}
              onChange={(e) => setThemeMode(e.target.value as AppThemeMode)}
              className="rounded-lg bg-[var(--subtle)] px-3 py-1.5 text-xs font-bold"
            >
              <option value="Dark">Dark</option>
              <option value="Light">Light</option>
              <option value="System">System</option>
            </select>
          </div>
        </div>
      </section>

      {/* Cloud Sync (Supabase) */}
      <section>
        <div className="mb-2.5 flex items-center justify-between">
          <span className="text-xs font-bold uppercase tracking-wider text-[var(--secondary)]">
            Cloud Sync (Supabase)
          </span>
          <span className="text-xs font-semibold text-[var(--cool-cyan)]">
            {user ? syncStatus : clientReady ? 'Not signed in' : 'Setup required'}
          </span>
        </div>

        <div className="rounded-2xl border border-[var(--card-border)] bg-[var(--card)] p-5 space-y-4">
          {user ? (
            <div className="space-y-3">
              <div className="flex items-center justify-between">
                <div>
                  <div className="flex items-center gap-2 text-sm font-bold">
                    <Cloud className="h-4 w-4 text-[var(--signal-green-text)]" />
                    <span>{user.email}</span>
                  </div>
                  <div className="text-xs text-[var(--secondary)]">
                    {lastSyncedAt
                      ? `Last synced ${new Date(lastSyncedAt).toLocaleTimeString()}`
                      : 'Connected to Supabase'}
                  </div>
                </div>
                <button
                  onClick={handleSignOut}
                  className="inline-flex items-center gap-1 rounded-xl bg-[var(--subtle)] px-3 py-1.5 text-xs font-semibold text-red-400"
                >
                  <LogOut className="h-3.5 w-3.5" /> Sign Out
                </button>
              </div>

              <button
                onClick={() => syncNow()}
                className="flex w-full items-center justify-center gap-2 rounded-xl bg-[var(--cool-cyan)]/15 py-2.5 text-xs font-bold text-[var(--cool-cyan)]"
              >
                <RefreshCw className="h-3.5 w-3.5" />
                <span>Sync Now</span>
              </button>
            </div>
          ) : clientReady ? (
            <form onSubmit={handleAuthSubmit} className="space-y-3">
              <div className="flex gap-2 rounded-xl bg-[var(--subtle)] p-1 text-xs font-bold">
                <button
                  type="button"
                  onClick={() => setAuthMode('signin')}
                  className={`flex-1 rounded-lg py-1.5 ${
                    authMode === 'signin' ? 'bg-[var(--card)]' : 'text-[var(--secondary)]'
                  }`}
                >
                  Sign In
                </button>
                <button
                  type="button"
                  onClick={() => setAuthMode('signup')}
                  className={`flex-1 rounded-lg py-1.5 ${
                    authMode === 'signup' ? 'bg-[var(--card)]' : 'text-[var(--secondary)]'
                  }`}
                >
                  Create Account
                </button>
              </div>

              <input
                type="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="Email address"
                className="w-full rounded-xl border border-[var(--card-border)] bg-[var(--input)] px-3 py-2.5 text-sm"
              />
              <input
                type="password"
                required
                minLength={6}
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="Password (min 6 chars)"
                className="w-full rounded-xl border border-[var(--card-border)] bg-[var(--input)] px-3 py-2.5 text-sm"
              />

              <button
                type="submit"
                disabled={authLoading}
                className="w-full rounded-xl bg-[#ff591f] py-2.5 text-sm font-bold text-white disabled:opacity-50"
              >
                {authLoading
                  ? 'Please wait...'
                  : authMode === 'signin'
                    ? 'Sign In & Sync'
                    : 'Create Account'}
              </button>
            </form>
          ) : null}

          {syncError && <p className="text-xs text-red-400">{syncError}</p>}
          {authMsg && <p className="text-xs text-[var(--cool-cyan)]">{authMsg}</p>}

          {/* Collapsible Supabase Project Setup */}
          <div className="border-t border-[var(--card-border)] pt-3">
            <button
              type="button"
              onClick={() => setShowSetup(!showSetup)}
              className="flex w-full items-center justify-between text-xs font-semibold text-[var(--secondary)]"
            >
              <span>Supabase Project Configuration</span>
              {showSetup ? <ChevronUp className="h-4 w-4" /> : <ChevronDown className="h-4 w-4" />}
            </button>

            {showSetup && (
              <div className="mt-3 space-y-3">
                <form onSubmit={handleSaveSupabaseConfig} className="space-y-2.5">
                  <input
                    type="url"
                    required
                    value={sbUrl}
                    onChange={(e) => setSbUrl(e.target.value)}
                    placeholder="https://your-project.supabase.co"
                    className="w-full rounded-xl border border-[var(--card-border)] bg-[var(--input)] px-3 py-2 text-xs"
                  />
                  <input
                    type="text"
                    required
                    value={sbKey}
                    onChange={(e) => setSbKey(e.target.value)}
                    placeholder="Supabase Anon Public Key"
                    className="w-full rounded-xl border border-[var(--card-border)] bg-[var(--input)] px-3 py-2 text-xs"
                  />
                  <button
                    type="submit"
                    className="w-full rounded-xl bg-[var(--subtle)] py-2 text-xs font-bold hover:bg-[var(--pill)]"
                  >
                    Save Connection
                  </button>
                </form>

                <div className="rounded-xl bg-[var(--bg)] p-3">
                  <div className="mb-1.5 flex items-center justify-between">
                    <span className="text-[11px] font-bold text-[var(--secondary)]">
                      1-time SQL Table Setup
                    </span>
                    <button
                      type="button"
                      onClick={() => {
                        navigator.clipboard.writeText(SUPABASE_SCHEMA_SQL);
                        setCopiedSql(true);
                        setTimeout(() => setCopiedSql(false), 2000);
                      }}
                      className="inline-flex items-center gap-1 text-[11px] font-bold text-[#ff591f]"
                    >
                      {copiedSql ? (
                        <>
                          <Check className="h-3 w-3" /> Copied
                        </>
                      ) : (
                        <>
                          <Copy className="h-3 w-3" /> Copy SQL
                        </>
                      )}
                    </button>
                  </div>
                  <pre className="max-h-28 overflow-auto text-[10px] text-[var(--secondary)]">
                    {SUPABASE_SCHEMA_SQL}
                  </pre>
                </div>
              </div>
            )}
          </div>
        </div>
      </section>

      {/* Export / Backup */}
      <section>
        <div className="mb-2.5 text-xs font-bold uppercase tracking-wider text-[var(--secondary)]">
          Export & Backup
        </div>
        <div className="divide-y divide-[var(--card-border)] rounded-2xl border border-[var(--card-border)] bg-[var(--card)]">
          <button
            onClick={handleExportCSV}
            className="flex w-full items-center gap-3 px-5 py-4 text-left text-sm font-semibold text-[var(--cool-cyan)]"
          >
            <Download className="h-4 w-4" /> Export Workouts as CSV
          </button>
          <button
            onClick={handleExportJSON}
            className="flex w-full items-center gap-3 px-5 py-4 text-left text-sm font-semibold"
          >
            <Download className="h-4 w-4 text-[var(--secondary)]" /> Export Full JSON Backup
          </button>
          <button
            onClick={() => fileRef.current?.click()}
            className="flex w-full items-center gap-3 px-5 py-4 text-left text-sm font-semibold"
          >
            <Upload className="h-4 w-4 text-[var(--secondary)]" /> Import JSON Backup
          </button>
          <input
            ref={fileRef}
            type="file"
            accept="application/json"
            onChange={handleImportJSON}
            className="hidden"
          />
        </div>
        <p className="mt-1.5 px-1 text-xs text-[var(--secondary)]">
          Weights are exported in kg, one row per set.
        </p>
      </section>
    </div>
  );
};
