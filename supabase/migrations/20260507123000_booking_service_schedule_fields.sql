alter table public.bookings
  add column if not exists service_name text not null default '',
  add column if not exists service_date date,
  add column if not exists service_time time,
  add column if not exists service_datetime timestamp;

update public.bookings as booking
set
  service_name = coalesce(
    nullif(booking.service_name, ''),
    package_record.name,
    ''
  ),
  service_datetime = coalesce(
    booking.service_datetime,
    booking.scheduled_at at time zone 'utc'
  ),
  service_date = coalesce(
    booking.service_date,
    (booking.scheduled_at at time zone 'utc')::date
  ),
  service_time = coalesce(
    booking.service_time,
    (booking.scheduled_at at time zone 'utc')::time
  )
from public.service_packages as package_record
where package_record.id = booking.package_id;

update public.bookings
set
  service_name = coalesce(nullif(service_name, ''), ''),
  service_datetime = coalesce(
    service_datetime,
    scheduled_at at time zone 'utc'
  ),
  service_date = coalesce(
    service_date,
    (scheduled_at at time zone 'utc')::date
  ),
  service_time = coalesce(
    service_time,
    (scheduled_at at time zone 'utc')::time
  )
where scheduled_at is not null;
