// Makes a local shop and signs this computer in to it, for development.
// Run: node scripts/dev-session.mjs   (after: wrangler d1 migrations apply vonky --local)
import { chmodSync, writeFileSync } from 'node:fs';
import { newSession } from './lib.mjs';

const token = newSession('.wrangler/state', { name: 'Dev shop' });
writeFileSync('.dev-token', token, { mode: 0o600 });
chmodSync('.dev-token', 0o600);
console.log('Saved a local sign-in token to api/.dev-token (not shown, not committed).');
