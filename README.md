# Daba: working prototype (v2, 28 Nov 2026)

One critical feature, *booking a quiet class at full price*, built as end-to-end sub-features. The structure follows Motiva; the colours are Daba's.

| # | Sub-feature | Spec | Screen | Ground-truth cases |
|---|---|---|---|---|
| 1 | Seat release (R1; R2 removed 28 Nov) | `specs/2026-11-27-seat-release-and-member-list/` | `owner.html` → Classes | GT-A01–A03 |
| 2 | Booking (R3–R6) | `specs/2026-11-27-newcomer-booking/` | `class.html?c=…` | GT-B01–B08, B10 |
| 3 | Attendance and report (R7, R8) | `specs/2026-11-27-attendance-and-summary/` | `owner.html` → Attendance, Report | GT-C01–C06 |
| 4 | Explore: list, map, near me (R9, R14) | `specs/2026-11-28-open-seats-map/` | `index.html` | GT-D01–D10 |
| 5 | Owner sign-up, studio location, Excel import (R11–R13) | `specs/2026-11-28-owner-onboarding-and-import/` | `owner.html` | GT-E01–E06, GT-F01–F07 |
| 6 | Demo card payment (R10, disclosed simulation) | `specs/2026-11-28-demo-payment/` | `class.html` → Payment | GT-G01–G04 |

Decisions and the evidence each rests on or goes against: `specs/decision-log.md`.

## Pages
| Page | Who | What |
|---|---|---|
| `index.html` | Anyone | Explore: list/map, Casablanca/Rabat, near me, categories |
| `class.html?c=<id>` | Anyone | Class, mini map, directions, booking, payment, ticket (`?t=<token>` reopens a ticket) |
| `bookings.html` | Anyone | Tickets booked on this phone |
| `profile.html` | Anyone | Language, default city, location status, privacy, link to studio space |
| `owner.html` | Studio owner | Sign up / sign in, Today, Classes (form + Excel import), Attendance, Report, Studio |

## What's here
```
prototype/
├── supabase/schema.sql      every rule: 5 tables (RLS, no policies), 16 callable functions
├── supabase/undo.sql        removes all of it (any version)
├── supabase/demo-seed.sql   7 fictional "(démo)" studios for the presentation map (+ demo-unseed.sql)
├── web/                     the pages above + style.css, common.js, strings, xlsx-lite.js, Excel template
├── ground-truth/            reference data + 45 cases with known answers + last run
├── tests/
│   ├── run-ground-truth.mjs scores every case as the anon role → scores.md
│   ├── e2e_demo.py          browser run of the whole story (also makes demo/ screenshots)
│   ├── fixtures-schedule-*.xlsx  real Excel files the browser run uploads (one valid, one with an error)
│   ├── dev-server.mjs       local stand-in for Supabase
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

## Deploy (Supabase + GitHub Pages, about 15 minutes)
1. supabase.com → New project (EU region). **SQL editor** → paste and run `supabase/schema.sql`.
2. Set the owner invite code (choose your own; **never commit it**):
   ```sql
   insert into app_setting values ('owner_invite', extensions.crypt('YOUR-INVITE-CODE', extensions.gen_salt('bf')));
   ```
3. Optional, for the presentation map: run `supabase/demo-seed.sql` after replacing `DEMO-PIN` with a 6–10 digit PIN. Remove later with `demo-unseed.sql`.
4. Supabase → Project Settings → API: copy the **Project URL** and the **publishable / anon** key into `web/config.js`. Never the secret / service_role key.
5. Commit and push. GitHub → Settings → Pages → *Deploy from a branch* → `main` / root. Links:
   - Classes app: `https://marianaserranoc.github.io/Rapid_prototyping/prototype/web/`
   - Studio space: `https://marianaserranoc.github.io/Rapid_prototyping/prototype/web/owner.html`
6. Smoke test on a phone: create a studio with the invite code, place it, add a class, book it from another phone, mark attendance, read the report.

**Undo:** run `supabase/undo.sql`. **Lost owner PIN:** `update studio set owner_pin_hash = extensions.crypt('NEW-PIN', extensions.gen_salt('bf')) where id = '<studio id>';`

## Test locally (no Supabase needed)
Needs Node 18+, Python 3 with Playwright and openpyxl, and a local Postgres.
```bash
cd prototype && npm install
export DATABASE_URL=postgres://user:pass@localhost:5432/daba_test   # a throwaway local database
npm test                                   # ground-truth set → scores.md
psql $DATABASE_URL -f ground-truth/reference-data.sql
node tests/dev-server.mjs &                # local stand-in for Supabase on :8787
python3 tests/e2e_demo.py demo             # browser run + screenshots
node tests/secret-scan.mjs                 # no secrets / phone numbers
```
For the local server, create `web/config.local.js` with `window.DABA_CONFIG = { url: "http://localhost:8787", anonKey: "local-dev" };` (git-ignored).
