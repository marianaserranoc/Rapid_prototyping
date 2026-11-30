# Daba

**Full-price off-peak seats for independent boutique studios in Casablanca and Rabat.**
Rapid Prototyping with AI · IE University · Team: [Leen Hussein, Yassin Hamed, Yacine Bakkoury, Karim Shaalan, Sofía Abadía, Khaled Hamawi,  Mariana Serrano]

---

## Working Backwards: press-release opener
*A future customer story we are testing, not a claim about today. Quotes are illustrative.*
*Updated 1 Dec: since 28 Nov **anyone can book** (the newcomers-only rule was dropped by team decision; `specs/decision-log.md`). Planned next: after 2–3 bookings as a guest, a goer needs an account (not built yet).*

### Boutique studios in Casablanca fill their quiet classes without a single discount
*Studio owners choose which off-peak seats to open, at their normal price; anyone gets a confirmed place in seconds with no package to buy.*

**CASABLANCA, March 2027.** Daba today launched a simple way for independent yoga, pilates and boxing studios to fill the classes that run half-empty every week, without lowering their prices or upsetting their regulars.

**The problem.** Every studio has a class like Tuesday at 11:00: rent and instructor pay are fixed, but three people turn up to a room for ten. Discounts bring deal-hunters and make regulars ask why they pay more. Meanwhile, people with a free morning scroll past a studio's story, send a message, wait for a reply, and go to the gym instead.

**The solution.** Owners pick the seats they want to fill. Anyone can see the class, book one session at the studio's normal price with no pack or membership, and get a confirmed place straight away. The owner's report shows which attendees were first visits and who came back.

**How it works.** The owner releases seats from their phone. A goer opens a link, enters a name and number, taps once, and is booked (after a few bookings as a guest, they create an account). After class, the owner sees how many attendees were new and how many came back.

> "I stopped discounting because my regulars noticed. Now I open two seats on Tuesday mornings to new people at my normal price, and I can see who comes back." — *Studio owner, Maârif (illustrative)*

> "My meeting got cancelled, I booked a reformer class in a minute and paid at the door." — *Goer, Casablanca (illustrative)*

**What would prove this wrong:** if newcomers don't book more without a package than with one, if they won't pay full price for a single class, or if they never come back. See `evidence-log/ERRC.md` and `evidence-log/experiment-card.md`.

---

## Submission links
| | Link |
|---|---|
| Classes app (start here) | https://daba-app.netlify.app/ |
| My bookings · Profile (goers) | https://daba-app.netlify.app/bookings · https://daba-app.netlify.app/profile |
| Studio space (owners) | https://daba-app.netlify.app/owner |
| Team dashboard | https://daba-app.netlify.app/team (team emails only) |
| Backup host (GitHub Pages) | https://marianaserranoc.github.io/Rapid_prototyping/prototype/web/ |
| Backup demo | `prototype/demo/`: screenshots of the full story from the automated browser run (`prototype/tests/e2e_demo.py`, test data, 28 Nov). Not the real class of 30 Nov |
| Presentation | `presentation/Daba-presentation.html` (offline, video included: open in a browser, F for full screen) |
| Final version | git tag `final` (on the submission commit) |

