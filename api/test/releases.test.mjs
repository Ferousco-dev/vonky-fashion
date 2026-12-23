import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { api } from './helpers.mjs';

// Puts an object in the local store the test server reads from.
function store(key, text) {
  const path = join(mkdtempSync(join(tmpdir(), 'vonky-')), 'object');
  writeFileSync(path, text);
  execFileSync(
    'wrangler',
    ['r2', 'object', 'put', `vonky-photos/${key}`, '--file', path, '--local', '--persist-to', process.env.PERSIST],
    { stdio: 'ignore' },
  );
}

const latest = async (platform) => (await fetch(`${api}/releases/latest?platform=${platform}`)).json();

test('with nothing published there is no update', async () => {
  assert.equal((await latest('macos')).version, null);
  assert.equal((await fetch(`${api}/releases/latest?platform=toaster`)).status, 400);
  assert.equal((await fetch(`${api}/releases/file/Vonky.dmg`)).status, 404);
});

test('the newest version and its package can be fetched by anyone', async () => {
  store(
    'releases/manifest.json',
    JSON.stringify({
      macos: { version: '1.2.0', file: 'Vonky-1.2.0.dmg', notes: 'Faster search.', sha256: 'a'.repeat(64) },
      ios: { version: '1.2.0', url: 'https://example.com/vonky' },
      android: { version: 'latest', file: 'Vonky.apk' },
      windows: { version: '1.0.0', file: '../secret' },
    }),
  );
  store('releases/files/Vonky-1.2.0.dmg', 'the package');
  const mac = await latest('macos');
  assert.equal(mac.version, '1.2.0');
  // A path on this same server: the app adds the address it already uses.
  assert.equal(mac.url, '/releases/file/Vonky-1.2.0.dmg');
  assert.equal(mac.notes, 'Faster search.');
  assert.equal(mac.sha256, 'a'.repeat(64));
  assert.equal((await latest('ios')).sha256, null);
  const page = await fetch(`${api}/`);
  const html = await page.text();
  assert.match(page.headers.get('content-type'), /text\/html/);
  assert.match(html, /Vonky-1\.2\.0\.dmg/);
  assert.ok(!html.includes('secret'), 'bad entries are left off the page');
  assert.match(html, /Coming to<\/small><b>Windows/, 'not out yet shows as soon');
  assert.match(html, /href="\/iphone"/, 'iPhone leads to its guide');
  assert.match(await (await fetch(`${api}/iphone`)).text(), /Add to Home Screen/);
  assert.match((await fetch(`${api}/icon.svg`)).headers.get('content-type'), /svg/);
  assert.equal((await latest('ios')).url, 'https://example.com/vonky');
  assert.equal((await latest('android')).version, null, 'a version that is not numbers');
  assert.equal((await latest('windows')).version, null, 'a file name that climbs out');
  const pack = await fetch(`${api}${mac.url}`);
  assert.equal(await pack.text(), 'the package');
  assert.match(pack.headers.get('content-disposition'), /attachment/);
  assert.equal((await fetch(`${api}/releases/file/manifest.json`)).status, 404);
});
