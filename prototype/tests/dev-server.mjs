// Local stand-in for Supabase, for testing the web pages without a Supabase project.
// Serves prototype/web/ and answers POST /rest/v1/rpc/<fn> like Supabase does, calling the
// same Postgres functions as the anon role. Usage:
//   DATABASE_URL=postgres://user:pass@localhost:5432/daba_test node prototype/tests/dev-server.mjs
// then open http://localhost:8787/index.html?c=<class id>  (config: web/config.local.js)
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import pg from 'pg';

const web = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../web');
const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL });
const ALLOWED = new Set(['get_class','list_open_classes','owner_set_listed','my_booking','owner_signup','owner_studio','owner_update_studio','owner_import_classes','book_seat','cancel_booking','owner_release','owner_withdraw',
  'owner_member','owner_classes','owner_bookings','owner_mark','owner_summary']);
const types = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css' };
const PORT = Number(process.env.PORT || 8787);

http.createServer(async (req, res) => {
  const cors = { 'access-control-allow-origin': '*', 'access-control-allow-headers': '*', 'access-control-allow-methods': 'POST, GET, OPTIONS' };
  if (req.method === 'OPTIONS') { res.writeHead(204, cors); return res.end(); }
  const m = req.url.match(/^\/rest\/v1\/rpc\/(\w+)/);
  if (m && req.method === 'POST') {
    let body = ''; for await (const ch of req) body += ch;
    const fn = m[1], args = JSON.parse(body || '{}');
    if (!ALLOWED.has(fn)) { res.writeHead(404, cors); return res.end('{}'); }
    const names = Object.keys(args);
    const sql = `select ${fn}(${names.map((n, i) => `${n} => $${i + 1}`).join(', ')}) as out`;
    const c = await pool.connect();
    try { await c.query('begin'); await c.query('set local role anon');
          const r = await c.query(sql, names.map(n => (args[n] !== null && typeof args[n] === "object") ? JSON.stringify(args[n]) : args[n])); await c.query("commit");
          res.writeHead(200, { ...cors, 'content-type': 'application/json' }); res.end(JSON.stringify(r.rows[0].out)); }
    catch (e) { await c.query('rollback'); res.writeHead(400, cors); res.end(JSON.stringify({ message: e.message })); }
    finally { c.release(); }
    return;
  }
  let file = path.join(web, decodeURIComponent(req.url.split('?')[0]));
  if (file.endsWith('/')) file += 'index.html';
  if (path.basename(file) === 'config.js' && fs.existsSync(path.join(web, 'config.local.js'))) file = path.join(web, 'config.local.js');
  if (!file.startsWith(web) || !fs.existsSync(file)) { res.writeHead(404); return res.end('not found'); }
  res.writeHead(200, { 'content-type': types[path.extname(file)] || 'application/octet-stream' });
  fs.createReadStream(file).pipe(res);
}).listen(PORT, () => console.log(`Daba dev server on http://localhost:${PORT}`));
