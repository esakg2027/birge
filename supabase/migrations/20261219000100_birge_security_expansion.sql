-- BIRGE security expansion: E2EE metadata and age-verification state.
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
for select to authenticated using (user_id = (select auth.uid()));
revoke insert, update, delete on public.birge_private_age_checks from authenticated;
grant select on public.birge_private_age_checks to authenticated;

-- Age verification fields can only be written by the trusted server-side webhook.
revoke update on public.birge_private_profiles from authenticated;
grant update (display_name,bio,city,interests,avatar_path,updated_at,e2ee_public_key,e2ee_key_version)
on public.birge_private_profiles to authenticated;
