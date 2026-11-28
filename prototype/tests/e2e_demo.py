"""End-to-end browser run of the whole demo story (v3, 28 Nov 2026): accounts + automatic confirmations.
Needs: dev server (tests/dev-server.mjs, NOTIFY_URL set) on :8787, the notify function (tests/notify-serve.ts) on :8798,
reference data + tests/mock-webhook.sql loaded (invite code DABA-TEST-INVITE). See tests/run-e2e.sh.
Usage: python3 prototype/tests/e2e_demo.py [screenshot_dir]
Doubles as the backup demo: screenshots of every step land in the given folder."""
import sys, os, datetime, json, urllib.request, time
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

def sent():
    return json.load(urllib.request.urlopen(f"{BASE}/__sent"))
def wait_sent(pred, what, timeout=6):
    end = time.time() + timeout
    while time.time() < end:
        if any(pred(x) for x in sent()): return
        time.sleep(0.3)
    raise AssertionError(f"not sent: {what}; got {[(x['channel'], x['to'], x.get('subject')) for x in sent()]}")
STAMP = str(int(time.time()))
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
    owner.click("#authBox [data-mode=up]")
    owner.fill("#authBox input[name=email]", f"lumiere{STAMP}@studio.test"); owner.fill("#authBox input[name=password]", "lumiere-2026")
    owner.click("#authBox .authForm .go")
    expect(owner.locator("#createForm")).to_be_visible()
    owner.fill("#sInvite", "WRONG"); owner.fill("#sName", "Studio Lumière"); owner.fill("#sAddr", "12 Rue Jean Jaurès, Gauthier")
    owner.click("#createForm .go")
    expect(owner.locator("#landMsg")).to_contain_text("Wrong invite"); shot(owner, "owner-create-wrong-invite")
    owner.fill("#sInvite", "DABA-TEST-INVITE"); owner.click("#createForm .go")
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
    # goer creates an account and saves her details (R16)
    g.goto(f"{BASE}/profile.html"); en(g)
    g.click("#authBox [data-mode=up]"); g.fill("#authBox input[name=email]", f"leila{STAMP}@mail.test")
    g.fill("#authBox input[name=password]", "short"); g.click("#authBox .authForm .go")
    expect(g.locator("#authBox .authMsg")).to_contain_text("too short")
    g.fill("#authBox input[name=password]", "leila-2026"); g.click("#authBox .authForm .go")
    expect(g.locator("#signedIn")).to_be_visible()
    g.fill("#pName", "Leila"); g.fill("#pPhone", "0655 44 33 22"); g.click("#detailsForm .go")
    expect(g.locator("#detailsMsg")).to_contain_text("Saved"); shot(g, "goer-account")
    g.goto(f"{BASE}/class.html?c={class_id}"); en(g)
    expect(g.locator("#cTime")).to_have_text("11:00"); expect(g.locator("#cPrice")).to_have_text("300 MAD")
    shot(g, "class-page")

    # ---- 5. Book: details → demo card (bad card refused first) → ticket ----
    g.click("#bookBtn")
    expect(g.locator("#acctLine")).to_contain_text(f"leila{STAMP}@mail.test")
    expect(g.locator("#fname")).to_have_value("Leila"); expect(g.locator("#phone")).to_have_value("+212655443322")
    assert g.locator("#emailField").is_hidden()
    g.click("#detailsForm .go")
    g.check("input[value=card_demo]"); expect(g.locator(".demo")).to_be_visible()
    g.fill("#ccNum", "4242 4242 4242 4241"); g.fill("#ccExp", "12/29"); g.fill("#ccCvc", "123"); g.click("#confirmBtn")
    expect(g.locator("#msg")).to_contain_text("Check the number")
    g.fill("#ccNum", "4242 4242 4242 4242"); shot(g, "pay-demo-card", full=True)
    with g.expect_request(lambda r: "book_seat" in r.url) as req:
        g.click("#confirmBtn")
    body = req.value.post_data or ""
    assert "4242" not in body and "cvc" not in body.lower(), "card data must never be sent"
    expect(g.locator("#done")).to_be_visible(); expect(g.locator("#dPay")).to_contain_text("demo")
    expect(g.locator("#sentTo")).to_contain_text(f"leila{STAMP}@mail.test")
    # automatic confirmations (R15): goer email with ticket, goer WhatsApp, owner email
    wait_sent(lambda x: x["channel"] == "email" and x["to"] == f"leila{STAMP}@mail.test" and "class.html?t=" in x["html"], "goer confirmation email")
    wait_sent(lambda x: x["channel"] == "whatsapp" and x["to"] == "212655443322", "goer WhatsApp")
    wait_sent(lambda x: x["channel"] == "email" and x["to"] == f"lumiere{STAMP}@studio.test" and "Leila" in x["html"], "owner new-booking email")
    g.wait_for_timeout(600); shot(g, "ticket", full=True)
    g.click("[aria-label=Daba] a[href='bookings.html']"); expect(g.locator(".bk")).to_have_count(1)
    expect(g.locator("#acct")).to_contain_text("leila"); shot(g, "my-bookings")
    # same account on another device sees the booking (R16)
    g4 = page(); g4.goto(f"{BASE}/profile.html"); en(g4)
    g4.fill("#authBox input[name=email]", f"leila{STAMP}@mail.test"); g4.fill("#authBox input[name=password]", "wrong-pass")
    g4.click("#authBox .authForm .go"); expect(g4.locator("#authBox .authMsg")).to_contain_text("Wrong email or password")
    g4.fill("#authBox input[name=password]", "leila-2026"); g4.click("#authBox .authForm .go"); expect(g4.locator("#signedIn")).to_be_visible()
    g4.goto(f"{BASE}/bookings.html"); expect(g4.locator(".bk")).to_have_count(1)

    # ---- 6. Second person pays at the studio; third finds it full (safe failure) ----
    g2 = page(); g2.goto(f"{BASE}/class.html?c={class_id}"); en(g2)
    g2.click("#bookBtn"); g2.fill("#fname", "Hiba"); g2.fill("#phone", "0611000001"); g2.fill("#email", "hiba@mail.test")
    g2.click("#detailsForm .go"); g2.click("#confirmBtn")
    expect(g2.locator("#done")).to_be_visible(); expect(g2.locator("#sentTo")).to_contain_text("hiba@mail.test")
    wait_sent(lambda x: x["channel"] == "email" and x["to"] == "hiba@mail.test", "guest confirmation email")
    g3 = page(); g3.goto(f"{BASE}/class.html?c={class_id}"); en(g3)
    expect(g3.locator("#msg")).to_contain_text("full"); assert g3.locator("#bookBtn").is_hidden(); shot(g3, "class-full")
    # guest cancels from her ticket → cancellation emails to her and the owner
    g2.click("#cancelBtn"); g2.click("#cancelBtn"); expect(g2.locator("#msg")).to_contain_text("cancelled")
    wait_sent(lambda x: x["channel"] == "email" and x["to"] == "hiba@mail.test" and "annul" in x["subject"].lower(), "guest cancellation email")
    wait_sent(lambda x: x["channel"] == "email" and x["to"] == f"lumiere{STAMP}@studio.test" and "annulation" in x["subject"].lower(), "owner cancellation email")

    # ---- 7. Owner: attendance and report ----
    owner.click("[data-tab=attend]"); owner.select_option("#aClass", value=class_id)
    expect(owner.locator("#aList .person")).to_have_count(1)
    expect(owner.locator("#aList .person").nth(0)).to_contain_text("paid by card (demo)")
    expect(owner.locator("#aList .person").nth(0)).to_contain_text("confirmed by")
    expect(owner.locator("#aList .person").nth(0)).to_contain_text("has an account")
    owner.locator("#aList .person").nth(0).get_by_role("button", name="Came").click()
    expect(owner.locator("#aList .person").nth(0).locator(".btn.on")).to_have_text("Came")
    shot(owner, "owner-attendance")
    owner.click("[data-tab=report]"); owner.fill("#sDay", day); owner.click("#sShow")
    expect(owner.locator("#sOut .kpi.hero")).to_contain_text("300 MAD"); shot(owner, "owner-report", full=True)
    owner.click("[data-tab=today]"); shot(owner, "owner-today")
    # owner signs out and back in → lands on her studio
    owner.click("#logoutBtn"); expect(owner.locator("#authBox")).to_be_visible()
    owner.fill("#authBox input[name=email]", f"lumiere{STAMP}@studio.test"); owner.fill("#authBox input[name=password]", "lumiere-2026")
    owner.click("#authBox .authForm .go"); expect(owner.locator("#helloLine")).to_contain_text("Studio Lumière")

    b.close()
    assert not errors, errors
print(f"E2E demo passed. Screenshots: {OUT}")
