# Requirements: pilot features (R19–R24)

**Added:** 29 Nov 2026, team request. **Why:** the Phase 2 pilot can only pass or fail on data the product collects (`roadmap.md` Phase 2 and 4 "must pass"). Today attendance depends on owners remembering, the cross-studio numbers don't exist anywhere, and nothing invites a goer back. No SMS: every message is email (free, Brevo, R15).

## R19: "Mark who came" email to the owner
- About 1 hour after a class ends, if any booking is still unmarked, the owner gets **one** email: class, how many to mark, and a button that opens that class in Attendance.
- Only classes that ended in the last 3 days; never twice for the same class; only if the owner has an account and email notifications on.
- **Why:** if owners forget, attendance, revenue, the Daba fee and every Phase 2 number stay at 0.

## R20: Team pilot dashboard
- A page for the Daba team (`team.html`), signed in, visible only to emails listed in `team_member`.
- For a date range, per studio and in total: classes released, seats released, booked, came, no-shows, late cancels, **extra attendees per released class**, **show-up rate** (came ÷ (came + no-shows)), **still releasing after week one** (a class created 7+ days after the studio's first), **goers who came back** (2+ attended classes at the studio), **feedback** yes/no counts, Daba fee.
- Phase 2/4 targets shown next to the totals: ≥ 2 extra attendees per class; owners still releasing after week one; ≥ 30% of goers come back.
- **Source:** DECISION: the Phase 2 targets (`goals.md`, `roadmap.md` Phase 2) can only be checked across studios if the team can see them in one place.

## R21: One-question feedback after class
- When the owner marks someone as **came**, the goer gets one email (if they gave an email): "Would you come back at full price?" with **Yes** / **No** buttons, and an optional "why?" box on the ticket page.
- Only attended bookings can answer; they can change the answer. Answers appear in the dashboard (R20).
- **Why:** Phase 0 left "is price a barrier on the second visit?" open (`roadmap.md` Phase 2).

## R22: Book your next class / came back
- The same email (R21) shows up to 3 upcoming open classes at that studio, each a link to book.
- The owner's report shows **came back** (people who came who had come before) per class and per week; Attendance labels them "came before".
- **Why:** Phase 4 target: 30% of trial goers rebook at full price; Owners C, D, E want to know who returns (STATED).

## R23: Repeat a release every week
- When releasing seats, the owner can repeat the same class every week for 2–12 weeks. Each week becomes its own class (same time, price, seats) that can be withdrawn on its own.
- **Why:** Phase 2 must-pass "owners keep releasing seats after week one"; Owner E won't do extra admin (REPORTED).

## R24: Waitlist for full classes
- When a class is full, the class page offers "Join the waitlist" (first name, phone, email; email required because messages are email only).
- When someone cancels, the first person on the waitlist who hasn't been told yet gets an email "A seat opened"; the seat is **not held**: the first to book gets it (simple, stated in the email).
- One waitlist entry per phone per class; people already booked can't join; full classes only.
- **Source:** HYPOTHESIS when added; supported on 29 Nov by G7, who was confused when a class went full (backlog B3, `user-feedback.md` §6).

## Out of scope
SMS, held seats for the waitlist, owner-editable messages, team roles beyond "listed or not".
