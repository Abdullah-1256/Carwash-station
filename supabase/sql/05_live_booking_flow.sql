create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  status text not null default 'Upcoming',
  schedule text not null,
  service_name text not null default '',
  service_date date,
  service_time time,
  service_datetime timestamp,
  address text not null,
  amount numeric(10, 2) not null default 0,
  vehicle text not null,
  badges text[] not null default '{}'::text[],
  package_id text references public.service_packages (id) on delete set null,
  washer_id text references public.washers (id) on delete set null,
  payment_method_id text references public.payment_methods (id) on delete set null,
  payment_status text not null default 'Pending',
  vehicle_plate text not null default '',
  notes text not null default '',
  latitude double precision,
  longitude double precision,
  stripe_payment_intent_id text not null default '',
  scheduled_at timestamptz,
  notification_sent boolean not null default false,
  notification_sent_at timestamptz,
  notification_claimed_at timestamptz,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

alter table public.bookings enable row level security;
grant select, insert, update, delete on public.bookings to authenticated;

drop policy if exists bookings_select_own on public.bookings;
create policy bookings_select_own
  on public.bookings for select to authenticated using (auth.uid() = user_id);
drop policy if exists bookings_insert_own on public.bookings;
create policy bookings_insert_own
  on public.bookings for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists bookings_update_own on public.bookings;
create policy bookings_update_own
  on public.bookings for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists bookings_delete_own on public.bookings;
create policy bookings_delete_own
  on public.bookings for delete to authenticated using (auth.uid() = user_id);

create index if not exists idx_bookings_user_created_at
  on public.bookings (user_id, created_at desc);
create index if not exists idx_bookings_scheduled_at
  on public.bookings (scheduled_at)
  where scheduled_at is not null;
create unique index if not exists idx_bookings_payment_intent
  on public.bookings (stripe_payment_intent_id)
  where stripe_payment_intent_id is not null and stripe_payment_intent_id <> '';

drop trigger if exists bookings_set_updated_at on public.bookings;
create trigger bookings_set_updated_at
before update on public.bookings
for each row
execute function public.set_updated_at();
