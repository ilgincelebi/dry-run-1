-- Slice 1, step 2: sample data. 50 seats, 90 days of activity each (4,500 rows).
-- Seat ids are deterministic: md5('seat-' || n).
-- Seat groups (n = seat number):
--   1-30  active (about one day in three)
--   31-40 idle (no activity in last 30 days, some earlier activity)
--   41-44 too_new (assigned 10 days ago, no activity)
--   45-47 on_leave (leave_until = today + 20, no activity in last 30 days)
--   48-50 active but low (three days in 90)
-- Holders 1-5 each hold two seats (seats 46-50 repeat holders 1-5).
-- Prices are PLACEHOLDERS until the owner supplies real £ per seat.
insert into public.seats (id, holder_name, holder_email, vendor, assigned_on, leave_until, seat_price_gbp, status)
select
  md5('seat-' || n)::uuid,
  'Sample Holder ' || (((n - 1) % 45) + 1),
  'sample.holder' || (((n - 1) % 45) + 1) || '@example.com',
  case when n <= 20 then 'claude' when n <= 38 then 'openai' else 'copilot' end,
  case when n <= 40 then current_date - (200 - n) when n <= 44 then current_date - 10 else current_date - 150 end,
  case when n between 45 and 47 then current_date + 20 end,
  case when n <= 20 then 30.00 when n <= 38 then 25.00 else 20.00 end,
  'assigned'
from generate_series(1, 50) as n;

insert into public.seat_activity (seat_id, activity_date, active)
select
  md5('seat-' || n)::uuid,
  current_date - d,
  case
    when n <= 30 then ((d + n) % 3 = 0)
    when n <= 40 then (d >= 30 and (d + n) % 4 = 0)
    when n <= 44 then false
    when n <= 47 then (d >= 30 and (d + n) % 5 = 0)
    else d in (3, 12, 25)
  end
from generate_series(1, 50) as n
cross join generate_series(0, 89) as d;
