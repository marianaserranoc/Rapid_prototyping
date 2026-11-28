# Plan: Seat release and member list

*Each task names its requirement. Test first: write the ground-truth case, see it fail, then build.*

| # | Task | Serves | Done when |
|---|---|---|---|
| A0 | Record build tool, storage and hosting in `specs/tech-stack.md` | — | No TBD left for those three rows |
| A1 | Data: `studio`, `member`, `released_class` with reference data for one studio | R1, R2 | Reference data loads from `prototype/ground-truth/` |
| A2 | Phone normalisation function | R2 | Ground-truth cases GT-A07 to GT-A10 pass |
| A3 | Member check | R2 | GT-A04 to GT-A06 pass |
| A4 | Owner screen: release seats at an entered price | R1 | GT-A01, GT-A02 pass; T2 under 2 min on a phone |
| A5 | Withdraw unbooked seats | R1 | GT-A03 passes |
| A6 | Owner edits member list | R2 | GT-A11 passes |
| A7 | Rerun the whole ground-truth set; record score in `prototype/scores.md` | All | 100% of A cases pass |

**Commits:** one task per commit, message starts with the requirement, e.g. `R2: normalise phone numbers before member check`.
**Brief:** `briefs/task-group-1.md`.
