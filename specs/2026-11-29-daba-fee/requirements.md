# Requirements: Daba fee on every Daba booking, incl. no-shows and late cancellations (R17)

**Added:** 29 Nov 2026. **Status:** VALIDATED WITH OWNERS (Round 2, 29 Nov: Owners D and E accepted 15%). Shown, not charged, during the Phase 2 pilot.
**Round 2 (29 Nov):** both pilot owners read the fee correctly and **accepted it**. Comments to settle before charging: Owner D on no-shows ("15% is fine if the person actually comes. If they don't show up, I'm paying for nothing"), Owner E on regulars ("I'd rather pay per new person"). Options in `evidence-log/user-feedback.md` §6, backlog B9; the team decides before charging anything.
**Why:** Daba has no revenue model (`specs/roadmap.md`: "commission per filled seat vs. monthly fee"). This makes one model visible on real bookings, so owners can react to a concrete number before any money moves.
**Depends on:** R7 attendance, R8 weekly report.

## R17: Owner sees what Daba would charge
> **Changed 29 Nov 2026 (team):** the fee applies to **every** Daba booking where the person came, not only first visits. First visits are still counted and shown, as information for owners.

> **Changed 29 Nov 2026 (team):** no-shows and late cancellations are charged too.

- Daba's fee is a **percentage of the class price** for every Daba booking that is **attended**, a **no-show**, or a **late cancellation**. Cancelling before the cutoff is free.
- **Cutoff:** `studio.cancel_cutoff_hours`, default 3 (0–48). Whether a cancellation is late is fixed when the person cancels (`booking.cancelled_late`), so changing the cutoff later never re-labels old cancellations.
- A booking **can't be cancelled after the class has started** (the person becomes a no-show if they don't come).
- A first visit (shown, not used for the fee) means: no earlier booking with the same phone number at the same studio was marked **attended** (by class start time). No-shows and cancellations don't count as a visit (for first visits and came back); the fee rules are in the first bullet.
- The rate is stored per studio (`studio.daba_fee_pct`), default **15%**, allowed 0–50%. Owners cannot change it from the web page.
- The weekly report shows: revenue from attendees, **Daba fee**, **you keep** (revenue − fee) and **first visits**, per class and per week.
- The Attendance list marks people who would be on their first visit.
- The report says clearly that the fee is **not charged during the pilot**.

## Why this model
- Owners want proof before paying (Owner A, STATED INTENT); this charges only when Daba brought a person who actually came.
- Owners reject discounting (5 of 6, REPORTED/STATED); the class price stays exactly what the owner set: the fee comes from Daba's side of the bill, not a lower price.
- **Risk (goes against owner evidence):** since anyone can book (28 Nov), owners now pay Daba on regulars who book through Daba too. If regulars move from packs to Daba bookings, the studio pays a commission on clients it already had. Watch this in the pilot: first visits vs. all attended.
- Goers already find the price high (10 of 27 A/B decliners; G6), so the fee is **not** added to the goer's price.
- **Risk (no-shows):** with "pay at the studio", the studio receives nothing from a no-show or late cancellation but would still owe Daba the fee. Owners may refuse this unless goers prepay or pay a no-show fee, which needs real card payment (CMI, `decision-log.md` 28 Nov). Ask about it in the pilot (U6).

## Known limits
- First visits are matched by phone number only.
- 15% was set by the team on 29 Nov and **validated with both pilot owners** the same day (Owners D and E, Round 2, `user-feedback.md` §6). Open before charging: Owner D on no-shows, Owner E on regulars (would rather pay per new person).
- How Daba would collect (monthly invoice vs. prepaid balance) is **TBD**; nothing is billed in this version.

## Out of scope
Billing, invoices, payment collection, owner-editable rates, fees on goers.
