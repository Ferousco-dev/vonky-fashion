const ID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;

export const isId = (v) => typeof v === 'string' && ID.test(v);
const isText = (v, max) => typeof v === 'string' && v.length <= max;
const isName = (v) => isText(v, 120) && v.trim().length > 0;
const optional = (v, check) => v === undefined || v === null || check(v);
const isAge = (v) => v === 'child' || v === 'teen' || v === 'adult';
// Money in whole naira. No fractions, nothing below zero.
const isAmount = (v) => Number.isSafeInteger(v) && v >= 0 && v <= 1_000_000_000;
const isObject = (v) => v !== null && typeof v === 'object' && !Array.isArray(v);

function isValues(v) {
  if (!isObject(v)) return false;
  const entries = Object.entries(v);
  if (entries.length === 0 || entries.length > 60) return false;
  return entries.every(
    ([part, size]) =>
      part.length > 0 &&
      part.length <= 60 &&
      Number.isFinite(size) &&
      size >= 0 &&
      size <= 1000,
  );
}

/** What each kind of change must carry. Anything else is refused. */
const payloads = {
  'client.add': (p) =>
    isName(p.name) && optional(p.phone, (v) => isText(v, 40)) && optional(p.age_group, isAge),
  'client.edit': (p) =>
    optional(p.name, isName) &&
    optional(p.age_group, isAge) &&
    optional(p.phone, (v) => isText(v, 40)) &&
    optional(p.archived, (v) => typeof v === 'boolean'),
  'garment.add': (p) =>
    isId(p.client_id) &&
    isName(p.name) &&
    optional(p.kind, (v) => isText(v, 60)) &&
    optional(p.photo_id, isId) &&
    optional(p.amount, isAmount) &&
    optional(p.note, (v) => isText(v, 2000)),
  // The amount agreed for a cloth can be changed later.
  'garment.edit': (p) => isAmount(p.amount),
  // A receipt is made once for a cloth and kept as it was written.
  'receipt.add': (p) =>
    isId(p.garment_id) &&
    ['title', 'number', 'client', 'date', 'time', 'item', 'note'].every((k) => isText(p[k], 60)) &&
    isAmount(p.amount) &&
    isAmount(p.deposit),
  'measurement.add': (p) =>
    isId(p.garment_id) &&
    optional(p.parent_id, isId) &&
    (p.unit === 'in' || p.unit === 'cm') &&
    isValues(p.values) &&
    optional(p.note, (v) => isText(v, 2000)),
  'photo.add': (p) => isId(p.garment_id) && isId(p.photo_id),
};

export const maxOps = 50;
const maxPayloadChars = 16_000;

/** Returns the cleaned ops, or null when the request is not acceptable. */
export function parsePush(body) {
  if (!isObject(body) || !isId(body.device_id)) return null;
  const { ops } = body;
  if (!Array.isArray(ops) || ops.length === 0 || ops.length > maxOps) return null;
  const clean = [];
  for (const op of ops) {
    if (!isObject(op) || !isId(op.op_id) || !isId(op.entity_id)) return null;
    if (!Number.isSafeInteger(op.created_at) || op.created_at < 0) return null;
    const check = Object.hasOwn(payloads, op.kind) ? payloads[op.kind] : null;
    if (!check || !isObject(op.payload) || !check(op.payload)) return null;
    const payload = JSON.stringify(op.payload);
    if (payload.length > maxPayloadChars) return null;
    clean.push({
      op_id: op.op_id,
      kind: op.kind,
      entity_id: op.entity_id,
      payload,
      created_at: op.created_at,
    });
  }
  return { device_id: body.device_id, ops: clean };
}
