# Requirements: Accounts and automatic confirmations (sub-feature 7)

**Added:** 28 Nov 2026, team decision (`specs/decision-log.md`). **Why:** a working service needs studios to receive their bookings without watching a screen, and goers to get a confirmation they can trust. Certainty of a place is a named barrier: G2 and G4 gave up when a DM went unanswered (`evidence-log/user-feedback.md`).
**Evidence status:** the need for instant confirmation is REPORTED (G2, G4). Accounts and email are DECISIONS; whether goers want an account is a HYPOTHESIS (the A/B test favoured the lowest-friction path, so booking as a guest stays possible).

## R11 (v3): Owners have real accounts
- An owner creates an account with email + password (Supabase Auth), confirms the email, then creates the studio with the invite code.
- Every owner action checks that the signed-in account owns the studio. The PIN is retired.
- Forgot password: reset link by email.

## R15: Automatic confirmations
- **New booking** → the goer gets an email (ticket link, time, address, price, cancellation rule, directions) if they gave or have an email, and a WhatsApp message once the Meta number is connected; the studio owner gets a "new booking" email (first name and last 3 digits only).
- **Cancellation** → the goer and the owner each get an email.
- Attendance changes send nothing. Owners can turn their emails off.
- Every attempt is recorded in `notification_log` as sent, skipped (with the reason) or failed (with the error); one failed message never blocks the others.
- Sending happens on the server (Edge Function `notify`), triggered by the database itself, so a confirmation can't be faked or skipped by the page.

## R16: Goers can have an account (optional)
- Create account / sign in / forgot password from Profile, or from the booking step ("Have an account? Sign in").
- Signed in: first name and phone are filled in, the confirmation goes to the account email, and *My bookings* shows the account's bookings on any device.
- Not signed in: booking works as before, with an optional email field for the confirmation.
- An account can only ever see its own bookings.
- **Source:** HYPOTHESIS (`decision-log.md`, 28 Nov: "Accounts for goers: HYPOTHESIS, so guest booking stays").

## R16 extension (1 Dec 2026): guest limit · **PLANNED, NOT BUILT**
- A goer can book **2–3 times as a guest** (counted by phone number); after that, booking asks them to create an account or sign in. The exact number (2 or 3) is set when this is built.
- Until then, guest booking has **no limit** in the app.
- **Why:** keeps the first booking frictionless (the A/B test favoured the lowest-friction path) while letting Daba recognise returning goers and limit fake or repeated guest bookings.
- **Source:** DECISION (`decision-log.md`, 1 Dec).

## Personal data (updates the AGENTS.md rule)
First name, phone, and an email only when the person gives one or has an account. Owners see first name + last 3 digits. Message content is not stored, only the outcome.

## Out of scope
Social login (Google), phone-number login (SMS costs), reminders before class, marketing emails, real payments.
