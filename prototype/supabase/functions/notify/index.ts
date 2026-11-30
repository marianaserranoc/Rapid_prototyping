// Supabase Edge Function "notify" (R15): sends automatic confirmations when a booking is made or cancelled.
//
// Trigger: a Database Webhook on table `booking` (INSERT and UPDATE) POSTs here with header
//          x-webhook-secret: <WEBHOOK_SECRET>.   Deploy with "Verify JWT" OFF (the secret header protects it).
// Sends:   booked    → email to the goer (if they gave/own an email) + WhatsApp to the goer (if Meta is set up)
//                     + email to the studio owner (if the studio has an owner account and notifications on)
//          cancelled → email to the goer + email to the owner
//                      + (R24) "a seat opened" email to the first person on the waitlist
//          attended  → (R21, R22) once per booking: thank-you email with "come back at full price? Yes / No"
//                      and up to 3 upcoming classes at that studio
//          tick      → (R19) body {"type":"tick"} every 15 min from Supabase Cron (same secret, see supabase/cron.sql):
//                      "mark who came" email to the owner, ~1 h after a class with unmarked bookings, once per class
// Logs:    every attempt (sent / skipped / failed) via log_notification() → table notification_log.
//
// Secrets (Supabase → Edge Functions → Secrets; NEVER in Git):
//   WEBHOOK_SECRET     any long random text, same value as the webhook header
//   BREVO_API_KEY      Brevo → SMTP & API → API Keys
//   SENDER_EMAIL       a verified sender in Brevo (e.g. your Gmail)
//   APP_URL            https://<your-site>.netlify.app  (or the GitHub Pages backup URL)
//   WHATSAPP_TOKEN, WHATSAPP_PHONE_ID   (optional) Meta WhatsApp Cloud API
//   WHATSAPP_TEMPLATE  (optional) approved template name; default "hello_world"
//   WHATSAPP_LANG      (optional) template language code; default "en_US"
// Provided automatically by Supabase: SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY.
// No libraries: only fetch, so it can be tested locally against stand-ins (tests/notify-test.mjs).

const env = (k: string, d = "") => Deno.env.get(k) ?? d;
const SUPABASE_URL = env("SUPABASE_URL");
const SERVICE_KEY = env("SUPABASE_SERVICE_ROLE_KEY") || env("SERVICE_KEY");
const BREVO_URL = env("BREVO_URL", "https://api.brevo.com/v3/smtp/email");
const WA_BASE = env("WHATSAPP_API_BASE", "https://graph.facebook.com/v21.0");

type Json = Record<string, any>;

function serviceHeaders(): HeadersInit {
  const h: Record<string, string> = { apikey: SERVICE_KEY, "Content-Type": "application/json" };
  if (!SERVICE_KEY.startsWith("sb_")) h.Authorization = `Bearer ${SERVICE_KEY}`;   // legacy JWT keys
  return h;
}
async function rpc(fn: string, args: Json) {
  const r = await fetch(`${SUPABASE_URL}/rest/v1/rpc/${fn}`, { method: "POST", headers: serviceHeaders(), body: JSON.stringify(args) });
  if (!r.ok) throw new Error(`${fn}: ${r.status} ${await r.text()}`);
  const t = await r.text(); return t ? JSON.parse(t) : null;
}
async function log(booking: string | null, event: string, audience: string, channel: string, status: string, detail: string) {
  try { await rpc("log_notification", { p_booking: booking, p_event: event, p_audience: audience, p_channel: channel, p_status: status, p_detail: detail }); }
  catch (e) { console.error("log failed", e); }
}

// ---------- formatting (Morocco = UTC+1, as in the app) ----------
const local = (iso: string) => new Date(new Date(iso).getTime() + 3600_000);
function when(iso: string, lang: "fr" | "en") {
  const d = local(iso);
  const day = d.toLocaleDateString(lang === "fr" ? "fr-FR" : "en-GB", { weekday: "long", day: "numeric", month: "long", timeZone: "UTC" });
  const time = d.toLocaleTimeString("fr-FR", { hour: "2-digit", minute: "2-digit", timeZone: "UTC" });
  return { day, time };
}
const esc = (s: unknown) => String(s ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]!));
const price = (n: number) => `${Number(n).toLocaleString("fr-FR")} MAD`;

