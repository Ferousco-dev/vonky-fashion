import assert from 'node:assert/strict';
import { test } from 'node:test';
import { api, auth, clientAdd, id, measurement, pullAll, push, tokens } from './helpers.mjs';

test('refuses requests without a live sign-in', async () => {
  for (const headers of [{}, auth('x'.repeat(43)), auth(tokens.expired), auth(tokens.revoked)]) {
    const pull = await fetch(`${api}/sync/pull`, { headers });
    assert.equal(pull.status, 401);
    const body = await pull.json();
    assert.deepEqual(Object.keys(body).sort(), ['error', 'message', 'ok']);
    const send = await fetch(`${api}/sync/push`, { method: 'POST', headers, body: '{}' });
    assert.equal(send.status, 401);
  }
});

test('a change sent twice is stored once', async () => {
  const op = clientAdd();
  const first = await push(tokens.a, [op]);
  assert.equal(first.body.results[0].status, 'accepted');
  const again = await push(tokens.a, [op]);
  assert.equal(again.body.results[0].status, 'duplicate');
  assert.equal(again.body.results[0].seq, first.body.results[0].seq);
  const stored = (await pullAll(tokens.a)).filter((o) => o.op_id === op.op_id);
  assert.equal(stored.length, 1);
});

test('many devices racing with the same change: exactly one wins', async () => {
  const op = clientAdd('Racer');
  const replies = await Promise.all(Array.from({ length: 25 }, () => push(tokens.a, [op])));
  assert.ok(replies.every((r) => r.status === 200));
  const accepted = replies.filter((r) => r.body.results[0].status === 'accepted');
  assert.equal(accepted.length, 1);
  const stored = (await pullAll(tokens.a)).filter((o) => o.op_id === op.op_id);
  assert.equal(stored.length, 1);
});

test('a reused key never replaces what was stored first', async () => {
  const op = clientAdd('First name');
  await push(tokens.a, [op]);
  const reply = await push(tokens.a, [{ ...op, payload: { name: 'Second name' } }]);
  assert.equal(reply.body.results[0].status, 'duplicate');
  const stored = (await pullAll(tokens.a)).find((o) => o.op_id === op.op_id);
  assert.equal(stored.payload.name, 'First name');
});

test('two measurements from the same starting point are both kept', async () => {
  const garment = id();
  const base = measurement(garment, null, { chest: 40 });
  const mine = measurement(garment, base.entity_id, { chest: 41 });
  const theirs = measurement(garment, base.entity_id, { chest: 39.5 });
  await push(tokens.a, [base]);
  await Promise.all([push(tokens.a, [mine]), push(tokens.a, [theirs], id())]);
  const kept = (await pullAll(tokens.a)).filter((o) => o.payload.garment_id === garment);
  assert.equal(kept.length, 3);
  assert.deepEqual(kept.map((o) => o.payload.values.chest).sort(), [39.5, 40, 41]);
});

test('one shop never sees or blocks another shop', async () => {
  const op = clientAdd('Only A');
  await push(tokens.a, [op]);
  assert.ok(!(await pullAll(tokens.b)).some((o) => o.op_id === op.op_id));
  const same = await push(tokens.b, [{ ...op, payload: { name: 'Only B' } }]);
  assert.equal(same.body.results[0].status, 'accepted');
  const a = (await pullAll(tokens.a)).find((o) => o.op_id === op.op_id);
  assert.equal(a.payload.name, 'Only A');
});

test('a cloth carries its kind, its photo and the client age group', async () => {
  const client = { ...clientAdd('Tolu'), payload: { name: 'Tolu', age_group: 'child' } };
  const cloth = {
    op_id: id(),
    kind: 'garment.add',
    entity_id: id(),
    payload: { client_id: client.entity_id, name: 'Cap', kind: 'cap', photo_id: id() },
    created_at: Date.now(),
  };
  const reply = await push(tokens.a, [client, cloth]);
  assert.deepEqual(reply.body.results.map((r) => r.status), ['accepted', 'accepted']);
  const stored = (await pullAll(tokens.a)).find((o) => o.op_id === cloth.op_id);
  assert.deepEqual(stored.payload, cloth.payload);
});

test('pull hands back changes in order, a page at a time', async () => {
  const ops = Array.from({ length: 5 }, (_, i) => clientAdd(`Page ${i}`));
  const sent = await push(tokens.a, ops);
  const start = sent.body.results[0].seq - 1;
  const page = await fetch(`${api}/sync/pull?after=${start}&limit=2`, { headers: auth(tokens.a) });
  const body = await page.json();
  assert.deepEqual(body.ops.map((o) => o.op_id), [ops[0].op_id, ops[1].op_id]);
  assert.equal(body.more, true);
  assert.equal(body.next, body.ops[1].seq);
});

test('refuses changes it does not understand', async () => {
  const good = clientAdd();
  const bad = [
    [{ ...good, kind: 'client.delete' }],
    [{ ...good, op_id: 'not-an-id' }],
    [{ ...good, payload: { name: '' } }],
    [{ ...good, payload: { name: 'Ada', age_group: 'old' } }],
    [{ ...good, kind: 'garment.add', payload: { client_id: id(), name: 'Cap', photo_id: 'x' } }],
    [measurement(id(), null, { chest: -1 })],
    [measurement(id(), null, { chest: 'wide' })],
    [{ ...measurement(id(), null, { chest: 40 }), payload: { garment_id: id(), unit: 'ft', values: { a: 1 } } }],
    Array.from({ length: 51 }, () => clientAdd()),
    [],
  ];
  for (const ops of bad) {
    const reply = await push(tokens.a, ops);
    assert.equal(reply.status, 400);
    assert.equal(reply.body.ok, false);
  }
  const huge = await fetch(`${api}/sync/push`, {
    method: 'POST',
    headers: auth(tokens.a),
    body: 'x'.repeat(1_000_001),
  });
  assert.equal(huge.status, 413);
});

test('unknown paths are refused before sign-in details leak', async () => {
  const reply = await fetch(`${api}/admin`, { headers: auth(tokens.a) });
  assert.equal(reply.status, 404);
});
