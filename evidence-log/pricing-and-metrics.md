# Pricing and metrics

*30 Nov 2026. Backs the economics slide. Every line is marked **MEASURED** (we have the number), **TARGET** (set before the pilot) or **HYPOTHESIS** (nobody has paid it or reacted to it yet), plus **VALIDATED WITH OWNERS** for the 15% fee (owners reacted to it on their own report and accepted it; nobody has paid it yet). Nothing is charged during the pilot.*

## 1. Cost per successful task
**Successful task:** one Daba booking that the owner marks as *came* (`prototype/cost-benchmark.md`).

| What it includes | Now (pilot) | 10 studios | 50 studios | Status |
|---|---|---|---|---|
| Database (Supabase) | 0 (free; pauses after a week idle) | Pro $25 ≈ 250 MAD | Pro + bigger compute + test copy ≈ $40 ≈ 400 MAD | Prices from supabase.com/pricing, Nov 2026; 50-studio size is our estimate |
| Hosting (Netlify) | 0 (free; pauses when credits run out) | Personal $9 ≈ 90 MAD | ≈ 115 MAD with credit packs | netlify.com/pricing; 50-studio figure is our estimate |
| Email (Brevo) | 0 (free, 300/day) | Starter 5,000/month ≈ 90 MAD | Starter 20,000/month ≈ 290 MAD | brevo.com/pricing; volume below |
| Map tiles | 0 (OpenStreetMap) | MapTiler Flex $25 ≈ 250 MAD (free plan is non-commercial) | ≈ 250 MAD | maptiler.com/cloud/pricing |
| Own email domain | — | ≈ 15 MAD | ≈ 15 MAD | Our estimate |
| Accountant (company) | — | 3,000–8,000 MAD/year ≈ 460 MAD | ≈ 460 MAD | Upsilon Consulting / lesmre.com, 2026 |
| **Total per month** | **0 MAD** | **≈ 1,150 MAD** | **≈ 1,530 MAD** | Derived (MAD at ≈ 10 per USD) |
| Successful tasks per month | 4 in the week of 30 Nov | ≈ 600 (10 × 2 extra × 7 classes × 4.3 weeks) | ≈ 3,000 | MEASURED / TARGET |
| **Running cost per successful task** | **0 MAD** | **≈ 1.9 MAD** | **≈ 0.5 MAD** | Derived |
| Daba fee income (15% of each booking; projections use an average class of 230 MAD) | 102 MAD in the week of 30 Nov (15% of 680 MAD; shown, not charged) | ≈ 20,700 MAD | ≈ 103,500 MAD | MEASURED / derived |
| Full delivery: AI build cost and human review time | See `cost-benchmark.md`, "Build cost" | Team time for onboarding owners and chasing attendance | | Open gap |

**Email volume (our estimate):** about 3.5 emails per booking (confirmation to goer and studio, thank-you, some cancellations and waitlist) plus one "who came?" email per class: ≈ 2,400 a month at 10 studios (≈ 80 a day, fits Brevo's free 300 a day) and ≈ 12,000 at 50 studios (≈ 400 a day, over the free cap). Either way we need our own sender domain: IE's Outlook bounces the student sender.

**Costs that come later, only when switched on:** automatic WhatsApp at Meta's Morocco utility rate (≈ $0.023 per message, 2 per booking: ≈ 280 MAD/month at 10 studios, ≈ 1,380 at 50); online card payments through CMI (1.5–2.5% per payment plus 1,500–5,000 MAD to open; ≈ 10–17% of our fee income, and Moroccan rules don't let us pass the commission to the goer); one operations person at around 50 studios (legal minimum 3,423 MAD gross a month; realistic 6,000–8,000 MAD, our estimate). One-off: creating a company (SARL), 5,000–15,000 MAD.

**Reading:** infrastructure is not what limits the price. The real cost is people: onboarding a studio and getting owners to mark attendance. We have not timed it yet.

**Risk on the free plan:** Supabase pauses free projects after one week without activity, so the pilot moves to Pro before week one.

## 2. Price
| | Choice | Why | Status |
|---|---|---|---|
| What we charge for | A booking made through Daba that **came, didn't show, or cancelled less than 3 h before** | The studio held the seat in all three cases; cancelling on time is free | DECISION (`specs/2026-11-29-daba-fee`) |
| Who pays | The studio, out of the full price it charges | Goers pay the studio's normal price; no discount, so regulars see no cheaper deal (Owners A–E) | DECISION |
| Packaging | **Now:** pay per booking, no subscription. **Later, once studios trust us:** a monthly studio plan (listing, who came, came-back report) with a lower or no per-booking fee. **Last:** a goer subscription, only for people who already come back | A newcomer sees a subscription as one more commitment: a 3-class pack cut bookings from 64% to 28% (`ab-test-results.md`), and NOVA's subscription failed at first while packs sold (`interview-nova-founder.md`) | Now: DECISION. Later steps: PLAN, not tested |
| Price | **15% of the class price** (34.50 MAD on a 230 MAD class) | Shown in the owner's report, not charged | **VALIDATED WITH OWNERS**: accepted by both pilot owners, D and E (29 Nov, STATED); not yet paid |
| Price floor | Above the cost per successful task, and above the team time per studio once measured | ≈ 1.9 MAD of running cost per booking at 10 studios (≈ 0.5 at 50); team time not yet measured | HYPOTHESIS |
| Alternative on the table | A fee per **first-time goer** only | Owner E: "I'd rather pay per new person than a percentage of everyone, because my regulars were already coming." | REPORTED (Owner E, 29 Nov) |

**Owner reactions (29 Nov, `user-feedback.md` §6):** Owner D: "15% is fine if the person actually comes. If they don't show up, I'm paying for nothing." Owner E prefers paying per new person. Nobody has paid any price yet.

## 3. Fit: do people want it?
| Strongest evidence | Next test that would strengthen it |
|---|---|
| A/B test, 50 class-goers: one class with no pack 16/25 (64%) vs the same class in a 3-class pack 7/25 (28%), +36 pp, p = 0.011, bar set before (`ab-test-results.md`). 30 Nov: first real class through the live app, 4 seats released, 3 booked, 3 came (`user-feedback.md` §6) | Phase 2 pilot with Owners D and E: the same weekly flow for 6 weeks, measuring the main metric below |

**Against fit (kept visible):** the owner test is **not met** (4 owners would offer it; the rule needs 5 of 8, `experiment-card.md`), and no owner has paid the fee yet.

## 4. Main metric and guardrails
| | Metric | Target | Data source | Status |
|---|---|---|---|---|
| **Main** | First-time goers who come back at full price within 6 weeks | **≥ 30%** | "Came back" in the owner report and team dashboard (`pilot_metrics`, R22, R20) | TARGET. MEASURED: 0 of 4 after week one (too early to count) |
| Guardrail 1 | Extra attendees per released off-peak class | **≥ 2** | Team dashboard: came ÷ classes released | TARGET (`goals.md`). Week of 30 Nov: 4 came over 2 classes = 2.0 |
| Guardrail 2 | Show-up rate: came ÷ (came + no-shows) | **≥ 80%** (set 30 Nov, before the pilot; revisit after two weeks) | Team dashboard | TARGET. MEASURED: 4 of 4 (100%) in one week, too small to rely on |
| Guardrail 3 | Studios still releasing seats after week one | **All pilot studios** | Team dashboard (`released_class.created_at`) | TARGET (R20) |

*Also from `goals.md`: no drop in members' pack purchases. We can't measure it in the app; we will ask owners each week.*
