-- BIRGE Signal protocol device/prekey/recovery infrastructure.
-- Public-key material only. Private Signal state must remain client-side or in
-- a client-encrypted backup envelope. This migration does not implement the
-- Signal protocol by itself.

create table if not exists public.birge_private_devices (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  device_label text not null default 'BIRGE device' check (char_length(device_label) between 1 and 80),
  registration_id integer not null check (registration_id between 1 and 16380),
  identity_key text not null,
  status text not null default 'active' check (status in ('active','revoked')),
  created_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  revoked_at timestamptz,
  unique(user_id,id),
  unique(user_id,registration_id)
);
create index if not exists birge_private_devices_user_active_idx on public.birge_private_devices(user_id) where status='active';

create table if not exists public.birge_private_device_signed_prekeys (
  device_id uuid primary key references public.birge_private_devices(id) on delete cascade,
  key_id integer not null check (key_id >= 0), public_key text not null, signature text not null,
  created_at timestamptz not null default now()
);
create table if not exists public.birge_private_device_kyber_prekeys (
  device_id uuid primary key references public.birge_private_devices(id) on delete cascade,
  key_id integer not null check (key_id >= 0), public_key text not null, signature text not null,
  created_at timestamptz not null default now()
);
create table if not exists public.birge_private_device_one_time_prekeys (
  id uuid primary key default gen_random_uuid(),
  device_id uuid not null references public.birge_private_devices(id) on delete cascade,
  key_id integer not null check (key_id >= 0), public_key text not null,
  created_at timestamptz not null default now(), unique(device_id,key_id)
);
create index if not exists birge_private_otpk_device_created_idx on public.birge_private_device_one_time_prekeys(device_id,created_at);

-- Ciphertext-only backup. KDF parameters are stored for client-side Argon2id
-- derivation; plaintext keys and recovery secrets are never sent to Supabase.
create table if not exists public.birge_private_key_backups (
  user_id uuid primary key references auth.users(id) on delete cascade,
  format_version integer not null default 1 check (format_version > 0),
  kdf_name text not null check (kdf_name in ('argon2id')),
  kdf_parameters jsonb not null, salt text not null, nonce text not null, ciphertext text not null,
  updated_at timestamptz not null default now()
);
create table if not exists public.birge_private_device_link_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  source_device_id uuid not null references public.birge_private_devices(id) on delete cascade,
  target_device_id uuid,
  ephemeral_public_key text not null, encrypted_snapshot text,
  status text not null default 'pending' check (status in ('pending','approved','rejected','expired','consumed')),
  expires_at timestamptz not null default now()+interval '10 minutes',
  created_at timestamptz not null default now(), approved_at timestamptz, consumed_at timestamptz
);
create index if not exists birge_private_device_link_user_idx on public.birge_private_device_link_requests(user_id,status,expires_at);

alter table public.birge_private_devices enable row level security;
alter table public.birge_private_device_signed_prekeys enable row level security;
alter table public.birge_private_device_kyber_prekeys enable row level security;
alter table public.birge_private_device_one_time_prekeys enable row level security;
alter table public.birge_private_key_backups enable row level security;
alter table public.birge_private_device_link_requests enable row level security;

drop policy if exists birge_device_owner_select on public.birge_private_devices;
create policy birge_device_owner_select on public.birge_private_devices for select to authenticated using (user_id=(select auth.uid()));
drop policy if exists birge_device_owner_insert on public.birge_private_devices;
create policy birge_device_owner_insert on public.birge_private_devices for insert to authenticated with check (user_id=(select auth.uid()));
drop policy if exists birge_device_owner_update on public.birge_private_devices;
create policy birge_device_owner_update on public.birge_private_devices for update to authenticated using (user_id=(select auth.uid())) with check (user_id=(select auth.uid()));

drop policy if exists birge_signed_prekey_owner_all on public.birge_private_device_signed_prekeys;
create policy birge_signed_prekey_owner_all on public.birge_private_device_signed_prekeys for all to authenticated
 using (exists(select 1 from public.birge_private_devices d where d.id=device_id and d.user_id=(select auth.uid())))
 with check (exists(select 1 from public.birge_private_devices d where d.id=device_id and d.user_id=(select auth.uid())));
