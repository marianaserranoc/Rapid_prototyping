# Validation: Demo payment

| ID | Check | Expected |
|---|---|---|
| GT-G01 | Book with `card_demo` | Recorded; owner sees "card_demo" |
| GT-G02 | Book with "bitcoin" | Refused |
| GT-G03 | Schema mentions card number / CVC / expiry | Never |
| GT-G04 | My booking by token; unknown token | Found; nothing |
| Browser | Card 4242 4242 4242 4241 (fails Luhn) | "Check the number" message; no booking |
| Browser | Network request for the booking | Contains no card digits and no CVC |
| Browser | Demo banner | Visible whenever card is chosen |

**Latest scored run:** `prototype/scores.md`.
