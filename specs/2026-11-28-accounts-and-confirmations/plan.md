# Plan: Accounts and automatic confirmations

| # | Task | Serves | Done when |
|---|---|---|---|
| A1 | Schema v3, safe to re-run: `studio.owner_id`, `booking.user_id/email`, `profile`, `notification_log`; owner checks on `auth.uid()`; owner functions only for signed-in accounts | R11, R16 | GT-E01–E06, GT-H01–H05; upgrade keeps all existing data |
| A2 | `notification_payload` + `log_notification`, callable only by the server | R15 | GT-H06 |
| A3 | Edge Function `notify` (no libraries, fetch only): Brevo email to goer and owner, WhatsApp template to goer, everything logged | R15 | GT-N01–N09 (`tests/notify-test.sh`) |
| A4 | Shared sign-in / sign-up / reset component (`web/auth.js`); goer Profile; owner landing → create studio | R11, R16 | Browser run |
| A5 | Booking step: prefill from account, guest email field; ticket says where the confirmation went | R15, R16 | Browser run |
| A6 | Local stand-ins: Supabase Auth + database webhook in `tests/dev-server.mjs`; full chain in `tests/run-e2e.sh` | All | Browser run sees each email and WhatsApp arrive |
| A7 | Mutation checks M10–M12 | All | Caught |

**Brief:** `briefs/task-group-6.md`.
