# Roadmap — version 0.5 (1 Dec 2026)

## Current behaviour (what the live prototype does today, 30 Nov)
- **Classes app** (`prototype/web/index.html`, Motiva structure): Explore with list/map switch (OpenStreetMap tiles), Casablanca/Rabat, **near me** (location stays on the phone), category chips; class page with mini map and directions; booking in two steps (details → pay at the studio or **demo card**); ticket with WhatsApp share and cancel (free until **3 h before**, not after the start); **My bookings**; **Profile**. Anyone can book (28 Nov decision). A full class offers a **waitlist** (R24). After class, the ticket asks **"would you come back at full price?"** (R21).
- **Owner dashboard** (`prototype/web/owner.html`): **account (email + password)**; a studio is created once with the team's **invite code**; place the studio on a map; add classes by hand, **repeated every week for 2–12 weeks** (R23), or **import an Excel schedule** (all or nothing); show/hide each class on the map; mark who came (labels "first visit" / "came before"); weekly report with fill rate, revenue, **first visits, came back** (R22) and the **Daba fee** (15%, shown, not charged; under review after Round 2, R17).
- **Team dashboard** (`prototype/web/team.html`, team emails only): Phase 2 numbers across studios against the targets (R20).
- **Automatic emails** (Brevo, logged): booking and cancellation to the goer and the studio; **"who came?"** to the owner ~1 h after class (R19, every 15 min once `supabase/cron.sql` is set up); **thank-you + feedback + next classes** when marked as came (R21, R22); **"a seat opened"** to the first person on the waitlist (R24). WhatsApp only through the goer's own tap (`wa.me`); no SMS (cost, 29 Nov).
- **Guaranteed by tests:** no overbooking under concurrent bookings, price never changed by code, no goer data exposed, no card data sent or stored, imports all-or-nothing, strangers can't create studios, only the studio's owner can act on it, server-only functions closed to the web. **68/68** ground-truth cases and **14/14** message cases (`prototype/scores.md`).
- **Not yet:** real payments (demo only), automatic WhatsApp to any number, SMS, Arabic, the **guest limit** (an account after 2–3 guest bookings, decided 1 Dec), and the Round 2 backlog B1–B9 (`evidence-log/user-feedback.md` §6).
- **Real-user status:** Round 2 done 27–30 Nov (3 owners and 12 goers used the prototype, incl. the first real class on 30 Nov with Owner G and G14–G17); retest done on that class; Phase 2 pilot starts the week of 7 Dec.

*Behaviours here, tasks in each feature's `plan.md`. Phase 0 and 1 in detail, later phases in outline. Each phase ends in validation, and a failed validation can stop or redirect the roadmap.*

## Phase 0 — Prove the barrier (now to Session 15)
**Behaviour:** a new goer opens a booking page for one off-peak class at full price and reserves a spot without buying a pack (or declines and says why).
**Built with:** a static two-version booking page on GitHub Pages (`booking-test/`), WhatsApp and a spreadsheet, run by the team. Attendance is not measured in this phase.
**Must pass:**
- Two-arm reservation test run with real class-goers (20 per arm, minimum 15) and results logged (`experiment-card.md`)
- Outcome read against the pre-set threshold (≥30 pp with p < 0.05 supports, under 15 pp counts against)
- Go / change / stop decision recorded at the Phase 1 gate

**Result (12 Oct): passed.** 25 per arm; Arm A 16/25 vs. Arm B 7/25, +36 pp, one-sided Fisher p = 0.011 (`evidence-log/ab-test-results.md`). Decision: continue to Phase 1.

**If it had failed:** commitment isn't the barrier. The decline reasons pick the pivot: price, certainty of a spot, or trust in the coach (`experiment-card.md`, decision rule).

## Phase 1 — First Working Skeleton: off-peak seat booking (Sessions 16–21) · **built 27 Nov; real-user run done 27–29 Nov (Round 2)**
**Behaviour:** an owner releases chosen off-peak seats; a new goer books one from a link with no package; the place is confirmed instantly; the studio marks who attended; the owner sees how many attendees were new.
**Feature spec (split 27 Nov 2026 into three end-to-end sub-features):**
1. `specs/2026-11-27-seat-release-and-member-list/` (R1, R2)
2. `specs/2026-11-27-newcomer-booking/` (R3–R6)
3. `specs/2026-11-27-attendance-and-summary/` (R7, R8)
4. `specs/2026-11-28-open-seats-map/` (R9, R14 near me; a hypothesis)
5. `specs/2026-11-28-owner-onboarding-and-import/` (R11–R13)
6. `specs/2026-11-28-demo-payment/` (R10, disclosed simulation)
7. `specs/2026-11-28-accounts-and-confirmations/` (R11 v3, R15, R16)
8. `specs/2026-11-29-daba-fee/` (R17, shown not charged; accepted by both pilot owners in Round 2)
9. `specs/2026-11-29-pilot-features/` (R19–R24, to measure the Phase 2 pilot)

Decisions and their evidence: `specs/decision-log.md`.

Original combined spec kept in `specs/2026-10-12-off-peak-seat-booking/` for history.
**Must pass:** every ground-truth case in each sub-feature's `validation.md`, including no double bookings, and one end-to-end run with a real owner. ("Regulars never seeing the offer" was dropped with the newcomers-only rule on 28 Nov, `decision-log.md`.)

## Phase 2 — First structured testing round (Sessions 22–23)
**Behaviour:** 2–3 pilot studios release real off-peak seats for two weeks; goers book through the skeleton. **Attendance and return visits are measured across studios.**
**Pilot studios:** Owners G, D and E, from the week of 7 Dec for 6 weeks (`evidence-log/build-decision.md`). Phase 0 left two questions for this phase: do people who reserve actually attend and pay, and is price a barrier on the second visit?
**Must pass:** at least 2 extra attendees per released class on average; reservations convert to attendance; owners keep releasing seats after week one.

## Phase 3 — Harden and measure (Sessions 24–26)
**Outline:** no-show handling, reminders, privacy review, accessibility check, and repeat checks after every change.
**Must pass:** no regressions on Phase 1 checks; a risk review signed off.

## Phase 4 — Second testing round and return rate (Sessions 27–28)
**Outline:** measure whether trial goers book again at full price.
**Must pass:** at least 30% of trial goers rebook at full price. *Only about 5 weeks run from Session 22 to Session 28, so the 6-week return window in `goals.md` will be reported as partial at the Phase 2 gate.*

## Later (not before evidence)
Online payment, more studios and cities. Each needs its own evidence first. *(Owner self-service onboarding was built on 28 Nov, R11–R13; the revenue model was set on 29 Nov: 15% of each Daba booking, validated with Owners D and E, R17.)*

