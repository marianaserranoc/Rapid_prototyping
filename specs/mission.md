# Mission — version 0.3 (1 Dec 2026)

*Read by every agent session. Signed off by the team: Leen Hussein, Yassin Hamed, Yacine Bakkoury, Karim Shaalan, Sofía Abadía, Khaled Hamawi and Mariana Serrano, 30 Nov 2026 (v0.2). v0.3 adds the 1 Dec row on guest bookings and records the fee as validated with owners. Each line is marked with its claim status: EVIDENCE (traced to a source file), DECISION (recorded team choice), MISSING (not yet known).*

| | Statement | Status | Source |
|---|---|---|---|
| **Purpose** | Help independent boutique studios in Casablanca and Rabat fill recurring off-peak seats with new people at full price. | EVIDENCE | `opportunity.md`, `user-feedback.md` (Owners A, C, D, E name their quiet slots) |
| **For whom** | Owners who set their own schedule (payer); goers with no studio commitment who have an unexpected free window or a friend inviting them to try (booker). | EVIDENCE | `JTBD.md` (G1, G2, G4, G5) |
| **Promise** | Owners never discount and always choose which seats go out; goers get a confirmed place in minutes with no package required. | DECISION | `ERRC.md` |
| **Core flow** | Owner releases chosen seats → goer sees the class and books → place confirmed instantly → studio marks attendance → owner sees **first visits and who came back** (R22). | DECISION | `ERRC.md` Create move; updated 29 Nov after Owner D (Round 2) |
| **Changed 28 Nov** | Anyone can book (newcomers-only rule removed); demo card payment added; owners self-onboard and import Excel. The first change goes against Owners C, D, E. | DECISION | `decision-log.md` |
| **Changed 29 Nov** | A 15% Daba fee is **shown** in the owner's report, not charged, and validated with Owners D and E on 29 Nov: both read it on their report and accepted it (points to settle: no-shows, regulars). Free cancellation until 3 h before class. Emails only (no SMS). Pilot features to measure Phase 2 (R19–R24). | DECISION; fee: EVIDENCE (Round 2, STATED by Owners D, E) | `decision-log.md`, `user-feedback.md` §6 |
| **Changed 1 Dec** | Anyone can book as a guest up to 2–3 times; after that an account is required (R16 extension). **Planned, not built**: today guest booking has no limit. | DECISION | `decision-log.md` |
| **Non-goals** | No discounts or price setting by us. No real payments in the prototype (goers pay at the studio; the card step is a labelled demo and the Daba fee is shown, not charged). No studio management software. No multi-studio subscription or credits in this phase (planned later, once studios and goers trust us: `pricing-and-metrics.md` §2). ~~No offers shown to existing members.~~ (dropped 28 Nov: anyone can book). | DECISION | `ERRC.md`, Owners B, C, D, E |
| **Success signal** | At least 2 extra attendees per off-peak class; at least 30% of trial goers rebook at full price within 6 weeks. | DECISION (proposed targets) | `goals.md` |
| **Answered (12 Oct)** | Removing the pack is a real barrier for newcomers: 16/25 reserved with no pack vs. 7/25 with a 3-class pack (+36 pp, p = 0.011). | EVIDENCE (reservations, not attendance) | `ab-test-results.md` |
| **Open** | Whether people who reserve actually attend and pay; whether trial goers return at full price; how much price and certainty matter on top of no-pack; whether owners prefer this to their own discovery packs. | MISSING | `experiment-card.md`, `open-gaps.md` |

**Working name:** Daba (Moroccan Darija for "now": book a class now, no pack)

