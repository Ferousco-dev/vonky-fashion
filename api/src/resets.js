import { allowed, hashPassword, sha256Hex } from './auth.js';
import { body, goodPassword, tidyEmail } from './accounts.js';
import { fail, log, ok } from './http.js';

const badCode = () => fail(400, 'bad_code', 'That code is not right, or it has run out. Ask for a new one.');
export const codeHash = (userId, code) => sha256Hex(`${userId}:${code}`);

function sixDigits() {
  const n = crypto.getRandomValues(new Uint32Array(1))[0] % 1_000_000;
  return String(n).padStart(6, '0');
}

/** Sends the code with Resend. The key is a Cloudflare secret. */
async function send(env, to, code) {
  if (!env.RESEND_API_KEY || !env.MAIL_FROM) {
    log({ level: 'warn', event: 'reset_not_sent', reason: 'mail_not_set_up' });
    return;
  }
  const response = await fetch('https://api.resend.com/emails', {
    method: 'POST',
    headers: { authorization: `Bearer ${env.RESEND_API_KEY}`, 'content-type': 'application/json' },
    body: JSON.stringify({
      from: env.MAIL_FROM,
      to: [to],
      subject: 'Your Vonky code',
      text: `Your code is ${code}. It works for 10 minutes. If you did not ask for it, ignore this email.`,
    }),
  });
  if (!response.ok) log({ level: 'error', event: 'reset_not_sent', status: response.status });
}

/** Always answers the same, so nobody learns which emails have accounts. */
export async function forgot(request, env) {
  const { value, reply } = await body(request);
  if (reply) return reply;
  const email = tidyEmail(value.email);
  const user = email
    ? await env.DB.prepare('SELECT id FROM users WHERE email = ?1').bind(email).first()
    : null;
  if (user && (await allowed(env, `forgot:${email}`, 3, 60))) {
    const code = sixDigits();
    const now = Date.now();
    await env.DB.batch([
      // An older code stops working when a new one is asked for.
      env.DB.prepare('UPDATE resets SET used_at = ?1 WHERE user_id = ?2 AND used_at IS NULL').bind(now, user.id),
      env.DB.prepare('INSERT INTO resets (id, user_id, code_hash, created_at, expires_at) VALUES (?1, ?2, ?3, ?4, ?5)').bind(crypto.randomUUID(), user.id, await codeHash(user.id, code), now, now + 600_000),
    ]);
    await send(env, email, code);
  }
  return ok();
}

/** Sets a new password with the code, and signs every device out. */
export async function reset(request, env) {
  const { value, reply } = await body(request);
  if (reply) return reply;
  const email = tidyEmail(value.email);
  const code = typeof value.code === 'string' ? value.code.replace(/\D/g, '') : '';
  if (!goodPassword(value.password)) {
    return fail(400, 'bad_password', 'Use a password with at least 8 characters.');
  }
  const user = email
    ? await env.DB.prepare('SELECT id FROM users WHERE email = ?1').bind(email).first()
    : null;
  if (!user || code.length !== 6) return badCode();
  const now = Date.now();
  // Counts the try first, in one step, so guesses cannot race past the limit.
  const row = await env.DB.prepare(
    `UPDATE resets SET tries = tries + 1
     WHERE id = (SELECT id FROM resets WHERE user_id = ?1 AND used_at IS NULL AND expires_at > ?2
                 ORDER BY created_at DESC LIMIT 1)
       AND tries < 5
     RETURNING id, code_hash`,
  )
    .bind(user.id, now)
    .first();
  if (!row || row.code_hash !== (await codeHash(user.id, code))) return badCode();
  // Single use: only one request can mark it used.
  const used = await env.DB.prepare('UPDATE resets SET used_at = ?1 WHERE id = ?2 AND used_at IS NULL')
    .bind(now, row.id)
    .run();
  if (used.meta.changes !== 1) return badCode();
  const { hash, salt } = await hashPassword(value.password);
  await env.DB.batch([
    env.DB.prepare('UPDATE users SET pass_hash = ?1, pass_salt = ?2 WHERE id = ?3').bind(hash, salt, user.id),
    env.DB.prepare('UPDATE sessions SET revoked_at = ?1 WHERE user_id = ?2 AND revoked_at IS NULL').bind(now, user.id),
  ]);
  return ok();
}
