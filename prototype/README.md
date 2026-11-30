# Daba: working prototype (v3, 28 Nov 2026)

One critical feature, *booking a quiet class at full price*, built as end-to-end sub-features. The structure follows Motiva; the colours are Daba's.

| # | Sub-feature | Spec | Screen | Ground-truth cases |
|---|---|---|---|---|
| 1 | Seat release (R1; R2 removed 28 Nov) | `specs/2026-11-27-seat-release-and-member-list/` | `owner.html` → Classes | GT-A01–A03 |
| 2 | Booking (R3–R6) | `specs/2026-11-27-newcomer-booking/` | `class.html?c=…` | GT-B01–B08, B10 |
| 3 | Attendance and report (R7, R8) | `specs/2026-11-27-attendance-and-summary/` | `owner.html` → Attendance, Report | GT-C01–C06 |
| 4 | Explore: list, map, near me (R9, R14) | `specs/2026-11-28-open-seats-map/` | `index.html` | GT-D01–D10 |
| 5 | Owner sign-up, studio location, Excel import (R11–R13) | `specs/2026-11-28-owner-onboarding-and-import/` | `owner.html` | GT-E01–E06, GT-F01–F07 |
| 6 | Demo card payment (R10, disclosed simulation) | `specs/2026-11-28-demo-payment/` | `class.html` → Payment | GT-G01–G04 |
| 7 | Accounts + automatic confirmations (R11 v3, R15, R16) | `specs/2026-11-28-accounts-and-confirmations/` | `profile.html`, `owner.html`, emails, WhatsApp | GT-E01–E06, GT-H01–H06, GT-N01–N09 |
| 8 | Daba fee (R17, proposed, not charged) | `specs/2026-11-29-daba-fee/` | `owner.html` → Report | GT-C07–C11 |
| 9 | Pilot features: who-came email, team dashboard, feedback, next class / came back, weekly repeat, waitlist (R19–R24) | `specs/2026-11-29-pilot-features/` | `owner.html`, `class.html`, `team.html`, emails | GT-P01–P12, GT-N10–N14 |

Decisions and the evidence each rests on or goes against: `specs/decision-log.md`.

## Pages
| Page | Who | What |
|---|---|---|
| `index.html` | Anyone | Explore: list/map, Casablanca/Rabat, near me, categories |
| `class.html?c=<id>` | Anyone | Class, mini map, directions, booking, payment, ticket (`?t=<token>` reopens a ticket) |
| `bookings.html` | Anyone | Tickets booked on this phone |
| `profile.html` | Anyone | Account (sign in / create / reset password, saved details), language, default city, location, privacy |
| `team.html` | Daba team | Pilot dashboard across studios vs. the Phase 2/4 targets (R20). Only emails in the `team_member` table |
| `owner.html` | Studio owner | Account → create studio (invite code), Today, Classes (form + Excel import), Attendance, Report, Studio (location, email notifications) |

## What's here
```
prototype/
├── supabase/schema.sql      every rule: 7 tables (RLS, no policies), public/account/server functions; safe to re-run
├── supabase/functions/notify/index.ts   Edge Function: confirmation emails + WhatsApp, logged
├── supabase/undo.sql        removes all of it (any version)
├── supabase/demo-seed.sql   7 fictional "(démo)" studios for the presentation map (+ demo-unseed.sql)
├── web/                     the pages above + style.css, common.js, strings, xlsx-lite.js, Excel template
├── ground-truth/            reference data + 51 cases with known answers + last run
├── tests/
│   ├── run-ground-truth.mjs scores every case as the anon role → scores.md
│   ├── e2e_demo.py          browser run of the whole story (also makes demo/ screenshots)
│   ├── fixtures-schedule-*.xlsx  real Excel files the browser run uploads (one valid, one with an error)
│   ├── dev-server.mjs       local stand-in for Supabase (database API, Auth, webhook) + email/WhatsApp capture
│   ├── notify-test.sh       runs the real notify function against stand-ins
│   ├── secret-scan.mjs      no secrets or phone numbers in Git
│   └── mutation-checks.md   proof the tests catch real bugs
├── tools/make-template.py   builds web/daba-modele-cours.xlsx
├── scores.md                every scored run, with commit
├── demo/                    backup demo screenshots
└── cost-benchmark.md
```

## Demo story (3 minutes)
1. **Owner** opens `owner.html`, creates the studio with the invite code (a wrong code is refused: safe failure), taps "use my current location" to place it on the map.
2. Adds one class by hand, then **imports a week from Excel**. A file with one bad price is stopped with the error on that row (safe failure); the fixed file imports.
3. **Goer** opens `index.html`, taps **Near me** (Daba explains before the phone asks), sees classes sorted by distance, switches to the **map**, opens a class.
4. Books: first name + phone → **pay at the studio** or **demo card** (striped DEMO banner; a wrong card number is refused). Gets a ticket, sends it to WhatsApp, sees it in **My bookings**.
5. The class fills; the next person sees "This class is full" (safe failure).
6. **Owner** marks who came; the **report** shows fill rate and revenue.

## Deploy (Supabase + GitHub Pages)

