// Brings customers from the old Vonky app's export into a shop.
// Safe to run twice: every change has a fixed id, so nothing is added again.
//
//   node scripts/import-old.mjs <customers.csv> --team <old code>            (counts only)
//   node scripts/import-old.mjs <customers.csv> --team <old code> --shop <shop id>
//   add --live to use the live database instead of the local one.
//   run with no --shop to list the shops and their ids.
import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { wrangler } from './lib.mjs';
import { idFor, opsFor, readCsv } from './old_data.mjs';

const args = process.argv.slice(2);
const flag = (name) => (args.includes(name) ? args[args.indexOf(name) + 1] : undefined);
const live = args.includes('--live');
const file = args.find((a) => a.endsWith('.csv'));
const team = flag('--team');
const shop = flag('--shop');
const api = live ? 'https://vonky.appmd.dev' : 'http://127.0.0.1:8791';
const where = live ? ['--remote'] : ['--local', '--persist-to', '.wrangler/state'];
const isId = (v) => /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/.test(v ?? '');

function sql(command) {
  const out = wrangler(['d1', 'execute', 'vonky', ...where, '--json', '--command', command]);
  return JSON.parse(out)[0].results;
}

if (!file || !team) {
  console.log('Give the customers file and the old team code. See the top of this script.');
  process.exit(1);
}

const rows = readCsv(readFileSync(file, 'utf8')).filter((r) => r.team_code === team);
const ops = rows.flatMap(opsFor);
const count = (kind) => ops.filter((o) => o.kind === kind).length;
console.log(
  `${rows.length} customers in team ${team}: ${count('garment.add')} cloths, ` +
    `${count('measurement.add')} sets of sizes.`,
);

if (!shop) {
  console.log(`Nothing sent. Shops in the ${live ? 'live' : 'local'} database:`);
  for (const s of sql('SELECT id, name FROM workspaces ORDER BY created_at')) console.log(`  ${s.id}  ${s.name}`);
  process.exit(0);
}
if (!isId(shop) || sql(`SELECT 1 FROM workspaces WHERE id = '${shop}'`).length !== 1) {
  console.log('That shop id was not found.');
  process.exit(1);
}

// A sign-in for this run only: ten minutes, and ended as soon as we finish.
const token = randomBytes(32).toString('base64url');
const hash = createHash('sha256').update(token).digest('hex');
const now = Date.now();
sql(`INSERT INTO sessions (id, workspace_id, token_hash, created_at, expires_at)
     VALUES ('${randomUUID()}', '${shop}', '${hash}', ${now}, ${now + 600_000})`);

const tally = { accepted: 0, duplicate: 0, refused: 0 };
try {
  for (let i = 0; i < ops.length; i += 50) {
    const res = await fetch(`${api}/sync/push`, {
      method: 'POST',
      headers: { authorization: `Bearer ${token}`, 'content-type': 'application/json' },
      body: JSON.stringify({ device_id: idFor('old-app-import'), ops: ops.slice(i, i + 50) }),
    });
    if (!res.ok) throw new Error(`The server said ${res.status} at change ${i + 1}.`);
    for (const r of (await res.json()).results) tally[r.status]++;
  }
} finally {
  sql(`UPDATE sessions SET revoked_at = ${Date.now()} WHERE token_hash = '${hash}'`);
}
console.log(`Added ${tally.accepted}, already there ${tally.duplicate}, refused ${tally.refused}.`);
