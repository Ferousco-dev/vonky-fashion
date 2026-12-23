// Turns rows from the old Vonky app's customer export into changes the new
// app understands. Nothing here talks to a server, so it can be tested.
import { createHash } from 'node:crypto';

/** Reads CSV text with quoted fields into a list of objects. */
export function readCsv(text) {
  const rows = [];
  let row = [];
  let cell = '';
  let quoted = false;
  const src = text.replace(/^\uFEFF/, '');
  for (let i = 0; i < src.length; i++) {
    const ch = src[i];
    if (quoted) {
      if (ch === '"' && src[i + 1] === '"') (cell += '"'), i++;
      else if (ch === '"') quoted = false;
      else cell += ch;
    } else if (ch === '"') quoted = true;
    else if (ch === ',') (row.push(cell), (cell = ''));
    else if (ch === '\n' || ch === '\r') {
      if (ch === '\r' && src[i + 1] === '\n') i++;
      row.push(cell);
      rows.push(row);
      (row = []), (cell = '');
    } else cell += ch;
  }
  if (cell !== '' || row.length) (row.push(cell), rows.push(row));
  const [head, ...rest] = rows.filter((r) => r.some((c) => c !== ''));
  return rest.map((r) => Object.fromEntries(head.map((k, i) => [k, r[i] ?? ''])));
}

/** The same input always gives the same id, so a second run adds nothing. */
export function idFor(...parts) {
  const h = createHash('sha256').update(parts.join('|')).digest('hex');
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-${h.slice(12, 16)}-${h.slice(16, 20)}-${h.slice(20, 32)}`;
}

// Old part names that the new app calls something else.
const renamed = { lap: 'thigh', cap: 'head' };

function partName(key, labels) {
  const typed = (labels.get(key) ?? key).replace(/_/g, ' ');
  const name = typed.trim().toLowerCase().replace(/\s+/g, ' ').slice(0, 60);
  return renamed[name] ?? name;
}

/** Old sizes as the new app stores them. Null when there are none to keep. */
function sizes(values, labels) {
  const out = {};
  for (const [key, size] of Object.entries(values ?? {})) {
    if (!Number.isFinite(size) || size < 0 || size > 1000) continue;
    let name = partName(key, labels);
    if (!name) continue;
    // Two old parts with one name: keep both.
    for (let n = 2; name in out; n++) name = `${partName(key, labels)} ${n}`;
    out[name] = size;
  }
  return Object.keys(out).length ? out : null;
}

// Old times have no zone. They are read as UTC.
const at = (text) => Date.parse(/[zZ]|[+-]\d\d(:?\d\d)?$/.test(text) ? text : `${text}Z`) || 0;

function noteFor(old, labels) {
  const lines = [];
  const two = Object.entries(old.readings ?? {}).map(([k, v]) => `${partName(k, labels)} ${v}`);
  if (two.length) lines.push(`Two readings: ${two.join(', ')}`);
  for (const job of old.jobs ?? []) {
    const what = [job.style, job.yards ? `${job.yards} yards` : '', job.notes].filter(Boolean);
    if (what.length) lines.push(`Old job: ${what.join(', ')}`);
  }
  return lines.length ? lines.join('\n').slice(0, 2000) : undefined;
}

const same = (a, b) => JSON.stringify(Object.entries(a).sort()) === JSON.stringify(Object.entries(b).sort());

/** The changes that bring one old customer in: the person, one cloth, their sizes. */
export function opsFor(row) {
  const old = JSON.parse(row.data);
  const labels = new Map((old.customFields ?? []).map((f) => [f.key, f.label]));
  const made = at(old.createdAt ?? row.updated_at);
  const cloth = idFor('cloth', row.id);
  const age = String(old.ageGroup ?? '').toLowerCase();
  const op = (kind, entity_id, payload, created_at) => ({
    op_id: idFor('op', kind, entity_id),
    kind,
    entity_id,
    payload,
    created_at,
  });
  const ops = [
    op(
      'client.add',
      row.id,
      {
        name: old.name.trim().slice(0, 120),
        phone: old.phone ? String(old.phone).slice(0, 40) : undefined,
        age_group: ['child', 'teen', 'adult'].includes(age) ? age : undefined,
      },
      made,
    ),
    op('garment.add', cloth, { client_id: row.id, name: 'Sizes', note: noteFor(old, labels) }, made),
  ];

  // Older sets first, then the newest, each one pointing at the one before.
  const sets = (old.history ?? [])
    .map((h) => ({ unit: h.unit, values: sizes(h.values, labels), at: at(h.date) }))
    .filter((s) => s.values)
    .sort((a, b) => a.at - b.at);
  const now = sizes(old.measurements, labels);
  if (now && !(sets.length && same(sets.at(-1).values, now))) {
    const last = sets.length ? sets.at(-1).at + 1 : 0;
    sets.push({ unit: old.unit, values: now, at: Math.max(at(old.updatedAt ?? row.updated_at), last) });
  }
  let parent;
  sets.forEach((set, i) => {
    const id = idFor('sizes', row.id, i);
    ops.push(
      op(
        'measurement.add',
        id,
        { garment_id: cloth, parent_id: parent, unit: set.unit === 'cm' ? 'cm' : 'in', values: set.values },
        set.at,
      ),
    );
    parent = id;
  });
  return ops;
}
