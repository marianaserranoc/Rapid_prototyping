# Requirements: Demo payment step (sub-feature 6)

**Added:** 28 Nov 2026 (`specs/decision-log.md`). **Status:** DISCLOSED SIMULATION. Real payment in the prototype is "pay at the studio".
**Why not real payment yet:** Stripe does not support Moroccan merchant accounts; the Moroccan card gateway (CMI) requires a merchant contract with a bank. Handling money also adds legal and trust risk the pilot doesn't need (`tech-stack.md`).

## R10: Goer chooses how to pay
- After name and phone, the goer chooses **Pay at the studio** (default) or **Pay by card now (demo)**.
- The card option shows a striped "DEMO · No money is charged" banner on screen at all times.
- Card fields are checked on the phone only (Luhn, future expiry, 3–4 digit CVC). **They are never sent to the server or stored**, and are cleared after booking.
- The booking records only the choice (`studio` or `card_demo`). Ticket, My bookings and the owner's attendance list show it ("paid by card (demo)").
- The owner's report shows revenue as price × people who came, with a note that card payments are a demo.
- **Source:** DECISION (`decision-log.md`, 28 Nov): show the intended flow without real money. HYPOTHESIS that goers would prepay; Stripe doesn't serve Moroccan merchants.

## Out of scope
Real charges, refunds, deposits, payouts to studios, invoices.

## Next decision (not built)
If pilot owners want prepayment: compare CMI direct vs. a Moroccan payment aggregator (fees, settlement time, onboarding) and decide before any real money moves.
