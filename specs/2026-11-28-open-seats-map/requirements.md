# Requirements: Open-seats map (sub-feature 4)

**Added:** 28 Nov 2026, team decision. **Part of:** the critical feature *off-peak seat booking*; it only adds a way to *find* a class. Booking still goes through sub-feature 2 unchanged.
**Evidence status:** HYPOTHESIS. Goers today discover studios on Instagram and book by DM (G2, G4); none asked for a map. We are testing whether a map of "open right now" classes helps a goer with an unexpected free window (JTBD trigger, G1, G2, G4) find one nearby.
**Update 28 Nov (v2):** with the newcomers rule removed, classes are **on the map by default** and the owner can take any class off. Added: category filter, list/map switch (Motiva structure) and **R14 "near me"**: the app explains why before the browser asks for location; the position stays on the phone (never sent), sorts classes by distance and shows km; refused or unavailable location falls back to choosing a city.

**Known tension (v1), stated:** Owners C, D and E said regulars must never see the offer. A public map makes listed classes visible to anyone.
**How we resolve it:** each class is **off the map by default**; the owner opts in per class and can switch it off at any time. Regulars who see a listed class still cannot book it (R2 is enforced on the server). Owners who want link-only keep exactly the old behaviour.

## R9: Newcomers find open classes on a map
- A public page shows a map of Casablanca or Rabat with one pin per studio, labelled with its soonest open class time.
- Below the map, classes are listed soonest first, grouped by day: time, class type, studio, coach, full price, seats left as dots.
- Tapping a pin highlights that studio's classes; tapping a class opens the normal booking page (sub-feature 2).
- Shown only if: the owner listed it, it is open, it starts in the next 7 days, it has seats left, and the studio has a location.
- The owner chooses "show on the map" when releasing seats (off by default) and can switch it on or off per class.
- No personal data appears on the map: no names, phones or who booked.

## Out of scope
Search, filters beyond city, user location ("near me"), ratings, any ranking by price, and any discount.

## Open questions
- Do goers actually use a map, or does the WhatsApp/Instagram link do the job? Test in the next user round.
- Would Owners C, D, E list any class at all? Ask before the pilot.
