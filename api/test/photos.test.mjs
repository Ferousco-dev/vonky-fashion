import assert from 'node:assert/strict';
import { test } from 'node:test';
import { api, auth, id, tokens } from './helpers.mjs';

const jpeg = (fill) => new Uint8Array([0xff, 0xd8, 0xff, 0xe0, ...Array(60).fill(fill)]);

const put = (token, photo, body, type = 'image/jpeg') =>
  fetch(`${api}/photos/${photo}`, {
    method: 'PUT',
    headers: { ...auth(token), 'content-type': type },
    body,
  });

test('a photo is stored once and never replaced', async () => {
  const photo = id();
  const first = await put(tokens.a, photo, jpeg(1));
  assert.equal((await first.json()).status, 'stored');
  const second = await put(tokens.a, photo, jpeg(2));
  assert.equal((await second.json()).status, 'duplicate');
  const back = await fetch(`${api}/photos/${photo}`, { headers: auth(tokens.a) });
  assert.equal(back.headers.get('content-type'), 'image/jpeg');
  assert.deepEqual(new Uint8Array(await back.arrayBuffer()), jpeg(1));
});

test('photos stay inside their own shop', async () => {
  const photo = id();
  await put(tokens.a, photo, jpeg(3));
  const other = await fetch(`${api}/photos/${photo}`, { headers: auth(tokens.b) });
  assert.equal(other.status, 404);
  const signedOut = await fetch(`${api}/photos/${photo}`);
  assert.equal(signedOut.status, 401);
});

test('only real pictures are accepted', async () => {
  const notPicture = new TextEncoder().encode('<script>alert(1)</script>....');
  assert.equal((await put(tokens.a, id(), notPicture)).status, 415);
  assert.equal((await put(tokens.a, id(), jpeg(1), 'text/html')).status, 415);
  assert.equal((await put(tokens.a, 'nope', jpeg(1))).status, 404);
  const big = new Uint8Array(8_000_001);
  big.set([0xff, 0xd8, 0xff]);
  assert.equal((await put(tokens.a, id(), big)).status, 413);
});
