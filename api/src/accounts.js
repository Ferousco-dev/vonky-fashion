import { allowed, hashPassword, sameText, startSession } from './auth.js';
import { fail, ok, readJson } from './http.js';
import { me } from './shops.js';

const wrong = () => fail(401, 'wrong_login', 'That email or password is not right.');
const slow = () => fail(429, 'slow_down', 'Too many tries. Wait a few minutes and try again.');

export const tidyEmail = (v) => (typeof v === 'string' ? v.trim().toLowerCase() : '');
const goodEmail = (v) => v.length <= 254 && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v);
export const goodPassword = (v) => typeof v === 'string' && v.length >= 8 && v.length <= 200;
export const tidyName = (v) => (typeof v === 'string' ? v.trim().replace(/\s+/g, ' ') : '');

/** Reads a small JSON object, or returns the reply to send back. */
export async function body(request) {
  const read = await readJson(request, 4096);
  const value = read.value;
  if (!value || typeof value !== 'object' || Array.isArray(value)) {
    return { reply: fail(400, 'bad_request', 'We could not read that.') };
  }
  return { value };
}

// Ten new accounts an hour from one address. Only the test run raises it.
const signUpsAllowed = (env) => Number(env.TEST_SIGNUPS) || 10;

export const ip = (request) => request.headers.get('cf-connecting-ip') ?? 'local';

export async function signUp(request, env) {
  const { value, reply } = await body(request);
  if (reply) return reply;
  const name = tidyName(value.name);
  const email = tidyEmail(value.email);
  if (!name || name.length > 60) return fail(400, 'bad_name', 'Add your name, up to 60 letters.');
  if (!goodEmail(email)) return fail(400, 'bad_email', 'That email does not look right.');
  if (!goodPassword(value.password)) {
    return fail(400, 'bad_password', 'Use a password with at least 8 characters.');
  }
  if (!(await allowed(env, `signup:${ip(request)}`, signUpsAllowed(env), 60))) return slow();
  const { hash, salt } = await hashPassword(value.password);
  const id = crypto.randomUUID();
  const made = await env.DB.prepare(
    `INSERT INTO users (id, email, name, pass_hash, pass_salt, created_at)
     VALUES (?1, ?2, ?3, ?4, ?5, ?6) ON CONFLICT (email) DO NOTHING`,
  )
    .bind(id, email, name, hash, salt, Date.now())
    .run();
  if (made.meta.changes !== 1) {
    return fail(409, 'email_taken', 'That email already has an account. Sign in.');
  }
  const token = await startSession(env, id);
  return ok({ token, ...(await me(env, { user_id: id, workspace_id: null })) });
}

export async function signIn(request, env) {
  const { value, reply } = await body(request);
  if (reply) return reply;
  const email = tidyEmail(value.email);
  if (!goodEmail(email) || typeof value.password !== 'string' || value.password.length > 200) {
    return wrong();
  }
  if (!(await allowed(env, `signin:${email}`, 10, 15))) return slow();
  const user = await env.DB.prepare('SELECT id, pass_hash, pass_salt FROM users WHERE email = ?1')
    .bind(email)
    .first();
  // The same slow work whether or not the email exists, so timing says nothing.
  const { hash } = await hashPassword(value.password, user?.pass_salt ?? '00'.repeat(16));
  if (!user || !sameText(hash, user.pass_hash)) return wrong();
  // Back into the shop joined most recently, if any.
  const last = await env.DB.prepare(
    "SELECT workspace_id FROM members WHERE user_id = ?1 AND status = 'active' ORDER BY joined_at DESC LIMIT 1",
  )
    .bind(user.id)
    .first();
  const workspace = last?.workspace_id ?? null;
  const token = await startSession(env, user.id, workspace);
  return ok({ token, ...(await me(env, { user_id: user.id, workspace_id: workspace })) });
}

/** Ends this session now. The token stops working at once. */
export async function signOut(_request, env, session) {
  await env.DB.prepare('UPDATE sessions SET revoked_at = ?1 WHERE id = ?2 AND revoked_at IS NULL')
    .bind(Date.now(), session.id)
    .run();
  return ok();
}