## Where we are (30 Nov 2026)
| | Status |
|---|---|
| **Built** | Classes app (Explore list/map + near me + categories, class page, demo card, ticket, My bookings, Profile, **waitlist**, one-question feedback); owner dashboard (account + invite code, studio location, classes by hand, **weekly repeat** or Excel import, attendance, report with **came back** and the **Daba fee**, shown not charged); **team dashboard** (`team.html`) against the Phase 2 targets. Specs: `specs/2026-11-27-*` to `specs/2026-11-29-*` |
| **Automatic emails** | Booking and cancellation (goer + studio), "who came?" to the owner after class, thank-you + feedback + next classes, "a seat opened" for the waitlist; all logged. No SMS (cost); WhatsApp only through the goer's own tap |
| **Economics** | Cost per successful booking 0 MAD to run today (≈ 1.9 MAD at 10 studios, ≈ 0.5 at 50, with paid plans and an accountant); price: 15% of each Daba booking, **validated with both pilot owners** on 29 Nov (Round 2: both read it on their report and accepted it; D: fine if the person comes; E: would also consider a fee per new person); main metric: ≥ 30% of first-time goers come back within 6 weeks, plus 3 guardrails (`evidence-log/pricing-and-metrics.md`, `prototype/cost-benchmark.md`) |
| **Decisions to defend** | Anyone can book (newcomers-only rule removed 28 Nov; Owners C, D and E had asked for it, so the report shows first visits and came back instead); after 2–3 guest bookings a goer will need an account (planned, not built); card payment is a labelled demo; the 15% Daba fee is **validated with both pilot owners** (29 Nov) and shown, not charged, during the pilot, with two points to settle before charging: no-shows (D) and regulars (E); the map is a hypothesis (`specs/decision-log.md`) |
| **Validated against ground truth** | **68/68** reference cases + **14/14** message cases with known answers, rerun after every change (`prototype/scores.md`); mutation checks prove the tests catch overbooking and data exposure |
| **Security** | RLS with no direct table access; rules enforced server-side; owners sign in with email + password and only act on their own studio; creating a studio needs the team's invite code; no secrets in Git; secret scan (`specs/tech-stack.md`) |
| **Real-user testing** | Round 1 (Oct): 6 owner + 7 goer interviews and a 50-person A/B test. **Round 2 (27–30 Nov):** 3 owners and 12 goers used the prototype themselves (incl. Owner G's real class with G14–G17 on 30 Nov); 12 results, 9 problems found (backlog B1–B9); **30 Nov: first real class run end to end** (19:00 class: 4 seats released, 3 booked, 3 came; week incl. an 11:00 class: 6 released, 4 booked, 4 came, 680 MAD, 102 MAD fee) (`evidence-log/user-feedback.md` §6) |
| **Next** | Phase 2 pilot with Owners G, D and E from the week of 7 Dec: same flow every week, to see whether first-time goers come back (`evidence-log/build-decision.md`) |

## Where we were at the Phase 1 gate (13 Oct 2026)

| | Status |
|---|---|
| **Riskiest assumption (tested)** | Goers avoid booking because committing before trying feels like a bad bet (regret-aversion) |
| **Result** | Two-arm reservation test, 11–12 Oct, 25 people per version: **one class with no pack 16/25 (64%) vs. the same class through a 3-class pack 7/25 (28%)**, +36 pp, one-sided Fisher p = 0.011. The bar was set before the test (≥30 pp and p < 0.05), and it was met (`evidence-log/ab-test-results.md`) |
| **Decision at the Phase 1 gate** | **Continue.** Build the First Working Skeleton; pilot with 2–3 real studios and measure attendance and return at full price |
| **Real evidence** | 6 owner interviews (5 of 6 reject discounting; most would release seats if they choose them and regulars never see it); 7 goer interviews (pack avoidance, including a Casablanca Hyrox athlete turned away by a monthly-only box; two lost bookings to slow DM replies; one friend-invitation path; one proxy for whom price is the barrier); the A/B test; 1 expert interview (NOVA, Egypt) |
| **New riskiest assumption** | Trial goers come back at full price. Owners only value newcomers who return, and price was cited in 10 of 27 declines |
| **What could still make us narrow, pivot or stop** | People reserve but don't turn up or pay (reservations were cheap talk); trial goers never return (we'd be a discounter in disguise); no owner commits a real class |
| **Size of the prize** | Owners' quietest classes run about 30% full: 1,200–2,100 MAD of empty seats per class per week; ≈ 450,000–680,000 MAD a week across both cities (`evidence-log/size-of-the-prize.md`) |
| **Blue ocean** | Stop competing on price: full price, newcomers only, owner-chosen seats (newcomers-only dropped 28 Nov; see above). The code is easy to copy; owner trust and newcomer-return data are not (`evidence-log/blue-ocean.md`) |
| **Ready to build?** | **GO, narrowly:** only the First Working Skeleton, because attendance and return can only be measured with something real people can book (`evidence-log/build-decision.md`) |
| **Fixed after sprint feedback** | Illustrative card trials and "Example-G3" relabelled as examples and removed from all evidence; JTBD now has two circumstances, with Pull and Anxiety marked as hypotheses; persona selection explained (`evidence-log/personas/persona-selection.md`) |
| **Fixed after Group Project I feedback (30 Nov)** | Owner test in `experiment-card.md` now uses its original rule (5 of 8): **4 → not met yet** (it had been called a pass at 67%); `open-gaps.md` Gap 10 reopened; every AI-log row dated from Git history; empty `presentation/` file and the old `trial_1/` folder removed (still in Git history); pilot studios (Owners G, D, E) and start date (week of 7 Dec) named in `build-decision.md` |