function card(title: string, time: string, lines: [string, string][], button?: [string, string], note?: string) {
  return `<!doctype html><html><body style="margin:0;background:#EEF0F7;font-family:Segoe UI,Helvetica,Arial,sans-serif;color:#14163A">
  <div style="max-width:520px;margin:0 auto;padding:24px 16px">
    <div style="font-weight:800;font-size:24px;color:#3540C8;margin-bottom:16px">daba</div>
    <div style="background:#3540C8;color:#fff;border-radius:20px;padding:22px">
      <div style="font-size:15px;opacity:.85">${esc(title)}</div>
      <div style="font-size:56px;font-weight:800;line-height:1;margin:8px 0 4px">${esc(time)}</div>
      ${lines.map(([k, v]) => `<div style="font-size:15px;margin-top:6px"><span style="opacity:.75">${esc(k)}</span> &nbsp;<b>${esc(v)}</b></div>`).join("")}
    </div>
    ${button ? `<a href="${esc(button[1])}" style="display:block;text-align:center;background:#167A55;color:#fff;text-decoration:none;font-weight:700;padding:14px;border-radius:14px;margin-top:14px">${esc(button[0])}</a>` : ""}
    ${note ? `<p style="font-size:13px;color:#5B5F80;line-height:1.5">${note}</p>` : ""}
    <p style="font-size:12px;color:#5B5F80">Daba · prototype étudiant, IE University. Vous recevez cet e-mail suite à une réservation sur Daba.</p>
  </div></body></html>`;
}

function goerEmail(p: Json, event: string) {
  const b = p.booking, c = p.class, s = p.studio, w = when(c.starts_at, "fr");
  const ticket = `${env("APP_URL")}/class.html?t=${b.token}`;
  const maps = s.lat ? `https://www.google.com/maps/dir/?api=1&destination=${s.lat},${s.lng}` : "";
  if (event === "cancelled") {
    return { subject: `Réservation annulée · ${c.class_type} ${w.day} ${w.time}`,
      html: card(`Réservation annulée / Booking cancelled · ${b.first_name}`, w.time,
        [["Cours", c.class_type], ["Quand", w.day], ["Studio", `${s.name}, ${s.address}`]],
        [`Voir d'autres cours / Find another class`, `${env("APP_URL")}/index.html`]) };
  }
  return { subject: `C'est réservé · ${c.class_type} ${w.day} à ${w.time}`,
    html: card(`À tout à l'heure, ${b.first_name} · See you there`, w.time,
      [["Cours", `${c.class_type} · ${c.instructor} · ${c.duration_min} min`], ["Quand", w.day], ["Studio", s.name], ["Adresse", s.address],
       ["Prix", `${price(c.price_mad)} ${b.payment === "card_demo" ? "(carte, démo)" : "· à payer sur place"}`], ["Annulation", s.cancellation_rule]],
      ["Mon billet / My ticket", ticket],
      `${maps ? `<a href="${esc(maps)}" style="color:#3540C8">Itinéraire / Directions</a> · ` : ""}Pour annuler, ouvrez votre billet. To cancel, open your ticket.`) };
}
// R21 + R22: thank-you after the owner marks "came": one feedback question + the studio's next classes.
function thanksEmail(p: Json) {
  const b = p.booking, c = p.class, s = p.studio, w = when(c.starts_at, "fr");
  const fb = (a: string) => `${env("APP_URL")}/class.html?t=${b.token}&fb=${a}`;
  const btn = (label: string, href: string, bg: string) =>
    `<a href="${esc(href)}" style="display:inline-block;background:${bg};color:#fff;text-decoration:none;font-weight:700;padding:12px 22px;border-radius:12px;margin:4px">${esc(label)}</a>`;
  const next = (p.next_classes ?? []) as Json[];
  const nextHtml = next.length
    ? `<p style="font-weight:700;margin:18px 0 6px">Prochains cours chez ${esc(s.name)} / Next classes</p>` + next.map((n) => {
        const nw = when(n.starts_at, "fr");
        return `<a href="${esc(`${env("APP_URL")}/class.html?c=${n.id}`)}" style="display:block;background:#fff;border:1px solid #D9DCEB;border-radius:12px;padding:10px 14px;margin:6px 0;color:#14163A;text-decoration:none"><b>${esc(nw.time)}</b> ${esc(n.class_type)} · ${esc(nw.day)} · ${esc(price(n.price_mad))}</a>`;
      }).join("")
    : "";
  return { subject: `Merci d'être venu·e, ${b.first_name} · ${c.class_type}`,
    html: card(`Merci, ${b.first_name} · Thanks for coming`, w.time,
      [["Cours", `${c.class_type} · ${c.instructor}`], ["Studio", s.name]], undefined,
      `<span style="font-size:16px;color:#14163A;font-weight:700">Reviendriez-vous au plein tarif (${esc(price(c.price_mad))}) ? / Would you come back at full price?</span><br>
       ${btn("Oui / Yes", fb("yes"), "#167A55")}${btn("Non / No", fb("no"), "#B3261E")}<br>Une seule question, ça nous aide beaucoup. One question, it helps a lot.${nextHtml}`) };
}
// R24: a seat opened on a class someone was waiting for. Not held: first to book gets it.
function seatOpenEmail(w: Json) {
  const t = when(w.starts_at, "fr");
  return { subject: `Une place s'est libérée · ${w.class_type} ${t.day} ${t.time}`,
    html: card(`Une place s'est libérée / A seat opened · ${w.first_name}`, t.time,
      [["Cours", w.class_type], ["Quand", t.day], ["Studio", w.studio]],
      ["Réserver maintenant / Book now", `${env("APP_URL")}/class.html?c=${w.class_id}`],
      "La place n'est pas gardée : la première personne qui réserve l'obtient. The seat isn't held: whoever books first gets it.") };
}
// R19: remind the owner to mark who came.
function nudgeEmail(n: Json) {
  const t = when(n.starts_at, "fr");
  return { subject: `Qui est venu ? · ${n.class_type} ${t.day} ${t.time}`,
    html: card(`Qui est venu ? / Who came? · ${n.studio}`, t.time,
      [["Cours", n.class_type], ["Quand", t.day], ["À marquer / To mark", String(n.to_mark)]],
      ["Marquer les présences / Mark attendance", `${env("APP_URL")}/owner.html#attend=${n.class_id}`],
      "Sans cela, votre rapport (revenus, présences) reste à zéro. Without it, your report stays at zero.") };
}

