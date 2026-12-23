import assert from 'node:assert/strict';
import { test } from 'node:test';
import { clientAdd, id, pullAll, push, tokens } from './helpers.mjs';

const cloth = (clientId, extra = {}) => ({
  op_id: id(),
  kind: 'garment.add',
  entity_id: id(),
  payload: { client_id: clientId, name: 'Agbada', kind: 'Agbada', ...extra },
  created_at: Date.now(),
});

const edit = (garmentId, payload) => ({
  op_id: id(),
  kind: 'garment.edit',
  entity_id: garmentId,
  payload,
  created_at: Date.now(),
});

test('a cloth can carry the amount agreed, and it can be changed', async () => {
  const client = clientAdd();
  const garment = cloth(client.entity_id, { amount: 25000 });
  const change = edit(garment.entity_id, { amount: 30000 });
  const reply = await push(tokens.a, [client, garment, change]);
  assert.equal(reply.status, 200);
  const stored = await pullAll(tokens.a);
  assert.equal(stored.find((o) => o.op_id === garment.op_id).payload.amount, 25000);
  assert.equal(stored.find((o) => o.op_id === change.op_id).payload.amount, 30000);
});

test('amounts that are not whole, positive money are refused', async () => {
  const client = clientAdd();
  await push(tokens.a, [client]);
  for (const amount of [-1, 12.5, '5000', 1e12, null]) {
    const bad = await push(tokens.a, [edit(id(), { amount })]);
    assert.equal(bad.status, 400, `edit with ${amount}`);
  }
  for (const amount of [-1, 12.5, '5000', 1e12]) {
    const bad = await push(tokens.a, [cloth(client.entity_id, { amount })]);
    assert.equal(bad.status, 400, `new cloth with ${amount}`);
  }
});
