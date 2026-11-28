# Validation: Owner onboarding and import

| ID | Input | Expected | Req |
|---|---|---|---|
| GT-E01 | Valid invite, name, address, city, PIN 246810 | Studio created; owner can sign in | R11 |
| GT-E02 | Wrong invite code | Refused; no studio created | R11 |
| GT-E03 | PIN "1234" or "abcdef" | Refused (6–10 digits) | R11 |
| GT-E04 | Owner sets location for a studio without one | Its classes appear on the map at that point | R12, R9 |
| GT-E05 | Location in Madrid | Refused | R12 |
| GT-E06 | Another studio's PIN edits the profile | Refused | R12 |
| GT-F01 | Valid 3-row file, check only | "valid", nothing saved | R13 |
| GT-F02 | Valid file, import | 3 saved; the row marked "no" is off the map | R13 |
| GT-F03 | Row 2 has price 0, import | Error on row 2 / price; **nothing** saved | R13 |
| GT-F04 | Same class twice | Row 2 flagged duplicate | R13 |
| GT-F05 | Past date, 25:61, "zumba", 99 seats | Each flagged on its row and field | R13 |
| GT-F06 | 201 rows | Refused | R13 |
| GT-F07 | Wrong PIN | Refused | R13 |

**Browser run** (`tests/e2e_demo.py`): wrong invite → refused; sign-up; location from the device; class by hand; a real .xlsx with one bad row is stopped with the error shown on that row; the fixed file imports 3 classes.

**Real-user check (next round):** a pilot owner imports their own schedule file without help. Fail → accept schedules by WhatsApp and import them for the owner.

**Latest scored run:** `prototype/scores.md`.
