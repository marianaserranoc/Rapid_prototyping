# AGENTS.md — rules for every AI agent in this repository

Read this file first in every session, then read the files it points to. If anything here conflicts with a request, stop and ask the team.

## 1. What this project is
A prototype that lets independent boutique studios in Casablanca and Rabat release chosen off-peak seats at full price; anyone can book one class with no package and get an instant confirmation (newcomers-only rule dropped 28 Nov; after 2–3 guest bookings an account will be required, planned). The owner's report shows first visits and who came back. The full intent is in `specs/mission.md`.

## 2. Read before you act
| Task | Read first |
|---|---|
| Any code | `specs/mission.md`, `specs/tech-stack.md`, the current feature folder in `specs/` |
| A new feature | `specs/roadmap.md`, then write `requirements.md`, `plan.md`, `validation.md` in a new `specs/YYYY-MM-DD-<feature>/` folder **before** code |
| Evidence or strategy files | The relevant file in `evidence-log/` and `evidence-log/open-gaps.md` |
| Persona rehearsal | `agents/persona-agent.md` |

## 3. Build rules
- **Specs before code.** Build only what the current `requirements.md` asks for. If something seems missing, propose a change to the spec; do not add it silently.
- **Validation first.** A task is done only when its checks in `validation.md` pass. Never weaken a check to make it pass. Write the ground-truth case in `prototype/ground-truth/cases.json` before the code, then run `cd prototype && npm test` after every change; the score is appended to `prototype/scores.md`.
- **No discounts, ever.** Never add promo codes, dynamic pricing, price suggestions or any price lower than the one the owner enters.
- **Owners stay in control.** Only the owner releases or withdraws seats. Never release, reprice or re-target seats automatically.
- **No card data, ever.** Card fields stay on the phone and are never sent, logged or stored; the booking keeps only `studio` or `card_demo` (GT-G03). The card step must always show the DEMO banner.
- **Imports are all or nothing.** Never save part of an Excel import (GT-F03).
- **No AI in the core flow.** Booking, seat counts, confirmation, prices, imports and map visibility are deterministic rules (`specs/tech-stack.md`, AI Fit Decision).
- **Minimal personal data.** First name and phone number; an email only when the person gives one or has an account (for confirmations). Owners see first name + last 3 digits. Never log message content, and never print, commit or show one person's data to another.
- **Messages are sent by the server only.** Confirmations come from the Edge Function `notify` (triggered by the database), never from the page; every attempt is logged in `notification_log`.
- **No secrets in Git.** Secret keys, database passwords, PINs, tokens and `.env` files stay out of the repository. Only the Supabase publishable (anon) key may be committed, in `prototype/web/config.js`. Run `node prototype/tests/secret-scan.mjs` before every push.
- **Small commits.** One requirement per commit, with the requirement number in the message (e.g. `R5: block bookings when seats run out`). *Disclosed:* until 1 Dec most changes were uploaded through GitHub's web page ("Add files via upload"), so few commit messages carry an R-number; the requirement behind each change is traced through the briefs, the specs and the `req` field of every case in `prototype/ground-truth/cases.json`.
- **Every table lives in `prototype/supabase/schema.sql`.** Its last block revokes all direct table access, so a table created anywhere else would be open to the web.
- **Record unknowns as TBD.** Don't guess a tool, a number or a user behaviour; write TBD and say what would decide it.

## How agents were used to build Daba
- **One lead coding agent** (Claude) per session, not parallel agents: every business rule sits in one SQL file, so parallel agents would edit the same file.
- The agent builds from a **written brief** per task group (`briefs/task-group-N.md`): scope, files it may touch, the checks it must pass and a review checklist. A **named human reviewer** (listed in each brief) checks the change against the brief's review checklist.
- The judge is not another AI: the ground-truth cases, the email tests, the browser run and the secret scan.
- Smaller tools for bounded jobs: Whisper (local) for interview transcripts, Gemini for a second opinion on assumptions, the Persona Agent for rehearsal only (`ai-usage-log.md`).

## 4. Evidence rules
- **Real users validate; AI explores.** Never present AI-generated, AI-simulated or Persona Agent output as user evidence.
- **Label every claim** as REPORTED, OBSERVED, STATED INTENT, DESK or HYPOTHESIS, consistent with `evidence-log/user-feedback.md`.
- **Don't invent** participants, quotes, numbers, dates, sources or model versions. If something is missing, say so.
- **Keep contradictions visible.** Don't smooth over evidence that weakens the riskiest assumption.

## 5. Logging
After any meaningful AI-assisted episode (code generated or reviewed, a spec drafted, evidence synthesised), propose a row for `evidence-log/ai-usage-log.md` using its six columns:
`Date | Tool & version | Stage/ Step | Use | Output used | Student's decisions`
Show the row to the team and write it only after they approve it.

## 6. Where things live
- `evidence-log/` — what we know and what supports it
- `specs/` — what we build and how we verify it
- `agents/` — rehearsal agents
- `prototype/` — the artifact being tested
- `downloads/` — the AI helper prompts used in the course
