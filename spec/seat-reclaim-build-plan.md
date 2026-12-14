# Seat Reclaim: build spec and plan

Status: **Draft. Awaiting approval. No slice starts without the owner's sign-off.**
Sources: `context/01` to `context/07`, `design-system/`, and the `ai-prototyping` skill.
Data: sample data only, until the owner says otherwise.

## Decisions carried into the build
- **Used** = at least one real prompt on a day. **Idle** = zero active days in the last 30 days (`context/07`).
- **Tags, no action:** "too new to judge" (seat assigned under 30 days) and "on leave". Tagged seats are never nudged or reclaimed.
- **Headline value:** "£X at risk from Y idle seats in the last 30 days". No tag counts on the summary.
- **Primary button:** "Nudge Y idle seats".
- **UI:** option 1, summary first, list second. **Mobile first, responsive** up to desktop.
- **Nudge and reclaim are independent.** A seat can be reclaimed without ever being nudged.
- **The list shows days since the nudge** (or "never nudged").

## Working rules (apply to every slice)
- **Git:** one commit and push to GitHub at the end of each slice. Commit messages follow the attribution rule in the system instructions.
- **Secrets:** never commit keys or secrets. `.env*` stays gitignored. Before each commit, check the staged files for keys and stop if any appear.
- **Stop point:** after each slice, report back in two parts:
  1. **What I did, and how I checked the done list.** Each done-check item marked pass or fail, with evidence.
  2. **What you test, in order.** A numbered list of steps for the owner, with the expected result for each.
- **Approval:** the next slice starts only after the owner approves the report.

## Open inputs (needed before Slice 1 is done)
- **Price per seat, per vendor, in £.** Without it, £X cannot be calculated. Slice 1 uses placeholder prices until the owner provides real ones.
- **What "reclaim" does per vendor:** unassign, downgrade, or cancel at renewal. The build treats it as an unassign.

---

## Slice 1: Rules, tables, sample data and tests on Supabase

**Context.** The numbers have to be right before any screen is built. This slice puts the tables, the sample data and the tag rules into Supabase and tests them. The only two tags are `too_new` (new joiner) and `on_leave`, and they are the only leave and new-joiner handling.

**Tasks (requirements)**
1. Create two tables in project `seat-reclaim`, with row-level security on:
   - `seats`: id, holder name, holder email, vendor, assigned_on, leave_until, seat_price_gbp, status.
   - `seat_activity`: seat_id, activity_date, active (true/false), one row per seat per day, 90 days.
2. Seed sample data: 50 seats across Claude, OpenAI and Copilot, some holders with two licences. Sample rows are stored like any other rows, with no special marker.
3. Rules as one SQL view or function (`seat_status_view`) that returns, per seat: active days in the last 30, last active date, and tag (`idle`, `too_new`, `on_leave`, `active`). The leave tag comes from a `leave_until` column, filled in for the sample seats that test it.
4. Rule checks: `too_new` = assigned under 30 days ago. `idle` = not too new, not on leave, zero active days in 30. Tagged seats are excluded from idle counts.
5. A test script (SQL) with expected results: seat counts by tag, total £ at risk, and the specific seats that must hit each rule.

**Output.** Two populated tables, the `seat_status_view`, and a passing test script. A short results note with the numbers.

**Excluded.** Any page build (no UI in this slice), nudge or reclaim writes, real vendor data, authentication.

**Done check**
- [ ] Both tables exist with row-level security on.
- [ ] Seed row counts are exactly 50 seats and 4,500 activity rows (50 seats × 90 days).
- [ ] A seat assigned 10 days ago is tagged `too_new`, never `idle`.
- [ ] A seat with a future `leave_until` is tagged `on_leave`.
- [ ] Sum of £ at risk from the view matches a hand total from the test script.
- [ ] Test script passes with no failed assertions.
- [ ] Git: commit and push made. No keys or secrets in the commit.

---

## Slice 2: Full UI (read-only)

**Context.** With the numbers proven, build the screen Maya will use. Still read-only: buttons exist but do nothing yet. Mobile first.

