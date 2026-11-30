# Brief: task group 3 · Attendance and summary

**Spec:** `specs/2026-11-27-attendance-and-summary/` (R7, R8) · **Written:** 27 Nov 2026 · **Lead agent:** Claude (Opus 5.5) · **Human reviewer:** Mariana Serrano, Yacine Bakkoury
**Depends on:** task group 2 passing.

## Goal
After class the owner marks each booking came / no-show (correctable), and a weekly summary shows released, booked, came, no-shows and **newcomers who came**, matching a hand count.

## Allowed to touch
`schema.sql` (`owner_bookings`, `owner_mark`, `owner_summary`), `web/owner.html` (Attendance, Summary tabs), reference week in `ground-truth/reference-data.sql`.

## Test first
Build the reference week by hand first (2 classes, 6 released, 5 booked, 1 cancelled, 3 came, 1 no-show, 1 attendee who became a member later), write the expected totals, then GT-C01 to GT-C06.

## Done when
- [ ] GT-C01 to GT-C06 pass; full set 100%
- [ ] Owner sees first name + last 3 digits only
- [ ] Browser run marks attendance and reads the summary
- [ ] AI-usage row proposed

## Review checklist (human)
- Recount the reference week on paper: do you get the same totals?
- Can another studio's PIN mark this studio's bookings? (GT-C06: should be no)
