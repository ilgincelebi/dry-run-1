create table if not exists public.context_documents (
  slug text primary key,
  title text not null,
  body_md text not null,
  sort_order int not null default 0,
  status text not null default 'discovery',
  updated_at timestamptz not null default now()
);
alter table public.context_documents enable row level security;

create table if not exists public.design_tokens (
  name text primary key,
  theme text not null check (theme in ('light','dark','shared')),
  grp text not null,
  value text not null,
  updated_at timestamptz not null default now()
);
alter table public.design_tokens enable row level security;

-- Seed: context library (source: context/*.md)
insert into public.context_documents (slug,title,body_md,sort_order) values ('01-customer-maya', $t$Customer: Maya$t$, $ctx$# Customer: Maya

**Who.** Maya, Head of IT at a 1,200-person company. Senior enough to get the tough
questions, not technical enough to read logs, and short on time.

**Situation.** Her company bought 1,400 AI licenses across a mix of Claude, OpenAI and
Copilot. Some people hold more than one. Renewal is in three months.

**Pressure.** The CFO has asked her to cut anything that isn't earning its keep. Vendor
dashboards show logins, and a login isn't the same as real use.

**What she wants.** A short list of seats worth taking back, and a quick way to act on
it. She has about fifteen minutes a week for this.

## Source
Brief pasted by the product owner (discovery kickoff, 2026-12-14). Persona is a starting
point: the owner invited sharpening, so any change must be logged below.

## Change log
- 2026-12-14: Initial persona, unchanged from the brief.
$ctx$, 0) on conflict (slug) do update set title=excluded.title, body_md=excluded.body_md, updated_at=now();
insert into public.context_documents (slug,title,body_md,sort_order) values ('02-problem', $t$Problem statement$t$, $ctx$# Problem statement

> "I'm paying for 1,400 AI licenses and I'd bet a third of them haven't been touched in a
> month. Just tell me whose, and what to do about it."

Framing from the brief: vendor dashboards report logins, and logins do not show real use.
The gap is knowing which seats are actually used and which are idle, across vendors.
$ctx$, 1) on conflict (slug) do update set title=excluded.title, body_md=excluded.body_md, updated_at=now();
insert into public.context_documents (slug,title,body_md,sort_order) values ('03-jobs-to-be-done', $t$Jobs to be done$t$, $ctx$# Jobs to be done

1. Decide which seats are idle.
2. Reclaim idle seats.
3. Defend the money spent to the CFO.
4. Decide the number of seats to renew in three months.
$ctx$, 2) on conflict (slug) do update set title=excluded.title, body_md=excluded.body_md, updated_at=now();
insert into public.context_documents (slug,title,body_md,sort_order) values ('04-pain-points-and-fears', $t$Pain points and fears$t$, $ctx$# Pain points and fears

## Pain points
- She does not know which accounts are used and which are unused.

## Fears
- Reclaiming a seat from the wrong account.
- Overspending on unused accounts.
$ctx$, 3) on conflict (slug) do update set title=excluded.title, body_md=excluded.body_md, updated_at=now();
insert into public.context_documents (slug,title,body_md,sort_order) values ('05-goals-metrics', $t$Goals, non-goals, success metrics$t$, $ctx$# Goals, non-goals, success metrics

## Goal (from the brief's PRD)
Maya can see idle seats from each vendor, and can take action about them.

## Constraints
- She has about 15 minutes a week.
- ASSUMPTION: she is likely to use the app on her mobile.

## Non-goals
- Not trying to go straight into the build. (Build direction is out of scope for discovery.)

## Success metrics
- Leading:
  - Reclaimed seats
  - Money saved on reclaimed seats
- Lagging:
  - Retention and renewal with the vendor
$ctx$, 4) on conflict (slug) do update set title=excluded.title, body_md=excluded.body_md, updated_at=now();
insert into public.context_documents (slug,title,body_md,sort_order) values ('06-open-questions', $t$Open questions (resolve before any build)$t$, $ctx$# Open questions (resolve before any build)

1. What counts as "used"? (Dashboards show logins; which activity signal is the real one, per vendor?)
2. What data can Maya actually get from each vendor (Claude, OpenAI, Copilot), and with which permissions?
3. How is an account mapped to a person when someone holds more than one license?
4. What is the sample data? (Owner: "more on that later.")
5. What does "reclaim" mean per vendor (unassign, downgrade, cancel at renewal)?
6. Which renewal number is the target, and what is the CFO's threshold?
$ctx$, 5) on conflict (slug) do update set title=excluded.title, body_md=excluded.body_md, updated_at=now();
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

Rules for this library:
- Record what was said or observed. Mark assumptions as `ASSUMPTION:`.
- Do not add solution ideas here. Those belong in a separate build brief, written later.
- Changes to the persona are logged in the "Change log" section of 01-customer-maya.md.
$ctx$, 6) on conflict (slug) do update set title=excluded.title, body_md=excluded.body_md, updated_at=now();
-- Seed: design tokens (source: design-system/tokens.json)
insert into public.design_tokens (name,theme,grp,value) values ('light.background','light','color','#ffffff') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.background-light','light','color','#F3F3F3') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.background-mid','light','color','#DADADA') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.border-light','light','color','#DADADA') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.border-dark','light','color','#A0A2A5') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.text-primary','light','color','#282E37') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.text-secondary','light','color','#6F7377') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.heading','light','color','#000000') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.primary-brand','light','color','#EE312E') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.accent-text','light','color','#D3222A') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.btn-bg','light','color','#D3222A') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.on-brand','light','color','#ffffff') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.red-1','light','color','#EE312E') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.red-2','light','color','#D3222A') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.red-3','light','color','#AF292E') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.card','light','color','#F3F3F3') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.logo-ink','light','color','#000000') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.cta-bg','light','color','#000000') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.on-dark','light','color','#ffffff') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.seg-1','light','color','#EE312E') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.seg-2','light','color','#282E37') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.seg-3','light','color','#055CE5') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.seg-4','light','color','#642FCF') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.seg-5','light','color','#6F7377') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('light.seg-6','light','color','#A0A2A5') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.background','dark','color','#14171c') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.background-light','dark','color','#282E37') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.background-mid','dark','color','#3a414c') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.border-light','dark','color','#3a414c') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.border-dark','dark','color','#6F7377') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.text-primary','dark','color','#F3F3F3') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.text-secondary','dark','color','#A0A2A5') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.heading','dark','color','#ffffff') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.accent-text','dark','color','#FF6B68') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.card','dark','color','#282E37') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.logo-ink','dark','color','#ffffff') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.seg-2','dark','color','#F3F3F3') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.seg-3','dark','color','#0092FF') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.seg-4','dark','color','#8B4BFA') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.seg-5','dark','color','#A0A2A5') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('dark.seg-6','dark','color','#6F7377') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('type.font-sans','shared','typography', $v$"Avenir Next LT Pro", "Avenir Next", Avenir, "Nunito Sans", "Segoe UI", -apple-system, BlinkMacSystemFont, Helvetica, Arial, sans-serif$v$) on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('type.font-mono','shared','typography', $v$"SF Mono", Consolas, monospace$v$) on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('type.h1','shared','typography', $v$clamp(2.3rem, 6vw, 4rem) / weight 300 / letter-spacing -0.025em$v$) on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('type.h2','shared','typography', $v$clamp(1.6rem, 3.2vw, 2.1rem) / weight 600 / letter-spacing -0.015em$v$) on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('type.h3','shared','typography', $v$1.05rem / weight 600$v$) on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('type.body','shared','typography', $v$16px / line-height 1.55$v$) on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('type.lede','shared','typography', $v$1.25rem / weight 300 / line-height 1.45$v$) on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('type.eyebrow','shared','typography', $v$13px / weight 600 / uppercase / letter-spacing .1em, with 28x3px brand bar$v$) on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('radius.xs','shared','radius','2px') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('radius.sm','shared','radius','4px') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('radius.pill','shared','radius','999px') on conflict (name) do update set value=excluded.value, updated_at=now();
insert into public.design_tokens (name,theme,grp,value) values ('radius.circle','shared','radius','50%') on conflict (name) do update set value=excluded.value, updated_at=now();
