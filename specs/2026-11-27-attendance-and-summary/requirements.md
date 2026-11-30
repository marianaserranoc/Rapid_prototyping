# Requirements: Attendance and new-vs-regular summary (sub-feature 3 of 3)

**Part of:** the critical feature *off-peak seat booking*. Split from `specs/2026-10-12-off-peak-seat-booking/` on 27 Nov 2026.
**Why it matters:** owners value newcomers only if they come back (Owner D); this is the first attendance data (`evidence-log/user-feedback.md`, section 5).
**Depends on:** sub-feature 2.

## R7: Studio marks attendance
- After the class, the owner or staff marks each booking attended or no-show, from a phone.
- Marking can be corrected the same day.
- **Source:** Owners C, D, E want to see who came and who is new (`user-feedback.md` §2); attendance is the Phase 2 measure (`experiment-card.md`, `roadmap.md`).

## R8: Owner sees the weekly report

> **Changed 28 Nov 2026:** "new vs. regular" removed with the newcomers rule; the report now shows released, booked, came, no-shows, fill rate and revenue from people who came (GT-C03).

### Original R8: Owner sees new vs. regular attendees
- Per released class and per week: seats released, booked, attended, no-shows, and how many attendees were new (not on the member list at booking time).
- Counts are rules, not estimates.
- **Source:** Owners C, D, E want this; none track it today.

## Out of scope
Return-visit tracking across weeks (Phase 4), automated no-show follow-up, AI-written summaries.
