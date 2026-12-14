# Definition of "used"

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
