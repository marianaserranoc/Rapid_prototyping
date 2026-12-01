# Validation: Newcomer booking

## Ground-truth cases
| ID | Input | Expected | Req |
|---|---|---|---|
| GT-B01 | New number books an open class | Booking created; no package or payment step | R3 |
| GT-B02 | 3 seats released, 4th booking attempt | Refused; class shows full | R5 |
| GT-B03 | 1 seat left, 2 bookings at the same moment (20 runs) | Exactly one succeeds every run | R5 |
| GT-B04 | Confirmation content | Has address, time, cancellation rule | R4, R6 |
| GT-B05 | Missing first name or phone | Refused, nothing saved | R3 |
| GT-B06 | Goer cancels | Status cancelled; seat count back up by 1 | R6 |
| GT-B07 | Same phone books the same class twice | Second refused | R5 |
| GT-B08 | Goer A's page or API response | Never shows goer B's name or phone | Privacy |
| ~~GT-B09~~ | ~~Member number reaches the booking endpoint directly (bypassing the page)~~ | ~~Refused server-side~~ | ~~R2~~ |

## Timed and real-user checks
| # | Check | Pass |
|---|---|---|
| T1 | Confirmation message arrives | Within 1 min, 5/5 |
| T3 | New goer, link to confirmation | Under 1 min |
| U2 | At least 3 real new goers book a real class | 3+ bookings logged in `evidence-log/user-feedback.md` |

## Must be trusted
GT-B03 (no overbooking) and GT-B02 (seat count enforced on the server, not just in the page). ~~GT-B09~~ retired 28 Nov with the newcomers-only rule.

**Latest scored run:** `prototype/scores.md` · detail in `prototype/ground-truth/last-run.json` · mutation proof in `prototype/tests/mutation-checks.md`.

> **28 Nov 2026:** GT-B09 (member refused) retired with the newcomers rule; GT-B10 checks a former member can book. Payment cases: `specs/2026-11-28-demo-payment/validation.md`.
