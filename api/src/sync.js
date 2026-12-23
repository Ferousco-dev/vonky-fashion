import { fail, ok, readJson } from './http.js';
import { forReader, maySend, permsOf } from './perms.js';
import { parsePush } from './validate.js';

const maxBodyBytes = 1_000_000;

/**
 * Adds a device's changes to the ledger. A change whose op_id is already
 * stored is skipped, so sending the same batch twice changes nothing.
 */
export async function push(request, env, session) {
  const body = await readJson(request, maxBodyBytes);
  if (body.tooBig) {
    return fail(413, 'too_large', 'That is too much to send at once. Try again with less.');
  }
  const input = body.bad ? null : parsePush(body.value);
  if (!input) {
    return fail(400, 'bad_request', 'We could not read those changes. Update the app and try again.');
  }

  // What this person may not do is left out, and they are told which.
  const perms = permsOf(session);
  const refused = input.ops.filter((op) => !maySend(perms, op));
  input.ops = input.ops.filter((op) => maySend(perms, op));
  const no = refused.map((op) => ({ op_id: op.op_id, status: 'refused' }));
  if (input.ops.length === 0) return ok({ results: no });

  const now = Date.now();
  const insert = env.DB.prepare(
    `INSERT INTO ops
       (workspace_id, op_id, device_id, kind, entity_id, payload, created_at, received_at)
     VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8)
     ON CONFLICT (workspace_id, op_id) DO NOTHING`,
  );
  const ids = input.ops.map((op) => op.op_id);
  const marks = ids.map((_, i) => `?${i + 2}`).join(', ');
  const lookup = env.DB.prepare(
    `SELECT op_id, seq FROM ops WHERE workspace_id = ?1 AND op_id IN (${marks})`,
  ).bind(session.workspace_id, ...ids);

  const results = await env.DB.batch([
    ...input.ops.map((op) =>
      insert.bind(
        session.workspace_id,
        op.op_id,
        input.device_id,
        op.kind,
        op.entity_id,
        op.payload,
        op.created_at,
        now,
      ),
    ),
    lookup,
  ]);

  const seqs = new Map(results.at(-1).results.map((row) => [row.op_id, row.seq]));
  return ok({
    results: [
      ...input.ops.map((op, i) => ({
        op_id: op.op_id,
        seq: seqs.get(op.op_id),
        status: results[i].meta.changes === 1 ? 'accepted' : 'duplicate',
      })),
      ...no,
    ],
  });
}

/** Changes after a point in the ledger, oldest first, for this workspace only. */
export async function pull(request, env, session) {
  const url = new URL(request.url);
  const after = Number(url.searchParams.get('after') ?? 0);
  const limit = Number(url.searchParams.get('limit') ?? 200);
  if (!Number.isSafeInteger(after) || after < 0 || !Number.isSafeInteger(limit) || limit < 1) {
    return fail(400, 'bad_request', 'We could not read that request. Update the app and try again.');
  }
  const size = Math.min(limit, 500);
  const perms = permsOf(session);
  const { results } = await env.DB.prepare(
    `SELECT seq, op_id, device_id, kind, entity_id, payload, created_at
     FROM ops WHERE workspace_id = ?1 AND seq > ?2 ORDER BY seq LIMIT ?3`,
  )
    .bind(session.workspace_id, after, size + 1)
    .all();
  const page = results.slice(0, size);
  return ok({
    // Sizes and prices this person may not see never leave the server.
    ops: page
      .map((row) => forReader(perms, { ...row, payload: JSON.parse(row.payload) }))
      .filter(Boolean),
    next: page.length ? page.at(-1).seq : after,
    more: results.length > size,
  });
}
