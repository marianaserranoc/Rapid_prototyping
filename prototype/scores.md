# Ground-truth scores

*Appended automatically by `tests/run-ground-truth.mjs` on every run. Cases: `ground-truth/cases.json`; latest detail: `ground-truth/last-run.json`.*

*Note on commits: the runs before 29 Nov were made in the lead agent's local clone, and those files were then uploaded through GitHub's web page, which creates new commits. So `33565cd`, `13c17a4`, `7b6f041`, `f74a73b`, `a768599`, `5c632c4` and `947d9e0` are local commit ids that don't exist on GitHub; the code they scored is the same code later uploaded. From 30 Nov (`d8b8dc0` on) the ids are GitHub commits.*

| Run | Commit | Score | Failing cases |
|---|---|---|---|
| 2026-11-27 18:19 UTC | `33565cd` | 27/27 | — |
| 2026-11-28 10:28 UTC | `13c17a4` | 27/27 | — |
| 2026-11-28 10:29 UTC | `13c17a4` | 27/27 | — |
| 2026-11-28 10:38 UTC | `7b6f041` | 37/37 | — |
| 2026-11-28 11:07 UTC | `f74a73b` | 45/45 | — |
| 2026-11-28 17:43 UTC | `a768599` | 51/51 | — |
| 2026-11-29 16:54 UTC | `5c632c4` | 56/56 | — |
| 2026-11-29 19:36 UTC | `947d9e0` | 68/68 | — |
| 2026-11-30 18:38 UTC | `d8b8dc0` | 0/68 | All: the local test database still held the demo data from the trailer (not reset), not a code failure. Rerun on a fresh database one minute later ↓ |
| 2026-11-30 18:39 UTC | `d8b8dc0` | 68/68 | — |
| 2026-11-30 19:01 UTC | `d8b8dc0` | 68/68 | — |
| 2026-11-30 22:53 UTC | `1cd5c01` | 68/68 | — (run on `1cd5c01` plus this upload's changes: build label, test fixture dates; no schema change) |
| 2026-11-30 23:21 UTC | `03839e3` | 68/68 | — (fresh local database; latest code commit `74a8b03`/`9226a46` changed only the footer label and a CSS comment). Same run: notify 14/14, browser run passed |
