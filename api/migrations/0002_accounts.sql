-- People. Only a salted, slow hash of the password is stored.
CREATE TABLE users (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  pass_hash TEXT NOT NULL,
  pass_salt TEXT NOT NULL,
  created_at INTEGER NOT NULL
);

-- Who belongs to which shop. The person who starts a shop is its admin.
CREATE TABLE members (
  workspace_id TEXT NOT NULL REFERENCES workspaces (id),
  user_id TEXT NOT NULL REFERENCES users (id),
  role TEXT NOT NULL CHECK (role IN ('admin', 'worker')),
  joined_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, user_id)
);
CREATE INDEX members_user ON members (user_id, joined_at);

-- The group code workers type to join a shop.
ALTER TABLE workspaces ADD COLUMN invite_code TEXT;
CREATE UNIQUE INDEX workspaces_code ON workspaces (invite_code);

-- A session now belongs to a person, and may not have a shop yet.
CREATE TABLE sessions_next (
  id TEXT PRIMARY KEY,
  user_id TEXT REFERENCES users (id),
  workspace_id TEXT REFERENCES workspaces (id),
  token_hash TEXT NOT NULL UNIQUE,
  created_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL,
  revoked_at INTEGER
);
INSERT INTO sessions_next (id, workspace_id, token_hash, created_at, expires_at, revoked_at)
  SELECT id, workspace_id, token_hash, created_at, expires_at, revoked_at FROM sessions;
DROP TABLE sessions;
ALTER TABLE sessions_next RENAME TO sessions;
CREATE INDEX sessions_user ON sessions (user_id);

-- Password reset codes. Only the hash is stored. Each works once,
-- for ten minutes, and gives up after five wrong tries.
CREATE TABLE resets (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users (id),
  code_hash TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL,
  used_at INTEGER,
  tries INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX resets_user ON resets (user_id, created_at);

-- Counts tries at sign-in, sign-up, joining and resets, to slow guessing.
CREATE TABLE attempts (key TEXT NOT NULL, at INTEGER NOT NULL);
CREATE INDEX attempts_key ON attempts (key, at);
