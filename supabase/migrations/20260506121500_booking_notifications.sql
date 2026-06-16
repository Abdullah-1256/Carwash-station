create extension if not exists pgcrypto;

create table if not exists public.user_devices (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  fcm_token text not null unique,
  device_name text,
  platform text,
  is_active boolean not null default true,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  last_used_at timestamptz not null default timezone('utc', now())
);

alter table public.user_devices enable row level security;

do $$
begin
  if not exists (
    select 1
    from pg_policies
    where schemaname = 'public'
      and tablename = 'user_devices'
      and policyname = 'user_devices_select_own'
  ) then
    create policy user_devices_select_own
      on public.user_devices
      for select
      to authenticated
      using (auth.uid() = user_id);
  end if;
end
$$;

create index if not exists idx_user_devices_active_user
  on public.user_devices (user_id)
  where is_active = true;

alter table public.bookings
  add column if not exists scheduled_at timestamptz,
  add column if not exists notification_sent boolean not null default false,
  add column if not exists notification_sent_at timestamptz,
  add column if not exists notification_claimed_at timestamptz;

create index if not exists idx_bookings_scheduled_at
  on public.bookings (scheduled_at)
  where scheduled_at is not null;

create index if not exists idx_bookings_pending_reminders
  on public.bookings (scheduled_at)
  where scheduled_at is not null
    and notification_sent = false;

create or replace function public.register_user_device(
  fcm_token text,
  device_name text default null,
  platform text default null
)
returns public.user_devices
language plpgsql
security definer
set search_path = public
as $$
declare
  registered_device public.user_devices;
  trimmed_fcm_token text := trim(fcm_token);
  normalized_device_name text := nullif(trim(coalesce(device_name, '')), '');
  normalized_platform text := nullif(trim(coalesce(platform, '')), '');
begin
  if auth.uid() is null then
    raise exception 'Authentication required.';
  end if;

  insert into public.user_devices (
    user_id,
    fcm_token,
    device_name,
    platform,
    is_active,
    updated_at,
    last_used_at
  )
  values (
    auth.uid(),
    trimmed_fcm_token,
    normalized_device_name,
    normalized_platform,
    true,
    timezone('utc', now()),
    timezone('utc', now())
  )
  on conflict (fcm_token) do update
    set user_id = excluded.user_id,
        device_name = coalesce(excluded.device_name, public.user_devices.device_name),
        platform = coalesce(excluded.platform, public.user_devices.platform),
        is_active = true,
        updated_at = timezone('utc', now()),
        last_used_at = timezone('utc', now())
  returning * into registered_device;

  return registered_device;
end;
$$;

create or replace function public.remove_user_device(fcm_token text)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  trimmed_fcm_token text := trim(fcm_token);
begin
  if auth.uid() is null then
    raise exception 'Authentication required.';
  end if;

  update public.user_devices
     set is_active = false,
         updated_at = timezone('utc', now())
   where user_id = auth.uid()
     and public.user_devices.fcm_token = trimmed_fcm_token;
end;
$$;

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

grant execute on function public.register_user_device(text, text, text)
  to authenticated, service_role;

grant execute on function public.remove_user_device(text)
  to authenticated, service_role;

grant execute on function public.claim_due_booking_reminders(
  timestamptz,
  timestamptz,
  timestamptz,
  integer
) to service_role;