---

## One coherent strategic chain

| Decision | Current one-liner | Source of truth |
|---|---|---|
| Target user | Owners of independent boutique studios in Casablanca and Rabat with a recurring underfilled off-peak class | `evidence-log/opportunity-v02.md` |
| Job to Be Done | Fill named quiet slots with new people at normal price, choosing which seats are offered | `evidence-log/JTBD.md` |
| Strongest alternative | Run the class near-empty or cut it (owners); the gym already paid for (goers) | `evidence-log/market-alternatives.md` |
| ERRC direction | Eliminate discounting; reduce first-visit commitment to one class; raise booking certainty; create owner-controlled seat release with a first-visit / came-back report (open to anyone since 28 Nov) | `evidence-log/ERRC.md` |
| Value hypothesis | Full-price, no-package single classes for newcomers fill at least 2 empty seats per off-peak class without hurting regulars' purchases | `evidence-log/ERRC.md` |
| Evidence status | Riskiest assumption supported at reservation level (A/B test); attendance and return untested; not a validated market or business model | `evidence-log/user-feedback.md`, `evidence-log/ab-test-results.md` |
| Next evidence | Phase 2 pilot: attendance, payment and return at full price with Owners D and E; a seat-release walk-through | `evidence-log/experiment-card.md`, `specs/roadmap.md` |

---

## Repository map — three layers of truth

