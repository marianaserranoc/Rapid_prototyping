# Validation: Open-seats map

## Ground-truth cases
| ID | Input | Expected | Req |
|---|---|---|---|
| GT-D01 | Listed open class | On the map with studio name, location, price 300, 3 seats | R9 |
| GT-D02 | Class not listed by the owner | Not on the map | R9 |
| GT-D03 | Listed class gets its last seat booked | Disappears from the map | R9, R5 |
| GT-D04 | Owner withdraws a listed class | Disappears | R9, R1 |
| GT-D05 | Past class, class beyond 7 days, studio without location | Not shown (the far class appears with a 31-day window) | R9 |
| GT-D06 | Map data | No names, phones or personal fields | Privacy |
| GT-D07 | City = Rabat | Only Rabat classes | R9 |
| GT-D08 | New release (v2) | On the map by default; owner can take a class off | R9, R1 |
| GT-D09 | Wrong PIN tries to list a class | Refused; class stays off the map | R9 |
| GT-D10 | Category = pilates | Only pilates classes | R9 |
| Browser | "Near me" | Explanation shown first; with permission, cards show km and sort by distance | R14 |

*R14 has no ground-truth case: "near me" runs only in the browser (the phone's location never reaches the server), so it is checked by hand and in the browser run. R18 was never used: the number was skipped when the pilot features were numbered R19–R24.*

## Mutation checks
Removing the `listed` filter fails GT-D02 and GT-D09; removing the seats-left filter fails GT-D03 (`prototype/tests/mutation-checks.md`).

## Real-user check (next round)
| Check | Pass | Fail → next move |
|---|---|---|
| A goer with a free hour finds and books a class from the map without help | Books in under 2 min | Keep link-only; drop the map |
| Owners D or E asked whether they'd list a class | At least one says yes for a specific class | Map stays off by default; revisit after the pilot |

**Latest scored run:** `prototype/scores.md`.