drop policy if exists birge_kyber_prekey_owner_all on public.birge_private_device_kyber_prekeys;
create policy birge_kyber_prekey_owner_all on public.birge_private_device_kyber_prekeys for all to authenticated
 using (exists(select 1 from public.birge_private_devices d where d.id=device_id and d.user_id=(select auth.uid())))
 with check (exists(select 1 from public.birge_private_devices d where d.id=device_id and d.user_id=(select auth.uid())));
drop policy if exists birge_otpk_owner_all on public.birge_private_device_one_time_prekeys;
create policy birge_otpk_owner_all on public.birge_private_device_one_time_prekeys for all to authenticated
 using (exists(select 1 from public.birge_private_devices d where d.id=device_id and d.user_id=(select auth.uid())))
 with check (exists(select 1 from public.birge_private_devices d where d.id=device_id and d.user_id=(select auth.uid())));
drop policy if exists birge_backup_owner_all on public.birge_private_key_backups;
create policy birge_backup_owner_all on public.birge_private_key_backups for all to authenticated using (user_id=(select auth.uid())) with check (user_id=(select auth.uid()));
drop policy if exists birge_link_owner_all on public.birge_private_device_link_requests;
create policy birge_link_owner_all on public.birge_private_device_link_requests for all to authenticated using (user_id=(select auth.uid())) with check (user_id=(select auth.uid()));

revoke all on public.birge_private_devices,public.birge_private_device_signed_prekeys,public.birge_private_device_kyber_prekeys,
 public.birge_private_device_one_time_prekeys,public.birge_private_key_backups,public.birge_private_device_link_requests from anon;
grant select,insert,update,delete on public.birge_private_devices to authenticated;
grant select,insert,update,delete on public.birge_private_device_signed_prekeys to authenticated;
grant select,insert,update,delete on public.birge_private_device_kyber_prekeys to authenticated;
grant select,insert,delete on public.birge_private_device_one_time_prekeys to authenticated;
grant select,insert,update,delete on public.birge_private_key_backups to authenticated;
grant select,insert,update,delete on public.birge_private_device_link_requests to authenticated;

create or replace function public.birge_claim_signal_prekey_bundle(p_target_user uuid,p_device_id uuid)
returns jsonb language plpgsql security definer set search_path=public,private as $$
declare v_device public.birge_private_devices%rowtype; v_signed public.birge_private_device_signed_prekeys%rowtype;
 v_kyber public.birge_private_device_kyber_prekeys%rowtype; v_otpk public.birge_private_device_one_time_prekeys%rowtype;
begin
 if auth.uid() is null then raise exception 'not_authenticated'; end if;
 if not private.birge_is_age_verified(auth.uid()) then raise exception 'age_verification_required'; end if;
 if not private.birge_is_age_verified(p_target_user) then raise exception 'recipient_not_age_verified'; end if;
 if p_target_user=auth.uid() then raise exception 'invalid_recipient'; end if;
 if exists(select 1 from public.birge_private_blocks b where
   (b.blocker_id=auth.uid() and b.blocked_id=p_target_user) or (b.blocker_id=p_target_user and b.blocked_id=auth.uid())) then raise exception 'user_unavailable'; end if;
 select * into v_device from public.birge_private_devices where id=p_device_id and user_id=p_target_user and status='active';
 if not found then raise exception 'device_unavailable'; end if;
 select * into v_signed from public.birge_private_device_signed_prekeys where device_id=p_device_id;
 select * into v_kyber from public.birge_private_device_kyber_prekeys where device_id=p_device_id;
 if v_signed.device_id is null or v_kyber.device_id is null then raise exception 'prekey_bundle_incomplete'; end if;
 delete from public.birge_private_device_one_time_prekeys where id=(
   select id from public.birge_private_device_one_time_prekeys where device_id=p_device_id order by created_at,id for update skip locked limit 1
 ) returning * into v_otpk;
 return jsonb_build_object('device_id',v_device.id,'registration_id',v_device.registration_id,'identity_key',v_device.identity_key,
  'signed_prekey',jsonb_build_object('id',v_signed.key_id,'public_key',v_signed.public_key,'signature',v_signed.signature),
  'kyber_prekey',jsonb_build_object('id',v_kyber.key_id,'public_key',v_kyber.public_key,'signature',v_kyber.signature),
  'one_time_prekey',case when v_otpk.id is null then null else jsonb_build_object('id',v_otpk.key_id,'public_key',v_otpk.public_key) end);
