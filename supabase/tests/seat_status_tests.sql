-- Slice 1, step 5: read-only assertions against the sample data.
-- Expected: every row returns pass = true.
select 'seat count is 50' as check_name, (select count(*) from public.seats) = 50 as pass
union all
select 'activity rows are 4,500', (select count(*) from public.seat_activity) = 4500
union all
select 'tag counts: too_new 4, on_leave 3, idle 10, active 33',
  (select count(*) filter (where tag = 'too_new') from public.seat_status_view) = 4
  and (select count(*) filter (where tag = 'on_leave') from public.seat_status_view) = 3
  and (select count(*) filter (where tag = 'idle') from public.seat_status_view) = 10
  and (select count(*) filter (where tag = 'active') from public.seat_status_view) = 33
union all
select '£ at risk from idle seats is 240.00',
  (select coalesce(sum(seat_price_gbp) filter (where tag = 'idle'), 0) from public.seat_status_view) = 240.00
union all
select 'seat-41 (assigned 10 days ago) is too_new',
  (select tag from public.seat_status_view where id = md5('seat-41')::uuid) = 'too_new'
union all
select 'seat-45 (leave_until in future) is on_leave',
  (select tag from public.seat_status_view where id = md5('seat-45')::uuid) = 'on_leave'
union all
select 'seat-35 (no activity in 30 days) is idle',
  (select tag from public.seat_status_view where id = md5('seat-35')::uuid) = 'idle'
union all
select 'no too_new seat is tagged idle',
  not exists (select 1 from public.seat_status_view where assigned_on > current_date - 30 and tag = 'idle')
union all
select 'holders 1-5 each hold two seats',
  (select count(*) from (select holder_email from public.seats group by holder_email having count(*) = 2) x) = 5;
