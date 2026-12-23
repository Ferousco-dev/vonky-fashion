import assert from 'node:assert/strict';
import { test } from 'node:test';
import { api, auth, clientAdd, id, measurement, pullAll, push } from './helpers.mjs';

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

async function account(name) {
  const made = await post('/auth/signup', { name, email: `r-${id()}@example.test`, password });
  return { token: made.body.token, id: made.body.user.id };
}

/** An admin with a shop, and a worker who has asked to join it. */
async function team() {
  const admin = await account('Boss');
  const shop = (await post('/shops', { name: 'Roles shop' }, admin.token)).body.shop;
  const worker = await account('Hand');
  const asked = await post('/shops/join', { code: shop.code }, worker.token);
  return { admin, worker, shop, asked };
}

const cloth = (clientId, extra = {}) => ({
  op_id: id(),
  kind: 'garment.add',
  entity_id: id(),
  payload: { client_id: clientId, name: 'Agbada', ...extra },
  created_at: Date.now(),
});
const price = (garmentId, amount) => ({
  op_id: id(),
  kind: 'garment.edit',
  entity_id: garmentId,
  payload: { amount },
  created_at: Date.now(),
});
const setPerms = (t, perms) => call('PATCH', '/team/member', { user_id: t.worker.id, perms }, t.admin.token);
const statusOf = (reply, op) => reply.body.results.find((r) => r.op_id === op.op_id).status;

test('joining is a request until the admin lets the person in', async () => {
  const t = await team();
  assert.equal(t.asked.body.entered, false);
  assert.equal(t.asked.body.teams[0].status, 'pending');
  assert.equal(JSON.stringify(t.asked.body).includes(t.shop.code), false);
  assert.equal((await push(t.worker.token, [clientAdd()])).status, 409);
  assert.equal((await post('/shops/switch', { shop_id: t.shop.id }, t.worker.token)).status, 403);

  // Only the admin of that team can let them in.
  const stranger = await account('Stranger');
  await post('/shops', { name: 'Other' }, stranger.token);
  assert.equal((await post('/team/approve', { user_id: t.worker.id }, stranger.token)).status, 404);
  assert.equal((await post('/team/approve', { user_id: t.worker.id }, t.worker.token)).status, 409);

  const list = await call('GET', '/team', null, t.admin.token);
  assert.equal(list.body.people.find((p) => p.id === t.worker.id).status, 'pending');
  assert.equal((await post('/team/approve', { user_id: t.worker.id }, t.admin.token)).status, 200);
  assert.equal((await post('/team/approve', { user_id: t.worker.id }, t.admin.token)).status, 404);

  // From now on the code, or a switch, goes straight in.
  const back = await post('/shops/join', { code: t.shop.code }, t.worker.token);
  assert.equal(back.body.entered, true);
  assert.equal(back.body.shop.role, 'worker');
  assert.equal((await push(t.worker.token, [clientAdd()])).status, 200);
});

test('a person in two teams switches between them, and only theirs', async () => {
  const t = await team();
  await post('/team/approve', { user_id: t.worker.id }, t.admin.token);
  const own = (await post('/shops', { name: 'My own' }, t.worker.token)).body;
  assert.equal(own.shop.role, 'admin');
  assert.equal(own.teams.length, 2);
  const mine = clientAdd('Mine only');
  await push(t.worker.token, [mine]);
  const moved = await post('/shops/switch', { shop_id: t.shop.id }, t.worker.token);
  assert.equal(moved.body.shop.id, t.shop.id);
  assert.equal((await pullAll(t.worker.token)).some((o) => o.op_id === mine.op_id), false);
  assert.equal((await post('/shops/switch', { shop_id: own.shop.id }, t.admin.token)).status, 403);
  assert.equal((await post('/shops/switch', { shop_id: 'nope' }, t.admin.token)).status, 403);
});

test('only the admin sees the team or changes it', async () => {
  const t = await team();
  await post('/team/approve', { user_id: t.worker.id }, t.admin.token);
  await post('/shops/join', { code: t.shop.code }, t.worker.token);
  assert.equal((await call('GET', '/team', null, t.worker.token)).status, 403);
  for (const path of ['/team/approve', '/team/remove']) {
    assert.equal((await post(path, { user_id: t.admin.id }, t.worker.token)).status, 403);
  }
  assert.equal((await call('PATCH', '/team/member', { user_id: t.worker.id, perms: ['amounts'] }, t.worker.token)).status, 403);
  // The admin cannot be removed or limited, even by themself.
  assert.equal((await post('/team/remove', { user_id: t.admin.id }, t.admin.token)).status, 404);
  assert.equal((await setPerms(t, ['fly'])).status, 400);
});

