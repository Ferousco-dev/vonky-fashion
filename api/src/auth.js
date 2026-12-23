const encoder = new TextEncoder();
const hex = (bytes) =>
  [...new Uint8Array(bytes)].map((b) => b.toString(16).padStart(2, '0')).join('');

export const sha256Hex = async (text) =>
  hex(await crypto.subtle.digest('SHA-256', encoder.encode(text)));

export function randomToken(bytes = 32) {
  const raw = crypto.getRandomValues(new Uint8Array(bytes));
  return btoa(String.fromCharCode(...raw)).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

/** Slow password hash. 100,000 rounds is the most Workers allows. */
export async function hashPassword(password, saltHex = hex(crypto.getRandomValues(new Uint8Array(16)))) {
  const key = await crypto.subtle.importKey('raw', encoder.encode(password), 'PBKDF2', false, ['deriveBits']);
  const bits = await crypto.subtle.deriveBits(
    { name: 'PBKDF2', hash: 'SHA-256', salt: encoder.encode(saltHex), iterations: 100_000 },
    key,
    256,
  );
  return { hash: hex(bits), salt: saltHex };
}

/** Compares two hex strings without stopping early at the first difference. */
export function sameText(a, b) {
  let diff = a.length ^ b.length;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i % (b.length || 1));
  return diff === 0;
}

/**
 * The live session for this request, or null. Checked on every request, so
 * logging out or changing the password ends access at once. The shop is only
 * given while the person is still a member of it.
 */
export async function sessionFor(request, env) {
  const header = request.headers.get('authorization') ?? '';
  const match = /^Bearer ([A-Za-z0-9_-]{32,128})$/.exec(header);
  if (!match) return null;
  const hash = await sha256Hex(match[1]);
  return env.DB.prepare(
    `SELECT s.id, s.user_id,
       CASE WHEN s.user_id IS NULL THEN s.workspace_id ELSE
         (SELECT m.workspace_id FROM members m
          WHERE m.workspace_id = s.workspace_id AND m.user_id = s.user_id
            AND m.status = 'active')
       END AS workspace_id,
       (SELECT m.role FROM members m
        WHERE m.workspace_id = s.workspace_id AND m.user_id = s.user_id
          AND m.status = 'active') AS role,
       (SELECT m.perms FROM members m
        WHERE m.workspace_id = s.workspace_id AND m.user_id = s.user_id
          AND m.status = 'active') AS perms
     FROM sessions s
     WHERE s.token_hash = ?1 AND s.revoked_at IS NULL AND s.expires_at > ?2`,
  )
    .bind(hash, Date.now())
    .first();
}

/** Starts a session and returns its token. Only the hash is kept. */
export async function startSession(env, userId, workspaceId = null) {
  const token = randomToken();
  const now = Date.now();
  await env.DB.prepare(
    `INSERT INTO sessions (id, user_id, workspace_id, token_hash, created_at, expires_at)
     VALUES (?1, ?2, ?3, ?4, ?5, ?6)`,
  )
    .bind(crypto.randomUUID(), userId, workspaceId, await sha256Hex(token), now, now + 30 * 86_400_000)
    .run();
  return token;
}

/** False once [key] has been tried [max] times in the last [minutes]. */
export async function allowed(env, key, max, minutes) {
  const now = Date.now();
  const { c } = await env.DB.prepare('SELECT count(*) AS c FROM attempts WHERE key = ?1 AND at > ?2')
    .bind(key, now - minutes * 60_000)
    .first();
  if (c >= max) return false;
  await env.DB.batch([
    env.DB.prepare('INSERT INTO attempts (key, at) VALUES (?1, ?2)').bind(key, now),
    env.DB.prepare('DELETE FROM attempts WHERE at < ?1').bind(now - 86_400_000),
  ]);
  return true;
}
