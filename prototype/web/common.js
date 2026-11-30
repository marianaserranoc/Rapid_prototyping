// Shared helpers for every page. Data only moves through the Supabase functions in supabase/schema.sql.
const cfg = window.DABA_CONFIG;
// Sessions are kept in this browser so people stay signed in (Supabase Auth, email + password).
const db = window.supabase.createClient(cfg.url, cfg.anonKey, { auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true } });
async function currentUser() { try { const { data } = await db.auth.getSession(); return data.session?.user ?? null; } catch { return null; } }
const appUrl = page => new URL(page, location.href).href;
// Turn Supabase Auth errors into our own messages.
function authCode(error) {
  const m = (error?.message || '').toLowerCase();
  if (m.includes('invalid login')) return 'auth_invalid';
  if (m.includes('not confirmed')) return 'auth_unconfirmed';
  if (m.includes('already registered') || m.includes('already been registered')) return 'auth_exists';
  if (m.includes('password') && (m.includes('least') || m.includes('weak') || m.includes('short'))) return 'auth_weak';
  if (m.includes('rate') || m.includes('too many') || m.includes('security purposes')) return 'auth_rate';
  if (m.includes('email') && m.includes('invalid')) return 'invalid_email';
  return 'network';
}
async function rpc(fn, args) {
  try {
    const { data, error } = await db.rpc(fn, args);
    if (error) { console.error(fn, error.message); return { ok: false, code: 'network' }; }
    return data;
  } catch (e) { console.error(fn, e); return { ok: false, code: 'network' }; }
}
const $ = id => document.getElementById(id);

// Small, failure-proof local storage (private browsing can throw).
const store = {
  get(k, d) { try { const v = localStorage.getItem(k); return v === null ? d : JSON.parse(v); } catch { return d; } },
  set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch {} }
};

let LANG = store.get('daba-lang', 'fr');
function t(key, vars = {}) {
  const s = (window.STRINGS[LANG] || window.STRINGS.fr)[key] ?? key;
  return String(s).replace(/\{(\w+)\}/g, (_, k) => vars[k] ?? '');
}
function applyLang() {
  document.documentElement.lang = LANG;
  document.querySelectorAll('[data-t]').forEach(el => { el.textContent = t(el.dataset.t); });
  document.querySelectorAll('[data-ph]').forEach(el => { el.placeholder = t(el.dataset.ph); });
  document.querySelectorAll('.lang').forEach(b => { b.textContent = LANG === 'fr' ? 'EN' : 'FR'; });
}
function toggleLang() { LANG = LANG === 'fr' ? 'en' : 'fr'; store.set('daba-lang', LANG); applyLang(); window.onLang?.(); }

// Morocco runs on UTC+1 (UTC+0 during Ramadan). Classes are saved and shown at +01:00, so saving and
// showing always agree whatever the phone's timezone data says. Ramadan: see tech-stack.md limits.
const MOROCCO_OFFSET_MS = 60 * 60 * 1000;
const local = x => new Date(new Date(x).getTime() + MOROCCO_OFFSET_MS);
function fmtWhen(iso) {
  return local(iso).toLocaleString(LANG === 'fr' ? 'fr-FR' : 'en-GB',
    { weekday: 'long', day: 'numeric', month: 'long', hour: '2-digit', minute: '2-digit', timeZone: 'UTC' });
}
function fmtParts(iso) {
  const d = local(iso), loc = LANG === 'fr' ? 'fr-FR' : 'en-GB';
  return { day: d.toLocaleDateString(loc, { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }),
           short: d.toLocaleDateString(loc, { weekday: 'short', day: 'numeric', month: 'short', timeZone: 'UTC' }),
           time: d.toLocaleTimeString('fr-FR', { hour: '2-digit', minute: '2-digit', timeZone: 'UTC' }) };
}
function dayLabel(iso) {
  const key = x => local(x).toISOString().slice(0, 10);
  const that = key(iso), now = Date.now();
  return that === key(now) ? t('today') : that === key(now + 864e5) ? t('tomorrow') : fmtParts(iso).day;
}
const fmtPrice = n => `${Number(n).toLocaleString('fr-FR')} MAD`;

