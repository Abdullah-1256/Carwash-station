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
