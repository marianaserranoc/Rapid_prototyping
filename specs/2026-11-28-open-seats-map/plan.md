# Plan: Open-seats map

| # | Task | Serves | Done when |
|---|---|---|---|
| M1 | Studio location (`city`, `lat`, `lng`) and per-class `listed` flag, off by default | R9 | Schema runs; GT-D08 passes |
| M2 | `list_open_classes(city, days)`: listed, open, future, seats left, located | R9 | GT-D01 to GT-D07 pass |
| M3 | `owner_set_listed` (PIN) and a "show on the map" checkbox and per-class switch on the owner page | R9, R1 | GT-D09 passes; browser run ticks the box |
| M4 | `web/map.html`: Leaflet map, time pins, city switch, day-grouped list linking to the booking page | R9 | Browser run: class appears on the map and opens the booking page |
| M5 | Rerun the full set (A–D) and the browser run | All | 37/37, no regressions |

**Brief:** `briefs/task-group-4.md`.
