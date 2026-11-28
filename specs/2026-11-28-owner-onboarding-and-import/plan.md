# Plan: Owner onboarding and import

| # | Task | Serves | Done when |
|---|---|---|---|
| O1 | `app_setting` invite code (hashed); `owner_signup` | R11 | GT-E01–E03 |
| O2 | `owner_studio`, `owner_update_studio` with Morocco bounds | R12 | GT-E04–E06 |
| O3 | `owner_import_classes(rows, commit)`: validate all, save all or none | R13 | GT-F01–F07 |
| O4 | `xlsx-lite.js` reader + template (`tools/make-template.py`) | R13 | Browser run imports the fixture files |
| O5 | Owner dashboard: landing (sign in / create), Today, Classes (form + import), Attendance, Report, Studio (map pin) | R11–R13 | `tests/e2e_demo.py` steps 1–3 and 7 |
| O6 | Mutation checks: import ignoring errors, no invite check, no duplicate check, profile without PIN | All | Each caught (`tests/mutation-checks.md`) |

**Brief:** `briefs/task-group-5.md`.
