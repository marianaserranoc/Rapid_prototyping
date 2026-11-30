# Validation: Attendance and summary

## Ground-truth cases
Reference week in `prototype/ground-truth/`: 2 classes, 6 seats released, 5 booked, 1 cancelled, 3 attended, 1 no-show; 1 attendee was a member added to the list after booking.

| ID | Input | Expected | Req |
|---|---|---|---|
| GT-C01 | Mark a booking attended | Status attended | R7 |
| GT-C02 | Correct attended → no-show | Status no-show; counts update | R7 |
| GT-C03 | Weekly summary on the reference week | released 6, booked 4 (excl. cancelled), attended 3, no-show 1 | R8 |
| ~~GT-C04~~ | ~~"New" count~~ | ~~Based on member list at booking time: 3 new~~ | ~~R8~~ |
| GT-C07–C11, GT-P03 | First visits and came back (replace C04) | See `2026-11-29-daba-fee/validation.md` and `2026-11-29-pilot-features/validation.md` | R17, R22 |
| GT-C05 | Cancelled bookings | Excluded from booked and attended | R8 |

## Real-user check
| # | Check | Pass |
|---|---|---|
| U3 | Pilot owner reads the summary | Says how many attendees were new without asking us |

**Latest scored run:** `prototype/scores.md` · detail in `prototype/ground-truth/last-run.json` · mutation proof in `prototype/tests/mutation-checks.md`.
