import { allowed } from './auth.js';
import { body, tidyName } from './accounts.js';
import { fail, ok } from './http.js';
import { permsOf, startPerms } from './perms.js';

// No 0, O, 1, I or L, so a code read aloud is not misheard.
const letters = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

function newCode() {
  const raw = crypto.getRandomValues(new Uint8Array(8));
  return [...raw].map((b) => letters[b % letters.length]).join('');
}

/** Who is signed in, the shop this session is in (or null), and their teams. */
export async function me(env, session) {
  const user = await env.DB.prepare('SELECT id, name, email, photo_id FROM users WHERE id = ?1')
    .bind(session.user_id)
    .first();
  const { results } = await env.DB.prepare(
    `SELECT w.id, w.name, w.invite_code AS code, m.role, m.status, m.perms FROM workspaces w
     JOIN members m ON m.workspace_id = w.id AND m.user_id = ?1 ORDER BY m.joined_at`,
  )
    .bind(session.user_id)
    .all();
  const here = results.find((t) => t.id === session.workspace_id && t.status === 'active');
  const shop = here
    ? { id: here.id, name: here.name, code: here.code, role: here.role, perms: [...permsOf({ ...session, ...here })] }
    : null;
  // The code of a team is only for people already inside it.
  const teams = results.map((t) => ({ id: t.id, name: t.name, role: t.role, status: t.status }));
  return { user, shop, teams };
}

export const whoAmI = async (_request, env, session) => ok(await me(env, session));

const badShopName = () => fail(400, 'bad_name', 'Give the shop a name, up to 60 letters.');

/** Starts a shop. The person who starts it is its admin. */
export async function createShop(request, env, session) {
  const { value, reply } = await body(request);
  if (reply) return reply;
  const name = tidyName(value.name);
  if (!name || name.length > 60) return badShopName();
  if (!(await allowed(env, `shop:${session.user_id}`, 5, 60))) {
    return fail(429, 'slow_down', 'Too many tries. Wait a few minutes and try again.');
  }
  const id = crypto.randomUUID();
  const now = Date.now();
  for (let tries = 0; tries < 5; tries++) {
    try {
      await env.DB.batch([
        env.DB.prepare('INSERT INTO workspaces (id, name, created_at, invite_code) VALUES (?1, ?2, ?3, ?4)').bind(id, name, now, newCode()),
        env.DB.prepare("INSERT INTO members (workspace_id, user_id, role, joined_at) VALUES (?1, ?2, 'admin', ?3)").bind(id, session.user_id, now),
        env.DB.prepare('UPDATE sessions SET workspace_id = ?1 WHERE id = ?2').bind(id, session.id),
      ]);
      return ok(await me(env, { ...session, workspace_id: id }));
    } catch (error) {
      // The code was already in use: try another.
      if (!String(error?.message).includes('UNIQUE')) throw error;
    }
  }
  throw new Error('no free code');
}

/**
 * Asks to join a shop with its group code. The first time, the admin has to
 * let the person in. After that the same code takes them straight in.
 */
export async function joinShop(request, env, session) {
  const { value, reply } = await body(request);
  if (reply) return reply;
  const code = typeof value.code === 'string' ? value.code.toUpperCase().replace(/[^A-Z0-9]/g, '') : '';
  if (!(await allowed(env, `join:${session.user_id}`, 10, 15))) {
    return fail(429, 'slow_down', 'Too many tries. Wait a few minutes and try again.');
  }
  const shop = code.length === 8
    ? await env.DB.prepare('SELECT id FROM workspaces WHERE invite_code = ?1').bind(code).first()
    : null;
  if (!shop) return fail(404, 'bad_code', 'That code does not match a team. Check it and try again.');
  await env.DB.prepare(
    `INSERT INTO members (workspace_id, user_id, role, joined_at, status, perms)
     VALUES (?1, ?2, 'worker', ?3, 'pending', ?4) ON CONFLICT DO NOTHING`,
  )
    .bind(shop.id, session.user_id, Date.now(), startPerms.join(','))
    .run();
  return enter(env, session, shop.id);
}

/** Moves this session into a team, if the person has been let in. */
async function enter(env, session, shopId) {
  const moved = await env.DB.prepare(
    `UPDATE sessions SET workspace_id = ?1 WHERE id = ?2 AND EXISTS
       (SELECT 1 FROM members WHERE workspace_id = ?1 AND user_id = ?3 AND status = 'active')`,
  )
    .bind(shopId, session.id, session.user_id)
    .run();
  const inside = moved.meta.changes === 1;
  return ok({ entered: inside, ...(await me(env, inside ? { ...session, workspace_id: shopId } : session)) });
}

/** Switches to another team the person already belongs to. */
export async function switchShop(request, env, session) {
  const { value, reply } = await body(request);
  if (reply) return reply;
  const entered = await enter(env, session, typeof value.shop_id === 'string' ? value.shop_id : '');
  const data = await entered.clone().json();
  return data.entered ? entered : fail(403, 'not_allowed', 'You are not in that team yet.');
}

/** Changes the shop's name. Only its admin may. */
export async function renameShop(request, env, session) {
  if (session.role !== 'admin') {
    return fail(403, 'not_allowed', 'Only the shop admin can change this.');
  }
  const { value, reply } = await body(request);
  if (reply) return reply;
  const name = tidyName(value.name);
  if (!name || name.length > 60) return badShopName();
  await env.DB.prepare('UPDATE workspaces SET name = ?1 WHERE id = ?2').bind(name, session.workspace_id).run();
  return ok(await me(env, session));
}
