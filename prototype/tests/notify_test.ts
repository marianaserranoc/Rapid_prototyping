// Runs the real Edge Function handler against the stand-ins in notify-mocks.mjs. Usage: tests/notify-test.sh
import { handle } from "../supabase/functions/notify/index.ts";
const M = "http://localhost:8799";
const B = (o: Record<string, unknown>) => new Request("http://fn/notify", { method: "POST",
  headers: { "content-type": "application/json", "x-webhook-secret": "test-secret" }, body: JSON.stringify(o) });
const sent = async () => (await (await fetch(`${M}/__sent`)).json()) as any[];
const reset = () => fetch(`${M}/__reset`);
let fails = 0, n = 0;
function check(id: string, what: string, ok: boolean, detail = "") { n++; if (!ok) fails++; console.log(`${ok ? "pass" : "FAIL"}  ${id.padEnd(7)} ${what}${ok ? "" : "\n      → " + detail}`); }
const ids = JSON.parse(Deno.env.get("IDS")!);

// N01 no / wrong secret
let r = await handle(new Request("http://fn", { method: "POST", body: "{}" }));
check("GT-N01", "Calls without the webhook secret are refused", r.status === 401, String(r.status));

// N02 booking by signed-in goer with email → goer email + WhatsApp + owner email
await reset();
r = await handle(B({ type: "INSERT", table: "booking", record: { id: ids.b1, status: "booked" } }));
let s = await sent(); let j = await r.json();
const ge = s.find((x) => x.channel === "email" && x.to === "goer@test.daba");
const oe = s.find((x) => x.channel === "email" && x.to === "owner.x@test.daba");
const wa = s.find((x) => x.channel === "whatsapp");
check("GT-N02", "New booking: goer email, goer WhatsApp and owner email are sent", !!ge && !!oe && !!wa, JSON.stringify(j));
check("GT-N03", "Goer email has the ticket link, time and address", !!ge && ge.html.includes(`class.html?t=${ids.t1}`) && ge.subject.includes("11:00") && ge.html.includes("1 Rue Test"), ge?.subject);
check("GT-N04", "Owner email shows first name and only the last 3 digits of the phone", !!oe && oe.html.includes("Leila") && oe.html.includes("…322") && !oe.html.includes("655443322"), oe?.subject);
check("GT-N05", "WhatsApp goes to the goer's number in international format", wa?.to === "212655443322" && wa?.template === "hello_world", JSON.stringify(wa));

// N06 guest without email; studio without owner account
await reset();
r = await handle(B({ type: "INSERT", table: "booking", record: { id: ids.b2, status: "booked" } }));
j = await r.json(); s = await sent();
const res = Object.fromEntries(j.results.map((x: any) => [`${x.audience}-${x.channel}`, x.status]));
check("GT-N06", "Guest with no email and a studio with no owner account: those messages are skipped, WhatsApp still sent",
  res["goer-email"] === "skipped" && res["owner-email"] === "skipped" && res["goer-whatsapp"] === "sent", JSON.stringify(j));

// N07 cancellation → goer + owner email, no WhatsApp
await reset();
r = await handle(B({ type: "UPDATE", table: "booking", record: { id: ids.b1, status: "cancelled" }, old_record: { status: "booked" } }));
s = await sent();
check("GT-N07", "Cancellation: goer and owner get an email; no WhatsApp", s.length === 2 && s.every((x) => x.channel === "email" && /annul/i.test(x.subject)), JSON.stringify(s.map((x) => x.subject)));

// N08 attendance change ignored
await reset();
r = await handle(B({ type: "UPDATE", table: "booking", record: { id: ids.b1, status: "attended" }, old_record: { status: "booked" } }));
check("GT-N08", "Attendance updates send nothing", (await r.json()).ignored === true && (await sent()).length === 0);

// N09 Brevo failure on goer → logged failed, owner still emailed
await reset();
r = await handle(B({ type: "INSERT", table: "booking", record: { id: ids.b3, status: "booked" } }));
j = await r.json();
const f = j.results.find((x: any) => x.audience === "goer" && x.channel === "email");
const o = j.results.find((x: any) => x.audience === "owner");
check("GT-N09", "If the goer's email fails, it is logged as failed and the owner is still emailed", f?.status === "failed" && o?.status === "sent", JSON.stringify(j));

console.log(`\nNotify score: ${n - fails}/${n}`);
Deno.exit(fails ? 1 : 0);
