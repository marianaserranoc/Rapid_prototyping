# Brief: task group 4 · Open-seats map

**Spec:** `specs/2026-11-28-open-seats-map/` (R9) · **Written:** 28 Nov 2026 · **Lead agent:** Claude (Opus 5.5) · **Human reviewer:** _name_ (fill in)
**Depends on:** task groups 1–3 passing.

## Goal
A newcomer opens one page, sees classes open to newcomers on a map of her city, and taps through to the normal booking page. Owners decide per class whether it appears.

## Allowed to touch
`schema.sql` (studio location, `listed`, `list_open_classes`, `owner_set_listed`, `owner_release` gets `p_listed default false`), `web/map.html`, the release form and class list in `web/owner.html`, `ground-truth/`.
**Not allowed:** changing booking (sub-feature 2), showing the map to anyone as "deals", sorting by price, any personal data on the map.

## Test first
GT-D01 to GT-D10 into `cases.json`; extend the runner with `expect_ids_in` / `expect_ids_not_in`.

## Done when
- [ ] 37/37 cases pass; mutation checks on the `listed` and seats-left filters fail as expected
- [ ] Browser run: owner ticks "show on the map", class appears, tap opens booking
- [ ] Tension with Owners C, D, E written in `requirements.md`, not hidden

## Review checklist (human)
- With the box unticked, does the class stay off the map? (GT-D08)
- Open the map's network response: any names or phones? (GT-D06)
- Would you defend the map to Owner C? If not, say so in the presentation.
