// Publishes one app package so every installed app sees the update.
// Run from api/:  node scripts/release.mjs <platform> <version> <file> [--local]
//   platform: macos | windows | android | ios
//   For macOS the file is a zip of Vonky.app (ditto -c -k --keepParent).
//   --local writes to the local dev store instead of the live one.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdtempSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, extname, join } from 'node:path';

const [platform, version, file, flag] = process.argv.slice(2);
if (!['macos', 'windows', 'android', 'ios'].includes(platform ?? '') || !/^\d+(\.\d+){0,3}$/.test(version ?? '') || !file) {
  console.error('Use: node scripts/release.mjs <platform> <version> <file> [--local]');
  process.exit(1);
}
const where = flag === '--local' ? ['--local', '--persist-to', '.wrangler/state'] : ['--remote'];
const wrangler = (args, quiet = true) =>
  execFileSync('wrangler', ['r2', 'object', ...args, ...where], { stdio: quiet ? ['ignore', 'pipe', 'ignore'] : 'inherit' });

const bytes = readFileSync(file);
const sha256 = createHash('sha256').update(bytes).digest('hex');
const name = `Vonky-${platform}-${version}${extname(basename(file))}`;
const scratch = mkdtempSync(join(tmpdir(), 'vonky-release-'));

let manifest = {};
try {
  const kept = join(scratch, 'old.json');
  wrangler(['get', 'vonky-photos/releases/manifest.json', '--file', kept]);
  manifest = JSON.parse(readFileSync(kept, 'utf8'));
} catch {
  // Nothing published yet.
}
wrangler(['put', `vonky-photos/releases/files/${name}`, '--file', file], false);
manifest[platform] = { version, file: name, sha256 };
const fresh = join(scratch, 'manifest.json');
writeFileSync(fresh, JSON.stringify(manifest, null, 2));
wrangler(['put', 'vonky-photos/releases/manifest.json', '--file', fresh, '--content-type', 'application/json'], false);
console.log(`Published ${platform} ${version} as ${name}`);
