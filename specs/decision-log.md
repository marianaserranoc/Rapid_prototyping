# Decision log

*One row per material decision: what, why, what evidence it rests on or goes against, and what would reverse it.*

| Date | Decision | Why | Evidence status | What would reverse it |
|---|---|---|---|---|
| 13 Oct 2026 | Continue to Phase 1 (build the skeleton) | A/B test: 16/25 no-pack vs 7/25 pack, +36 pp, p = 0.011 | EVIDENCE (`ab-test-results.md`) | Pilot shows reservations don't turn into attendance |
| 27 Nov 2026 | Supabase + plain web pages on GitHub Pages | Smallest stack the team can read and defend; row locks make "no overbooking" provable | DECISION (`tech-stack.md`) | Pilot needs native features (push, offline) |
| 28 Nov 2026 | Add an open-seats map (R9) | Help a goer with a free window find a class nearby | HYPOTHESIS: no goer asked for a map; goers find studios on Instagram (G2, G4) | Goers in the next round book from links and ignore the map |
| 28 Nov 2026 | **Drop the newcomers-only rule:** anyone can book; member list and "new vs regular" report removed | Team choice: simpler product, larger market, no member list for owners to maintain | **Goes against owner evidence:** Owners C, D and E said regulars must never see or get the offer, or it feels like a discount (`user-feedback.md`). Owner D values newcomers who return. | Owners in the pilot refuse to list classes, or regulars switch from packs to single Daba classes |
| 28 Nov 2026 | Add a **demo** card payment step (R10), clearly labelled; real payment stays "pay at the studio" | Show the intended flow. Stripe doesn't support Moroccan merchants; the Moroccan gateway (CMI) needs a bank merchant contract | DECISION. Disclosed simulation: no card data is sent or stored (GT-G03) | A pilot studio wants online prepayment → open a CMI merchant account (or a local aggregator), price the fees |
| 28 Nov 2026 | Owners sign up themselves (invite code), set their location on a map, and import schedules from Excel (R11–R13) | Owners are solo operators; most keep schedules in Excel or on paper; typing every class is the main barrier to listing | STATED INTENT: Owner A checks bookings on the phone; Owner E refuses extra admin (`tech-stack.md` evidence) | Pilot owners prefer to send us the schedule on WhatsApp |
| 28 Nov 2026 | Structure follows Motiva (Explore list/map + categories, class page, My bookings, Profile; owner dashboard) with Daba's colours | Reuse a structure already designed and reviewed for the same job | DECISION | — |
