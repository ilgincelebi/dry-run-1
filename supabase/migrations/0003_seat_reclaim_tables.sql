-- Slice 1, step 1: tables (already applied as migration "seat_reclaim_tables")
create table if not exists public.seats (
  id uuid primary key default gen_random_uuid(),
  holder_name text not null,
  holder_email text not null,
  vendor text not null check (vendor in ('claude', 'openai', 'copilot')),
  assigned_on date not null,
  leave_until date,
  seat_price_gbp numeric(10,2),
  status text not null default 'assigned',
  created_at timestamptz not null default now()
);

create table if not exists public.seat_activity (
  seat_id uuid not null references public.seats(id) on delete cascade,
  activity_date date not null,
  active boolean not null default false,
  primary key (seat_id, activity_date)
);

alter table public.seats enable row level security;
alter table public.seat_activity enable row level security;
