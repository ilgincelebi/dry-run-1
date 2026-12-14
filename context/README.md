# Context library: Seat Reclaim (discovery)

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