**Tasks (requirements)**
1. Summary at the top: "£X at risk from Y idle seats in the last 30 days". Primary button "Nudge Y idle seats", disabled with a note until Slice 3.
2. List below: one row per seat with holder, vendor, active days (30), last active, tag, and "days since nudge" (shows "never" until Slice 3).
3. Filters by tag and by vendor. Tagged seats show their tag and no action.
4. Mobile-first layout: single column on phones, cards on small screens, a table from a tablet width up. Tokens from `app/tokens.css`.
5. Data loads from the view in Slice 1 through a server route. No secret key reaches the browser.

**Output.** The Seat Reclaim page on a Vercel preview URL, reading live from Supabase.

**Excluded.** Nudge and reclaim writes, saved actions, production deployment, authentication.

**Done check**
- [ ] £X and Y on screen match the Slice 1 results note.
- [ ] Layout works at 375px wide with no horizontal scroll.
- [ ] Layout works at 1280px wide as a table.
- [ ] Filters by tag and vendor change the list correctly.
- [ ] Tagged rows show no action control.
- [ ] Browser network tab shows no secret key.
- [ ] Git: commit and push made. No keys or secrets in the commit.

---

## Slice 3: Saved actions and deploy

**Context.** Maya's actions have to be saved and visible. Nudge and reclaim are independent. This slice also puts the app live on Vercel.

**Tasks (requirements)**
1. **Nudge:** select one or many idle seats, preview the message ("You haven't used your AI seat in 30 days. Do you still need it?"), confirm, then save to a `nudges` table (seat, time, sent by, message version). Sending is simulated, with no real email.
2. **Summary nudge button:** "Nudge Y idle seats" nudges idle seats not nudged in the last 7 days, after a confirmation that shows the count.
3. **Reclaim:** works on any idle seat, with or without a nudge. Single row action and bulk select, both with a confirmation that shows the £ saved. Saved to a `reclaims` table (seat, time, action, nudged_first, £ saved). Simulated: the seat is marked reclaimed, with no vendor API calls.
4. Tagged seats cannot be nudged or reclaimed, including by bulk select.
5. "Days since nudge" column is live. "£Z saved by reclaiming" is shown on the summary, separate from the "at risk" figure.
6. Deploy to Vercel production with `SUPABASE_URL` and `SUPABASE_SECRET_KEY` set in the Vercel project environment, not in the repo.

**Output.** Working nudge and reclaim with saved history, and the app live at `https://seat-reclaim.vercel.app`.

**Excluded.** Real email or Slack delivery, vendor API calls, undo after reclaim, grace periods, auto-reclaim, authentication.

**Done check**
- [ ] Nudging 3 selected seats creates exactly 3 rows in `nudges`.
- [ ] Reclaiming a never-nudged seat succeeds and is saved with `nudged_first = false`.
- [ ] Reclaiming 2 seats worth £40 and £60 shows "£100 saved".
- [ ] A reclaimed seat leaves the idle count and the "at risk" figure.
- [ ] Tagged seats cannot be nudged or reclaimed, even by bulk select.
- [ ] A seat nudged 8 days ago is included in bulk nudge; one nudged 3 days ago is not.
- [ ] Production URL loads and shows live data.
- [ ] Git: commit and push made. No keys or secrets in the commit.

---

## Test order for the owner (after each slice)

**After Slice 1**
1. Open the Supabase project `seat-reclaim` and check that the two tables and the view exist, with 50 seats and 4,500 activity rows.
2. Run the test script. Expected: all assertions pass.
3. Pick one seat tagged `too_new` and confirm it was assigned under 30 days ago.

**After Slice 2**
1. Open the preview URL on a phone. Expected: summary on top, single-column list, no sideways scrolling.
2. Open it on a laptop. Expected: table layout with the same £X and Y as Slice 1.
3. Apply the tag filter, then the vendor filter. Expected: the list narrows each time.
4. Look at a tagged row. Expected: no action control.

**After Slice 3**
1. Select 3 idle seats and nudge them. Expected: 3 new rows in `nudges`, and "0 days since nudge" on each.
2. Reclaim one seat that was never nudged. Expected: it disappears from the idle count, and the £ saved goes up.
3. Try to select a tagged seat for bulk nudge or reclaim. Expected: it cannot be selected.
4. Open the production URL. Expected: the same data as the preview.