```
.
├── README.MD                  ← you are here
├── AGENTS.md                  ← rules every coding agent follows, and how agents built Daba
├── netlify.toml               ← live hosting (Netlify) + the build label shown in every footer
├── agents/
│   └── persona-agent.md       ← rehearsal with synthetic personas (never evidence)
├── specs/                     ← what we build, under which constraints
│   ├── mission.md
│   ├── tech-stack.md          ← decisions, security controls, run / undo / roll back / backup
│   ├── roadmap.md             ← phases + current behaviour
│   ├── decision-log.md        ← what we decided, and the evidence for or against
│   ├── 2026-11-27-seat-release-and-member-list/   ← sub-feature 1 (R1; R2 removed 28 Nov)
│   ├── 2026-11-27-newcomer-booking/               ← sub-feature 2 (R3–R6)
│   ├── 2026-11-27-attendance-and-summary/         ← sub-feature 3 (R7, R8)
│   ├── 2026-11-28-open-seats-map/                 ← sub-feature 4 (R9, R14 near me; hypothesis)
│   ├── 2026-11-28-owner-onboarding-and-import/    ← sub-feature 5 (R11–R13: sign-up, location, Excel)
│   ├── 2026-11-28-demo-payment/                   ← sub-feature 6 (R10, disclosed simulation)
│   ├── 2026-11-28-accounts-and-confirmations/     ← sub-feature 7 (R11 v3, R15, R16; guest limit planned)
│   ├── 2026-11-29-daba-fee/                       ← sub-feature 8 (R17, shown not charged)
│   ├── 2026-11-29-pilot-features/                 ← sub-feature 9 (R19–R24: who-came email, dashboard, feedback, came back, weekly repeat, waitlist)
│   └── 2026-10-12-off-peak-seat-booking/          ← original combined spec (superseded)
│   (each feature folder: requirements.md, plan.md, validation.md)
├── briefs/                    ← build brief per task group (1–8), with scope, checks and review checklist
├── prototype/                 ← the working app: schema, pages, Edge Function, ground truth, tests, demo
│   ├── supabase/              ← schema.sql (all rules), cron.sql, undo.sql, functions/notify (emails)
│   ├── web/                   ← the pages served by Netlify
│   ├── ground-truth/          ← cases.json (68 cases with known answers) + last-run.json
│   ├── tests/                 ← runner, email tests, browser run, mutation checks, secret scan
│   ├── scores.md              ← every ground-truth run, with its commit
│   ├── cost-benchmark.md      ← cost per successful task, build cost
│   └── demo/                  ← screenshots from the automated browser run (test data)
├── presentation/              ← the final deck: Daba-presentation.html (offline, video included)
├── booking-test/              ← two-version booking page used in the reservation test
├── test-brief.md              ← one-page brief of the test and interviews
├── downloads/                 ← course AI prompts used
├── evidence-log/              ← what we know, and what supports it
│   ├── opportunity.md   goals.md   assumptions.md   experiment-card.md
│   ├── recruitment.md   JTBD.md    ERRC.md          user-feedback.md
│   ├── market-alternatives.md   Fermi_estimate.md   open-gaps.md
│   ├── interview-nova-founder.md   opportunity-v02.md
│   ├── ab-test-results.md       ← A/B reservation test: results and per-participant log
│   ├── ab-test-analysis.md      ← how sure we are: intervals, fragility, threats to validity
│   ├── interviews/
│   │   ├── README.md              ← index: every real interview, its code, transcript and recording
│   │   ├── transcriptions/        ← one report per interview
│   │   └── audio-video/           ← the recordings
│   ├── pivot-log.md             ← how evidence changed our decisions
│   ├── size-of-the-prize.md     ← what empty seats are worth, from our own owner data
│   ├── pricing-and-metrics.md   ← cost, price, fit, main metric and guardrails (economics)
│   ├── blue-ocean.md            ← where we stop competing on price; what's hard to copy
│   ├── build-decision.md        ← go/no-go, next move, pilot owners and start date, kill criteria
│   ├── pre-mortem.md            ← how Daba could fail, early warnings, what we'd do
│   ├── ai-usage-log.md
│   └── personas/
│       ├── persona-selection.md   ← why these personas, and the fate of the other candidates
│       ├── selected_personas/     ← gym_goers, gym_owners, interview questions, oz-trials (example only)
│       └── hypothetical/          ← candidates not selected, kept for traceability
├── Venture_Skeleton _v0/      ← first skeleton page (timing hypothesis, before pivot #2)
└── prototype/prototype-v0.pdf ← v1 concierge nudge test (timing hypothesis; superseded, see pivot-log #2)
```

- **Evidence** (`evidence-log/`, Sessions 3–11): what do we know, and what supports it?
- **Constitution and feature spec** (`specs/`, Sessions 12–13): what we build next, and how we verify it.
- **Agent context** (`AGENTS.md`, `agents/`, Session 13): how AI agents work in this repo.

## How to use this repository
- **People:** start with this README, then `evidence-log/build-decision.md` (are we ready to build?), `evidence-log/blue-ocean.md` and `evidence-log/user-feedback.md`.
- **Coding agents:** read `AGENTS.md`, then `specs/`, before writing anything.
- **Persona rehearsal:** follow `agents/persona-agent.md`. Synthetic answers create questions, not evidence.

All AI assistance is logged in `evidence-log/ai-usage-log.md`.
