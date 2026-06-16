create table if not exists public.services (
  id text primary key,
  name text not null,
  price numeric(10, 2) not null default 0,
  icon_key text not null default 'wash',
  description text not null default '',
  sort_order integer not null default 0,
  created_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.washers (
  id text primary key,
  name text not null,
  subtitle text not null default '',
  rating numeric(3, 2) not null default 0,
  badges text[] not null default '{}'::text[],
  color_seed text not null default 'green',
  latitude double precision not null default 0,
  longitude double precision not null default 0,
  created_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.service_packages (
  id text primary key,
  name text not null,
  price numeric(10, 2) not null default 0,
  description text not null default '',
  features text[] not null default '{}'::text[],
  is_featured boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.service_locations (
  id text primary key,
  title text not null,
  subtitle text not null default '',
  is_selected boolean not null default false,
  kind text not null default 'delivery',
  latitude double precision,
  longitude double precision,
  sort_order integer not null default 0,
  created_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.time_slots (
  id text primary key,
  label text not null,
  is_available boolean not null default true,
  is_selected boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.payment_methods (
  id text primary key,
  title text not null,
  subtitle text not null default '',
  icon_key text not null default 'cash',
  is_selected boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default timezone('utc', now())
);

alter table public.services enable row level security;
alter table public.washers enable row level security;
alter table public.service_packages enable row level security;
alter table public.service_locations enable row level security;
alter table public.time_slots enable row level security;
alter table public.payment_methods enable row level security;

grant select on public.services to anon, authenticated;
grant select on public.washers to anon, authenticated;
grant select on public.service_packages to anon, authenticated;
grant select on public.service_locations to anon, authenticated;
grant select on public.time_slots to anon, authenticated;
grant select on public.payment_methods to anon, authenticated;

drop policy if exists services_public_read on public.services;
create policy services_public_read on public.services for select to anon, authenticated using (true);
drop policy if exists washers_public_read on public.washers;
create policy washers_public_read on public.washers for select to anon, authenticated using (true);
drop policy if exists service_packages_public_read on public.service_packages;
create policy service_packages_public_read on public.service_packages for select to anon, authenticated using (true);
drop policy if exists service_locations_public_read on public.service_locations;
create policy service_locations_public_read on public.service_locations for select to anon, authenticated using (true);
drop policy if exists time_slots_public_read on public.time_slots;
create policy time_slots_public_read on public.time_slots for select to anon, authenticated using (true);
drop policy if exists payment_methods_public_read on public.payment_methods;
create policy payment_methods_public_read on public.payment_methods for select to anon, authenticated using (true);

insert into public.services (id, name, price, icon_key, description, sort_order)
values
  ('service-basic', 'Basic Wash', 638, 'foam', 'Exterior and rinse', 1),
  ('service-detail', 'Full Detail', 8439, 'spray', 'Complete detailing', 2),
  ('service-interior', 'Interior', 418, 'seat', 'Cabin refresh', 3),
  ('service-premium', 'Premium', 2439, 'shine', 'Full care package', 4)
on conflict (id) do update
  set name = excluded.name,
      price = excluded.price,
      icon_key = excluded.icon_key,
      description = excluded.description,
      sort_order = excluded.sort_order;

insert into public.washers (id, name, subtitle, rating, badges, color_seed, latitude, longitude)
values
  ('washer-1', 'Sank Wask', 'Greenbar Washers', 4.8, array['Bakro', 'Reieowls'], 'emerald', 40.7580, -73.9855),
  ('washer-2', 'Hsiwd Iazr', 'Fast arrival', 4.7, array['Baivo'], 'ocean', 40.7614, -73.9776),
  ('washer-3', 'Polite Name', 'Trusted and punctual', 4.9, array['ETNA'], 'gold', 40.7498, -73.9876)
on conflict (id) do update
  set name = excluded.name,
      subtitle = excluded.subtitle,
      rating = excluded.rating,
      badges = excluded.badges,
      color_seed = excluded.color_seed,
      latitude = excluded.latitude,
      longitude = excluded.longitude;

insert into public.service_packages (id, name, price, description, features, is_featured, sort_order)
values
  ('basic', 'Basic', 799, 'Exterior wash', array['Exterior wash', 'Rinse', 'Dry'], false, 1),
  ('standard', 'Standard', 1499, 'Interior vacuum window clean', array['Interior vacuum', 'Window clean'], true, 2),
  ('premium', 'Premium', 2499, 'Full detail wax tire shine', array['Interior vacuum', 'Window clean', 'Tire shine'], false, 3)
on conflict (id) do update
  set name = excluded.name,
      price = excluded.price,
      description = excluded.description,
      features = excluded.features,
      is_featured = excluded.is_featured,
      sort_order = excluded.sort_order;

insert into public.service_locations (id, title, subtitle, is_selected, kind, sort_order)
values
  ('come-to-me', 'Come to me', 'Arrives in ~25 min', false, 'delivery', 1),
  ('bring-it', 'I’ll bring it', 'Drop at washer station', false, 'garage', 2)
on conflict (id) do update
  set title = excluded.title,
      subtitle = excluded.subtitle,
      is_selected = excluded.is_selected,
      kind = excluded.kind,
      sort_order = excluded.sort_order;

insert into public.time_slots (id, label, is_available, is_selected, sort_order)
values
  ('08:00', '8:00 AM', true, false, 1),
  ('09:40', '9:40 AM', true, true, 2),
  ('14:00', '2:00 PM', true, false, 3),
  ('17:00', '5:00 PM', true, false, 4)
on conflict (id) do update
  set label = excluded.label,
      is_available = excluded.is_available,
      is_selected = excluded.is_selected,
      sort_order = excluded.sort_order;

insert into public.payment_methods (id, title, subtitle, icon_key, is_selected, sort_order)
values
  ('stripe', 'Stripe', 'Card', 'card', true, 1),
  ('easypaisa', 'EasyPaisa', 'Wallet', 'wallet', false, 2),
  ('jazzcash', 'JazzCash', 'Wallet', 'walletAlt', false, 3),
  ('cash', 'Cash', 'Pay on arrival', 'cash', false, 4)
on conflict (id) do update
  set title = excluded.title,
      subtitle = excluded.subtitle,
      icon_key = excluded.icon_key,
      is_selected = excluded.is_selected,
      sort_order = excluded.sort_order;
