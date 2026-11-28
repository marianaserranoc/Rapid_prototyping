// Ground-truth runner for the Daba skeleton.
// Usage: DATABASE_URL=postgres://user:pass@localhost:5432/daba_test node prototype/tests/run-ground-truth.mjs
// It DROPS and recreates the Daba schema in that database, so it refuses non-local databases
// unless ALLOW_REMOTE_TEST=1 (never point it at the pilot database).
// Every function is called as the `anon` role: the same permissions the public web page has.
import fs from 'node:fs';
import path from 'node:path';
import { execSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import pg from 'pg';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '..');
const url = process.env.DATABASE_URL;
if (!url) { console.error('Set DATABASE_URL to a local test database.'); process.exit(2); }
if (!/localhost|127\.0\.0\.1/.test(url) && process.env.ALLOW_REMOTE_TEST !== '1') {
  console.error('Refusing: DATABASE_URL is not local. This runner wipes the schema.'); process.exit(2);
}
const schemaSql = fs.readFileSync(path.join(root, 'supabase/schema.sql'), 'utf8');
const undoSql   = fs.readFileSync(path.join(root, 'supabase/undo.sql'), 'utf8');
const refSql    = fs.readFileSync(path.join(root, 'ground-truth/reference-data.sql'), 'utf8');
const { ids, cases, row_sets, users } = JSON.parse(fs.readFileSync(path.join(root, 'ground-truth/cases.json'), 'utf8'));

const pool = new pg.Pool({ connectionString: url, max: 6 });

async function setup() {
  const c = await pool.connect();
  try {
    // Supabase has these roles already; create them locally so permissions are tested the same way.
    await c.query(`do $$ begin
      if not exists (select 1 from pg_roles where rolname='anon') then create role anon nologin; end if;
      if not exists (select 1 from pg_roles where rolname='authenticated') then create role authenticated nologin; end if;
    end $$; grant usage on schema public to anon, authenticated;`);
    await c.query(fs.readFileSync(path.join(here, 'mock-supabase-auth.sql'), 'utf8'));
    await c.query(undoSql);
    await c.query(schemaSql);
  } finally { c.release(); }
}
const reset = () => pool.query(refSql);

function dayOffset(n) { const d = new Date(Date.now() + n * 864e5); return d.toISOString().slice(0, 10); }
function rowSet(name) {
  if (name === 'too_many') return Array.from({ length: 201 }, (_, i) => ({ ...row_sets.valid3[0], time: '06:00' }));
  return resolve(row_sets[name], {});
}
function resolve(v, saved) {
  if (Array.isArray(v)) return v.map(x => resolve(x, saved));
  if (v && typeof v === 'object') {
    if (v.$rows) return JSON.stringify(rowSet(v.$rows));        // jsonb argument
    return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, resolve(x, saved)]));
  }
  if (typeof v !== 'string') return v;
  const m = v.match(/^\$DAYS([+-])(\d+)$/); if (m) return dayOffset((m[1] === '-' ? -1 : 1) * Number(m[2]));
  if (v.startsWith('$saved.')) { const [, name, field] = v.split('.'); return saved[name]?.[field]; }
  return ids[v] ?? v;
}
async function asRole(c, who) {
  if (who) {
    await c.query('set local role authenticated');
    await c.query("select set_config('request.jwt.claims', $1, true)", [JSON.stringify({ sub: users[who], role: 'authenticated' })]);
  } else await c.query('set local role anon');
}
async function callAsAnon(fn, args, client, who) {
  const c = client ?? await pool.connect();
  try {
    await c.query('begin'); await asRole(c, who);
    const ph = args.map((_, i) => `$${i + 1}`).join(',');
    const r = await c.query(`select ${fn}(${ph}) as out`, args);
    await c.query('commit');
    return r.rows[0].out;
  } catch (e) { await c.query('rollback').catch(() => {}); throw e; }
  finally { if (!client) c.release(); }
}
// partial deep match: every expected key must equal; arrays match element-wise on given elements
function matches(actual, expected, p = '') {
  if (expected !== null && typeof expected === 'object') {
    if (actual === null || typeof actual !== 'object') return `${p || 'value'}: expected object, got ${JSON.stringify(actual)}`;
    for (const k of Object.keys(expected)) {
      const m = matches(actual[k], expected[k], p ? `${p}.${k}` : k); if (m) return m;
    }
    return null;
  }
  const a = typeof expected === 'number' && actual !== null ? Number(actual) : actual;
  return a === expected ? null : `${p}: expected ${JSON.stringify(expected)}, got ${JSON.stringify(actual)}`;
}
const getPath = (o, p) => p.split('.').reduce((x, k) => x?.[k], o);

