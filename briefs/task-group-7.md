# Brief: task group 7 · Daba fee in the owner's report

**Spec:** `specs/2026-11-29-daba-fee/` (R17) · **Written:** 29 Nov 2026 · **Lead agent:** Claude (Opus 5.5) · **Human reviewer:** Yacine Bakkoury, Khaled Elhamawi

## Goal
The owner's weekly report shows what Daba would charge (15% of the price of every Daba booking that came, didn't show, or cancelled late) and what the studio keeps, clearly marked "not charged during the pilot". Free cancellation until the studio's cutoff (default 3 h); no cancelling after the class starts.

## Allowed to touch
`prototype/supabase/schema.sql` (`studio.daba_fee_pct`, `studio.cancel_cutoff_hours`, `booking.cancelled_at`, `booking.cancelled_late`, `is_first_visit`, `cancel_booking`, `owner_summary`, `owner_bookings`), `prototype/web/owner.html`, `owner-strings.js`, `class.html` (cancel message), `prototype/ground-truth/*`.
**Not allowed:** changing any price a goer sees; charging or billing anyone; letting owners edit the rate from the web.

## Test first
GT-C07 to GT-C11 written before the code (reference week: 3 came, 1 no-show → 4 charged × 45 MAD = 180 MAD).

## Done when
- [ ] GT-C07–C11 pass; full set passes (56/56 on 29 Nov; 68/68 after task group 8)
- [ ] A cutoff change never re-labels an earlier on-time cancellation (GT-C10)
- [ ] Schema re-run on existing data keeps every studio and booking
- [ ] Report says "not charged during the pilot" in EN and FR

## Review checklist (human)
- Recompute the reference week by hand: do you get 180 MAD fee and 720 MAD kept?
- Read the report as an owner: is it clear nothing is charged yet?
- Round 2 (29 Nov): Owners D and E accepted the fee, with comments on no-shows (D) and regulars (E). Are those logged as B9?
