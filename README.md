# Seat Reclaim

A prototype for Maya, Head of IT, to find AI seats that are idle, nudge their holders, and reclaim them before renewal. Built on Next.js, Supabase and Vercel. Runs on sample data only.

- **Product note:** [product_note.md](product_note.md) covers the user, problem, decisions and what's out of scope.
- **Context library:** [context/](context/) holds the discovery notes. The same text is in Supabase, served at `/context`.
- **Build spec:** [spec/seat-reclaim-build-plan.md](spec/seat-reclaim-build-plan.md) covers the three slices.
- **Design system:** [design-system/](design-system/) holds the tokens taken from the CS2 reference file.

## Running it locally

```bash
npm install
npm run dev
```

Set these in `.env.local` (never commit it):

- `SUPABASE_URL`: the project URL
- `SUPABASE_SECRET_KEY`: the server key, used only by server code

## Database

Migrations are in `supabase/migrations/` and must be applied in order. Tests are in `supabase/tests/`. Run them in the Supabase SQL editor by pasting the file contents.

- `0001` context library and design tokens
- `0002` definition of "used"
- `0003` seat and activity tables
- `0004` sample data (50 seats, 90 days)
- `0005` rules view
- `0006` nudges, reclaims, action functions, and access rules

## Deploy

Deployed to Vercel. The `SUPABASE_URL` and `SUPABASE_SECRET_KEY` variables are set in the Vercel project, not in the repo.

## Learn more

- [Next.js documentation](https://nextjs.org/docs)
