-- Pre-flight skeleton: table used by app/api/health/route.ts
-- Run once in Supabase Dashboard -> SQL Editor.

create table if not exists public.preflight_check (
  id uuid primary key default gen_random_uuid(),
  note text,
  created_at timestamptz not null default now()
);

-- RLS on with no policies: anon/authenticated clients get no access.
-- The server route uses SUPABASE_SECRET_KEY, which bypasses RLS.
alter table public.preflight_check enable row level security;
