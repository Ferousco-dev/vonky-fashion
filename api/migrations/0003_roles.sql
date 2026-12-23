-- Joining a shop is a request until its admin lets the person in.
-- People already in a shop stay in.
ALTER TABLE members ADD COLUMN status TEXT NOT NULL DEFAULT 'active'
  CHECK (status IN ('pending', 'active'));

-- What a worker may do, as a comma list. The admin may do everything.
-- See src/perms.js for the names.
ALTER TABLE members ADD COLUMN perms TEXT NOT NULL
  DEFAULT 'see_sizes,edit_sizes,amounts,receipts,add_cloths';
