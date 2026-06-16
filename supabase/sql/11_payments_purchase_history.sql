create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  booking_id uuid references public.bookings (id) on delete set null,
  payment_intent_id text not null unique,
  amount numeric(10, 2) not null default 0,
  currency text not null default 'usd',
  status text not null default 'Pending',
  slip_url text not null default '',
  receipt_url text not null default '',
  card_brand text not null default '',
  card_last4 text not null default '',
  payment_method_type text not null default 'card',
  issued_at timestamptz not null default timezone('utc', now()),
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

alter table public.payments enable row level security;
grant select, insert, update, delete on public.payments to authenticated;

drop policy if exists payments_select_own on public.payments;
create policy payments_select_own
  on public.payments for select to authenticated using (auth.uid() = user_id);
drop policy if exists payments_insert_own on public.payments;
create policy payments_insert_own
  on public.payments for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists payments_update_own on public.payments;
create policy payments_update_own
  on public.payments for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists payments_delete_own on public.payments;
create policy payments_delete_own
  on public.payments for delete to authenticated using (auth.uid() = user_id);

create index if not exists idx_payments_user_issued_at
  on public.payments (user_id, issued_at desc);

drop trigger if exists payments_set_updated_at on public.payments;
create trigger payments_set_updated_at
before update on public.payments
for each row
execute function public.set_updated_at();

create or replace view public.payment_purchase_details
with (security_invoker = true)
as
select
  payment.id,
  payment.booking_id,
  payment.amount,
  payment.currency,
  payment.status,
  payment.slip_url,
  booking.package_id,
  package_record.name as package_name,
  package_record.description as package_description,
  payment.payment_intent_id,
  payment.receipt_url,
  payment.card_brand,
  payment.card_last4,
  payment.payment_method_type,
  coalesce(
    nullif(booking.schedule, ''),
    to_char(
      booking.scheduled_at at time zone 'utc',
      'Dy, Mon FMDD, FMHH12:MI AM'
    ),
    ''
  ) as schedule,
  booking.address as location,
  booking.vehicle,
  booking.vehicle_plate,
  booking.status as booking_status,
  booking.payment_status as booking_payment_status,
  coalesce(payment.issued_at, payment.created_at) as issued_at,
  payment.created_at
from public.payments as payment
left join public.bookings as booking on booking.id = payment.booking_id
left join public.service_packages as package_record on package_record.id = booking.package_id;

create or replace view public.payment_slips
with (security_invoker = true)
as
select * from public.payment_purchase_details;

create or replace view public.account_history
with (security_invoker = true)
as
select
  payment.id,
  'payment'::text as event_type,
  coalesce(package_record.name, 'Payment') as title,
  concat_ws(
    ' - ',
    payment.currency || ' ' || trim(to_char(payment.amount, 'FM999999990.00')),
    case when booking.id is null then null else 'Booking ' || booking.id::text end,
    nullif(package_record.description, '')
  ) as description,
  coalesce(payment.issued_at, payment.created_at) as created_at
from public.payments as payment
left join public.bookings as booking on booking.id = payment.booking_id
left join public.service_packages as package_record on package_record.id = booking.package_id;

grant select on public.payment_purchase_details to authenticated;
grant select on public.payment_slips to authenticated;
grant select on public.account_history to authenticated;
