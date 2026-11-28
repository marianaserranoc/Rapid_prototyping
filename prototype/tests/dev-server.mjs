// TEST ONLY: local stand-in for Supabase, so the pages and the notify function can be tested without a project.
//   * serves prototype/web/ (config.js is swapped for config.local.js)
//   * /rest/v1/rpc/<fn>   like PostgREST: anon, or "authenticated" with the signed-in user's id, or service_role
//   * /auth/v1/*          a minimal Supabase Auth (signup, password sign-in, refresh, user, logout, recover)
//   * database webhook:   LISTENs to the test trigger (tests/mock-webhook.sql) and POSTs to NOTIFY_URL, like Supabase
//   * /__mock/brevo, /__mock/wa/<id>/messages  capture outgoing email / WhatsApp; GET /__sent lists them
// Usage: DATABASE_URL=… [NOTIFY_URL=http://localhost:8798] node prototype/tests/dev-server.mjs
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { fileURLToPath } from 'node:url';
import pg from 'pg';

const web = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../web');
const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL });
const SECRET = 'local-dev-jwt-secret', SERVICE_KEY = 'test-service-key';
const AUTOCONFIRM = process.env.AUTOCONFIRM !== '0';
const sent = [];
const types = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.png': 'image/png',
  '.xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' };
const PORT = Number(process.env.PORT || 8787);

// ---- tiny JWT (HS256) ----
const b64 = b => Buffer.from(b).toString('base64url');
function sign(payload) {
  const h = b64(JSON.stringify({ alg: 'HS256', typ: 'JWT' })), p = b64(JSON.stringify(payload));
  return `${h}.${p}.${crypto.createHmac('sha256', SECRET).update(`${h}.${p}`).digest('base64url')}`;
}
function verify(tok) {
  const [h, p, s] = String(tok || '').split('.');
  if (!s || crypto.createHmac('sha256', SECRET).update(`${h}.${p}`).digest('base64url') !== s) return null;
  const c = JSON.parse(Buffer.from(p, 'base64url')); return c.exp * 1000 > Date.now() ? c : null;
}
const refreshTokens = new Map();
function session(u) {
  const now = Math.floor(Date.now() / 1000), rt = crypto.randomUUID(); refreshTokens.set(rt, u);
  const user = { id: u.id, aud: 'authenticated', role: 'authenticated', email: u.email, email_confirmed_at: u.email_confirmed_at,
                 app_metadata: { provider: 'email' }, user_metadata: {}, created_at: u.created_at };
  return { access_token: sign({ sub: u.id, email: u.email, role: 'authenticated', aud: 'authenticated', exp: now + 3600, iat: now }),
           token_type: 'bearer', expires_in: 3600, expires_at: now + 3600, refresh_token: rt, user };
}
const authErr = (res, code, msg, error_code) => send(res, code, { code, error_code, msg, message: msg, error_description: msg });

function send(res, code, obj, extra = {}) {
  res.writeHead(code, { 'content-type': 'application/json', 'access-control-allow-origin': '*', 'access-control-allow-headers': '*', 'access-control-allow-methods': '*', ...extra });
  res.end(obj === undefined ? '' : JSON.stringify(obj));
}

async function handleAuth(req, res, url, body) {
  const q = (sql, a) => pool.query(sql, a);
  if (url.pathname === '/auth/v1/signup') {
    const { email, password } = body;
    if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email || '')) return authErr(res, 400, 'Unable to validate email address: invalid format', 'validation_failed');
    if ((password || '').length < 8) return authErr(res, 422, 'Password should be at least 8 characters.', 'weak_password');
    const exists = await q('select 1 from auth.users where lower(email)=lower($1)', [email]);
    if (exists.rowCount) return authErr(res, 422, 'User already registered', 'user_already_exists');
    const r = await q(`insert into auth.users (email, encrypted_password, email_confirmed_at) values (lower($1), extensions.crypt($2, extensions.gen_salt('bf')), ${AUTOCONFIRM ? 'now()' : 'null'}) returning *`, [email, password]);
    if (AUTOCONFIRM) return send(res, 200, session(r.rows[0]));
    sent.push({ channel: 'auth-email', to: email, subject: 'Confirm your signup' });
    return send(res, 200, { id: r.rows[0].id, email: r.rows[0].email, aud: 'authenticated', role: 'authenticated', confirmation_sent_at: new Date().toISOString() });
  }
  if (url.pathname === '/auth/v1/token' && url.searchParams.get('grant_type') === 'password') {
    const r = await q('select * from auth.users where lower(email)=lower($1) and encrypted_password = extensions.crypt($2, encrypted_password)', [body.email, body.password]);
    if (!r.rowCount) return authErr(res, 400, 'Invalid login credentials', 'invalid_credentials');
    if (!r.rows[0].email_confirmed_at) return authErr(res, 400, 'Email not confirmed', 'email_not_confirmed');
    return send(res, 200, session(r.rows[0]));
  }
  if (url.pathname === '/auth/v1/token' && url.searchParams.get('grant_type') === 'refresh_token') {
    const u = refreshTokens.get(body.refresh_token); if (!u) return authErr(res, 400, 'Invalid Refresh Token', 'refresh_token_not_found');
    return send(res, 200, session(u));
  }
  if (url.pathname === '/auth/v1/user') {
    const c = verify((req.headers.authorization || '').replace('Bearer ', '')); if (!c) return authErr(res, 401, 'invalid JWT', 'bad_jwt');
    const r = await q('select * from auth.users where id=$1', [c.sub]); return send(res, 200, session(r.rows[0]).user);
  }
  if (url.pathname === '/auth/v1/logout') return send(res, 204);
  if (url.pathname === '/auth/v1/recover') { sent.push({ channel: 'auth-email', to: body.email, subject: 'Reset your password' }); return send(res, 200, {}); }
  return authErr(res, 404, 'not found', 'not_found');
}

