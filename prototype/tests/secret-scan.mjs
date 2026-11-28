// Validation D10: no secrets or real phone numbers in the repository.
// Usage: node prototype/tests/secret-scan.mjs   (exit 1 if anything is found)
// Test numbers in prototype/ground-truth/ and tests/ are fake and allowed.
import { execSync } from 'node:child_process';
import fs from 'node:fs';
const root = execSync('git rev-parse --show-toplevel').toString().trim();
const files = execSync('git ls-files', { cwd: root }).toString().split('\n').filter(f =>
  f && !/\.(m4a|opus|pdf|png|jpg|jpeg|xlsx)$/i.test(f) && !f.includes('node_modules') && !f.startsWith('prototype/web/vendor/'));
const rules = [
  ['Supabase secret / service_role key', /sb_secret_[A-Za-z0-9_-]{10,}|service_role"?\s*[:=]\s*"?ey/],
  ['Private key', /-----BEGIN [A-Z ]*PRIVATE KEY-----/],
  ['Database URL with password', /postgres(?:ql)?:\/\/[^:\s]+:[^@\s]+@(?!localhost|127\.0\.0\.1)/],
  ['Generic API token', /(?:api[_-]?key|secret|token)\s*[:=]\s*["'][A-Za-z0-9_\-]{24,}["']/i],
  ['Phone number', /(?<![\w-])(?:\+|00)?(?:212|34|33|20)[ -]?[5-7]\d{1,2}[ -]?\d{2,3}[ -]?\d{2,3}[ -]?\d{0,3}(?![\w-])/],
];
const allowPhones = f => f.startsWith('prototype/ground-truth/') || f.startsWith('prototype/tests/') || f.startsWith('specs/');
let found = 0;
for (const f of files) {
  const text = fs.readFileSync(`${root}/${f}`, 'utf8');
  text.split('\n').forEach((line, i) => {
    for (const [name, re] of rules) {
      if (name === 'Phone number' && allowPhones(f)) continue;
      if (re.test(line)) { found++; console.log(`${name}: ${f}:${i + 1}`); }
    }
  });
}
console.log(found ? `\n${found} finding(s).` : 'Secret scan: clean.');
process.exit(found ? 1 : 0);
