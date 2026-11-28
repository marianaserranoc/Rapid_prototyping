# Requirements: Seat release and member list (sub-feature 1 of 3)

**Part of:** the critical feature *off-peak seat booking* (`specs/roadmap.md`, Phase 1). Split from `specs/2026-10-12-off-peak-seat-booking/` on 27 Nov 2026; requirement numbers kept.
**Tests these assumptions:** 2.1 seen as different from discounting, 2.3 fits owner workflow (`evidence-log/assumptions.md`).
**Runs end to end when:** an owner releases seats for a real class at their own price, and a member's number is refused while a new number gets through.

## R1: Owner releases seats
*As an owner, I want to choose which off-peak seats to release, so that I stay in control of my schedule.*
- Owner selects a class (day, time, type, instructor) and a number of seats.
- Price is the studio's normal single-class price, entered by the owner. The system never suggests or applies a lower price.
- Owner can withdraw unbooked seats at any time; booked seats are kept.
- **Source:** Owners B, C (control as a condition of adoption).

## R2: Offer shown only to new clients · **REMOVED 28 Nov 2026**

> Team decision to let anyone book (`specs/decision-log.md`). This goes against Owners C, D and E; kept here so the trail shows what changed and why. Cases GT-A04–A11 and GT-B09 were retired; GT-B10 now checks that a former member number can book.

*As an owner, I want regulars not to see this offer, so that it never looks like a discount.*
- A goer enters a phone number before seeing booking options.
- If that number is on the studio's member list, the goer is told the class is for first-time visitors and sees no booking button.
- Owner can add or remove numbers from the member list.
- Numbers are compared after normalising (spaces, dashes, leading `+` / `00`, Moroccan `0` → `212`), so `06 12 34 56 78` and `+212612345678` match.
- **Source:** Owner C ("if regulars can see or get the same offer, it feels like a discount"); Owners D, E.

## Out of scope here
Booking itself (sub-feature 2), attendance and reporting (sub-feature 3), any discount, any AI in this flow.

## Open questions
- Who maintains the member list: the owner by hand, or a one-time import? **Default for the pilot:** owner pastes numbers once; TBD with Owner D.