test('what a worker may not do is refused, and what they may not see is never sent', async () => {
  const t = await team();
  await post('/team/approve', { user_id: t.worker.id }, t.admin.token);
  await post('/shops/join', { code: t.shop.code }, t.worker.token);
  const me = await call('GET', '/me', null, t.worker.token);
  assert.deepEqual(me.body.shop.perms.sort(), ['add_cloths', 'edit_sizes', 'see_sizes']);

  const client = clientAdd();
  const garment = cloth(client.entity_id, { amount: 25000 });
  const sizes = measurement(garment.entity_id, null, { chest: 40 });
  const raise = price(garment.entity_id, 30000);
  await push(t.admin.token, [client, garment, sizes, raise]);

  // Money is off at first: no prices in or out.
  let seen = await pullAll(t.worker.token);
  assert.equal('amount' in seen.find((o) => o.op_id === garment.op_id).payload, false);
  assert.equal(seen.some((o) => o.op_id === raise.op_id), false);
  assert.ok(seen.some((o) => o.op_id === sizes.op_id));
  const tryPrice = price(garment.entity_id, 1);
  const priced = cloth(client.entity_id, { amount: 5 });
  const plain = cloth(client.entity_id);
  const sent = await push(t.worker.token, [tryPrice, priced, plain]);
  assert.equal(statusOf(sent, tryPrice), 'refused');
  assert.equal(statusOf(sent, priced), 'refused');
  assert.equal(statusOf(sent, plain), 'accepted');
  const stored = await pullAll(t.admin.token);
  assert.equal(stored.some((o) => o.op_id === tryPrice.op_id || o.op_id === priced.op_id), false);

  // Switched off, it stops at once, with the same sign-in.
  await setPerms(t, ['edit_amounts']);
  seen = await pullAll(t.worker.token);
  assert.equal(seen.some((o) => o.kind === 'measurement.add'), false);
  assert.equal(seen.find((o) => o.op_id === garment.op_id).payload.amount, 25000);
  const more = measurement(garment.entity_id, null, { chest: 41 });
  const another = cloth(client.entity_id);
  const second = await push(t.worker.token, [more, another, price(garment.entity_id, 2)]);
  assert.equal(statusOf(second, more), 'refused');
  assert.equal(statusOf(second, another), 'refused');
  assert.equal(second.body.results.filter((r) => r.status === 'accepted').length, 1);
  const photo = await fetch(`${api}/photos/${id()}`, { method: 'PUT', headers: auth(t.worker.token), body: 'x' });
  assert.equal(photo.status, 403);
});

test('a removed worker loses access at once', async () => {
  const t = await team();
  await post('/team/approve', { user_id: t.worker.id }, t.admin.token);
  await post('/shops/join', { code: t.shop.code }, t.worker.token);
  assert.equal((await push(t.worker.token, [clientAdd()])).status, 200);
  assert.equal((await post('/team/remove', { user_id: t.worker.id }, t.admin.token)).status, 200);
  assert.equal((await push(t.worker.token, [clientAdd()])).status, 409);
  assert.equal((await call('GET', '/me', null, t.worker.token)).body.shop, null);
});

test('many approvals racing let the person in once', async () => {
  const t = await team();
  const replies = await Promise.all(
    Array.from({ length: 12 }, () => post('/team/approve', { user_id: t.worker.id }, t.admin.token)),
  );
  assert.equal(replies.filter((r) => r.status === 200).length, 1);
});

const receipt = (garmentId, extra = {}) => ({
  op_id: id(),
  kind: 'receipt.add',
  entity_id: id(),
  payload: {
    garment_id: garmentId,
    title: 'Roles shop',
    number: 'Receipt #1',
    client: 'Ada',
    date: '1 Jan 2027',
    time: '9:00am',
    item: 'Agbada',
    amount: 25000,
    deposit: 5000,
    note: 'Thank you!',
    ...extra,
  },
  created_at: Date.now(),
});