end; $$;
revoke all on function public.birge_claim_signal_prekey_bundle(uuid,uuid) from public,anon;
grant execute on function public.birge_claim_signal_prekey_bundle(uuid,uuid) to authenticated;


-- Fail closed until the application has a reviewed Signal client.
drop policy if exists bp_message_insert on public.birge_private_messages;
create policy bp_message_insert on public.birge_private_messages for insert to authenticated
with check (sender_id=(select auth.uid()) and private.birge_is_chat_member(chat_id)
 and private.birge_is_age_verified((select auth.uid())) and is_encrypted=true
 and encryption_version=2 and body like 'BIRGE2:%');
drop policy if exists bp_message_update on public.birge_private_messages;
create policy bp_message_update on public.birge_private_messages for update to authenticated
using (sender_id=(select auth.uid()) and private.birge_is_chat_member(chat_id) and private.birge_is_age_verified((select auth.uid())))
with check (sender_id=(select auth.uid()) and private.birge_is_chat_member(chat_id) and private.birge_is_age_verified((select auth.uid()))
 and ((is_encrypted=true and encryption_version=2 and body like 'BIRGE2:%') or (body is null and deleted_at is not null)));
drop policy if exists bp_attachment_insert on public.birge_private_attachments;
revoke insert on public.birge_private_attachments from authenticated;
drop policy if exists bp_storage_insert on storage.objects;

create or replace function public.birge_list_signal_devices(p_target_user uuid)
returns jsonb language plpgsql security definer set search_path=public,private as $$
declare v_result jsonb;
begin
 if auth.uid() is null then raise exception 'not_authenticated'; end if;
 if not private.birge_is_age_verified(auth.uid()) or not private.birge_is_age_verified(p_target_user) then raise exception 'age_verification_required'; end if;
 if p_target_user=auth.uid() then raise exception 'invalid_recipient'; end if;
 if exists(select 1 from public.birge_private_blocks b where
   (b.blocker_id=auth.uid() and b.blocked_id=p_target_user) or (b.blocker_id=p_target_user and b.blocked_id=auth.uid())) then raise exception 'user_unavailable'; end if;
 select coalesce(jsonb_agg(jsonb_build_object('device_id',d.id,'device_label',d.device_label,
   'registration_id',d.registration_id,'identity_key',d.identity_key,'last_seen_at',d.last_seen_at)
   order by d.created_at), '[]'::jsonb)
 into v_result from public.birge_private_devices d where d.user_id=p_target_user and d.status='active';
 return v_result;
end; $$;
revoke all on function public.birge_list_signal_devices(uuid) from public,anon;
grant execute on function public.birge_list_signal_devices(uuid) to authenticated;


-- Keep SECURITY DEFINER helpers outside the exposed PostgREST schema.
alter function public.birge_claim_signal_prekey_bundle(uuid,uuid) set schema private;
alter function public.birge_list_signal_devices(uuid) set schema private;
create or replace function public.birge_claim_signal_prekey_bundle(p_target_user uuid,p_device_id uuid)
returns jsonb language sql security invoker set search_path=public,private
as $$ select private.birge_claim_signal_prekey_bundle(p_target_user,p_device_id); $$;
create or replace function public.birge_list_signal_devices(p_target_user uuid)
returns jsonb language sql security invoker set search_path=public,private
as $$ select private.birge_list_signal_devices(p_target_user); $$;
revoke all on function private.birge_claim_signal_prekey_bundle(uuid,uuid),private.birge_list_signal_devices(uuid) from public,anon;
grant execute on function private.birge_claim_signal_prekey_bundle(uuid,uuid),private.birge_list_signal_devices(uuid) to authenticated;
revoke all on function public.birge_claim_signal_prekey_bundle(uuid,uuid),public.birge_list_signal_devices(uuid) from public,anon;
grant execute on function public.birge_claim_signal_prekey_bundle(uuid,uuid),public.birge_list_signal_devices(uuid) to authenticated;


