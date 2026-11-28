# Tech Stack — version 0.4 (28 Nov 2026, evening)

*Evidence backs each need; the team chooses each tool. Not knowing yet is a decision to record, not hide.*

## Choices

| Layer | Current choice | Why (evidence or decision) | Status |
|---|---|---|---|
| Phase 0 test | A static two-version booking page on GitHub Pages (`booking-test/`), sending reservations to WhatsApp; one shared spreadsheet (Microsoft 365) to count them | Test the riskiest assumption before building anything (`experiment-card.md`) | **Done**: 16/25 vs. 7/25 (`ab-test-results.md`) |
| Goer surface | Mobile web app with Motiva's structure (Explore list/map + categories, class page, My bookings, Profile), opened from the map or a WhatsApp/Instagram link; no app to install | Goers discover on Instagram and book by DM (G2, G4); the A/B test ran on exactly this kind of page and 23 of 50 people reserved through it | **Decided** |
| Owner surface | Owner dashboard (`prototype/web/owner.html`): sign-up with invite code, Today, Classes (form + Excel import), Attendance, Report, Studio (profile + map pin); works on phone and laptop | Owners are solo operators who check bookings on their phone (Owner A); Owner E refuses anything that fills his class without him, so the owner does every release by hand | **Decided** (27 Nov) |
| Build tool for the First Working Skeleton | Plain HTML/JS pages + SQL functions, written with a coding agent (Claude) from the specs | Smallest stack the team can read line by line and defend; every rule lives in one SQL file that the ground-truth set tests directly. Lovable/Bolt rejected: harder to show a spec trail and to test the no-overbooking rule | **Decided** (27 Nov) |
| Data storage | Supabase (Postgres), free tier. Schema and every rule in `prototype/supabase/schema.sql` | Course default; row locks make R5 (no overbooking) provable (GT-B03); Row Level Security blocks direct table access | **Decided** (27 Nov) |
| Hosting | GitHub Pages, same as `booking-test/` | Free, already used for the A/B test page, deploys from the repo | **Decided** (27 Nov) |
| Map (R9) | Leaflet 1.9 (bundled in `web/vendor/leaflet/`) with CARTO Voyager tiles from OpenStreetMap data; attribution shown | Free, no API key, no account; enough for a pilot. Google Maps rejected: needs a billing account and a key | **Decided** (28 Nov). Check CARTO's free-use terms before any public launch |
| Payments | Real: pay at the studio. Plus a **demo** card step, labelled on screen, that records only the choice and never sends card data (R10) | Stripe doesn't support Moroccan merchants; the Moroccan gateway (CMI) needs a bank merchant contract; money adds legal and trust risk | **Decided** (28 Nov). Next decision: CMI direct vs. a local aggregator, if pilot owners want prepayment |
| Excel import | Own reader in the browser (`web/xlsx-lite.js`, built-in unzip) + downloadable template | The usual `xlsx` 0.18.5 npm package has known vulnerabilities (prototype pollution, ReDoS); the fixed version isn't on npm | **Decided** (28 Nov) |
| Accounts | Supabase Auth, email + password, email confirmation and password reset. Owners: required, plus the invite code to create a studio. Goers: optional | Built into Supabase, free; no extra service to secure | **Decided** (v3). PIN retired. Phone/SMS login rejected: per-message SMS cost |
| Automatic confirmations | Edge Function `notify` (Deno, no libraries) triggered by a Database Webhook on `booking`; email via **Brevo** API; WhatsApp via **Meta WhatsApp Cloud API**; every attempt in `notification_log` | Server-side so it can't be skipped or faked by the page; Brevo free tier (300 emails/day) needs no domain; Meta has a free test number | **Decided** (v3). Limits below |
| Auth emails (sign-up, reset) | Supabase Auth through Brevo SMTP | Supabase's built-in sender only reaches the project's own team | **Decided** |
| Location | Goer "near me": browser geolocation, used on the phone only, never sent. Owner: tap/drag a pin or use device location; stored as lat/lng | Sort by distance without collecting location data | **Decided** |
| Confirmation | Instant on-screen confirmation + one tap to send it to the goer's own WhatsApp (pre-filled `wa.me` message with time, address, cancellation rule and cancel link) | Certainty of a place is a named barrier: G2 and G4 both gave up when a DM went unanswered | **Decided. Disclosed limit:** the message is goer-initiated, not sent automatically. Automatic sending needs a WhatsApp Business API provider (e.g. Twilio) and a verified sender: next step if the pilot shows people miss confirmations |
| Interface language | French by default, English toggle | French is the working language of Casablanca/Rabat studios; English for the course demo | Decided for the pilot. **TBD:** Arabic/Darija, ask pilot users |
| Personal data | First name and phone number only; consent at booking; deleted after the pilot | Morocco's personal-data law (Law 09-08, overseen by the CNDP) | Decided: minimise. **TBD:** confirm obligations |

## AI Fit Decision — where AI belongs and where it does not

