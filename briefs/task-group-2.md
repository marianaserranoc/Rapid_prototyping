# Brief: task group 2 · Newcomer booking

**Spec:** `specs/2026-11-27-newcomer-booking/` (R3–R6) · **Written:** 27 Nov 2026 · **Lead agent:** Claude (Opus 5.5) · **Human reviewer:** Mariana Serrano, Leen Hussein
**Depends on:** task group 1 passing.

## Goal
A newcomer opens a class link, enters phone then first name, taps once and is confirmed; the last seat can never be sold twice; cancellation reopens the seat.

## Allowed to touch
`schema.sql` (booking table, `get_class`, `book_seat`, `cancel_booking`), `web/index.html`, `web/strings.js`, `web/common.js`, `ground-truth/`.
**Not allowed:** payment, packs, discounts, reminders, AI in the flow, returning any goer's name or phone from a public function.

## Test first
GT-B01 to GT-B09 into `cases.json` before code. GT-B03 must run two real concurrent connections 20 times, not a simulated sequence.

## Done when
- [ ] GT-B01 to GT-B09 pass; A cases still pass (no regression)
- [ ] Mutation check: removing the row lock makes GT-B03 fail (`tests/mutation-checks.md`)
- [ ] Browser run: member refused, newcomer confirmed, class full (`tests/e2e_demo.py`)
- [ ] AI-usage row proposed

## Review checklist (human)
- Is the seat check and insert inside one locked transaction?
- Does the page show the price, cancellation rule and "no pack" **before** the confirm tap?
- Open `get_class` output in the browser network tab: any names or phones? (should be none)
