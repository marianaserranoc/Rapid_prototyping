# Cost benchmark: cost per successful task

**Successful task:** one newcomer booking that the owner marks as *came* (the outcome owners value, `user-feedback.md`).
**Cost per successful task** = (running cost + AI build cost attributable to the period) ÷ successful tasks.

## Running cost (pilot scale: 2–3 studios)
| Item | Plan | Cost | Source / check |
|---|---|---|---|
| Database + functions | Supabase free plan | 0 MAD | Check current free-plan limits and pausing rules before the pilot |
| Hosting | GitHub Pages | 0 MAD | Public repo |
| Confirmation message | Goer sends to her own WhatsApp | 0 MAD | Automatic WhatsApp API would add a per-message fee: price it before switching |
| Payments | Pay at the studio; card step is a demo | 0 MAD | Real card payments (CMI or an aggregator) add a per-transaction fee: get quotes before the decision in `decision-log.md` |
| Confirmation emails | Brevo free plan | 0 MAD up to 300/day | Paid plans above that |
| WhatsApp | Meta Cloud API test number | 0 MAD | Production: Meta per-conversation pricing for utility templates in Morocco: check current rates |
| Map tiles | CARTO basemaps (OpenStreetMap data) | 0 MAD | Free for low traffic; check terms before launch |
| AI at run time | None: no AI in the core flow (`tech-stack.md`, AI Fit Decision) | 0 MAD | By design |

## Build cost (AI)
| Item | Measure | Value |
|---|---|---|
| Coding-agent sessions to build v1 | Sessions / hours logged in `ai-usage-log.md` | _fill in_ |
| Subscription or API spend in the build period | MAD | _fill in from the team's plans_ |

## Measured
| Period | Successful tasks (came) | Running cost | Cost per successful task |
|---|---|---|---|
| Phase 1 real-owner run | _from summary screen_ | 0 MAD | _compute_ |
| Phase 2 pilot | _from summary screen_ | 0 MAD | _compute_ |

**Reading it:** running cost is ~0 at pilot scale, so the number that matters is **build cost ÷ newcomers who came**, and whether owners would pay more than that per newcomer (revenue model question in `roadmap.md`, Later).
