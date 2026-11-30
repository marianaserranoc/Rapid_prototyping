# Brief: task group 8 · Pilot features

**Spec:** `specs/2026-11-29-pilot-features/` (R19–R24) · **Written:** 29 Nov 2026 · **Lead agent:** Claude (Opus 5.5) · **Human reviewer:** _name_ (fill in)

## Goal
Make the Phase 2 pilot measurable and keep owners releasing seats: "who came?" email to the owner (R19), team dashboard (R20), one-question feedback after class (R21), next classes + "came back" (R22), weekly repeat (R23), waitlist (R24). Email only, no SMS.

## Allowed to touch
`prototype/supabase/schema.sql`, `prototype/supabase/undo.sql`, `prototype/supabase/cron.sql`, `prototype/supabase/functions/notify/index.ts`, `prototype/web/*` (incl. new `team.html`), `prototype/tests/*`, `prototype/ground-truth/*`, `prototype/README.md`.
**Not allowed:** secrets in Git (the cron reads the webhook secret from Vault); holding seats for the waitlist; showing pilot numbers to anyone outside `team_member`; calling server-only functions from the web.

## Test first
GT-P01 to GT-P12 (database) and GT-N10 to GT-N14 (emails) written before the code.

## Done when
- [ ] 68/68 database cases, 14/14 message cases, browser run passes
- [ ] Each email goes once: thank-you per booking, "who came?" per class, waitlist per person
- [ ] Schema re-run and `undo.sql` tested on a database with data
- [ ] Setup steps (team emails, notify redeploy, cron) in `prototype/README.md`

## Review checklist (human)
- Add your email to `team_member` and open `team.html`: do the numbers match the owner's report for the same week?
- Mark a booking as came: did the thank-you email arrive once, with Yes/No links that work?
- Fill a class, join the waitlist, cancel a booking: did the first person waiting get "a seat opened"?
