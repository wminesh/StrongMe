import { createClient, type SupabaseClient } from '@supabase/supabase-js';

const CONFIG_KEY = 'StrongMe.SupabaseConfig.v1';

export interface SupabaseConfig {
  url: string;
  anonKey: string;
}

export function getSupabaseConfig(): SupabaseConfig | null {
  const envUrl = import.meta.env.VITE_SUPABASE_URL as string | undefined;
  const envKey = import.meta.env.VITE_SUPABASE_ANON_KEY as string | undefined;
  if (envUrl && envKey) {
    return { url: envUrl, anonKey: envKey };
  }
  try {
    const raw = localStorage.getItem(CONFIG_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw) as SupabaseConfig;
    if (parsed.url && parsed.anonKey) return parsed;
  } catch {
    // ignore
  }
  return null;
}

export function saveSupabaseConfig(config: SupabaseConfig | null) {
  if (!config || (!config.url && !config.anonKey)) {
    localStorage.removeItem(CONFIG_KEY);
  } else {
    localStorage.setItem(CONFIG_KEY, JSON.stringify(config));
  }
  cachedClient = null;
  cachedKey = '';
}

let cachedClient: SupabaseClient | null = null;
let cachedKey = '';

export function getSupabaseClient(): SupabaseClient | null {
  const cfg = getSupabaseConfig();
  if (!cfg) return null;
  const key = `${cfg.url}|${cfg.anonKey}`;
  if (cachedClient && cachedKey === key) return cachedClient;
  try {
    cachedClient = createClient(cfg.url, cfg.anonKey);
    cachedKey = key;
    return cachedClient;
  } catch {
    return null;
  }
}

export const SUPABASE_SCHEMA_SQL = `-- Run this in your Supabase SQL Editor once:
create table if not exists public.user_store (
  user_id uuid primary key references auth.users(id) on delete cascade,
  snapshot jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.user_store enable row level security;

create policy "Users can read own store"
  on public.user_store for select
  using (auth.uid() = user_id);

create policy "Users can insert own store"
  on public.user_store for insert
  with check (auth.uid() = user_id);

create policy "Users can update own store"
  on public.user_store for update
  using (auth.uid() = user_id);`;