function ownerEmail(p: Json, event: string) {
  const b = p.booking, c = p.class, w = when(c.starts_at, "fr");
  const who = `${b.first_name} (…${String(b.phone).slice(-3)})`;
  const title = event === "cancelled" ? `Annulation / Cancellation · ${who}` : `Nouvelle réservation / New booking · ${who}`;
  return { subject: `${event === "cancelled" ? "Annulation" : "Nouvelle réservation"} · ${c.class_type} ${w.day} ${w.time}`,
    html: card(title, w.time,
      [["Cours", `${c.class_type} · ${c.instructor}`], ["Quand", w.day], ["Places libres", String(c.seats_left)],
       ["Paiement", b.payment === "card_demo" ? "carte (démo)" : "sur place"]],
      ["Ouvrir l'espace studio / Open studio space", `${env("APP_URL")}/owner.html`]) };
}

async function sendEmail(to: string, name: string, msg: { subject: string; html: string }) {
  const r = await fetch(BREVO_URL, { method: "POST",
    headers: { "api-key": env("BREVO_API_KEY"), "Content-Type": "application/json", accept: "application/json" },
    body: JSON.stringify({ sender: { email: env("SENDER_EMAIL"), name: "Daba" }, to: [{ email: to, name }], subject: msg.subject, htmlContent: msg.html }) });
  const t = await r.text();
  if (!r.ok) throw new Error(`Brevo ${r.status}: ${t.slice(0, 200)}`);
  return t.slice(0, 120);
}
async function sendWhatsApp(p: Json) {
  const b = p.booking, c = p.class, s = p.studio, w = when(c.starts_at, "fr");
  const name = env("WHATSAPP_TEMPLATE", "hello_world");
  const template: Json = { name, language: { code: env("WHATSAPP_LANG", "en_US") } };
  if (name !== "hello_world") template.components = [{ type: "body", parameters:
    [b.first_name, c.class_type, `${w.day} ${w.time}`, `${s.name}, ${s.address}`].map((text) => ({ type: "text", text: String(text) })) }];
  const r = await fetch(`${WA_BASE}/${env("WHATSAPP_PHONE_ID")}/messages`, { method: "POST",
    headers: { Authorization: `Bearer ${env("WHATSAPP_TOKEN")}`, "Content-Type": "application/json" },
    body: JSON.stringify({ messaging_product: "whatsapp", to: String(b.phone).replace(/\D/g, ""), type: "template", template }) });
  const t = await r.text();
  if (!r.ok) throw new Error(`WhatsApp ${r.status}: ${t.slice(0, 200)}`);
  return t.slice(0, 120);
}

