# Brief: task group 1 · Seat release and member list

**Spec:** `specs/2026-11-27-seat-release-and-member-list/` (R1, R2) · **Written:** 27 Nov 2026 · **Lead agent:** Claude (Opus 5.5) · **Human reviewer:** Mariana Serrano

## Goal
An owner releases seats for one class at her own price and can withdraw unbooked seats; a member's phone number is refused the offer while a new number gets through.

## Read first
`AGENTS.md`, `specs/mission.md`, `specs/tech-stack.md`, the three files in the spec folder.

## Allowed to touch
`prototype/supabase/schema.sql` (studio, member, released_class, `normalize_phone`, `check_offer`, `owner_release`, `owner_withdraw`, `owner_member`, `owner_classes`), `prototype/web/owner.html` (Seats and Members tabs), `prototype/ground-truth/`.
**Not allowed:** any price logic other than storing the owner's figure; any AI call; any new table.

## Test first
1. Add GT-A01 to GT-A11 to `ground-truth/cases.json` from `validation.md`.
2. Run `npm test` → they fail (functions don't exist).
3. Build until they pass. Do not edit an expected answer to make a case pass; if a case looks wrong, stop and ask.

## Done when
- [ ] GT-A01 to GT-A11 pass; full set rerun, score in `prototype/scores.md`
- [ ] Owner page releases and withdraws on a 390 px screen
- [ ] Secret scan clean
- [ ] Row proposed for `evidence-log/ai-usage-log.md`

## Review checklist (human)
- Does any code path change `price_mad` after release? (should be none; GT-A02 static check)
- ~~Is the member check in SQL, not only in the page?~~ (retired 28 Nov with R2)
- Read `normalize_phone`: would a real Moroccan number from the pilot owner's list match?
