# Product note: Seat Reclaim

**Status:** prototype on sample data (50 seats). Not connected to any vendor.

## User
Maya, Head of IT at a 1,200-person company. Senior, not technical, about 15 minutes a week for this. Under pressure from the CFO to cut AI seats that aren't earning their keep. Renewal is in three months.

## Problem statement
The company pays for 1,400 AI licences across Claude, OpenAI and Copilot. Vendor dashboards show logins, not real use. Maya can't tell which seats are idle, so she can't tell the CFO what to cut or reclaim seats before renewal.

## Decisions
- **Used** means at least one real prompt on a day. **Idle** means zero active days in the last 30 days.
- **Tags, no action:** "too new to judge" (assigned under 30 days) and "on leave". Tagged seats are never nudged or reclaimed.
- **Headline:** "£X at risk from Y idle seats in the last 30 days", with £ saved by reclaiming on its own line.
- **Nudge and reclaim are independent.** A seat can be reclaimed without a nudge. Nudges are skipped for seats nudged in the last 7 days.
- **Bulk and single actions both exist**, each with a preview and a confirmation.
- **Mobile first:** cards on phones, a table from tablet width up.
- **Access:** only the server uses the secret key. The public key can't read the seat data.

## Purposely left out
- Real vendor data, API connections, and real email or Slack delivery. Nudges are logged only.
- Reclaim as an API call. Reclaim only marks the seat in our database.
- Undo, grace periods, auto-reclaim, and reply handling.
- A manual leave hold. Leave is a tag only.
- Login and multiple users. The app has no sign-in yet.
- Real seat prices. Current prices (£20–£30) are placeholders, so £ figures are not final.
- Vendor and tag filters.
- Renewal sizing view. The 90-day window is defined but not built.

## Open questions
See `context/06-open-questions.md`. The top ones: what counts as "used" per vendor, how to map seats to people, and real seat prices.
