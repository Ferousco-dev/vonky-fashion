import assert from 'node:assert/strict';
import { test } from 'node:test';
import { api, auth, id } from './helpers.mjs';

const jpeg = (fill) => new Uint8Array([0xff, 0xd8, 0xff, 0xe0, ...Array(60).fill(fill)]);

async function newAccount() {
  const response = await fetch(`${api}/auth/signup`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ name: 'Ada Obi', email: `${id()}@example.com`, password: 'a-long-password' }),
  });
  return (await response.json()).token;
}

const save = (token, body) =>
  fetch(`${api}/me`, {
    method: 'PATCH',
    headers: { ...auth(token), 'content-type': 'application/json' },
    body: JSON.stringify(body),
  });

const putFace = (token, photo, bytes) =>
  fetch(`${api}/me/photo/${photo}`, {
    method: 'PUT',
    headers: { ...auth(token), 'content-type': 'image/jpeg' },
    body: bytes,
  });

test('a profile picture and name follow the account', async () => {
  const token = await newAccount();
  const photo = id();
  assert.equal((await putFace(token, photo, jpeg(7))).status, 200);
  const saved = await (await save(token, { name: '  Ada   O  ', photo_id: photo })).json();
  assert.equal(saved.user.name, 'Ada O');
  assert.equal(saved.user.photo_id, photo);
  const seen = await (await fetch(`${api}/me`, { headers: auth(token) })).json();
  assert.equal(seen.user.photo_id, photo);
  const back = await fetch(`${api}/me/photo/${photo}`, { headers: auth(token) });
  assert.deepEqual(new Uint8Array(await back.arrayBuffer()), jpeg(7));
});

test('a profile picture is only for its owner, and must exist', async () => {
  const [mine, theirs] = [await newAccount(), await newAccount()];
  const photo = id();
  await putFace(mine, photo, jpeg(1));
  assert.equal((await fetch(`${api}/me/photo/${photo}`, { headers: auth(theirs) })).status, 404);
  assert.equal((await save(theirs, { name: 'Bola', photo_id: photo })).status, 400);
  assert.equal((await save(mine, { name: 'Ada', photo_id: id() })).status, 400);
  assert.equal((await save(mine, { name: '', photo_id: null })).status, 400);
  assert.equal((await fetch(`${api}/me/photo/${photo}`)).status, 401);
  assert.equal((await save(mine, { name: 'Ada', photo_id: null })).status, 200);
});
