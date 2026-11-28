# Plan: Demo payment

| # | Task | Serves | Done when |
|---|---|---|---|
| P1 | `booking.payment` ('studio' / 'card_demo'); `book_seat(p_payment)` | R10 | GT-G01, GT-G02 |
| P2 | Static check: no card fields anywhere in the schema | R10 | GT-G03 |
| P3 | Payment step on the class page with demo banner and on-phone card check | R10 | Browser run: invalid card refused, valid card books, request body has no card digits |
| P4 | Payment shown on ticket, My bookings, owner attendance; revenue in report | R10, R8 | GT-C03 (revenue 900), browser run step 7 |
