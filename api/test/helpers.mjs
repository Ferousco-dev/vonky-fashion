import { randomUUID } from 'node:crypto';

export const api = process.env.API;
export const tokens = {
  a: process.env.TOKEN_A,
  b: process.env.TOKEN_B,
  expired: process.env.TOKEN_EXPIRED,
  revoked: process.env.TOKEN_REVOKED,
};
export const device = randomUUID();
export const id = randomUUID;

export const auth = (token) => ({ authorization: `Bearer ${token}` });

export async function push(token, ops, deviceId = device) {
  const response = await fetch(`${api}/sync/push`, {
    method: 'POST',
    headers: { ...auth(token), 'content-type': 'application/json' },
    body: JSON.stringify({ device_id: deviceId, ops }),
  });
  return { status: response.status, body: await response.json() };
}

export async function pullAll(token) {
  const ops = [];
  let after = 0;
  for (;;) {
    const response = await fetch(`${api}/sync/pull?after=${after}&limit=500`, {
      headers: auth(token),
    });
    const body = await response.json();
    ops.push(...body.ops);
    after = body.next;
    if (!body.more) return ops;
  }
}

export const clientAdd = (name = 'Ada Obi') => ({
  op_id: id(),
  kind: 'client.add',
  entity_id: id(),
  payload: { name },
  created_at: Date.now(),
});

export const measurement = (garment, parent, values) => ({
  op_id: id(),
  kind: 'measurement.add',
  entity_id: id(),
  payload: { garment_id: garment, parent_id: parent, unit: 'in', values },
  created_at: Date.now(),
});
