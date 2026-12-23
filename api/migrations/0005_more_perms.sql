-- More switches for the admin: phone numbers, customer details, setting
-- prices and seeing receipts are now their own permissions. People already
-- in a shop keep what they could do before; the admin can then switch off.
UPDATE members SET perms = perms || ',see_phones'
  || CASE WHEN instr(perms, 'add_cloths') > 0 THEN ',edit_customers' ELSE '' END
  || CASE WHEN instr(perms, 'amounts') > 0 THEN ',edit_amounts' ELSE '' END
  || CASE WHEN instr(perms, 'receipts') > 0 THEN ',see_receipts' ELSE '' END
WHERE role = 'worker';
