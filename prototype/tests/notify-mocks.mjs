// TEST ONLY: stand-ins for Supabase REST (service role → real local Postgres), Brevo and WhatsApp Cloud API.
// Captured outgoing messages are available at GET /__sent. Emails to *fail@* get a 400 (to test failures).
import http from 'node:http';
import pg from 'pg';
const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL });
const sent = [];
http.createServer(async (req, res) => {
  let body = ''; for await (const ch of req) body += ch;
  const json = body ? JSON.parse(body) : {};
  const out = (code, obj) => { res.writeHead(code, { 'content-type': 'application/json' }); res.end(obj === undefined ? '' : JSON.stringify(obj)); };
  if (req.url === '/__sent') return out(200, sent);
  if (req.url === '/__reset') { sent.length = 0; return out(200, {}); }
  const m = req.url.match(/^\/rest\/v1\/rpc\/(\w+)/);
  if (m) {
    if (req.headers.apikey !== 'test-service-key') return out(401, { message: 'bad key' });
    const names = Object.keys(json), c = await pool.connect();
    try {
      await c.query('begin'); await c.query('set local role service_role');
      const r = await c.query(`select ${m[1]}(${names.map((n, i) => `${n} => $${i + 1}`).join(', ')}) as out`, names.map(n => json[n]));
      await c.query('commit'); return out(200, r.rows[0].out);
    } catch (e) { await c.query('rollback'); return out(400, { message: e.message }); } finally { c.release(); }
  }
  if (req.url === '/brevo') {
    if (req.headers['api-key'] !== 'test-brevo-key') return out(401, { message: 'Key not found' });
    const to = json.to?.[0]?.email || '';
    if (to.startsWith('fail@')) return out(400, { code: 'invalid_parameter', message: 'email is not valid' });
    sent.push({ channel: 'email', to, subject: json.subject, html: json.htmlContent, sender: json.sender?.email });
    return out(201, { messageId: '<test@brevo>' });
  }
  const w = req.url.match(/^\/wa\/(\w+)\/messages$/);
  if (w) {
    if (req.headers.authorization !== 'Bearer test-wa-token') return out(401, { error: { message: 'Invalid OAuth access token' } });
    sent.push({ channel: 'whatsapp', to: json.to, template: json.template?.name, phoneId: w[1] });
    return out(200, { messages: [{ id: 'wamid.TEST' }] });
  }
  out(404, { message: 'not found' });
}).listen(8799, () => console.log('mocks on :8799'));
