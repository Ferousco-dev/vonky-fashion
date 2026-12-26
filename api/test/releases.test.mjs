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

test('an Android phone gets the package for its own chip', async () => {
  const sum = (letter) => letter.repeat(64);
  store(
    'releases/manifest.json',
    JSON.stringify({
      android: { version: '2.0.0', file: 'Vonky-android-2.0.0.apk', sha256: sum('b') },
      'android-armeabi-v7a': { version: '2.0.0', file: 'Vonky-android-armeabi-v7a-2.0.0.apk', sha256: sum('c') },
      macos: { version: '2.0.0', file: 'Vonky-macos-2.0.0.zip', sha256: sum('d') },
    }),
  );
  const chip = async (abi) => (await fetch(`${api}/releases/latest?platform=android&abi=${abi}`)).json();
  // An app from before chips existed asks with none, and still gets 64-bit.
  const old = await latest('android');
  assert.equal(old.url, '/releases/file/Vonky-android-2.0.0.apk');
  assert.equal(old.sha256, sum('b'));
  assert.deepEqual(await chip('arm64-v8a'), old);
  const small = await chip('armeabi-v7a');
  assert.equal(small.url, '/releases/file/Vonky-android-armeabi-v7a-2.0.0.apk');
  assert.equal(small.sha256, sum('c'));
  // A chip we publish nothing for is never handed another chip's package.
  assert.equal((await chip('x86_64')).version, null);
  assert.equal((await chip('__proto__')).version, null);
  assert.equal((await chip('')).version, null);
  // The chip only matters on Android.
  assert.equal((await (await fetch(`${api}/releases/latest?platform=macos&abi=armeabi-v7a`)).json()).sha256, sum('d'));
  assert.equal((await fetch(`${api}/releases/latest?platform=android-armeabi-v7a`)).status, 400);
});
