import assert from 'node:assert/strict';
import { test } from 'node:test';
import { newReset } from '../scripts/lib.mjs';
import { api, auth, clientAdd, id, pullAll, push, tokens } from './helpers.mjs';

const persist = process.env.PERSIST;
const password = 'a-long-test-password';

async function call(method, path, body, token) {
  const response = await fetch(`${api}${path}`, {
    method,
    headers: { ...(token ? auth(token) : {}), 'content-type': 'application/json' },
    body: body ? JSON.stringify(body) : undefined,
  });
  return { status: response.status, body: await response.json() };
}
const post = (path, body, token) => call('POST', path, body, token);
const mail = () => `t-${id()}@example.test`;

async function account(name = 'Ada Obi') {
  const email = mail();
  const made = await post('/auth/signup', { name, email, password });
  assert.equal(made.status, 200);
  return { email, token: made.body.token, user: made.body.user };
}

test('a new account is signed in but has no shop, so it cannot sync yet', async () => {
  const a = await account();
  const me = await call('GET', '/me', null, a.token);
  assert.equal(me.body.user.email, a.email);
  assert.equal(me.body.shop, null);
  assert.equal(JSON.stringify(me.body).includes('pass'), false);
  assert.equal((await push(a.token, [clientAdd()])).status, 409);

  const again = await post('/auth/signup', { name: 'Other', email: a.email.toUpperCase(), password });
  assert.equal(again.status, 409);
  for (const bad of [
    { name: '', email: mail(), password },
    { name: 'A', email: 'not-an-email', password },
    { name: 'A', email: mail(), password: 'short' },
  ]) {
    assert.equal((await post('/auth/signup', bad)).status, 400);
  }
});

test('signing in: a wrong password and an unknown email look the same', async () => {
  const a = await account();
  const wrong = await post('/auth/signin', { email: a.email, password: 'not-the-password' });
  const unknown = await post('/auth/signin', { email: mail(), password });
  assert.equal(wrong.status, 401);
  assert.deepEqual(wrong.body, unknown.body);
  const right = await post('/auth/signin', { email: ` ${a.email.toUpperCase()} `, password });
  assert.equal(right.status, 200);
  assert.notEqual(right.body.token, a.token);
});

test('an admin starts a shop, a worker joins with the code, and they share work', async () => {
  const admin = await account('Boss');
  const shop = await post('/shops', { name: '  Vonky   Lagos ' }, admin.token);
  assert.equal(shop.body.shop.name, 'Vonky Lagos');
  assert.equal(shop.body.shop.role, 'admin');
  assert.match(shop.body.shop.code, /^[A-HJ-KMNP-Z2-9]{8}$/);

  const worker = await account('Hand');
  assert.equal((await post('/shops/join', { code: 'AAAAAAAA' }, worker.token)).status, 404);
  const code = shop.body.shop.code;
  const joined = await post('/shops/join', { code: `${code.slice(0, 4)}-${code.slice(4).toLowerCase()}` }, worker.token);
  // The first time is a request: the admin has to let them in.
  assert.equal(joined.body.entered, false);
  assert.equal(joined.body.shop, null);
  await post('/team/approve', { user_id: worker.user.id }, admin.token);
  const inside = await post('/shops/join', { code }, worker.token);
  assert.equal(inside.body.shop.role, 'worker');
  assert.equal(inside.body.shop.code, code);

  const op = clientAdd('Shared');
  await push(admin.token, [op]);
  assert.ok((await pullAll(worker.token)).some((o) => o.op_id === op.op_id));

  const outsider = await account('Elsewhere');
  await post('/shops', { name: 'Other shop' }, outsider.token);
  assert.equal((await pullAll(outsider.token)).some((o) => o.op_id === op.op_id), false);

  assert.equal((await call('PATCH', '/shop', { name: 'Mine now' }, worker.token)).status, 403);
  const renamed = await call('PATCH', '/shop', { name: 'Vonky Ikeja' }, admin.token);
  assert.equal(renamed.body.shop.name, 'Vonky Ikeja');
  assert.equal((await call('GET', '/me', null, worker.token)).body.shop.name, 'Vonky Ikeja');

  // Signing in again lands back in the shop.
  const back = await post('/auth/signin', { email: worker.email, password });
  assert.equal(back.body.shop.code, code);
});

test('logging out ends access at once', async () => {
  const a = await account();
  await post('/shops', { name: 'Shop' }, a.token);
  assert.equal((await push(a.token, [clientAdd()])).status, 200);
  assert.equal((await post('/auth/signout', null, a.token)).status, 200);
  assert.equal((await call('GET', '/me', null, a.token)).status, 401);
  assert.equal((await push(a.token, [clientAdd()])).status, 401);
});

test('account routes need a person and a live sign-in', async () => {
  for (const token of [null, tokens.expired, tokens.revoked]) {
    assert.equal((await call('GET', '/me', null, token)).status, 401);
    assert.equal((await post('/shops', { name: 'X' }, token)).status, 401);
  }
  // A bare device token belongs to no person.
  assert.equal((await post('/shops', { name: 'X' }, tokens.a)).status, 403);
});

test('a reset code works once, even when many race, and signs every device out', async () => {
  const a = await account();
  assert.deepEqual((await post('/auth/forgot', { email: mail() })).body, { ok: true });
  assert.deepEqual((await post('/auth/forgot', { email: a.email })).body, { ok: true });
  newReset(persist, a.user.id, '123456');
  const fresh = 'a-brand-new-password';
  assert.equal((await post('/auth/reset', { email: a.email, code: '000000', password: fresh })).status, 400);
  const racers = await Promise.all(
    Array.from({ length: 4 }, () => post('/auth/reset', { email: a.email, code: '123456', password: fresh })),
  );
  assert.equal(racers.filter((r) => r.status === 200).length, 1);
  assert.equal((await post('/auth/reset', { email: a.email, code: '123456', password: fresh })).status, 400);
  assert.equal((await call('GET', '/me', null, a.token)).status, 401);
  assert.equal((await post('/auth/signin', { email: a.email, password })).status, 401);
  assert.equal((await post('/auth/signin', { email: a.email, password: fresh })).status, 200);
});

test('a reset code gives up after five wrong tries, and an old one does not work', async () => {
  const a = await account();
  newReset(persist, a.user.id, '654321');
  for (let i = 0; i < 5; i++) {
    assert.equal((await post('/auth/reset', { email: a.email, code: '111111', password })).status, 400);
  }
  assert.equal((await post('/auth/reset', { email: a.email, code: '654321', password })).status, 400);
  newReset(persist, a.user.id, '222222', { expiresIn: -1000 });
  assert.equal((await post('/auth/reset', { email: a.email, code: '222222', password })).status, 400);
});

test('too many sign-in tries for one email are slowed down', async () => {
  const email = mail();
  const replies = [];
  for (let i = 0; i < 11; i++) replies.push(await post('/auth/signin', { email, password }));
  assert.equal(replies.slice(0, 10).every((r) => r.status === 401), true);
  assert.equal(replies[10].status, 429);
});
