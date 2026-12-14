---
name: ai-prototyping
description: Use when prototyping the Seat Reclaim product. Loads the discovery context library and design tokens from Supabase before any design or code work, and keeps prototypes on the reference design system.
---

# AI prototyping (Seat Reclaim)

## Steps
1. **Load context first.** Read the library from Supabase (table `context_documents`,
   project `mkzfgunusrvxiymwrwob`, or `GET /api/context`). Also read `context/*.md` in the repo.
   Do not invent persona details, metrics or vendor facts that are not in the library.
2. **Check open questions.** Read `06-open-questions` before proposing anything. If a
   question blocks the prototype, say so and ask the user.
3. **Load the design system.** Read `design_tokens` (or `GET /api/tokens`) and
   `app/tokens.css`. Use CSS variables only, never raw hex values. Follow
   `design-system/README.md`.
4. **Build against real data.** Use the Supabase backend for any persisted state. Use the
   server-only client in `lib/supabase-server.ts` (secret key). Never expose the secret key
   to the browser.
5. **Record changes.** Edit context only through the `context/` files and a new migration.
   Log persona changes in the change log in `01-customer-maya.md`.

## Guardrails
- Discovery stage: do not write build solutions into the context library.
- Sample data is not yet defined. Use clearly labelled placeholders and mark them `SAMPLE`.
- Mobile use is an assumption, so check it before designing for mobile only.
- Deploy only when the user asks. Target: Vercel.
