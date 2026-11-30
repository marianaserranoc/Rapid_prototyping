# Requirements: Newcomer booking (sub-feature 2 of 3)

**Part of:** the critical feature *off-peak seat booking*. Split from `specs/2026-10-12-off-peak-seat-booking/` on 27 Nov 2026.
**Tests this assumption:** 1.1 regret-aversion (A/B test: 16/25 no-pack vs 7/25 with pack, `evidence-log/ab-test-results.md`).
**Depends on:** sub-feature 1 (released classes and member check).
**Runs end to end when:** a new goer opens a link, books one class with name and phone, and gets a confirmation; the last seat can never be sold twice.

## R3: Goer books one class with no package
- Goer sees class, time, studio, instructor and full price.
- Booking needs first name and phone only, plus one confirm tap.
- No package, membership or payment step. Payment at the studio.
- **Source:** G1, G4, G5; A/B reservation test.

## R4: Instant confirmation
- Shown on screen at once, and sent by message within 1 minute.
- Contains studio address, class time and cancellation rule.
- **Source:** G2 and G4 abandoned bookings after unanswered DMs.

## R5: No overbooking
- Bookings never exceed seats released, including two people booking the last seat at the same moment.
- The class shows full as soon as the last seat goes.
- **Source:** REPORTED need for a certain place (G2, G4 lost bookings waiting for DM replies); a sold-twice seat would break owner trust (Owners A–E, `user-feedback.md` §2).

## R6: Cancellation terms stated up front
- Rule shown before confirming. **Pilot default:** free cancellation up to 3 h before; confirm with the pilot owner.
- Goer can cancel from the confirmation link; the seat reopens.
- **Source:** DECISION (3 h default, to confirm with the pilot owner); owners need to plan the room (Owners A–E, `user-feedback.md` §2).

## Safe failure (for the demo)
Booking a full class, or as a member, fails with a clear message and changes nothing.

## Out of scope
Online payment, reminders, no-show follow-up, discounts, AI anywhere in this flow.
