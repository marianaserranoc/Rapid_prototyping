# Cost benchmark: cost per successful task

**Successful task:** one Daba booking that the owner marks as *came* (the outcome owners value, `user-feedback.md`). Since 28 Nov anyone can book, so the report also splits *first visits* and *came back* (R22).
**Cost per successful task** = (running cost + AI build cost attributable to the period) ÷ successful tasks.

## Running cost (pilot scale: 2–3 studios)
| Item | Plan | Cost | Source / check |
|---|---|---|---|
| Database + functions | Supabase free plan | 0 MAD | Check current free-plan limits and pausing rules before the pilot |
| Hosting | Netlify free plan (GitHub Pages as backup) | 0 MAD | Public repo |
| Confirmation message | Goer sends to her own WhatsApp | 0 MAD | Automatic WhatsApp API would add a per-message fee: price it before switching |
| Payments | Pay at the studio; card step is a demo | 0 MAD | Real card payments (CMI or an aggregator) add a per-transaction fee: get quotes before the decision in `decision-log.md` |
| Confirmation emails | Brevo free plan | 0 MAD up to 300/day | Paid plans above that |
| WhatsApp | Meta Cloud API test number | 0 MAD | Production: Meta per-conversation pricing for utility templates in Morocco: check current rates |
| Map tiles | OpenStreetMap tiles (CARTO only with a free key) | 0 MAD | Changed 29 Nov: CARTO now requires a key. OpenStreetMap's tile servers are for light use with attribution: move to a keyed provider before launch |
| Scheduled emails | Supabase Cron + pg_net ("who came?", R19) | 0 MAD | Included in the Supabase free plan; counts against the 300 emails/day |
| SMS | Not used | 0 MAD | Considered 29 Nov and dropped: Brevo SMS needs paid credits, ~2 SMS per message (long ticket link), and a sender ID for Morocco |
| Email sender domain | Not yet (sender is `@student.ie.edu`) | 0 MAD now | Needed: IE's Outlook soft-bounces the current sender. A domain of our own costs a small yearly fee: check a registrar before buying |
| AI at run time | None: no AI in the core flow (`tech-stack.md`, AI Fit Decision) | 0 MAD | By design |

## Build cost (AI)
| Item | Measure | Value |
|---|---|---|
| Coding-agent sessions to build v1 | Sessions logged in `ai-usage-log.md` | 17 logged sessions, 27–30 Nov (build of v1–v3); hours not tracked |
| Subscription or API spend in the build period | MAD | One existing Claude subscription, already paid by a team member; no API spend and no other paid AI tool. Extra cost of the build: 0 MAD |

## Measured
| Period | Successful tasks (came) | Running cost | Cost per successful task |
|---|---|---|---|
| Round 2 (27–29 Nov) | Not counted: sample classes in test sessions, not real bookings (`user-feedback.md` §6) | 0 MAD | n/a |
| Week of 30 Nov (Owner G's real classes) | 4 (from the owner's weekly report, `user-feedback.md` §6) | 0 MAD | 0 MAD running; build cost 0 MAD extra, so 0 MAD per successful task |
| Phase 2 pilot (from 7 Dec) | From the team dashboard (`team.html`) each week | 0 MAD at pilot scale | Running cost ÷ people who came |

**Reading it:** running cost is ~0 at pilot scale, so the number that matters is **build cost ÷ newcomers who came**, and whether owners would pay more than that per newcomer (revenue model question in `roadmap.md`, Later).

## Revenue side (proposed, not charged)
The 15% Daba fee (R17) is shown in the owner's report but not charged, and was **validated with both pilot owners** in Round 2 (29 Nov: Owners D and E accepted it), with two points to settle before charging: no-shows (Owner D) and regulars (Owner E). Example: on a 230 MAD class, one successful task would bring Daba 34.50 MAD. Compare that with the cost per successful task once the pilot gives a real count.

