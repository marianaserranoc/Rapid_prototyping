# Plan: Daba fee on every Daba booking (R17)

*Title updated 1 Dec: the fee started as "per first visit" and was changed on 29 Nov to every booking that came, didn't show or cancelled late (`requirements.md`). Step 7 done on 29 Nov: 15% accepted by Owners D and E.*

| # | Task | Where |
|---|---|---|
| 1 | Write GT-C07–C09 before code | `prototype/ground-truth/cases.json` |
| 2 | Add `studio.daba_fee_pct` (default 15, 0–50), safe to re-run | `prototype/supabase/schema.sql` |
| 3 | `owner_summary`: first visits, Daba fee, you keep, per class and per week | `schema.sql` |
| 4 | `owner_bookings`: `first_visit` flag per booking | `schema.sql` |
| 5 | Report: three new KPIs, two new table columns, "not charged in the pilot" note; Attendance: "first visit" label | `prototype/web/owner.html`, `owner-strings.js` (EN + FR) |
| 6 | Run `npm test`; all cases pass | `prototype/scores.md` |
| 7 | Pilot: show owners the report and ask about the rate (U5) | `evidence-log/user-feedback.md` |
