-- BIRGE Private security and age verification migration.
alter table public.birge_private_profiles
  add column if not exists e2ee_public_key text,
  add column if not exists e2ee_key_version integer not null default 1,
  add column if not exists age_verification_status text not null default 'unverified',
  add column if not exists age_verified_at timestamptz,
  add column if not exists age_verification_provider text,
  add column if not exists age_verification_reference text;
alter table public.birge_private_messages
  add column if not exists is_encrypted boolean not null default false,
  add column if not exists encryption_version integer,
  add column if not exists encryption_nonce text;
alter table public.birge_private_attachments
  add column if not exists is_encrypted boolean not null default false,
  add column if not exists encryption_nonce text;

create table if not exists public.birge_private_age_checks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  provider text not null,
  provider_reference text,
  status text not null default 'pending' check (status in ('pending','verified','rejected','expired','error')),
  age_threshold integer not null default 18 check (age_threshold >= 18),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(provider, provider_reference)
);
alter table public.birge_private_age_checks enable row level security;
drop policy if exists bp_age_check_read_own on public.birge_private_age_checks;
create policy bp_age_check_read_own on public.birge_private_age_checks
  for select to authenticated using (user_id=(select auth.uid()));
drop policy if exists bp_age_check_insert_own on public.birge_private_age_checks;
revoke insert,update,delete on public.birge_private_age_checks from authenticated;
grant select on public.birge_private_age_checks to authenticated;

-- Only the trusted Sumsub webhook can set verification state.
revoke all on table public.birge_private_profiles from anon,authenticated;
grant select on table public.birge_private_profiles to authenticated;
grant insert (user_id,username,display_name) on public.birge_private_profiles to authenticated;
grant update (display_name,bio,city,interests,avatar_path,updated_at,e2ee_public_key,e2ee_key_version)
  on public.birge_private_profiles to authenticated;

-- Keep privileged helpers in a non-exposed schema.
create schema if not exists private;
create or replace function private.birge_is_chat_member(p_chat uuid,p_user uuid default auth.uid())
returns boolean language sql stable security definer set search_path=public
as $ select exists(select 1 from public.birge_private_chat_members where chat_id=p_chat and user_id=p_user); $;
drop function if exists public.birge_is_chat_member(uuid,uuid);

create or replace function private.birge_create_private_chat(p_other_user uuid,p_title text default null)
returns uuid language plpgsql security definer set search_path=public as $$
declare v_chat uuid;
begin
  if auth.uid() is null then raise exception 'not_authenticated'; end if;
  if p_other_user is null or p_other_user=auth.uid() then raise exception 'invalid_recipient'; end if;
  if not exists(select 1 from public.birge_private_profiles where user_id=auth.uid() and age_verification_status='verified') then raise exception 'age_verification_required'; end if;
  if not exists(select 1 from public.birge_private_profiles where user_id=p_other_user and age_verification_status='verified') then raise exception 'recipient_not_age_verified'; end if;
  if exists(select 1 from public.birge_private_blocks where (blocker_id=auth.uid() and blocked_id=p_other_user) or (blocker_id=p_other_user and blocked_id=auth.uid())) then raise exception 'user_unavailable'; end if;
  select c.id into v_chat from public.birge_private_chats c
    join public.birge_private_chat_members a on a.chat_id=c.id and a.user_id=auth.uid()
    join public.birge_private_chat_members b on b.chat_id=c.id and b.user_id=p_other_user
    where (select count(*) from public.birge_private_chat_members x where x.chat_id=c.id)=2 limit 1;
  if v_chat is not null then return v_chat; end if;
  insert into public.birge_private_chats(title,created_by)
    values(nullif(left(coalesce(p_title,''),80),''),auth.uid()) returning id into v_chat;
  insert into public.birge_private_chat_members(chat_id,user_id) values(v_chat,auth.uid()),(v_chat,p_other_user);
  return v_chat;
end; $$;

grant usage on schema private to authenticated;
grant execute on function private.birge_is_chat_member(uuid,uuid),private.birge_create_private_chat(uuid,text) to authenticated;
create or replace function public.birge_create_private_chat(p_other_user uuid,p_title text default null)
returns uuid language sql security invoker set search_path=public
as $$ select private.birge_create_private_chat(p_other_user,p_title); $$;
revoke all on function public.birge_create_private_chat(uuid,text) from public,anon;
grant execute on function public.birge_create_private_chat(uuid,text) to authenticated;

drop policy if exists bp_member_insert on public.birge_private_chat_members;
create policy bp_member_insert on public.birge_private_chat_members for insert to authenticated
  with check (user_id=(select auth.uid()) and exists(select 1 from public.birge_private_chats c where c.id=birge_private_chat_members.chat_id and c.created_by=(select auth.uid())));
drop policy if exists bp_member_select on public.birge_private_chat_members;
create policy bp_member_select on public.birge_private_chat_members for select to authenticated
  using (user_id=(select auth.uid()) or private.birge_is_chat_member(chat_id));
drop policy if exists bp_chat_select on public.birge_private_chats;
create policy bp_chat_select on public.birge_private_chats for select to authenticated
  using (private.birge_is_chat_member(id));
