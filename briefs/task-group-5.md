# Brief: task group 5 · v2 rebuild (owner onboarding + import, demo payment, app structure modelled on Motiva, an earlier booking-app project by a team member)

**Specs:** `specs/2026-11-28-owner-onboarding-and-import/`, `specs/2026-11-28-demo-payment/`, `specs/2026-11-28-open-seats-map/` (v2) · **Decisions:** `specs/decision-log.md` (28 Nov)
**Written:** 28 Nov 2026 · **Lead agent:** Claude (Opus 5.5) · **Human reviewer:** Karim Shaalan

## Goal
Owners can onboard themselves and load a week of classes from Excel in minutes; goers explore by list, map or "near me", book, choose pay-at-studio or a clearly labelled demo card, and keep tickets in My bookings.

## Allowed to touch
`prototype/supabase/*`, `prototype/web/*`, `prototype/ground-truth/*`, `prototype/tests/*`, `prototype/tools/make-template.py`.
**Not allowed:** real payment processing; sending card data anywhere; saving part of an import; any discount; AI in the core flow; third-party spreadsheet libraries with known vulnerabilities.

## Test first
Retire member cases (GT-A04–A11, B09, D10); add GT-B10, GT-D08 (v2), GT-D10 (category), GT-E01–E06, GT-F01–F07, GT-G01–G04; run, see them fail, build.

## Done when
- [ ] 45/45 at the time (68/68 now, `prototype/scores.md`); mutation checks M6–M9 and M1 rerun caught
- [ ] Browser run (`tests/e2e_demo.py`) passes the full story, including "no card digits in the request"
- [ ] Decision to drop the newcomers rule written in `decision-log.md`, with the owner evidence it goes against

## Review checklist (human)
- Upload the bad template file yourself: is the error obvious to an owner?
- Open the booking request in the browser's network tab while paying by demo card: any card digits? (should be none)
- Can you defend "anyone can book" against Owner C's quote?
