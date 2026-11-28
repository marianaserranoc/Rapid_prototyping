# Plan: Newcomer booking

| # | Task | Serves | Done when |
|---|---|---|---|
| B1 | `booking` record (class, first name, phone, booked at, status) | R3 | Reference bookings load |
| B2 | Booking page from a class link: details, full price, cancellation rule, name + phone, confirm | R3, R6 | GT-B01, GT-B05 pass |
| B3 | Atomic seat check-and-book (single database transaction / row lock) | R5 | GT-B02, GT-B03 pass, including the concurrent case |
| B4 | On-screen confirmation + message (WhatsApp link or SMS; TBD in `tech-stack.md`) | R4 | GT-B04 passes; T1 within 1 min, 5/5 |
| B5 | Cancel from confirmation link; seat reopens | R6 | GT-B06 passes |
| B6 | Rerun all A and B cases; record score | All | 100% pass, no A regressions |

**Brief:** `briefs/task-group-2.md`.
