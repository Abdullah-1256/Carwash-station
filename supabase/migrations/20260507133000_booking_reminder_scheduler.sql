  grant select, update on public.bookings to service_role;
  grant select, update on public.user_devices to service_role;

  do $$
  begin
    if exists (
      select 1
      from pg_available_extensions
      where name = 'pg_net'
    ) then
      create extension if not exists pg_net;
    end if;

    if exists (
      select 1
      from pg_available_extensions
      where name = 'pg_cron'
    ) then
      create extension if not exists pg_cron;
    end if;
  end
  $$;

  create or replace function public.enqueue_booking_reminder_run()
  returns bigint
  language plpgsql
  security definer
  set search_path = public
  as $$
  declare
    project_url text;
    anon_key text;
  begin
    if not exists (
      select 1
      from pg_namespace
      where nspname = 'vault'
    ) then
      raise exception 'Enable Vault before scheduling booking reminders.';
    end if;

    execute $sql$
      select decrypted_secret
      from vault.decrypted_secrets
      where name = 'booking_reminder_project_url'
      order by updated_at desc nulls last, created_at desc
      limit 1
    $sql$ into project_url;

    execute $sql$
      select decrypted_secret
      from vault.decrypted_secrets
      where name = 'booking_reminder_anon_key'
      order by updated_at desc nulls last, created_at desc
      limit 1
    $sql$ into anon_key;

    if coalesce(project_url, '') = '' or coalesce(anon_key, '') = '' then
      raise exception
        'Vault secrets booking_reminder_project_url and booking_reminder_anon_key are required.';
    end if;

    return net.http_post(
      url := rtrim(project_url, '/') || '/functions/v1/send-booking-reminders',
      headers := jsonb_build_object(
        'Content-Type',
        'application/json',
        'Authorization',
        'Bearer ' || anon_key
      ),
      body := jsonb_build_object(
        'source',
        'pg_cron',
        'triggered_at',
        timezone('utc', now())::text
      ),
      timeout_milliseconds := 10000
    );
  end;
  $$;

  do $$
  begin
    if exists (select 1 from pg_namespace where nspname = 'cron')
        and exists (select 1 from pg_namespace where nspname = 'net') then
      if exists (
        select 1
        from cron.job
        where jobname = 'send-booking-reminders-every-5-minutes'
      ) then
        perform cron.unschedule('send-booking-reminders-every-5-minutes');
      end if;

      perform cron.schedule(
        'send-booking-reminders-every-5-minutes',
        '*/5 * * * *',
        'select public.enqueue_booking_reminder_run();'
      );
    end if;
  end
  $$;
