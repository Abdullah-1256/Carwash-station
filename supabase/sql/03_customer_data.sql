create table if not exists public.vehicles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null,
  plate text not null,
  color text not null default '',
  icon_key text not null default 'sedan',
  is_primary boolean not null default false,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.saved_addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  label text not null,
  address_line text not null,
  city text not null,
  state text not null,
  postal_code text not null,
  is_default boolean not null default false,
  latitude double precision,
  longitude double precision,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.customer_locations (
  user_id uuid primary key references auth.users (id) on delete cascade,
  label text not null,
  latitude double precision not null,
  longitude double precision not null,
  accuracy double precision not null default 0,
  captured_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

alter table public.vehicles enable row level security;
alter table public.saved_addresses enable row level security;
alter table public.customer_locations enable row level security;

grant select, insert, update, delete on public.vehicles to authenticated;
grant select, insert, update, delete on public.saved_addresses to authenticated;
grant select, insert, update on public.customer_locations to authenticated;

drop policy if exists vehicles_select_own on public.vehicles;
create policy vehicles_select_own
  on public.vehicles for select to authenticated using (auth.uid() = user_id);
drop policy if exists vehicles_insert_own on public.vehicles;
create policy vehicles_insert_own
  on public.vehicles for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists vehicles_update_own on public.vehicles;
create policy vehicles_update_own
  on public.vehicles for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists vehicles_delete_own on public.vehicles;
create policy vehicles_delete_own
  on public.vehicles for delete to authenticated using (auth.uid() = user_id);

drop policy if exists saved_addresses_select_own on public.saved_addresses;
create policy saved_addresses_select_own
  on public.saved_addresses for select to authenticated using (auth.uid() = user_id);
drop policy if exists saved_addresses_insert_own on public.saved_addresses;
create policy saved_addresses_insert_own
  on public.saved_addresses for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists saved_addresses_update_own on public.saved_addresses;
create policy saved_addresses_update_own
  on public.saved_addresses for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists saved_addresses_delete_own on public.saved_addresses;
create policy saved_addresses_delete_own
  on public.saved_addresses for delete to authenticated using (auth.uid() = user_id);

drop policy if exists customer_locations_select_own on public.customer_locations;
create policy customer_locations_select_own
  on public.customer_locations for select to authenticated using (auth.uid() = user_id);
drop policy if exists customer_locations_insert_own on public.customer_locations;
create policy customer_locations_insert_own
  on public.customer_locations for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists customer_locations_update_own on public.customer_locations;
create policy customer_locations_update_own
  on public.customer_locations for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

create unique index if not exists idx_vehicles_user_plate
  on public.vehicles (user_id, plate);

drop trigger if exists vehicles_set_updated_at on public.vehicles;
create trigger vehicles_set_updated_at
before update on public.vehicles
for each row
execute function public.set_updated_at();

drop trigger if exists saved_addresses_set_updated_at on public.saved_addresses;
create trigger saved_addresses_set_updated_at
before update on public.saved_addresses
for each row
execute function public.set_updated_at();

drop trigger if exists customer_locations_set_updated_at on public.customer_locations;
create trigger customer_locations_set_updated_at
before update on public.customer_locations
for each row
execute function public.set_updated_at();
