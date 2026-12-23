/** Everything an admin can switch on or off for a worker. */
export const allPerms = [
  'see_sizes',
  'edit_sizes',
  'add_cloths',
  'edit_customers',
  'see_phones',
  'amounts',
  'edit_amounts',
  'see_receipts',
  'receipts',
];

/** What a person gets when the admin first lets them in. Money and phone numbers stay off. */
export const startPerms = ['see_sizes', 'edit_sizes', 'add_cloths'];

// Changing a thing needs seeing it. `amounts` is seeing prices and
// `receipts` is making receipts: the names are older than the split.
const comesWith = { edit_sizes: 'see_sizes', edit_amounts: 'amounts', receipts: 'see_receipts' };

/** A list of permissions with what each one needs added, in a fixed order. */
export function tidyPerms(list) {
  const want = new Set(list);
  for (const [perm, needs] of Object.entries(comesWith)) if (want.has(perm)) want.add(needs);
  return allPerms.filter((p) => want.has(p));
}

/** The permissions of a session. Admins, and device tokens, have them all. */
export function permsOf(session) {
  if (!session.user_id || session.role === 'admin') return new Set(allPerms);
  return new Set(tidyPerms(String(session.perms ?? '').split(',')));
}

/** Which permission a change needs. A kind not listed here is refused. */
const needs = {
  'client.add': 'add_cloths',
  'client.edit': 'edit_customers',
  'garment.add': 'add_cloths',
  'photo.add': 'add_cloths',
  'measurement.add': 'edit_sizes',
  'garment.edit': 'edit_amounts',
  'receipt.add': 'receipts',
};

/** May this person make this change? `payload` is the stored JSON text. */
export function maySend(perms, op) {
  const need = Object.hasOwn(needs, op.kind) ? needs[op.kind] : null;
  if (!need || !perms.has(need)) return false;
  // Setting a price on a new cloth needs the money permission too.
  if (op.kind === 'garment.add' && !perms.has('edit_amounts')) {
    return JSON.parse(op.payload).amount == null;
  }
  return true;
}

/** A change as this person may see it, or null when it is not for them. */
export function forReader(perms, op) {
  if (op.kind === 'measurement.add' && !perms.has('see_sizes')) return null;
  if (op.kind === 'receipt.add' && !perms.has('see_receipts')) return null;
  if ((op.kind === 'client.add' || op.kind === 'client.edit') && !perms.has('see_phones')) {
    const { phone: _hidden, ...rest } = op.payload;
    op = { ...op, payload: rest };
  }
  if (perms.has('amounts')) return op;
  if (op.kind === 'garment.edit') return null;
  if (op.kind === 'garment.add' && op.payload.amount != null) {
    const { amount: _hidden, ...rest } = op.payload;
    return { ...op, payload: rest };
  }
  return op;
}
