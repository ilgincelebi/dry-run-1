insert into public.context_documents (slug,title,body_md,sort_order) values ('06-open-questions', $t$Open questions (resolve before any build)$t$, $ctx$# Open questions (resolve before any build)

1. ~~What counts as "used"?~~ **Resolved:** active days in a window. See 07-definition-of-used.md.
   - New question: does each vendor expose daily per-user activity (prompt-level or day-level)?
2. What data can Maya actually get from each vendor (Claude, OpenAI, Copilot), and with which permissions?
3. How is an account mapped to a person when someone holds more than one license?
4. What is the sample data? (Owner: "more on that later.")
5. What does "reclaim" mean per vendor (unassign, downgrade, cancel at renewal)?
6. Which renewal number is the target, and what is the CFO's threshold?
7. Is the seat assignment date available per vendor? (Needed for the new-joiner rule.)
8. Where does leave come from? (No HR feed assumed; manual hold is the default.)
9. How far back does each vendor keep activity history? (Need at least 90 days.)
10. Are mid-term seat reductions refunded, or only saved at renewal?
$ctx$, 5) on conflict (slug) do update set title=excluded.title, body_md=excluded.body_md, updated_at=now();
insert into public.context_documents (slug,title,body_md,sort_order) values ('07-definition-of-used', $t$Definition of "used"$t$, $ctx$# Definition of "used"

Status: **Decided (discovery).** Owner chose active days in a window.

## Definition
- **Active day:** the seat has at least one real prompt that day.
- **Idle seat:** zero active days in the last 30 days. Re-checked weekly.
- **Renewal candidate:** zero active days in the trailing 90 days. Used to size the renewal.

## Tags (no action taken)
- **New joiner:** seat assigned less than 30 days ago. Tagged "too new to judge". Never flagged idle.
- **On leave:** tagged "on leave". Maya does not act on these seats. No hold feature.

## Actions (decided)
- **Nudge:** message the seat holder ("You haven't used your AI seat in 30 days. Do you still need it?").
  Applies to idle seats only.
- **Reclaim:** remove or downgrade the seat. Applies to idle seats that got no reply after the nudge.
  Reclaim is not applied to any tagged seat.

## Options considered
| Window | Verdict | Reason |
|---|---|---|
| 14 days | Rejected | Creates false flags during holidays and short leave. That is the wrong-account fear. |
| 21 days | Rejected | Matches no billing or calendar cycle, and adds no clear benefit. |
| 30 days | **Chosen (weekly list)** | Matches "haven't been touched in a month". Easy to explain to the CFO. |
| 90 days | **Chosen (renewal)** | Covers a quarter, which matches the renewal in three months. |

## Rejected signals
- **Last login:** a single login counts as use, which is the logins-only view the brief rejects.
- **Tokens / volume:** likely unavailable for Copilot, and hard to compare across vendors.
  Kept as optional detail only.

## ASSUMPTIONS (unverified)
- Each vendor exposes daily per-user activity and the seat assignment date.
- There is no HR or leave feed.
- Roughly 90 days of activity history is available from each vendor.
- Reducing seats mid-term is usually not refunded on annual contracts.
$ctx$, 7) on conflict (slug) do update set title=excluded.title, body_md=excluded.body_md, updated_at=now();
insert into public.context_documents (slug,title,body_md,sort_order) values ('README', $t$Context library: Seat Reclaim (discovery)$t$, $ctx$# Context library: Seat Reclaim (discovery)

Status: **Discovery.** No solution or build direction is recorded here yet.
Source of truth for the text is this folder; the same documents are seeded into
Supabase table `context_documents` (project `seat-reclaim`) so the app and any
prototyping session can read them from the backend.

| # | File | What it holds |
|---|------|---------------|
| 01 | 01-customer-maya.md | Who the user is, situation, pressure, what she wants |
| 02 | 02-problem.md | Problem statement in the user's own words |
| 03 | 03-jobs-to-be-done.md | Jobs Maya is trying to get done |
| 04 | 04-pain-points-and-fears.md | Pain points and fears |
| 05 | 05-goals-metrics.md | Goals, non-goals, success metrics |
| 06 | 06-open-questions.md | Unknowns to resolve before any build |
| 07 | 07-definition-of-used.md | How "used" is defined (active days, windows, special cases) |

Rules for this library:
- Record what was said or observed. Mark assumptions as `ASSUMPTION:`.
- Do not add solution ideas here. Those belong in a separate build brief, written later.
- Changes to the persona are logged in the "Change log" section of 01-customer-maya.md.
$ctx$, 6) on conflict (slug) do update set title=excluded.title, body_md=excluded.body_md, updated_at=now();
