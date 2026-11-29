# Validation: pilot features (R19–R24)

## Ground-truth cases (database)
| ID | Input | Expected | Req |
|---|---|---|---|
| GT-P01 | Release "every week for 4 weeks" | 4 classes, exactly 7 days apart, same price/seats | R23 |
| GT-P02 | Repeat 13 weeks / 0 weeks | Refused (`bad_weeks`) | R23 |
| GT-P03 | Someone who came before comes again | Report: came back 1 for that week; first visits 0 | R22 |
| GT-P04 | Feedback from an attended booking: No, then Yes with a note | Saved; last answer wins; note kept | R21 |
| GT-P05 | Feedback from a booking that didn't attend; bad answer | Refused (`not_attended`, `bad_answer`) | R21 |
| GT-P06 | Join waitlist on a class with seats / on a full class / twice / when already booked | `open` / ok / `already_waiting` / `already_booked` | R24 |
| GT-P07 | A seat frees up: claim the waitlist twice | First claim returns the person; second returns nobody | R24 |
| GT-P08 | Public calls to server-only functions (nudges, waitlist claim, thanks) | Permission denied | R19, R21, R24 |
| GT-P09 | Classes ended 3 h ago with unmarked bookings; one already all marked; one older than 3 days | Only the first is selected, once | R19 |
| GT-P10 | Dashboard as a non-team user | Refused (`not_team`) | R20 |
| GT-P11 | Dashboard for the reference week | Studio X: 2 classes, 3 came, 1 no-show, 1.5 extra attendees per class, show-up 75% | R20 |
| GT-P12 | Thank-you claimed twice for the same booking | Sent once | R21 |

## Notification cases (`tests/notify_test.ts`)
| ID | Input | Expected | Req |
|---|---|---|---|
| GT-N10 | Owner marks a goer as came | One email with Yes/No links and up to 3 next classes | R21, R22 |
| GT-N11 | Marked came again (corrected back and forth) | No second email | R21 |
| GT-N12 | Cancellation on a full class with a waitlist | First waiting person gets "a seat opened" | R24 |
| GT-N13 | Scheduled run with a class ended 1 h ago, unmarked | Owner gets one "mark who came" email with a link to that class | R19 |
| GT-N14 | Scheduled run without the secret | Refused | R19 |

## Real-user checks (Phase 2 pilot)
| # | Check | Pass |
|---|---|---|
| U8 | Owners mark attendance within 24 h | ≥ 90% of past classes fully marked |
| U9 | Goers answer the feedback email | ≥ 1 in 3 answer (record the Yes/No split as evidence for "price on the second visit") |
| U10 | Owners use repeat | At least 1 of 2–3 pilot owners repeats a release |