-- Message delivery and read receipts. One row per recipient, created on
-- message insertion and advanced only by the recipient through an RPC.
create table if not exists public.birge_private_message_receipts (
  message_id uuid not null references public.birge_private_messages(id) on delete cascade,
  recipient_id uuid not null references auth.users(id) on delete cascade,
  delivered_at timestamptz,
  read_at timestamptz,
  created_at timestamptz not null default now(),
  primary key(message_id,recipient_id),
  check (read_at is null or delivered_at is not null)
);
create index if not exists birge_private_receipts_recipient_idx
 on public.birge_private_message_receipts(recipient_id,read_at,delivered_at);
alter table public.birge_private_message_receipts enable row level security;
revoke all on public.birge_private_message_receipts from anon,authenticated;
grant select on public.birge_private_message_receipts to authenticated;
drop policy if exists birge_receipts_participant_select on public.birge_private_message_receipts;
create policy birge_receipts_participant_select on public.birge_private_message_receipts for select to authenticated using (
 recipient_id=(select auth.uid()) or exists(select 1 from public.birge_private_messages m where m.id=message_id and m.sender_id=(select auth.uid()))
);
create or replace function private.birge_create_message_receipts()
returns trigger language plpgsql security definer set search_path=public,private as $$
begin
 insert into public.birge_private_message_receipts(message_id,recipient_id)
 select new.id,cm.user_id from public.birge_private_chat_members cm
 where cm.chat_id=new.chat_id and cm.user_id<>new.sender_id
 on conflict(message_id,recipient_id) do nothing;
 return new;
end; $$;
revoke all on function private.birge_create_message_receipts() from public,anon,authenticated;
drop trigger if exists birge_message_create_receipts on public.birge_private_messages;
create trigger birge_message_create_receipts after insert on public.birge_private_messages for each row execute function private.birge_create_message_receipts();
create or replace function private.birge_mark_chat_delivered(p_chat_id uuid,p_read boolean default false)
returns integer language plpgsql security definer set search_path=public,private as $$
declare v_count integer;
begin
 if auth.uid() is null then raise exception 'not_authenticated'; end if;
 if not private.birge_is_age_verified(auth.uid()) then raise exception 'age_verification_required'; end if;
 if not private.birge_is_chat_member(p_chat_id) then raise exception 'chat_unavailable'; end if;
 update public.birge_private_message_receipts r set delivered_at=coalesce(r.delivered_at,now()),
 read_at=case when p_read then coalesce(r.read_at,now()) else r.read_at end
 from public.birge_private_messages m where r.message_id=m.id and m.chat_id=p_chat_id and r.recipient_id=auth.uid()
 and (r.delivered_at is null or (p_read and r.read_at is null));
 get diagnostics v_count=row_count; return v_count;
end; $$;
revoke all on function private.birge_mark_chat_delivered(uuid,boolean) from public,anon,authenticated;
create or replace function public.birge_mark_chat_delivered(p_chat_id uuid,p_read boolean default false)
returns integer language sql security invoker set search_path=public,private as $$ select private.birge_mark_chat_delivered(p_chat_id,p_read); $$;
revoke all on function public.birge_mark_chat_delivered(uuid,boolean) from public,anon;
grant execute on function public.birge_mark_chat_delivered(uuid,boolean) to authenticated;
do $$ begin
 if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='birge_private_message_receipts') then
 alter publication supabase_realtime add table public.birge_private_message_receipts; end if;
exception when undefined_object then null; end $$;

-- Authenticated clients call only the guarded private helper through the public RPC wrapper.
grant execute on function private.birge_mark_chat_delivered(uuid,boolean) to authenticated;
