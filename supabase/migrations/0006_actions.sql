-- Slice 3: saved nudges and reclaims.

-- 1. Action history tables, RLS on, no public policies.
create table if not exists public.nudges (
  id uuid primary key default gen_random_uuid(),
  seat_id uuid not null references public.seats(id) on delete cascade,
  sent_at timestamptz not null default now(),
  sent_by text not null,
  message_version text not null
);

create table if not exists public.reclaims (
  id uuid primary key default gen_random_uuid(),
  seat_id uuid not null references public.seats(id) on delete cascade,
  reclaimed_at timestamptz not null default now(),
  action text not null check (action in ('unassign')),
  nudged_first boolean not null,
  gbp_saved numeric(10,2) not null
);

alter table public.nudges enable row level security;
alter table public.reclaims enable row level security;

-- 2. Rules view: a reclaimed seat gets its own tag, so it leaves the idle count and at-risk total.
create or replace view public.seat_status_view as
with activity as (
  select
    seat_id,
    count(*) filter (where active and activity_date >= current_date - 29) as active_days_30,
    max(activity_date) filter (where active) as last_active
  from public.seat_activity
  group by seat_id
)
select
  s.id,
  s.holder_name,
  s.holder_email,
  s.vendor,
  s.assigned_on,
  s.leave_until,
  s.seat_price_gbp,
  coalesce(a.active_days_30, 0) as active_days_30,
  a.last_active,
  case
    when s.status = 'reclaimed' then 'reclaimed'
    when s.assigned_on > current_date - 30 then 'too_new'
    when s.leave_until >= current_date then 'on_leave'
    when coalesce(a.active_days_30, 0) = 0 then 'idle'
    else 'active'
  end as tag
from public.seats s
left join activity a on a.seat_id = s.id;

-- 3. Nudge idle seats. Optionally skip seats nudged within p_skip_within_days (0 = no skip).
create or replace function public.nudge_seats(
  p_seat_ids uuid[],
  p_skip_within_days int default 0,
  p_message_version text default 'v1'
) returns int
language plpgsql
as $$
declare
  n int;
begin
  insert into public.nudges (seat_id, sent_by, message_version)
  select v.id, 'maya (simulated)', p_message_version
  from public.seat_status_view v
  where v.id = any(p_seat_ids)
    and v.tag = 'idle'
    and (
      p_skip_within_days = 0
      or not exists (
        select 1 from public.nudges n2
        where n2.seat_id = v.id
          and n2.sent_at > now() - make_interval(days => p_skip_within_days)
      )
    );
  get diagnostics n = row_count;
  return n;
end $$;

-- 4. Reclaim idle seats, with or without a prior nudge. Returns count and £ saved.
create or replace function public.reclaim_seats(p_seat_ids uuid[])
returns table (reclaimed_count int, saved_gbp numeric)
language plpgsql
as $$
declare
  v_count int;
  v_gbp numeric;
begin
  with target as (
    select
      v.id,
      coalesce(v.seat_price_gbp, 0) as price,
      exists (select 1 from public.nudges n where n.seat_id = v.id) as nudged_first
    from public.seat_status_view v
    where v.id = any(p_seat_ids) and v.tag = 'idle'
  ),
  ins as (
    insert into public.reclaims (seat_id, action, nudged_first, gbp_saved)
    select id, 'unassign', nudged_first, price from target
    returning gbp_saved
  ),
  upd as (
    update public.seats set status = 'reclaimed'
    where id in (select id from target)
    returning id
  )
  select count(*)::int, coalesce(sum(gbp_saved), 0)
  into v_count, v_gbp
  from ins;

  return query select v_count, v_gbp;
end $$;

-- 5. Access: only the server (service_role, secret key) may touch these.
-- Revokes the anon/authenticated grants that let the public key read the rules view.
revoke all on public.seat_status_view from anon, authenticated;
revoke all on public.seats, public.seat_activity, public.nudges, public.reclaims from anon, authenticated;
revoke execute on function public.nudge_seats(uuid[], int, text) from public, anon, authenticated;
revoke execute on function public.reclaim_seats(uuid[]) from public, anon, authenticated;
grant execute on function public.nudge_seats(uuid[], int, text) to service_role;
grant execute on function public.reclaim_seats(uuid[]) to service_role;
