create index if not exists idx_washers_coordinates
  on public.washers (latitude, longitude);

create or replace function public.nearby_washers(
  user_lat double precision,
  user_lng double precision,
  radius_meters integer default 1000
)
returns table (
  id text,
  name text,
  subtitle text,
  rating numeric,
  badges text[],
  color_seed text,
  latitude double precision,
  longitude double precision,
  distance_meters double precision
)
language sql
stable
as $$
  with computed as (
    select
      washer.id,
      washer.name,
      washer.subtitle,
      washer.rating,
      washer.badges,
      washer.color_seed,
      washer.latitude,
      washer.longitude,
      (
        2 * 6371000 * asin(
          sqrt(
            power(sin(radians((washer.latitude - user_lat) / 2)), 2) +
            cos(radians(user_lat)) *
            cos(radians(washer.latitude)) *
            power(sin(radians((washer.longitude - user_lng) / 2)), 2)
          )
        )
      ) as distance_meters
    from public.washers as washer
  )
  select *
  from computed
  where distance_meters <= greatest(coalesce(radius_meters, 1000), 0)
  order by distance_meters asc, rating desc;
$$;

grant execute on function public.nearby_washers(double precision, double precision, integer)
  to anon, authenticated;
