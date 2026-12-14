-- Slice 3 tests. Run in the SQL editor. The block always rolls back (it ends in a raised error),
-- so the sample data is left unchanged. The result appears as the error message:
-- "SLICE 3 TESTS ALL PASSED: [PASS] ..." or "SLICE 3 TESTS FAILED: [FAIL] ...".
do $$
declare
  v_int int; v_num numeric; v_ok boolean; v_all boolean := true; v_txt text := '';
begin
  insert into public.nudges (seat_id, sent_by, message_version, sent_at) values
    (md5('seat-31')::uuid, 'fixture', 'v1', now() - interval '8 days'),
    (md5('seat-32')::uuid, 'fixture', 'v1', now() - interval '3 days');

  v_int := public.nudge_seats(array[md5('seat-31')::uuid, md5('seat-32')::uuid], 7);
  v_ok := v_int = 1;
  v_all := v_all and v_ok; v_txt := v_txt || format('[%s] A stale filter: got %s, expect 1; ', case when v_ok then 'PASS' else 'FAIL' end, v_int);

  v_int := public.nudge_seats(array[md5('seat-41')::uuid], 0);
  v_ok := v_int = 0;
  v_all := v_all and v_ok; v_txt := v_txt || format('[%s] B tagged nudge: got %s, expect 0; ', case when v_ok then 'PASS' else 'FAIL' end, v_int);

  v_int := public.nudge_seats(array[md5('seat-33')::uuid, md5('seat-34')::uuid, md5('seat-35')::uuid], 0);
  v_ok := v_int = 3;
  v_all := v_all and v_ok; v_txt := v_txt || format('[%s] C nudge 3 selected: got %s, expect 3; ', case when v_ok then 'PASS' else 'FAIL' end, v_int);

  select reclaimed_count, saved_gbp into v_int, v_num from public.reclaim_seats(array[md5('seat-36')::uuid, md5('seat-31')::uuid]);
  v_ok := v_int = 2 and v_num = 50.00;
  v_all := v_all and v_ok; v_txt := v_txt || format('[%s] D reclaim 36+31: count %s, saved %s, expect 2 and 50.00; ', case when v_ok then 'PASS' else 'FAIL' end, v_int, v_num);

  select reclaimed_count, saved_gbp into v_int, v_num from public.reclaim_seats(array[md5('seat-37')::uuid, md5('seat-39')::uuid, md5('seat-41')::uuid]);
  v_ok := v_int = 2 and v_num = 45.00;
  v_all := v_all and v_ok; v_txt := v_txt || format('[%s] E reclaim 37+39+41(tagged): count %s, saved %s, expect 2 and 45.00; ', case when v_ok then 'PASS' else 'FAIL' end, v_int, v_num);

  select count(*)::int into v_int from public.reclaims where nudged_first;
  v_ok := v_int = 1
    and (select nudged_first from public.reclaims where seat_id = md5('seat-31')::uuid) is true
    and (select nudged_first from public.reclaims where seat_id = md5('seat-36')::uuid) is false;
  v_all := v_all and v_ok; v_txt := v_txt || format('[%s] F nudged_first: nudged reclaims %s, 31 true, 36 false; ', case when v_ok then 'PASS' else 'FAIL' end, v_int);

  select count(*)::int into v_int from public.seat_status_view where tag = 'idle';
  v_ok := v_int = 6;
  v_all := v_all and v_ok; v_txt := v_txt || format('[%s] G idle count: got %s, expect 6; ', case when v_ok then 'PASS' else 'FAIL' end, v_int);

  select coalesce(sum(seat_price_gbp), 0) into v_num from public.seat_status_view where tag = 'idle';
  v_ok := v_num = 145.00;
  v_all := v_all and v_ok; v_txt := v_txt || format('[%s] H at risk: got %s, expect 145.00; ', case when v_ok then 'PASS' else 'FAIL' end, v_num);

  select coalesce(sum(gbp_saved), 0) into v_num from public.reclaims;
  v_ok := v_num = 95.00;
  v_all := v_all and v_ok; v_txt := v_txt || format('[%s] I saved total: got %s, expect 95.00; ', case when v_ok then 'PASS' else 'FAIL' end, v_num);

  v_ok := (select tag from public.seat_status_view where id = md5('seat-36')::uuid) = 'reclaimed'
    and (select tag from public.seat_status_view where id = md5('seat-41')::uuid) = 'too_new';
  v_all := v_all and v_ok; v_txt := v_txt || format('[%s] J tags: 36 reclaimed, 41 too_new; ', case when v_ok then 'PASS' else 'FAIL' end);

  raise exception 'SLICE 3 TESTS %: %', case when v_all then 'ALL PASSED' else 'FAILED' end, v_txt;
end $$;
