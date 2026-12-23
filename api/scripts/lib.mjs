import { execFileSync } from 'node:child_process';
import { createHash, randomBytes, randomUUID } from 'node:crypto';

const day = 86_400_000;

export function wrangler(args, options = {}) {
  // The local database lets one writer in at a time. On a slow computer the
  // running server can be mid-write, so a locked database is tried again.
  for (let tries = 0; ; tries++) {
    try {
      return execFileSync('wrangler', args, { stdio: 'pipe', encoding: 'utf8', ...options });
    } catch (error) {
      if (tries >= 5 || !/database is locked/.test(`${error.stdout}${error.stderr}`)) throw error;
      Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, 400);
    }
  }
}

export function migrate(persist) {
  wrangler(['d1', 'migrations', 'apply', 'vonky', '--local', '--persist-to', persist], {
    env: { ...process.env, CI: '1' },
  });
}

/** Makes a shop and a signed-in device in the local database. Returns the token. */
export function newSession(persist, { name, expiresIn = 30 * day, revoked = false }) {
  const token = randomBytes(32).toString('base64url');
  const hash = createHash('sha256').update(token).digest('hex');
  const workspace = randomUUID();
  const now = Date.now();
  const sql = [
    `INSERT INTO workspaces (id, name, created_at) VALUES ('${workspace}', '${name.replace(/'/g, "''")}', ${now});`,
    `INSERT INTO sessions (id, workspace_id, token_hash, created_at, expires_at, revoked_at)
     VALUES ('${randomUUID()}', '${workspace}', '${hash}', ${now}, ${now + expiresIn}, ${revoked ? now : 'NULL'});`,
  ].join(' ');
  wrangler(['d1', 'execute', 'vonky', '--local', '--persist-to', persist, '--command', sql]);
  return token;
}

/** Puts a known reset code in the local database, as the server would. */
export function newReset(persist, userId, code, { expiresIn = 600_000 } = {}) {
  const hash = createHash('sha256').update(`${userId}:${code}`).digest('hex');
  const now = Date.now();
  const sql = `UPDATE resets SET used_at = ${now} WHERE user_id = '${userId}' AND used_at IS NULL;
    INSERT INTO resets (id, user_id, code_hash, created_at, expires_at)
    VALUES ('${randomUUID()}', '${userId}', '${hash}', ${now}, ${now + expiresIn});`;
  wrangler(['d1', 'execute', 'vonky', '--local', '--persist-to', persist, '--command', sql]);
}
