# Validation: Accounts and automatic confirmations

## Database (ground truth, `npm test`)
| ID | Check | Expected |
|---|---|---|
| GT-E01 | Signed-in account + invite code creates a studio | Created, listed in "my studios", owner email shown |
| GT-E02 | Wrong invite code | Refused, nothing created |
| GT-E03 | Not signed in: create studio, owner functions | Permission denied |
| GT-A01b, C06, D09, E06, F07 | Another studio's owner acts on this studio | Refused (`not_owner`) |
| GT-H01 | Signed-in goer books | Linked to account, email from account, details remembered, listed in my bookings |
| GT-H02 | Another account / no account asks for my bookings | Sees none / permission denied |
| GT-H03 | Guest gives an email; bad email | Stored lower-case; refused |
| GT-H04 | Save profile; bad phone | Saved; refused |
| GT-H05 | Direct read of profile, message log, studio table | Denied |
| GT-H06 | Public or signed-in user calls the server-only message functions | Permission denied |

## Messages (`tests/notify-test.sh`, real function code against stand-ins)
| ID | Check | Expected |
|---|---|---|
| GT-N01 | Call without the webhook secret | 401 |
| GT-N02 | New booking | Goer email + goer WhatsApp + owner email |
| GT-N03 | Goer email | Ticket link, time, address |
| GT-N04 | Owner email | First name, last 3 digits only |
| GT-N05 | WhatsApp | Goer's number in international format |
| GT-N06 | Guest without email; studio without owner account | Those skipped (reason logged); WhatsApp still sent |
| GT-N07 | Cancellation | Goer + owner emails, no WhatsApp |
| GT-N08 | Attendance change | Nothing sent |
| GT-N09 | Goer email fails | Logged as failed; owner still emailed |

## Browser run (`tests/run-e2e.sh`)
Owner creates an account (wrong invite refused), studio, classes; goer creates an account (short password refused), saves details, books with details filled in, sees "confirmation sent to …"; the goer's email, WhatsApp and the owner's email arrive; the same account on a second device (wrong password refused) sees the booking; a guest books with email, then cancels and both get cancellation emails; the owner signs out and back in.

## Live check (after setup, by the team)
| Check | Pass |
|---|---|
| Sign up on the live site with a real email | Confirmation email arrives (check spam) |
| Book a class with your email | Ticket email within 1 minute; owner email to the studio account |
| `select * from notification_log order by id desc` in Supabase | One row per message, status `sent` |

**Latest scored run:** `prototype/scores.md`.

## Planned: guest limit (R16 extension, 1 Dec, not built)
Cases to write before the code (not in `cases.json` yet, so not in the 68):
| Case | Expected |
|---|---|
| Guest books with a phone that has fewer than the limit (2–3) earlier guest bookings | Booked |
| Guest books with a phone that has reached the limit | Refused with `account_required`; booking as a signed-in account works |
| Signed-in account | Never limited |