// Map tiles. CARTO now needs a free key (carto.com/basemaps/apikey): put it in config.js as `cartoKey`.
// Without a key, fall back to OpenStreetMap's own tiles (fine for a small pilot; attribution required).
function baseTiles() {
  const k = window.DABA_CONFIG?.cartoKey;
  const osm = '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>';
  return k
    ? L.tileLayer(`https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png?key=${encodeURIComponent(k)}`,
        { maxZoom: 19, attribution: osm + ' &copy; <a href="https://carto.com/attributions">CARTO</a>' })
    : L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', { maxZoom: 19, attribution: osm });
}
function seatDots(left, total) {
  return Array.from({ length: total }, (_, i) => `<span class="seat${i < left ? '' : ' taken'}"></span>`).join('');
}
function esc(s) { return String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c])); }

// Categories: one colour each, used on tiles, chips and pins.
const CATS = ['reformer', 'pilates', 'yoga', 'barre', 'boxing', 'hyrox', 'dance', 'other'];
const catLabel = c => t('cat_' + (CATS.includes(c) ? c : 'other'));
const catTile = (c, extra = '') => `<div class="tile cat-${CATS.includes(c) ? c : 'other'} ${extra}"><span>${esc(catLabel(c))}</span></div>`;

// Distance in km between two points (haversine).
function distanceKm(a, b) {
  const R = 6371, r = x => x * Math.PI / 180;
  const dLat = r(b.lat - a.lat), dLng = r(b.lng - a.lng);
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(r(a.lat)) * Math.cos(r(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.asin(Math.sqrt(h));
}
const CITY_CENTRES = { Casablanca: { lat: 33.5800, lng: -7.6300 }, Rabat: { lat: 33.9950, lng: -6.8500 } };

// Bookings made on this phone (private cancel tokens), newest first.
const myTokens = () => store.get('daba-bookings', []);
function rememberBooking(token) { store.set('daba-bookings', [token, ...myTokens().filter(x => x !== token)].slice(0, 50)); }

// Bottom tab bar (Explore / My bookings / Profile), as in Motiva.
const ICONS = {
  explore: '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M15.5 8.5l-2 5-5 2 2-5z"/></svg>',
  bookings: '<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3.5" y="5" width="17" height="15" rx="2.5"/><path d="M3.5 10h17M8 3v4M16 3v4"/></svg>',
  profile: '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="8.5" r="3.8"/><path d="M4.5 20c1.3-3.6 4.2-5.3 7.5-5.3s6.2 1.7 7.5 5.3"/></svg>'
};
function tabBar(active) {
  const tabs = [['explore', 'index.html', 'tabExplore'], ['bookings', 'bookings.html', 'tabBookings'], ['profile', 'profile.html', 'tabProfile']];
  const nav = document.createElement('nav'); nav.className = 'tabbar'; nav.setAttribute('aria-label', 'Daba');
  nav.innerHTML = tabs.map(([k, href, label]) =>
    `<a href="${href}" ${k === active ? 'aria-current="page"' : ''}>${ICONS[k]}<span data-t="${label}">${t(label)}</span></a>`).join('');
  document.body.appendChild(nav);
}

// Version label: which commit this deploy runs. Netlify writes version.json at deploy time
// (netlify.toml); elsewhere the file is absent and nothing is shown.
fetch('version.json', { cache: 'no-store' })
  .then(r => (r.ok ? r.json() : null))
  .then(v => {
    if (!v || !/^[0-9a-f]{7,40}$/.test(v.commit || '')) return;
    const f = document.querySelector('.foot');
    if (!f) return;
    const p = document.createElement('p');
    p.className = 'foot';
    p.id = 'build';
    p.textContent = 'build ' + v.commit.slice(0, 7);
    f.after(p);
  })
  .catch(() => {});
