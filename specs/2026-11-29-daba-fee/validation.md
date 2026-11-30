# Validation: Daba fee on every Daba booking (R17)

## Ground-truth cases
Reference week (`ground-truth/reference-data.sql`, week of 16 Nov 2026, studio X, 300 MAD classes): 3 people came (all first visits), 1 no-show, 1 cancellation (on time).

| ID | Input | Expected | Req |
|---|---|---|---|
| GT-C07 | Weekly report on the reference week | 3 came + 1 no-show = 4 charged, fee 15%, Daba fee 180 MAD (4 × 45), you keep 720 MAD, first visits 3 | R17 |
| GT-C08 | Someone who already attended comes back to another class | Still charged: Daba fee 45 MAD, you keep 255; shown as not a first visit | R17 |
| GT-C09 | A no-show is charged | Fee stays 180 when the no-show is corrected to came; revenue rises to 1,200, you keep 1,020 | R17 |
| GT-C10 | Cancel before vs. after the cutoff | Before: free (`late` false). After: late cancellation, 45 MAD fee, no revenue. Changing the cutoff later doesn't re-label the first one | R17 |
| GT-C11 | Cancel after the class started | Refused (`past`) | R17 |

## Real-user checks (Phase 2 pilot)
| # | Check | Pass |
|---|---|---|
| U4 | Pilot owner reads the report | Explains "Daba fee" and "you keep" without help |
| U6 | Ask: "Would you pay Daba's fee for a no-show or a late cancellation, when the person didn't pay you?" | Record answers; if most say no, charge only people who came |
| U5 | Ask: "Would you pay this per new person who came?" at two rates (e.g. 10% and 15%) | At least 2 of 3 pilot owners say yes at one rate; record their exact words |

**Results (Round 2, 29 Nov, Owners D and E; `evidence-log/user-feedback.md` §6):** U4 **passed** (both read "Daba fee" and "you keep" alone). U5 **passed at 15%** (2 of 3 pilot owners accepted it; the second rate was not asked). U6 **open**: Owner D would not pay a fee for a no-show while goers pay at the studio.
