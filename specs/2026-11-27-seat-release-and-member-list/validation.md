# Validation: Seat release and member list

*Written before building. Done only when every case passes on the reference data and again after the last change.*

## Ground-truth cases (known answers)
Stored as data in `prototype/ground-truth/` and run by the test script; scores go to `prototype/scores.md`.

| ID | Input | Expected | Req |
|---|---|---|---|
| GT-A01 | Owner releases 3 seats, Tue 11:00 Reformer, price 300 MAD | Class open, 3 seats, price shown = 300 | R1 |
| GT-A02 | Any code path that could change the price | Price stays exactly the owner's figure; no lower price anywhere | R1 |
| GT-A03 | 3 released, 1 booked, owner withdraws | 1 seat kept (booked), 2 withdrawn | R1 |
| ~~GT-A04~~ | ~~Member number checks the offer~~ | ~~No booking button; first-visit message~~ | ~~R2~~ |
| ~~GT-A05~~ | ~~New number checks the offer~~ | ~~Booking allowed~~ | ~~R2~~ |
| ~~GT-A06~~ | ~~Member of studio X checks studio Y's offer~~ | ~~Booking allowed (lists are per studio)~~ | ~~R2~~ |
| ~~GT-A07~~ | ~~`06 12 34 56 78` vs stored `212612345678`~~ | ~~Match~~ | ~~R2~~ |
| ~~GT-A08~~ | ~~`+212 612-345-678` vs stored `212612345678`~~ | ~~Match~~ | ~~R2~~ |
| ~~GT-A09~~ | ~~`00212612345678` vs stored `212612345678`~~ | ~~Match~~ | ~~R2~~ |
| ~~GT-A10~~ | ~~Empty or non-numeric input~~ | ~~Rejected with a clear message, no crash~~ | ~~R2~~ |
| ~~GT-A11~~ | ~~Owner removes a number, then it checks the offer~~ | ~~Booking allowed~~ | ~~R2~~ |

*Struck rows: retired 28 Nov with R2 (newcomers-only rule); they are no longer in `cases.json`. Phone normalisation is still exercised by bookings with `+212` numbers.*

## Timed and real-user checks
| # | Check | Pass |
|---|---|---|
| T2 | Owner releases seats on a real phone | Under 2 min, first try, no help |
| U1 | Pilot owner (D or E) releases seats for one real class | Completes it and says they would do it again |

## Must be trusted
GT-A02 (full price only) and GT-A01b (only the studio's own account can release). GT-A04 (regulars never see the offer) was **retired on 28 Nov** with the newcomers-only rule (`decision-log.md`).

**Latest scored run:** `prototype/scores.md` · detail in `prototype/ground-truth/last-run.json` · mutation proof in `prototype/tests/mutation-checks.md`.