test('receipts: only those allowed make or see them, and they must be well formed', async () => {
  const t = await team();
  await post('/team/approve', { user_id: t.worker.id }, t.admin.token);
  await post('/shops/join', { code: t.shop.code }, t.worker.token);
  const garment = id();
  const kept = receipt(garment);
  assert.equal(statusOf(await push(t.admin.token, [kept]), kept), 'accepted');
  assert.equal((await pullAll(t.worker.token)).some((o) => o.kind === 'receipt.add'), false);
  const mine = receipt(garment);
  assert.equal(statusOf(await push(t.worker.token, [mine]), mine), 'refused');

  await setPerms(t, ['receipts']);
  assert.ok((await pullAll(t.worker.token)).some((o) => o.op_id === kept.op_id));
  assert.equal(statusOf(await push(t.worker.token, [mine]), mine), 'accepted');
  for (const bad of [{ amount: -1 }, { deposit: 1.5 }, { title: 'x'.repeat(61) }, { garment_id: 'no' }, { note: 7 }]) {
    assert.equal((await push(t.admin.token, [receipt(garment, bad)])).status, 400);
  }
});

const edit = (clientId, payload) => ({
  op_id: id(),
  kind: 'client.edit',
  entity_id: clientId,
  payload,
  created_at: Date.now(),
});

test('phone numbers and customer details: hidden and refused until switched on, and again after', async () => {
  const t = await team();
  await post('/team/approve', { user_id: t.worker.id }, t.admin.token);
  await post('/shops/join', { code: t.shop.code }, t.worker.token);
  const client = { ...clientAdd(), payload: { name: 'Ada Obi', phone: '08011112222' } };
  const moved = edit(client.entity_id, { phone: '08033334444' });
  await push(t.admin.token, [client, moved]);
  const phones = async () =>
    (await pullAll(t.worker.token)).filter((o) => o.entity_id === client.entity_id).map((o) => o.payload.phone);

  // Off at first: the person arrives with a name and no number.
  assert.deepEqual(await phones(), [undefined, undefined]);
  assert.equal(JSON.stringify(await pullAll(t.worker.token)).includes('0803333'), false);
  const rename = edit(client.entity_id, { name: 'Ada O.' });
  assert.equal(statusOf(await push(t.worker.token, [rename]), rename), 'refused');
  // A worker can still add a customer with a number they were given.
  const walkIn = { ...clientAdd(), payload: { name: 'Bola', phone: '08055556666' } };
  assert.equal(statusOf(await push(t.worker.token, [walkIn]), walkIn), 'accepted');

  await setPerms(t, ['see_phones', 'edit_customers']);
  assert.deepEqual(await phones(), ['08011112222', '08033334444']);
  assert.equal(statusOf(await push(t.worker.token, [rename]), rename), 'accepted');

  await setPerms(t, []);
  assert.deepEqual(await phones(), [undefined, undefined, undefined]);
  const again = edit(client.entity_id, { archived: true });
  assert.equal(statusOf(await push(t.worker.token, [again]), again), 'refused');
});

test('seeing is separate from changing: prices and receipts', async () => {
  const t = await team();
  await post('/team/approve', { user_id: t.worker.id }, t.admin.token);
  await post('/shops/join', { code: t.shop.code }, t.worker.token);
  const client = clientAdd();
  const garment = cloth(client.entity_id, { amount: 25000 });
  const kept = receipt(garment.entity_id);
  await push(t.admin.token, [client, garment, kept]);

  // May look at prices and receipts, may not set or make them.
  const set = await setPerms(t, ['amounts', 'see_receipts']);
  assert.deepEqual(set.body.people.find((p) => p.id === t.worker.id).perms, ['amounts', 'see_receipts']);
  const seen = await pullAll(t.worker.token);
  assert.equal(seen.find((o) => o.op_id === garment.op_id).payload.amount, 25000);
  assert.ok(seen.some((o) => o.op_id === kept.op_id));
  const tryPrice = price(garment.entity_id, 1);
  const priced = cloth(client.entity_id, { amount: 5 });
  const mine = receipt(garment.entity_id);
  const sent = await push(t.worker.token, [tryPrice, priced, mine]);
  for (const op of [tryPrice, priced, mine]) assert.equal(statusOf(sent, op), 'refused');

  // Changing a thing brings seeing it along.
  const both = await setPerms(t, ['edit_amounts', 'receipts', 'edit_sizes']);
  assert.deepEqual(both.body.people.find((p) => p.id === t.worker.id).perms, [
    'see_sizes',
    'edit_sizes',
    'amounts',
    'edit_amounts',
    'see_receipts',
    'receipts',
  ]);
  const now = await push(t.worker.token, [tryPrice, mine]);
  assert.equal(statusOf(now, tryPrice), 'accepted');
  assert.equal(statusOf(now, mine), 'accepted');
});
