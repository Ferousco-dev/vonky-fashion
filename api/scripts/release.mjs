// Publishes one app package so every installed app sees the update.
// Run from api/:  node scripts/release.mjs <platform> <version> <file> [--abi armeabi-v7a] [--local]
//   platform: macos | windows | android | ios
//   --abi armeabi-v7a publishes the Android package for 32-bit phones. Without
//   it an Android package is the 64-bit one, which is what older apps ask for.
//   For macOS the file is a zip of Vonky.app (ditto -c -k --keepParent).
//   --local writes to the local dev store instead of the live one.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdtempSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, extname, join } from 'node:path';

const [platform, version, file, ...flags] = process.argv.slice(2);
const chipAt = flags.indexOf('--abi');
const chip = chipAt < 0 ? null : flags.splice(chipAt, 2)[1];
const wrongChip = chip !== null && (platform !== 'android' || chip !== 'armeabi-v7a');
const known = flags.every((flag) => flag === '--local');
if (!['macos', 'windows', 'android', 'ios'].includes(platform ?? '') || !/^\d+(\.\d+){0,3}$/.test(version ?? '') || !file || wrongChip || !known) {
  console.error('Use: node scripts/release.mjs <platform> <version> <file> [--abi armeabi-v7a] [--local]');
  process.exit(1);
}
// The line in the list of releases: "android" for 64-bit, as it always was.
const line = chip ? `${platform}-${chip}` : platform;
const where = flags.includes('--local') ? ['--local', '--persist-to', '.wrangler/state'] : ['--remote'];
const wrangler = (args, quiet = true) =>
  execFileSync('wrangler', ['r2', 'object', ...args, ...where], { stdio: quiet ? ['ignore', 'pipe', 'ignore'] : 'inherit' });

const bytes = readFileSync(file);
const sha256 = createHash('sha256').update(bytes).digest('hex');
const name = `Vonky-${line}-${version}${extname(basename(file))}`;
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
manifest[line] = { version, file: name, sha256 };
const fresh = join(scratch, 'manifest.json');
writeFileSync(fresh, JSON.stringify(manifest, null, 2));
wrangler(['put', 'vonky-photos/releases/manifest.json', '--file', fresh, '--content-type', 'application/json'], false);
console.log(`Published ${line} ${version} as ${name}`);
