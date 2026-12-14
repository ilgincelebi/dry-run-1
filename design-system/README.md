# Design system (base: CS2 for Product Managers 2)

Tokens come from `design-system/tokens.json` (extracted from
`CS2 for Product Managers 2.html`). `app/tokens.css` exposes them as CSS variables.
The same values are seeded into Supabase table `design_tokens`.

## Principles (observed in the reference)
- White background, black headings, dark slate body text, one red brand colour.
- Light grey cards (`#F3F3F3`) for content blocks. Borders are light grey.
- Thin 3–4px accent bars for emphasis (eyebrow, keypoint, card top borders).
- Few corners: radius 2–4px. Pills only for chips.
- Uppercase, tracked eyebrow labels above sections.
- Full dark mode: `html[data-theme='dark']` swaps the surface and text tokens.

## Usage
- Use the CSS variables, never raw hex, in prototypes.
- Heading weight 300 for display, 600 for section titles.
- The brand red is for emphasis and primary actions only.
