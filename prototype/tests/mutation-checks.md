# Mutation checks: do the tests catch real bugs?

*27 Nov 2026. A green score only means something if the tests fail when the code is wrong. We broke the code on purpose, ran `npm test`, and restored it.*

| # | What we broke | Requirement at risk | Case that failed | Result |
|---|---|---|---|---|
| M1 | Removed `for update` (row lock) from `book_seat`, plus a 50 ms pause to widen the race | R5 no overbooking | GT-B03 | **Caught**: run 1, both people got the last seat (2 succeeded, expected 1) |
| M2 | Deleted the server-side member check in `book_seat` | R2 regulars never see the offer | GT-B09 | **Caught**: a member calling the function directly was booked |
| M3 | Added `grant select on booking to anon` | Privacy, bounded permissions | GT-B08 | **Caught**: anon could read the booking table |
| M4 (28 Nov) | Removed the `listed` filter from `list_open_classes` | R9 owner opt-in | GT-D02, GT-D09 | **Caught**: unlisted classes appeared on the map |
| M5 (28 Nov) | Removed the seats-left filter | R9, R5 | GT-D03 | **Caught**: a full class stayed on the map |
| M6 (v2) | Import saves rows even when some have errors | R13 all-or-nothing | GT-F03 | **Caught** |
| M7 (v2) | Removed the invite-code check | R11 | GT-E02 | **Caught**: a stranger created a studio |
| M8 (v2) | Removed the duplicate check in imports | R13 | GT-F04 | **Caught** |
| M9 (v2) | Removed the PIN check from `owner_update_studio` | R12 | GT-E06 | **Caught**: another studio's PIN edited the profile |
| M1 rerun (v2) | Row lock removed again | R5 | GT-B03 | **Caught** |

| M10 (v3) | `owner_ok` only checks that someone is signed in, not that they own the studio | R11 | GT-A01b, C06, D09, E06, F07 | **Caught** |
| M11 (v3) | Owner functions also granted to the public | R11 | GT-E03, H02 | **Caught** |
| M12 (v3) | `my_bookings` returns everyone's bookings | R16 | GT-H01, H02 | **Caught** |

*M2 (member check) was retired with the newcomers rule on 28 Nov.*

Score after restoring the code: 51/51 database + 9/9 messages (v3, 28 Nov) (`prototype/scores.md`).

## Failures found by the ground-truth set while building (not injected)
| Date | Case that failed | What was wrong | Fix | Rerun |
|---|---|---|---|---|
| 29 Nov | GT-C10 (R17) | The first version decided whether a cancellation was "late" from the studio's **current** cutoff each time the report ran. When the case changed the cutoff from 3 h to 48 h, an earlier on-time cancellation turned into a charged late one | `booking.cancelled_late` is now set once, when the person cancels (`cancel_booking`), and the report reads it (`specs/2026-11-29-daba-fee/requirements.md`) | Whole set rerun: 56/56 (`prototype/scores.md`, 29 Nov 16:54 UTC) |

*Runs made before a fix was committed are not in `scores.md`, which logs one run per committed version; this table records them.*

## Bugs found by the browser run (`tests/e2e_demo.py`)
| Date | Bug | Fix | Verified by |
|---|---|---|---|
| 27 Nov | Switching FR → EN left warning messages (e.g. "class full") in French | `say()` now remembers the message code and re-renders it on language change | e2e step 4 |
| 27 Nov | Owner entered 11:00, goer saw 10:00: browser's Morocco timezone data disagreed with the fixed UTC+1 used when saving | Display uses the same fixed UTC+1 offset as saving (`common.js`); Ramadan limit logged in `tech-stack.md` | e2e step 3 asserts "11:00" |
| 28 Nov | Attendance tab used the class list from sign-in, so new bookings didn't appear | The tab reloads classes when opened (`owner.html`) | e2e step 7 |
| 28 Nov | Import preview table squeezed the "Add a class" form; the error column was off-screen | Grid columns `minmax(0,1fr)`; "To fix" column moved next to the row number | Screenshot review |
| 28 Nov | Two studios close together: the top map pin blocked taps on the one underneath | Pins rise on hover, and a tapped pin comes to the front (`map.html`) | Manual browser check |
| 30 Nov | The sample spreadsheets had classes dated 30 Nov 09:00, so after that hour the "bad" file showed 2 errors instead of 1 (the extra one: "in the past"). Test data, not a code bug | Sample dates moved 30 days later (`tests/fixtures-schedule-*.xlsx`) | Whole browser run passes again |
