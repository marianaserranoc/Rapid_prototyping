# Plan: pilot features (R19–R24)

| # | Task | Where |
|---|---|---|
| 1 | Write GT-P01–P12 and GT-N10–N14 before code | `prototype/ground-truth/cases.json`, `prototype/tests/notify_test.ts` |
| 2 | Schema: `created_at`, `nudged_at` on classes; feedback + `thanked_at` on bookings; `waitlist`, `team_member` tables; functions `owner_release(… p_weeks)`, `give_feedback`, `join_waitlist`, `claim_waitlist`, `claim_attendance_nudges`, `claim_thanks`, `pilot_metrics`; `owner_summary` came back | `prototype/supabase/schema.sql`, `undo.sql` |
| 3 | Emails: owner nudge (cron), thank-you + feedback + next classes (on "came"), seat opened (on cancel) | `supabase/functions/notify/index.ts`, `supabase/cron.sql` |
| 4 | Pages: repeat weeks + came back (owner), waitlist + feedback (class page), team dashboard | `prototype/web/` (EN + FR) |
| 5 | All suites pass; browser run | `npm test`, `tests/notify-test.sh`, `tests/run-e2e.sh` |
| 6 | Team: add your emails to `team_member`; set up the cron job; review | Supabase SQL editor |
