alter table public.bookings
  add column if not exists service_name text not null default '',
  add column if not exists service_date date,
  add column if not exists service_time time,
  add column if not exists service_datetime timestamp,
  add column if not exists package_id text,
  add column if not exists washer_id text,
  add column if not exists payment_method_id text,
  add column if not exists payment_status text not null default 'Pending',
  add column if not exists vehicle_plate text not null default '',
  add column if not exists notes text not null default '',
  add column if not exists latitude double precision,
  add column if not exists longitude double precision,
  add column if not exists stripe_payment_intent_id text not null default '',
  add column if not exists scheduled_at timestamptz,
  add column if not exists notification_sent boolean not null default false,
  add column if not exists notification_sent_at timestamptz,
  add column if not exists notification_claimed_at timestamptz;

alter table public.bookings
  alter column user_id set default auth.uid(),
  alter column badges set default '{}'::text[];

create index if not exists idx_bookings_user_created_at
  on public.bookings (user_id, created_at desc);
create index if not exists idx_bookings_pending_reminders
  on public.bookings (scheduled_at)
  where scheduled_at is not null and notification_sent = false;
create unique index if not exists idx_bookings_payment_intent
  on public.bookings (stripe_payment_intent_id)
  where stripe_payment_intent_id is not null and stripe_payment_intent_id <> '';