drop policy if exists bp_chat_update on public.birge_private_chats;
create policy bp_chat_update on public.birge_private_chats for update to authenticated
  using (private.birge_is_chat_member(id)) with check (private.birge_is_chat_member(id));

drop policy if exists bp_message_insert on public.birge_private_messages;
create policy bp_message_insert on public.birge_private_messages for insert to authenticated
  with check (sender_id=(select auth.uid()) and private.birge_is_chat_member(chat_id) and exists(select 1 from public.birge_private_profiles p where p.user_id=(select auth.uid()) and p.age_verification_status='verified'));
drop policy if exists bp_message_select on public.birge_private_messages;
create policy bp_message_select on public.birge_private_messages for select to authenticated
  using (private.birge_is_chat_member(chat_id) and exists(select 1 from public.birge_private_profiles p where p.user_id=(select auth.uid()) and p.age_verification_status='verified'));
drop policy if exists bp_message_update on public.birge_private_messages;
create policy bp_message_update on public.birge_private_messages for update to authenticated
  using (sender_id=(select auth.uid()) and private.birge_is_chat_member(chat_id) and exists(select 1 from public.birge_private_profiles p where p.user_id=(select auth.uid()) and p.age_verification_status='verified'))
  with check (sender_id=(select auth.uid()) and private.birge_is_chat_member(chat_id) and exists(select 1 from public.birge_private_profiles p where p.user_id=(select auth.uid()) and p.age_verification_status='verified'));

drop policy if exists bp_attachment_insert on public.birge_private_attachments;
create policy bp_attachment_insert on public.birge_private_attachments for insert to authenticated
  with check (owner_id=(select auth.uid()) and private.birge_is_chat_member((select m.chat_id from public.birge_private_messages m where m.id=birge_private_attachments.message_id)) and exists(select 1 from public.birge_private_profiles p where p.user_id=(select auth.uid()) and p.age_verification_status='verified'));
drop policy if exists bp_attachment_select on public.birge_private_attachments;
create policy bp_attachment_select on public.birge_private_attachments for select to authenticated
  using (private.birge_is_chat_member((select m.chat_id from public.birge_private_messages m where m.id=birge_private_attachments.message_id)) and exists(select 1 from public.birge_private_profiles p where p.user_id=(select auth.uid()) and p.age_verification_status='verified'));

drop policy if exists bp_reaction_manage on public.birge_private_reactions;
create policy bp_reaction_manage on public.birge_private_reactions for all to authenticated
  using (user_id=(select auth.uid()) and exists(select 1 from public.birge_private_messages m where m.id=birge_private_reactions.message_id and private.birge_is_chat_member(m.chat_id)))
  with check (user_id=(select auth.uid()) and exists(select 1 from public.birge_private_messages m where m.id=birge_private_reactions.message_id and private.birge_is_chat_member(m.chat_id)));

drop policy if exists bp_storage_insert on storage.objects;
create policy bp_storage_insert on storage.objects for insert to authenticated
  with check (bucket_id='birge-private' and (storage.foldername(name))[1]=(select auth.uid())::text and exists(select 1 from public.birge_private_profiles p where p.user_id=(select auth.uid()) and p.age_verification_status='verified'));
drop policy if exists bp_storage_select on storage.objects;
create policy bp_storage_select on storage.objects for select to authenticated
  using (bucket_id='birge-private' and exists(select 1 from public.birge_private_attachments a join public.birge_private_messages m on m.id=a.message_id where a.storage_path=objects.name and private.birge_is_chat_member(m.chat_id) and exists(select 1 from public.birge_private_profiles p where p.user_id=(select auth.uid()) and p.age_verification_status='verified')));
drop policy if exists bp_avatar_select on storage.objects;
create policy bp_avatar_select on storage.objects for select to authenticated
  using (bucket_id='birge-private' and exists(select 1 from public.birge_private_profiles p where p.avatar_path=objects.name and (p.user_id=(select auth.uid()) or p.age_verification_status='verified')));


-- Avoid recursive RLS lookups when checking a user's verified-age state.
create or replace function private.birge_is_age_verified(p_user uuid default auth.uid())
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.birge_private_profiles where user_id=p_user and age_verification_status='verified'); $$;
grant execute on function private.birge_is_age_verified(uuid) to authenticated;

drop policy if exists bp_profile_select on public.birge_private_profiles;
create policy bp_profile_select on public.birge_private_profiles for select to authenticated
using (user_id=(select auth.uid()) or (age_verification_status='verified' and private.birge_is_age_verified((select auth.uid()))));

drop policy if exists bp_reaction_manage on public.birge_private_reactions;
create policy bp_reaction_manage on public.birge_private_reactions for all to authenticated
using (user_id=(select auth.uid()) and exists(select 1 from public.birge_private_messages m where m.id=birge_private_reactions.message_id and private.birge_is_chat_member(m.chat_id)) and private.birge_is_age_verified((select auth.uid())))
with check (user_id=(select auth.uid()) and exists(select 1 from public.birge_private_messages m where m.id=birge_private_reactions.message_id and private.birge_is_chat_member(m.chat_id)) and private.birge_is_age_verified((select auth.uid())));
