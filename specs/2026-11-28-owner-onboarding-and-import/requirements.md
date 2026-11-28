# Requirements: Owner onboarding, studio profile and Excel import (sub-feature 5)

**Added:** 28 Nov 2026 (`specs/decision-log.md`). **Why:** owners are solo operators who won't take on new admin (Owner E; `tech-stack.md`). Typing every class by hand is the main barrier to listing, and most keep their schedule in a spreadsheet or on paper.
**Evidence status:** STATED INTENT (owner interviews); the Excel route is a HYPOTHESIS to check with pilot owners.

## R11: Owner signs up with an invite code
- Owner enters the invite code from the Daba team, studio name, address, city (Casablanca or Rabat) and a 6–10 digit PIN.
- Wrong invite code: nothing is created. Weak PIN: refused.
- After sign-up the owner gets a private link to their studio space (link + PIN = sign in).

## R12: Owner edits the studio profile and places it on the map
- Name, address, city, cancellation rule.
- Location: tap the map, drag the pin, or "use my current location" (browser asks permission; refused or unavailable → clear message, map still works).
- Locations outside Morocco are refused. A studio without a location is never shown on the public map.

## R13: Owner adds classes by hand or imports an Excel/CSV schedule
- By hand: date, time, class name, category, coach, normal price, seats, length, show on map (on by default).
- Import: .xlsx or .csv, French or English column names (template provided: `web/daba-modele-cours.xlsx`). Excel date/time cells and dd/mm/yyyy dates are understood; category synonyms (boxe → boxing, danse → dance…) are mapped.
- Every row is checked before saving; the owner sees a preview with each problem next to its row (date, time, class, coach, price 1–5,000, seats 1–50, length 15–240, category, past date, duplicate).
- **All or nothing:** nothing is saved while any row has an error. Maximum 200 rows per import.
- The file is read in the browser with our own small reader (`web/xlsx-lite.js`), not the vulnerable `xlsx` 0.18.5 package.

## Out of scope
Recurring classes ("every Tuesday"), editing an imported class (withdraw and re-add), photos, multiple staff accounts, password reset (lost PIN: the team resets it in SQL).
