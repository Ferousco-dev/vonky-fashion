/** Everything an admin can switch on or off for a worker. */
export const allPerms = ['see_sizes', 'edit_sizes', 'amounts', 'receipts', 'add_cloths'];

/** What a person gets when the admin first lets them in. Money stays off. */
export const startPerms = ['see_sizes', 'edit_sizes', 'add_cloths'];

/** The permissions of a session. Admins, and device tokens, have them all. */
export function permsOf(session) {
  if (!session.user_id || session.role === 'admin') return new Set(allPerms);
  return new Set(String(session.perms ?? '').split(',').filter((p) => allPerms.includes(p)));
}

/** Which permission a change needs. A kind not listed here is refused. */
const needs = {
  'client.add': 'add_cloths',
  'client.edit': 'add_cloths',
  'garment.add': 'add_cloths',
  'photo.add': 'add_cloths',
  'measurement.add': 'edit_sizes',
  'garment.edit': 'amounts',
  'receipt.add': 'receipts',
};

/** May this person make this change? `payload` is the stored JSON text. */
export function maySend(perms, op) {
  const need = Object.hasOwn(needs, op.kind) ? needs[op.kind] : null;
  if (!need || !perms.has(need)) return false;
  // Setting a price on a new cloth needs the money permission too.
  if (op.kind === 'garment.add' && !perms.has('amounts')) {
    return JSON.parse(op.payload).amount == null;
  }
  return true;
}

/** A change as this person may see it, or null when it is not for them. */
export function forReader(perms, op) {
  if (op.kind === 'measurement.add' && !perms.has('see_sizes')) return null;
  if (op.kind === 'receipt.add' && !perms.has('receipts')) return null;
  if (perms.has('amounts')) return op;
  if (op.kind === 'garment.edit') return null;
  if (op.kind === 'garment.add' && op.payload.amount != null) {
    const { amount: _hidden, ...rest } = op.payload;
    return { ...op, payload: rest };
  }
  return op;
}
