insert into storage.buckets (id, name, public)
values ('profile-avatars', 'profile-avatars', true)
on conflict (id) do update set public = excluded.public;

drop policy if exists profile_avatars_public_read on storage.objects;
create policy profile_avatars_public_read
  on storage.objects for select
  to public
  using (bucket_id = 'profile-avatars');

drop policy if exists profile_avatars_owner_insert on storage.objects;
create policy profile_avatars_owner_insert
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'profile-avatars' and
    auth.uid()::text = split_part(name, '/', 1)
  );

drop policy if exists profile_avatars_owner_update on storage.objects;
create policy profile_avatars_owner_update
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'profile-avatars' and
    auth.uid()::text = split_part(name, '/', 1)
  )
  with check (
    bucket_id = 'profile-avatars' and
    auth.uid()::text = split_part(name, '/', 1)
  );

drop policy if exists profile_avatars_owner_delete on storage.objects;
create policy profile_avatars_owner_delete
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'profile-avatars' and
    auth.uid()::text = split_part(name, '/', 1)
  );

create unique index if not exists idx_vehicles_primary_per_user
  on public.vehicles (user_id)
  where is_primary = true;

create unique index if not exists idx_saved_addresses_default_per_user
  on public.saved_addresses (user_id)
  where is_default = true;

create or replace function public.ensure_single_primary_vehicle()
returns trigger
language plpgsql
as $$
begin
  if new.is_primary then
    update public.vehicles
       set is_primary = false
     where user_id = new.user_id
       and id <> new.id;
  end if;
  return new;
end;
$$;

create or replace function public.ensure_single_default_saved_address()
returns trigger
language plpgsql
as $$
begin
  if new.is_default then
    update public.saved_addresses
       set is_default = false
     where user_id = new.user_id
       and id <> new.id;
  end if;
  return new;
end;
$$;

drop trigger if exists vehicles_single_primary on public.vehicles;
create trigger vehicles_single_primary
before insert or update on public.vehicles
for each row
execute function public.ensure_single_primary_vehicle();

drop trigger if exists saved_addresses_single_default on public.saved_addresses;
create trigger saved_addresses_single_default
before insert or update on public.saved_addresses
for each row
execute function public.ensure_single_default_saved_address();