async function attempt(booking: string | null, event: string, audience: string, channel: string, enabled: string | null, fn: () => Promise<string>) {
  if (enabled) { await log(booking, event, audience, channel, "skipped", enabled); return { audience, channel, status: "skipped", why: enabled }; }
  try { const d = await fn(); await log(booking, event, audience, channel, "sent", d); return { audience, channel, status: "sent" }; }
  catch (e) { const m = String((e as Error).message ?? e); await log(booking, event, audience, channel, "failed", m); return { audience, channel, status: "failed", why: m }; }
}

export async function handle(req: Request): Promise<Response> {
  if (req.method !== "POST") return new Response("method not allowed", { status: 405 });
  const secret = env("WEBHOOK_SECRET");
  if (!secret || req.headers.get("x-webhook-secret") !== secret) return new Response("unauthorized", { status: 401 });
  let body: Json;
  try { body = await req.json(); } catch { return new Response("bad json", { status: 400 }); }
  const emailOff = !env("BREVO_API_KEY") || !env("SENDER_EMAIL") ? "email not configured" : null;
  if (body.type === "tick") {                                            // R19: scheduled run
    const ids: string[] = (await rpc("claim_attendance_nudges", {})) ?? [];
    const results = [];
    for (const id of ids) {
      const n = await rpc("class_nudge_payload", { p_class: id });
      if (!n) continue;
      results.push(await attempt(null, "mark_attendance", "owner", "email",
        emailOff ?? (!n.owner_email ? "studio has no owner account" : !n.notify_email ? "owner turned emails off" : null),
        () => sendEmail(n.owner_email, n.studio, nudgeEmail(n))));
    }
    return Response.json({ event: "tick", classes: ids.length, results });
  }
  const rec = body.record ?? {}, old = body.old_record ?? {};
  if (body.table === "booking" && body.type === "UPDATE" && rec.status === "attended" && old.status !== "attended") {
    if (!(await rpc("claim_thanks", { p_booking: rec.id }))) return Response.json({ ignored: true, why: "already thanked" });
    const p = await rpc("notification_payload", { p_booking: rec.id });
    const b = p.booking;
    const r = await attempt(b.id, "thanks", "goer", "email", emailOff ?? (b.email ? null : "no email given"),
      () => sendEmail(b.email, b.first_name, thanksEmail(p)));
    return Response.json({ event: "thanks", results: [r] });
  }
  let event = "";
  if (body.table === "booking" && body.type === "INSERT" && rec.status === "booked") event = "booked";
  if (body.table === "booking" && body.type === "UPDATE" && rec.status === "cancelled" && old.status !== "cancelled") event = "cancelled";
  if (!event) return Response.json({ ignored: true });

  const p = await rpc("notification_payload", { p_booking: rec.id });
  if (!p) return Response.json({ ignored: true, why: "booking not found" });
  const b = p.booking, s = p.studio;
  const waOff = !env("WHATSAPP_TOKEN") || !env("WHATSAPP_PHONE_ID") ? "whatsapp not configured" : null;

  const results = [];
  results.push(await attempt(b.id, event, "goer", "email", emailOff ?? (b.email ? null : "no email given"),
    () => sendEmail(b.email, b.first_name, goerEmail(p, event))));
  if (event === "booked") results.push(await attempt(b.id, event, "goer", "whatsapp", waOff, () => sendWhatsApp(p)));
  results.push(await attempt(b.id, event, "owner", "email",
    emailOff ?? (!s.owner_email ? "studio has no owner account" : !s.notify_email ? "owner turned emails off" : null),
    () => sendEmail(s.owner_email, s.name, ownerEmail(p, event))));
  if (event === "cancelled") {                                           // R24: tell the next person waiting
    const w = await rpc("claim_waitlist", { p_class: p.class.id });
    if (w) results.push(await attempt(null, "seat_open", "waitlist", "email", emailOff, () => sendEmail(w.email, w.first_name, seatOpenEmail(w))));
  }
  return Response.json({ event, results });
}

if (import.meta.main) Deno.serve(handle);
