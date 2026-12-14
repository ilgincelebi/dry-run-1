-- Slice 1, step 3: rules. Tag precedence: too_new, then on_leave, then idle, then active.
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
    when s.assigned_on > current_date - 30 then 'too_new'
    when s.leave_until >= current_date then 'on_leave'
    when coalesce(a.active_days_30, 0) = 0 then 'idle'
    else 'active'
  end as tag
from public.seats s
left join activity a on a.seat_id = s.id;