http.createServer(async (req, res) => {
  if (req.method === 'OPTIONS') return send(res, 204);
  const url = new URL(req.url, 'http://x');
  let raw = ''; for await (const ch of req) raw += ch;
  const body = raw ? (() => { try { return JSON.parse(raw); } catch { return {}; } })() : {};
  try {
    if (url.pathname === '/__sent') return send(res, 200, sent);
    if (url.pathname === '/__reset') { sent.length = 0; return send(res, 200, {}); }
    if (url.pathname.startsWith('/auth/v1/')) return await handleAuth(req, res, url, body);

    const m = url.pathname.match(/^\/rest\/v1\/rpc\/(\w+)$/);
    if (m && req.method === 'POST') {
      const names = Object.keys(body);
      const sql = `select ${m[1]}(${names.map((n, i) => `${n} => $${i + 1}`).join(', ')}) as out`;
      const claims = verify((req.headers.authorization || '').replace('Bearer ', ''));
      const c = await pool.connect();
      try {
        await c.query('begin');
        if (req.headers.apikey === SERVICE_KEY) await c.query('set local role service_role');
        else if (claims) { await c.query('set local role authenticated'); await c.query("select set_config('request.jwt.claims', $1, true)", [JSON.stringify(claims)]); }
        else await c.query('set local role anon');
        const r = await c.query(sql, names.map(n => (body[n] !== null && typeof body[n] === 'object') ? JSON.stringify(body[n]) : body[n]));
        await c.query('commit'); return send(res, 200, r.rows[0].out);
      } catch (e) { await c.query('rollback'); return send(res, e.message.includes('permission denied') ? 401 : 400, { message: e.message, code: '42501' }); }
      finally { c.release(); }
    }
    if (url.pathname === '/__mock/brevo') {
      if (req.headers['api-key'] !== 'test-brevo-key') return send(res, 401, { message: 'Key not found' });
      sent.push({ channel: 'email', to: body.to?.[0]?.email, subject: body.subject, html: body.htmlContent }); return send(res, 201, { messageId: '<local@brevo>' });
    }
    const w = url.pathname.match(/^\/__mock\/wa\/(\w+)\/messages$/);
    if (w) { sent.push({ channel: 'whatsapp', to: body.to, template: body.template?.name }); return send(res, 200, { messages: [{ id: 'wamid.LOCAL' }] }); }

    let file = path.join(web, decodeURIComponent(url.pathname));
    if (file.endsWith('/') || file === web) file = path.join(file, 'index.html');
    if (path.basename(file) === 'config.js' && fs.existsSync(path.join(web, 'config.local.js'))) file = path.join(web, 'config.local.js');
    if (!file.startsWith(web) || !fs.existsSync(file)) { res.writeHead(404); return res.end('not found'); }
    res.writeHead(200, { 'content-type': types[path.extname(file)] || 'application/octet-stream' });
    fs.createReadStream(file).pipe(res);
  } catch (e) { console.error(e); send(res, 500, { message: e.message }); }
}).listen(PORT, () => console.log(`Daba dev server on http://localhost:${PORT}`));

// ---- database webhook stand-in: forward booking changes to the notify function ----
if (process.env.NOTIFY_URL) {
  const l = new pg.Client({ connectionString: process.env.DATABASE_URL });
  await l.connect(); await l.query('LISTEN booking_webhook');
  l.on('notification', async n => {
    try { await fetch(process.env.NOTIFY_URL, { method: 'POST', headers: { 'content-type': 'application/json', 'x-webhook-secret': 'test-secret' }, body: n.payload }); }
    catch (e) { console.error('webhook failed', e.message); }
  });
}
