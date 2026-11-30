# Brief: task group 6 · Accounts and automatic confirmations

**Spec:** `specs/2026-11-28-accounts-and-confirmations/` (R11 v3, R15, R16) · **Written:** 28 Nov 2026 · **Lead agent:** Claude (Opus 5.5) · **Human reviewer:** _name_ (fill in)

## Goal
Studios and goers have real accounts; every booking and cancellation automatically emails the goer and the owner (and WhatsApps the goer), with each message logged.

## Allowed to touch
`prototype/supabase/schema.sql`, `prototype/supabase/functions/notify/`, `prototype/web/*`, `prototype/tests/*`, `prototype/ground-truth/*`.
**Not allowed:** API keys or secrets in Git (they live in Supabase secrets); sending from the browser; showing one person's data to another; making accounts compulsory for booking.

## Done when
- [ ] 51/51 database cases, 9/9 message cases, browser run passes (at the time; 68/68 and 14/14 now)
- [ ] Schema upgrade tested on a copy of the v2 database: no data lost, safe to re-run
- [ ] Mutation checks M10–M12 caught
- [ ] Setup steps for Supabase, Brevo and Meta written in `prototype/README.md`

## Review checklist (human)
- Book on the live site with your own email: did both emails arrive? Is anything in them wrong for a Moroccan studio?
- In Supabase, run `select * from notification_log order by id desc limit 10`: does every row make sense?
- Try to open another person's ticket or bookings: can you?
