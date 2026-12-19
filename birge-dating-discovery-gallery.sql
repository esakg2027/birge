-- BIRGE dating discovery + profile media
-- Applied to Supabase project foaskcavbqxjbabrslgd.
create table if not exists public.birge_private_profile_media (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  storage_path text not null unique,
  media_type text not null check (media_type in ('image','video')),
  caption text not null default '' check (char_length(caption)<=240),
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);
create index if not exists birge_private_profile_media_user_sort on public.birge_private_profile_media(user_id,sort_order,created_at);
alter table public.birge_private_profile_media enable row level security;
drop policy if exists birge_profile_media_select on public.birge_private_profile_media;
create policy birge_profile_media_select on public.birge_private_profile_media for select to authenticated using (
 user_id=auth.uid() or exists(select 1 from public.birge_private_profiles me where me.user_id=auth.uid() and me.age_verification_status='verified')
);
drop policy if exists birge_profile_media_insert on public.birge_private_profile_media;
create policy birge_profile_media_insert on public.birge_private_profile_media for insert to authenticated with check (
 user_id=auth.uid() and exists(select 1 from public.birge_private_profiles p where p.user_id=auth.uid() and p.age_verification_status='verified')
);
drop policy if exists birge_profile_media_update on public.birge_private_profile_media;
create policy birge_profile_media_update on public.birge_private_profile_media for update to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
drop policy if exists birge_profile_media_delete on public.birge_private_profile_media;
create policy birge_profile_media_delete on public.birge_private_profile_media for delete to authenticated using(user_id=auth.uid());

create table if not exists public.birge_private_discovery_actions (
 user_id uuid not null references auth.users(id) on delete cascade,
 target_user_id uuid not null references auth.users(id) on delete cascade,
 action text not null check(action in ('like','pass')),
 created_at timestamptz not null default now(),
 primary key(user_id,target_user_id),
 check(user_id<>target_user_id)
);
alter table public.birge_private_discovery_actions enable row level security;
drop policy if exists birge_discovery_actions_self on public.birge_private_discovery_actions;
create policy birge_discovery_actions_self on public.birge_private_discovery_actions for select to authenticated using(user_id=auth.uid());

create or replace function public.birge_record_discovery_action(p_target_user uuid,p_action text)
returns boolean language plpgsql security definer set search_path=public,pg_temp as $$
declare v_me uuid:=auth.uid(); v_match boolean:=false;
begin
 if v_me is null then raise exception 'Authentication required'; end if;
 if p_action not in ('like','pass') then raise exception 'Invalid action'; end if;
 if p_target_user is null or p_target_user=v_me then raise exception 'Invalid profile'; end if;
 if not exists(select 1 from public.birge_private_profiles where user_id=v_me and age_verification_status='verified') then raise exception 'Age verification required'; end if;
 if not exists(select 1 from public.birge_private_profiles where user_id=p_target_user and age_verification_status='verified') then raise exception 'Profile unavailable'; end if;
 insert into public.birge_private_discovery_actions(user_id,target_user_id,action)
 values(v_me,p_target_user,p_action)
 on conflict(user_id,target_user_id) do update set action=excluded.action,created_at=now();
 if p_action='like' then
   insert into public.birge_private_likes(from_user,to_user) values(v_me,p_target_user) on conflict do nothing;
   select exists(select 1 from public.birge_private_likes where from_user=p_target_user and to_user=v_me) into v_match;
 end if;
 return v_match;
end $$;
revoke all on function public.birge_record_discovery_action(uuid,text) from public,anon;
grant execute on function public.birge_record_discovery_action(uuid,text) to authenticated;

drop policy if exists birge_profile_media_storage_read on storage.objects;
create policy birge_profile_media_storage_read on storage.objects for select to authenticated using (
 bucket_id='birge-private' and (storage.foldername(name))[1] in (select user_id::text from public.birge_private_profiles where user_id=auth.uid() or age_verification_status='verified')
);
drop policy if exists birge_profile_media_storage_insert on storage.objects;
create policy birge_profile_media_storage_insert on storage.objects for insert to authenticated with check (
 bucket_id='birge-private' and (storage.foldername(name))[1]=auth.uid()::text
 and exists(select 1 from public.birge_private_profiles p where p.user_id=auth.uid() and p.age_verification_status='verified')
);
drop policy if exists birge_profile_media_storage_delete on storage.objects;
create policy birge_profile_media_storage_delete on storage.objects for delete to authenticated using (
 bucket_id='birge-private' and (storage.foldername(name))[1]=auth.uid()::text
);
