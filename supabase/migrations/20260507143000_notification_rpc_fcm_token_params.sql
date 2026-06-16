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
