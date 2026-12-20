-- Defence in depth for the reaction XSS fix in index.html: a reaction is a short emoji, never arbitrary text.
-- NOT applied automatically. Review, then run in the Supabase SQL editor for project foaskcavbqxjbabrslgd.
alter table public.birge_private_reactions
  add constraint birge_private_reactions_reaction_len
  check (char_length(reaction) between 1 and 16) not valid;   -- not valid: does not scan/reject existing rows
-- after checking that existing rows comply:
-- alter table public.birge_private_reactions validate constraint birge_private_reactions_reaction_len;
