import assert from 'node:assert/strict';
import { test } from 'node:test';
import { opsFor, readCsv } from '../scripts/old_data.mjs';
import { parsePush } from '../src/validate.js';
import { id, pullAll, push, tokens } from './helpers.mjs';

// A made-up customer in the shape of the old app's export.
const data = {
  name: 'Ada Test',
  phone: '08000000000',
  unit: 'in',
  ageGroup: 'Adult',
  createdAt: '2026-08-01T10:00:00.000000',
  updatedAt: '2026-08-03T10:00:00.000000',
  measurements: { lap: 24.5, round_chest: 40, cap: 22, custom_1: 9 },
  customFields: [{ key: 'custom_1', label: 'Arm Hole' }],
  readings: { sleeve: '24/36' },
  jobs: [{ style: 'Agbada, "big" one', yards: 5, notes: '' }],
  history: [{ date: '2026-08-02T10:00:00.000000', unit: 'in', values: { lap: 24 } }],
};
const csv = (customer) =>
  `id,team_code,name,data\n${customer},T1,Ada Test,"${JSON.stringify(data).replaceAll('"', '""')}"\n`;

test('an old customer becomes a person, a cloth and their sizes', () => {
  const customer = id();
  const ops = opsFor(readCsv(csv(customer))[0]);
  assert.deepEqual(ops.map((o) => o.kind), ['client.add', 'garment.add', 'measurement.add', 'measurement.add']);
  assert.equal(ops[1].payload.note, 'Two readings: sleeve 24/36\nOld job: Agbada, "big" one, 5 yards');
  assert.deepEqual(ops[2].payload.values, { thigh: 24 });
  assert.deepEqual(ops[3].payload.values, { thigh: 24.5, 'round chest': 40, head: 22, 'arm hole': 9 });
  assert.equal(ops[3].payload.parent_id, ops[2].entity_id);
  // The server's own checks accept every change.
  assert.ok(parsePush(JSON.parse(JSON.stringify({ device_id: id(), ops }))));
});

test('bringing the same old customer in twice adds them once', async () => {
  const ops = opsFor(readCsv(csv(id()))[0]);
  const first = await push(tokens.a, ops);
  assert.ok(first.body.results.every((r) => r.status === 'accepted'));
  const again = await push(tokens.a, opsFor(readCsv(csv(ops[0].entity_id))[0]));
  assert.ok(again.body.results.every((r) => r.status === 'duplicate'));
  const stored = (await pullAll(tokens.a)).filter((o) => o.entity_id === ops[0].entity_id);
  assert.equal(stored.length, 1);
});