| Step | Who does it | Why |
|---|---|---|
| Releasing seats, setting price and seat limit | **Owner (person)** | Owner control is a condition of adoption (Owners B, C, D, E) |
| Showing the offer only to new clients | **Code (rule)** | Must be exact: a regular seeing the offer turns it into a visible discount (Owners C, D, E) |
| Booking, seat count, confirmation | **Code (rule)** | Must never double-book or guess; deterministic and testable |
| Marking attendance | **Owner or studio staff (person)** | Only the studio knows who walked in |
| New vs. regular report | **Code (rule)** | A count, not a judgement |
| Drafting outreach and reminder messages | **AI, reviewed by a person** | Saves team time; a person approves every message before sending |
| Summarising interview notes and open feedback | **AI, verified against the notes** | Logged in `ai-usage-log.md` |
| Rehearsing persona reactions | **AI (Persona Agent)** | Rehearsal only, never evidence (`agents/persona-agent.md`) |

**Rule:** AI never touches price, seat release, booking, or who sees an offer. In the prototype, those are rules or people.

## Security controls (rubric: no secrets, bounded permissions, untrusted input handled)
| Control | How | Proof |
|---|---|---|
| No direct table access | RLS on all seven tables, no policies; anon can execute 5 public functions, signed-in accounts 15 more; 2 message functions are server-only | GT-B08 (anon `select` on `booking` is denied); mutation M3 in `prototype/tests/mutation-checks.md` |
| Rules enforced on the server, not the page | Seat count, price, import validation and payment values live in SQL, not JS | GT-B02, GT-F03, GT-G02 |
| No card data | Card fields have no name, are checked on the phone and cleared; the booking stores only `studio` / `card_demo` | GT-G03; browser run checks the request body |
| Strangers can't create studios | Invite code checked inside `owner_signup` | GT-E02; mutation M7 |
| No overbooking under concurrency | `select … for update` on the class row | GT-B03, 20 concurrent runs; mutation M1 |
| Owner actions need the owner's account | Every owner function checks `auth.uid()` = `studio.owner_id`; not callable at all without signing in | GT-A01b, C06, D09, E03, E06, F07; mutations M10, M11 |
| Goers see only their own bookings | `my_bookings()` filters on `auth.uid()`; tickets by private token | GT-H02; mutation M12 |
| Message function can't be abused | Requires the webhook secret header; secrets only in Supabase; reads data through server-only functions | GT-N01, GT-H06 |
| Untrusted input | Phone normalised and length-checked; names trimmed; seats 1–50; price 1–5,000; location inside Morocco; import rows validated one by one; max 200 rows; page output escaped (`esc()`) | GT-B05, GT-E05, GT-F05, GT-F06 |
| Data minimisation | First name + phone only; public functions never return them; owner sees first name + last 3 digits | GT-B08 |
| No secrets in Git | `.gitignore` for `.env`; only the publishable (anon) key in `web/config.js`, which is public by design; secret scan | `node prototype/tests/secret-scan.mjs` |

## Run, undo and backup
| | Steps |
|---|---|
| **Run (deploy)** | 1. Supabase → new project → SQL editor → run `prototype/supabase/schema.sql`. 2. Set the owner invite code (SQL in `prototype/README.md`; never commit it). 3. Put the project URL and publishable key in `prototype/web/config.js`. 4. Push; GitHub Pages serves `prototype/web/`. 5. Owners sign up themselves at `owner.html`. |
| **Run (local, no Supabase)** | `cd prototype && npm install`, then `npm test` (ground truth) and `node tests/dev-server.mjs` + `python3 tests/e2e_demo.py` (browser run). Needs a local Postgres. |
| **Undo** | Run `prototype/supabase/undo.sql` (drops all Daba tables and functions); revert `config.js`. The A/B test page in `booking-test/` is unaffected. |
| **Backup demo** | `prototype/demo/` screenshots of the full story from `tests/e2e_demo.py`; record a screen video before the defence. |

## Known limits (stated, not hidden)
- **Ramadan:** Morocco moves to UTC+0. Times are saved and shown at UTC+1; during Ramadan the owner must enter times one hour later, or we add a timezone switch.
- **PIN brute force:** no rate limit yet. Acceptable for a 2–3 studio pilot with 6+ digit PINs; add a lockout before more studios.
- **Confirmation is goer-initiated on WhatsApp** (see table above).
- **No automated return-visit tracking** across weeks (roadmap Phase 4).
- **Anyone can book (28 Nov):** the newcomers-only rule was removed by team decision, against Owners C, D, E (`decision-log.md`).
- **Card payment is a demo:** no money moves.
- **Invite code is shared:** anyone with it and an account can create a studio (max 3 per account); rotate it after the pilot.
- **WhatsApp test number:** Meta's free test number only messages up to 5 phone numbers registered in Meta, using the `hello_world` template unless a custom template is approved. The temporary access token expires after 24 h; a permanent token needs a Meta Business system user.
- **Email:** Brevo free plan, 300 emails/day; sending from a Gmail address may land in spam. A custom domain fixes this.
- **Existing demo studios have no owner account**, so their bookings email only the goer.
- **CARTO tiles:** free for low traffic; check terms before a public launch.
- **Demo studios:** `supabase/demo-seed.sql` adds fictional studios labelled "(démo)" for the presentation. Not evidence; remove with `demo-unseed.sql` before a real pilot.

## Run rules
- One repository; specs in `specs/` are the source of truth for what gets built.
- No secret keys, database passwords, PINs or phone numbers in Git. The Supabase publishable (anon) key is the one exception: it is public by design and grants nothing beyond the 11 functions.
- Commit small, with a message saying which requirement it serves.
- Every phase ends with the checks in that feature's `validation.md` passing.
