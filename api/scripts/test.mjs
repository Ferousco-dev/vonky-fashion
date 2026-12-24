// Runs the API tests against a real local server with a throwaway database.
// Run: node scripts/test.mjs
import { spawn } from 'node:child_process';
import { mkdtempSync, rmSync } from 'node:fs';
import { join } from 'node:path';
import { migrate, newSession } from './lib.mjs';

const port = 8799;
const base = `http://127.0.0.1:${port}`;
const persist = mkdtempSync(join(process.cwd(), '.wrangler-test-'));
let server;
let code = 1;

try {
  migrate(persist);
  const env = {
    ...process.env,
    API: base,
    PERSIST: persist,
    TOKEN_A: newSession(persist, { name: 'Shop A' }),
    TOKEN_B: newSession(persist, { name: 'Shop B' }),
    TOKEN_EXPIRED: newSession(persist, { name: 'Old', expiresIn: -1000 }),
    TOKEN_REVOKED: newSession(persist, { name: 'Out', revoked: true }),
  };
  server = spawn('wrangler', // The tests make more accounts in a minute than one address may in an hour.
    ['dev', '--port', String(port), '--persist-to', persist, '--var', 'TEST_SIGNUPS:500'], {
    stdio: 'ignore',
  });
  await ready();
  code = await new Promise((resolve) =>
    spawn('node', ['--test', '--test-concurrency=1', 'test/*.test.mjs'], { stdio: 'inherit', env }).on('exit', resolve),
  );
} finally {
  server?.kill('SIGTERM');
  rmSync(persist, { recursive: true, force: true });
}
process.exit(code ?? 1);

async function ready() {
  for (let i = 0; i < 120; i++) {
    try {
      if ((await fetch(`${base}/health`)).ok) return;
    } catch {
      // not up yet
    }
    await new Promise((r) => setTimeout(r, 500));
  }
  throw new Error('The local server did not start.');
}