async function runStep(step, saved) {
  if (step.static === 'no_card_fields') {
    return /card_number|cardnumber|\bcvc\b|\bcvv\b|expiry|exp_month/i.test(schemaSql) ? 'schema mentions card fields' : null;
  }
  if (step.static === 'no_price_update') {
    const bad = /update\s+released_class\s+set[^;]*price_mad/i.test(schemaSql);
    return bad ? 'schema contains code that updates price_mad' : null;
  }
  if (step.sql) { const r = await pool.query(step.sql); return matches(r.rows[0], step.expect); }
  if (step.anon_select) {
    const c = await pool.connect();
    try { await c.query('begin'); await asRole(c, step.as);
          await c.query(`select * from ${step.anon_select} limit 1`); return `anon could read ${step.anon_select}`; }
    catch (e) { return /permission denied/.test(e.message) ? null : `unexpected error: ${e.message}`; }
    finally { await c.query('rollback').catch(() => {}); c.release(); }
  }
  let out;
  try { out = await callAsAnon(step.call, resolve(step.args, saved), null, step.as); }
  catch (e) {
    if (step.expect_error) return e.message.includes(step.expect_error) ? null : `${step.call}: expected "${step.expect_error}", got "${e.message}"`;
    throw e;
  }
  if (step.expect_error) return `${step.call}: expected an error "${step.expect_error}", but it ran`;
  if (step.expect_len !== undefined) return (Array.isArray(out) && out.length === step.expect_len) ? null : `${step.call}: expected ${step.expect_len} items, got ${JSON.stringify(out)}`;
  if (step.save) saved[step.save] = out;
  if (step.expect_null) return out === null ? null : `${step.call}: expected nothing, got ${JSON.stringify(out)}`;
  if (step.expect) { const m = matches(out, resolve(step.expect, saved)); if (m) return `${step.call}: ${m}`; }
  for (const k of step.expect_keys ?? []) if (getPath(out, k) == null) return `${step.call}: missing ${k}`;
  for (const t of step.expect_absent_text ?? []) if (JSON.stringify(out).includes(t)) return `${step.call}: leaks "${t}"`;
  const outIds = Array.isArray(out) ? out.map(o => o.id) : [];
  for (const id of resolve(step.expect_ids_in ?? [], saved)) if (!outIds.includes(id)) return `${step.call}: ${id} missing from list`;
  for (const id of resolve(step.expect_ids_not_in ?? [], saved)) if (outIds.includes(id)) return `${step.call}: ${id} should not be listed`;
  if (step.expect_item) {
    const item = out.find(o => o.id === resolve(step.expect_item.id, saved));
    if (!item) return `${step.call}: item not found`;
    const m = matches(item, step.expect_item.match); if (m) return `${step.call}: ${m}`;
  }
  return null;
}
async function runConcurrent(spec) {
  for (let i = 0; i < spec.repeat; i++) {
    await reset();
    const clients = await Promise.all(spec.args_list.map(() => pool.connect()));
    try {
      const outs = await Promise.all(spec.args_list.map((a, j) => callAsAnon(spec.call, resolve(a, {}), clients[j], spec.as)));
      const okCount = outs.filter(o => o.ok).length;
      if (okCount !== spec.expect_ok_count) return `run ${i + 1}: ${okCount} succeeded, expected ${spec.expect_ok_count}`;
    } finally { clients.forEach(c => c.release()); }
  }
  return null;
}

await setup();
const results = [];
for (const tc of cases) {
  let fail = null;
  try {
    if (tc.concurrent) fail = await runConcurrent(tc.concurrent);
    else { await reset(); const saved = {}; for (const s of tc.steps) { fail = await runStep(s, saved); if (fail) break; } }
  } catch (e) { fail = `error: ${e.message}`; }
  results.push({ id: tc.id, req: tc.req, what: tc.what, pass: !fail, detail: fail ?? '' });
  console.log(`${fail ? 'FAIL' : 'pass'}  ${tc.id.padEnd(8)} ${tc.what}${fail ? '\n      → ' + fail : ''}`);
}
await pool.end();

const passed = results.filter(r => r.pass).length;
let commit = 'uncommitted';
try { commit = execSync('git rev-parse --short HEAD', { cwd: root }).toString().trim(); } catch {}
const when = new Date().toISOString().replace('T', ' ').slice(0, 16) + ' UTC';
console.log(`\nScore: ${passed}/${results.length}`);

fs.writeFileSync(path.join(root, 'ground-truth/last-run.json'), JSON.stringify({ when, commit, passed, total: results.length, results }, null, 2));
const row = `| ${when} | \`${commit}\` | ${passed}/${results.length} | ${results.filter(r => !r.pass).map(r => r.id).join(', ') || '—'} |`;
const scoresPath = path.join(root, 'scores.md');
let scores = fs.existsSync(scoresPath) ? fs.readFileSync(scoresPath, 'utf8') :
  `# Ground-truth scores\n\n*Appended automatically by \`tests/run-ground-truth.mjs\` on every run. Cases: \`ground-truth/cases.json\`; latest detail: \`ground-truth/last-run.json\`.*\n\n| Run | Commit | Score | Failing cases |\n|---|---|---|---|\n`;
fs.writeFileSync(scoresPath, scores.trimEnd() + '\n' + row + '\n');
process.exit(passed === results.length ? 0 : 1);
