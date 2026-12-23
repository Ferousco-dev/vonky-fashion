import { body } from './accounts.js';
import { fail, ok } from './http.js';
import { allPerms } from './perms.js';

const adminOnly = () => fail(403, 'not_allowed', 'Only the team admin can do this.');
const notFound = () => fail(404, 'not_found', 'That person is not in this team.');

/** Everyone in the team and everyone asking to join. Admin only. */
export async function listTeam(_request, env, session) {
  if (session.role !== 'admin') return adminOnly();
  const { results } = await env.DB.prepare(
    `SELECT u.id, u.name, u.email, m.role, m.status, m.perms FROM members m
     JOIN users u ON u.id = m.user_id WHERE m.workspace_id = ?1 ORDER BY m.joined_at`,
  )
    .bind(session.workspace_id)
    .all();
  return ok({
    people: results.map((p) => ({
      ...p,
      perms: p.role === 'admin' ? allPerms : p.perms.split(',').filter((x) => allPerms.includes(x)),
    })),
  });
}

/** Reads `user_id` from the body, for an admin acting on a worker. */
async function target(request, session) {
  if (session.role !== 'admin') return { reply: adminOnly() };
  const { value, reply } = await body(request);
  if (reply) return { reply };
  if (typeof value.user_id !== 'string' || value.user_id === session.user_id) {
    return { reply: notFound() };
  }
  return { value };
}

/** Lets a person who asked to join into the team. */
export async function approve(request, env, session) {
  const { value, reply } = await target(request, session);
  if (reply) return reply;
  const done = await env.DB.prepare(
    "UPDATE members SET status = 'active' WHERE workspace_id = ?1 AND user_id = ?2 AND status = 'pending'",
  )
    .bind(session.workspace_id, value.user_id)
    .run();
  return done.meta.changes === 1 ? listTeam(request, env, session) : notFound();
}

/** Takes a worker out of the team, or turns a request down. Access ends at once. */
export async function remove(request, env, session) {
  const { value, reply } = await target(request, session);
  if (reply) return reply;
  const done = await env.DB.prepare(
    "DELETE FROM members WHERE workspace_id = ?1 AND user_id = ?2 AND role = 'worker'",
  )
    .bind(session.workspace_id, value.user_id)
    .run();
  return done.meta.changes === 1 ? listTeam(request, env, session) : notFound();
}

/** Sets what a worker may do. */
export async function setPerms(request, env, session) {
  const { value, reply } = await target(request, session);
  if (reply) return reply;
  const { perms } = value;
  if (!Array.isArray(perms) || perms.length > allPerms.length || !perms.every((p) => allPerms.includes(p))) {
    return fail(400, 'bad_request', 'We could not read that. Update the app and try again.');
  }
  const done = await env.DB.prepare(
    "UPDATE members SET perms = ?3 WHERE workspace_id = ?1 AND user_id = ?2 AND role = 'worker'",
  )
    .bind(session.workspace_id, value.user_id, [...new Set(perms)].join(','))
    .run();
  return done.meta.changes === 1 ? listTeam(request, env, session) : notFound();
}
