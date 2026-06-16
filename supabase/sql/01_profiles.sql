create extension if not exists pgcrypto;

grant usage on schema public to anon, authenticated, service_role;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = timezone('utc', now());
  return new;
end;
$$;

create or replace function public.handle_auth_user_created()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (
    id,
    email,
    name,
    phone,
    avatar_url,
    tier
  )
  values (
    new.id,
    coalesce(new.email, ''),
    coalesce(
      nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''),
      split_part(coalesce(new.email, ''), '@', 1)
    ),
    '',
    coalesce(new.raw_user_meta_data ->> 'avatar_url', ''),
    coalesce(new.raw_user_meta_data ->> 'tier', 'Gold')
  )
  on conflict (id) do update
    set email = excluded.email,
        name = case
          when trim(public.profiles.name) = '' then excluded.name
          else public.profiles.name
        end,
        avatar_url = case
          when trim(public.profiles.avatar_url) = '' then excluded.avatar_url
          else public.profiles.avatar_url
        end,
        updated_at = timezone('utc', now());

  return new;
end;
$$;

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null default '',
  name text not null default '',
  phone text not null default '',
  avatar_url text not null default '',
  fcm_token text not null default '',
  tier text not null default 'Gold',
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

alter table public.profiles enable row level security;
grant select, insert, update on public.profiles to authenticated;

drop policy if exists profiles_select_own on public.profiles;
create policy profiles_select_own
  on public.profiles
  for select
  to authenticated
  using (auth.uid() = id);

drop policy if exists profiles_insert_own on public.profiles;
create policy profiles_insert_own
  on public.profiles
  for insert
  to authenticated
  with check (auth.uid() = id);

drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own
  on public.profiles
  for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
before update on public.profiles
for each row
execute function public.set_updated_at();

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row
execute function public.handle_auth_user_created();

insert into public.profiles (id, email, name, tier)
select
  user_record.id,
  coalesce(user_record.email, ''),
  coalesce(
    nullif(trim(user_record.raw_user_meta_data ->> 'full_name'), ''),
    split_part(coalesce(user_record.email, ''), '@', 1)
  ),
  coalesce(user_record.raw_user_meta_data ->> 'tier', 'Gold')
from auth.users as user_record
on conflict (id) do nothing;
