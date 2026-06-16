update public.bookings
set
  service_datetime = scheduled_at at time zone 'utc',
  service_date = (scheduled_at at time zone 'utc')::date,
  service_time = (scheduled_at at time zone 'utc')::time
where scheduled_at is not null
  and (
    service_datetime is distinct from scheduled_at at time zone 'utc'
    or service_date is distinct from (scheduled_at at time zone 'utc')::date
    or service_time is distinct from (scheduled_at at time zone 'utc')::time
  );

create or replace function public.reward_summary()
returns table (
  notification_count integer,
  reward_points integer,
  points_to_next_tier integer,
  completed_bookings integer,
  upcoming_count integer,
  total_spent numeric,
  next_schedule text,
  next_address text,
  next_scheduled_at timestamptz
)
language sql
stable
as $$
  with my_bookings as (
    select *
    from public.bookings
    where user_id = auth.uid()
  ),
  completed as (
    select
      count(*)::integer as completed_bookings,
      coalesce(sum(amount), 0)::numeric as total_spent
    from my_bookings
    where lower(status) = 'completed'
  ),
  upcoming as (
    select *
    from my_bookings
    where lower(status) = 'upcoming'
  ),
  next_booking as (
    select address, schedule, scheduled_at
    from upcoming
    where scheduled_at is not null
    order by scheduled_at asc
    limit 1
  )
  select
    0::integer as notification_count,
    (completed.completed_bookings * 500)::integer as reward_points,
    greatest(3000 - (completed.completed_bookings * 500), 0)::integer as points_to_next_tier,
    completed.completed_bookings,
    (select count(*)::integer from upcoming) as upcoming_count,
    completed.total_spent,
    coalesce(
      (
        select coalesce(
          nullif(next_booking.schedule, ''),
          to_char(
            next_booking.scheduled_at at time zone 'utc',
            'Dy, Mon FMDD, FMHH12:MI AM'
          )
        )
        from next_booking
      ),
      ''
    ) as next_schedule,
    coalesce((select address from next_booking), '') as next_address,
    (select scheduled_at from next_booking) as next_scheduled_at
  from completed;
$$;

grant execute on function public.reward_summary() to authenticated;

create or replace function public.claim_due_booking_reminders(
  p_window_start timestamptz,
  p_window_end timestamptz,
  p_claimed_at timestamptz default timezone('utc', now()),
  p_limit integer default 100
)
returns table (
  id uuid,
  user_id uuid,
  schedule text,
  address text,
  status text,
  scheduled_at timestamptz
)
language plpgsql
security definer
set search_path = public
as $$
begin
  return query
  with due_bookings as (
    select booking.id
      from public.bookings as booking
     where booking.scheduled_at is not null
       and booking.notification_sent = false
       and (
         booking.notification_claimed_at is null or
         booking.notification_claimed_at <= p_claimed_at - interval '15 minutes'
       )
       and booking.scheduled_at >= p_window_start
       and booking.scheduled_at < p_window_end
       and lower(coalesce(booking.status, '')) not in ('cancelled', 'completed')
     order by booking.scheduled_at asc
     limit greatest(coalesce(p_limit, 100), 1)
     for update skip locked
  )
  update public.bookings as booking
     set notification_claimed_at = p_claimed_at
    from due_bookings
   where booking.id = due_bookings.id
  returning
    booking.id,
    booking.user_id,
    coalesce(
      nullif(booking.schedule, ''),
      to_char(
        booking.scheduled_at at time zone 'utc',
        'Dy, Mon FMDD, FMHH12:MI AM'
      ),
      ''
    ) as schedule,
    booking.address,
    booking.status,
    booking.scheduled_at;
end;
$$;

grant execute on function public.claim_due_booking_reminders(
  timestamptz,
  timestamptz,
  timestamptz,
  integer
) to service_role;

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
left join public.service_packages as package_record
  on package_record.id = booking.package_id;

create or replace view public.payment_slips
with (security_invoker = true)
as
select * from public.payment_purchase_details;

grant select on public.payment_purchase_details to authenticated;
grant select on public.payment_slips to authenticated;