### A. Database and website (done 28 Nov for project `xbatdsrcvqoutxnllxvf`)
1. Supabase → SQL editor → run `supabase/schema.sql`. **Safe to re-run**: it upgrades an existing Daba database in place and keeps its data.
2. Owner invite code (choose your own, never commit it):
   `insert into app_setting values ('owner_invite', extensions.crypt('YOUR-CODE', extensions.gen_salt('bf'))) on conflict (key) do update set value_hash = excluded.value_hash;`
3. Optional demo map: run `supabase/demo-seed.sql` (replace `DEMO-PIN`); remove with `demo-unseed.sql`.
4. Project URL + publishable key in `web/config.js` (never the secret key). Hosting: netlify.com → *Add new project → Import from GitHub* → this repo → Deploy (settings come from `netlify.toml`; nothing to fill in). GitHub Pages (`main` / root) stays as a backup. Below, `SITE` = your Netlify address, e.g. `https://daba.netlify.app`.

### B. Accounts (Supabase Auth)
1. **Authentication → URL Configuration**: Site URL `SITE/`; Redirect URLs: add `SITE/**` (and `https://marianaserranoc.github.io/Rapid_prototyping/prototype/web/**` if you keep the backup).
2. **Authentication → Emails → SMTP Settings** → enable custom SMTP: host `smtp-relay.brevo.com`, port `587`, username = Brevo SMTP login, password = Brevo SMTP key, sender = your verified Brevo sender, name `Daba`. (Without this, Supabase only emails the project's own team.)
3. **Authentication → Sign In / Providers → Email**: keep *Confirm email* on; minimum password length 8.

### C. Automatic confirmations (Edge Function + webhook)
1. **Edge Functions → Deploy a new function → Via Editor** → name `notify` → paste `supabase/functions/notify/index.ts` → Deploy. In the function's **Settings**, turn **Verify JWT / Enforce JWT verification OFF** (the webhook secret protects it).
2. **Edge Functions → Secrets** → add: `WEBHOOK_SECRET` (any long random text), `BREVO_API_KEY`, `SENDER_EMAIL` (verified in Brevo), `APP_URL` = `SITE` (no trailing slash; used for the links inside emails).
3. **Database → Webhooks** (enable if asked) → *Create a new hook*: name `booking_notify`, table `booking`, events **Insert** and **Update**, type **HTTP Request**, method **POST**, URL `https://xbatdsrcvqoutxnllxvf.supabase.co/functions/v1/notify`, headers `Content-Type: application/json` and `x-webhook-secret: <same WEBHOOK_SECRET>`.
4. Test: book a class on the live site with your email → check your inbox (and spam). In SQL: `select * from notification_log order by id desc limit 10;`

### C2. Pilot features (29 Nov: R19–R24)
1. **SQL Editor:** run `supabase/schema.sql` again (safe to re-run; keeps data). Then add the team: `insert into team_member (email) values ('you@example.com'), ('teammate@example.com');`
2. **Edge Functions → notify:** paste the new `supabase/functions/notify/index.ts` and deploy again. The webhook from step C already sends the "came" and "cancelled" updates it needs.
3. **"Who came?" email every 15 min:** follow `supabase/cron.sql` (turn on pg_cron + pg_net, put the webhook secret in Vault as `daba_webhook_secret`, run the file once).
4. Open `team.html` signed in with a team email.

### D. WhatsApp (Meta Cloud API, optional)
1. developers.facebook.com → My Apps → Create app → *Business* → add **WhatsApp** → *API Setup*.
2. Under "To", add and verify up to 5 phone numbers that will receive messages (the free test number can't message anyone else).
3. Copy the **Phone number ID** and the **temporary access token** (expires after 24 h; for the presentation, generate it the same day, or create a permanent token with a Business system user).
4. Edge Functions → Secrets: `WHATSAPP_PHONE_ID`, `WHATSAPP_TOKEN`. Optional: `WHATSAPP_TEMPLATE` + `WHATSAPP_LANG` for an approved custom template with 4 body variables (name, class, when, studio); otherwise Meta's `hello_world` template is sent.
5. Each booking then WhatsApps the goer's number if it's one of the verified ones; others are logged as failed.

**Undo:** `supabase/undo.sql` removes the tables and functions; delete the webhook and the `notify` function in the dashboard, and stop the scheduler with `select cron.unschedule('daba-tick');`.

## Test locally (no Supabase needed)
Needs Node 18+, Python 3 with Playwright and openpyxl, and a local Postgres.
```bash
cd prototype && npm install
export DATABASE_URL=postgres://user:pass@localhost:5432/daba_test   # a throwaway local database
npm test                                   # 51 database cases → scores.md
tests/notify-test.sh                       # 14 message cases (needs deno)
tests/run-e2e.sh demo                      # full browser run: accounts, booking, emails, WhatsApp (stand-ins)
node tests/secret-scan.mjs                 # no secrets / phone numbers
```
For the local server, create `web/config.local.js` with `window.DABA_CONFIG = { url: "http://localhost:8787", anonKey: "local-dev" };` (git-ignored).
