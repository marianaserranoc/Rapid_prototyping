"""End-to-end browser run of the whole demo story on phone-sized screens (v2, 28 Nov 2026).
Needs the dev server (tests/dev-server.mjs) on :8787 with reference data loaded (invite code DABA-TEST-INVITE).
Usage: python3 prototype/tests/e2e_demo.py [screenshot_dir]
Doubles as the backup demo: screenshots of every step land in the given folder."""
import sys, os, datetime
from playwright.sync_api import sync_playwright, expect

BASE = "http://localhost:8787"
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = sys.argv[1] if len(sys.argv) > 1 else "/tmp/daba-shots"
os.makedirs(OUT, exist_ok=True)
step = 0
def shot(page, name, full=False):
    global step; step += 1
    page.wait_for_timeout(250)
    page.screenshot(path=f"{OUT}/{step:02d}-{name}.png", full_page=full)

PHONE = dict(viewport={"width": 390, "height": 844}, device_scale_factor=2)
with sync_playwright() as p:
    b = p.chromium.launch()
    errors = []
    def en(pg):   # switch to English only if the page is in French (language is remembered per browser)
        pg.wait_for_timeout(150)
        if pg.locator(".lang").first.inner_text().strip() == "EN": pg.locator(".lang").first.click()
    def page(**kw):
        pg = b.new_context(**{**PHONE, **kw}).new_page()
        pg.on("pageerror", lambda e: errors.append(str(e)))
        return pg

    # ---- 1. Owner signs up (wrong invite = safe failure), places the studio on the map ----
    owner = b.new_context(viewport={"width": 1280, "height": 860}, device_scale_factor=1,
                          geolocation={"latitude": 33.5885, "longitude": -7.6290}, permissions=["geolocation"]).new_page()
    owner.on("pageerror", lambda e: errors.append(str(e)))
    owner.goto(f"{BASE}/owner.html"); en(owner)
    owner.click("#tSignup")
    owner.fill("#sInvite", "WRONG"); owner.fill("#sName", "Studio Lumière"); owner.fill("#sAddr", "12 Rue Jean Jaurès, Gauthier")
    owner.fill("#sPin", "482913"); owner.click("#signupForm .go")
    expect(owner.locator("#landMsg")).to_contain_text("Wrong invite"); shot(owner, "owner-signup-wrong-invite")
    owner.fill("#sInvite", "DABA-TEST-INVITE"); owner.click("#signupForm .go")
    expect(owner.locator("#tab-studio")).to_be_visible()
    owner.click("#useLoc"); owner.wait_for_timeout(400)
    expect(owner.locator("#locText")).to_contain_text("33.5885")
    owner.click("#studioForm .go"); expect(owner.locator("#studioMsg")).to_contain_text("Saved")
    shot(owner, "owner-studio-location")

    # ---- 2. Owner adds a class by hand ----
    owner.click("[data-tab=classes]")
    day = (datetime.date.today() + datetime.timedelta(days=5)).isoformat()
    owner.fill("#rDate", day); owner.fill("#rTime", "11:00"); owner.fill("#rType", "Reformer Pilates")
    owner.select_option("#rCat", "reformer"); owner.fill("#rInstr", "Salma"); owner.fill("#rPrice", "300"); owner.fill("#rSeats", "2")
    owner.click("#releaseForm .go"); expect(owner.locator("#releasedBox")).to_be_visible()
    class_id = owner.input_value("#releasedLink").split("c=")[1]

    # ---- 3. Excel import: a file with an error is stopped; the fixed file imports ----
    owner.set_input_files("#fileIn", os.path.join(HERE, "fixtures-schedule-bad.xlsx"))
    expect(owner.locator("#impMsg")).to_contain_text("row(s) to fix")
    expect(owner.locator("#impTable tr.bad")).to_have_count(1); assert owner.locator("#impBtn").is_hidden()
    shot(owner, "owner-import-error", full=True)
    owner.set_input_files("#fileIn", os.path.join(HERE, "fixtures-schedule-ok.xlsx"))
    expect(owner.locator("#impBtn")).to_have_text("Import 3 classes"); shot(owner, "owner-import-preview", full=True)
    owner.click("#impBtn"); expect(owner.locator("#impMsg")).to_contain_text("3 classes imported")
    expect(owner.locator("#classList .slot")).to_have_count(4); shot(owner, "owner-classes", full=True)

    # ---- 4. Newcomer explores: near me, list, map ----
    g = page(geolocation={"latitude": 33.5870, "longitude": -7.6310}, permissions=["geolocation"])
    g.goto(f"{BASE}/index.html"); en(g)
    expect(g.locator(f'.card[href*="{class_id}"]')).to_be_visible(); shot(g, "explore-list")
    g.click("#nearBtn"); expect(g.locator("#locAsk")).to_be_visible(); shot(g, "explore-location-ask")
    g.click("#locYes"); expect(g.locator(".card-foot").first).to_contain_text("km away"); shot(g, "explore-near-me")
    g.click("#vMap"); g.wait_for_timeout(500)
    expect(g.locator(".pin").first).to_be_visible(); shot(g, "explore-map")
    g.goto(f"{BASE}/class.html?c={class_id}"); en(g)
    expect(g.locator("#cTime")).to_have_text("11:00"); expect(g.locator("#cPrice")).to_have_text("300 MAD")
    shot(g, "class-page")

    # ---- 5. Book: details → demo card (bad card refused first) → ticket ----
    g.click("#bookBtn"); g.fill("#fname", "Leila"); g.fill("#phone", "0655 44 33 22"); g.click("#detailsForm .go")
    g.check("input[value=card_demo]"); expect(g.locator(".demo")).to_be_visible()
    g.fill("#ccNum", "4242 4242 4242 4241"); g.fill("#ccExp", "12/29"); g.fill("#ccCvc", "123"); g.click("#confirmBtn")
    expect(g.locator("#msg")).to_contain_text("Check the number")
    g.fill("#ccNum", "4242 4242 4242 4242"); shot(g, "pay-demo-card", full=True)
    with g.expect_request(lambda r: "book_seat" in r.url) as req:
        g.click("#confirmBtn")
    body = req.value.post_data or ""
    assert "4242" not in body and "cvc" not in body.lower(), "card data must never be sent"
    expect(g.locator("#done")).to_be_visible(); expect(g.locator("#dPay")).to_contain_text("demo")
    g.wait_for_timeout(600); shot(g, "ticket", full=True)
    g.click("[aria-label=Daba] a[href='bookings.html']"); expect(g.locator(".bk")).to_have_count(1); shot(g, "my-bookings")

    # ---- 6. Second person pays at the studio; third finds it full (safe failure) ----
    g2 = page(); g2.goto(f"{BASE}/class.html?c={class_id}"); en(g2)
    g2.click("#bookBtn"); g2.fill("#fname", "Hiba"); g2.fill("#phone", "0611000001"); g2.click("#detailsForm .go"); g2.click("#confirmBtn")
    expect(g2.locator("#done")).to_be_visible()
    g3 = page(); g3.goto(f"{BASE}/class.html?c={class_id}"); en(g3)
    expect(g3.locator("#msg")).to_contain_text("full"); assert g3.locator("#bookBtn").is_hidden(); shot(g3, "class-full")

    # ---- 7. Owner: attendance and report ----
    owner.click("[data-tab=attend]"); owner.select_option("#aClass", value=class_id)
    expect(owner.locator("#aList .person")).to_have_count(2)
    expect(owner.locator("#aList .person").nth(0)).to_contain_text("paid by card (demo)")
    owner.locator("#aList .person").nth(0).get_by_role("button", name="Came").click()
    expect(owner.locator("#aList .person").nth(0).locator(".btn.on")).to_have_text("Came")
    owner.locator("#aList .person").nth(1).get_by_role("button", name="No-show").click()
    expect(owner.locator("#aList .person").nth(1).locator(".btn.on")).to_have_text("No-show")
    shot(owner, "owner-attendance")
    owner.click("[data-tab=report]"); owner.fill("#sDay", day); owner.click("#sShow")
    expect(owner.locator("#sOut .kpi.hero")).to_contain_text("300 MAD"); shot(owner, "owner-report", full=True)
    owner.click("[data-tab=today]"); shot(owner, "owner-today")

    b.close()
    assert not errors, errors
print(f"E2E demo passed. Screenshots: {OUT}")
