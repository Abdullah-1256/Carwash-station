grant usage on schema public to anon, authenticated, service_role;

do $$
begin
  if exists (
    select 1
    from pg_class relation
    join pg_namespace namespace
      on namespace.oid = relation.relnamespace
    where namespace.nspname = 'public'
      and relation.relname = 'bookings'
      and relation.relkind = 'r'
  ) then
    execute 'alter table public.bookings enable row level security';
    execute 'grant select, insert, update, delete on public.bookings to authenticated';

    execute 'drop policy if exists bookings_select_own on public.bookings';
    execute $policy$
      create policy bookings_select_own
        on public.bookings
        for select
        to authenticated
        using (auth.uid() = user_id)
    $policy$;

    execute 'drop policy if exists bookings_insert_own on public.bookings';
    execute $policy$
      create policy bookings_insert_own
        on public.bookings
        for insert
        to authenticated
        with check (auth.uid() = user_id)
    $policy$;

    execute 'drop policy if exists bookings_update_own on public.bookings';
    execute $policy$
      create policy bookings_update_own
        on public.bookings
        for update
        to authenticated
        using (auth.uid() = user_id)
        with check (auth.uid() = user_id)
    $policy$;

    execute 'drop policy if exists bookings_delete_own on public.bookings';
    execute $policy$
      create policy bookings_delete_own
        on public.bookings
        for delete
        to authenticated
        using (auth.uid() = user_id)
    $policy$;
  end if;
end
$$;

do $$
begin
  if exists (
    select 1
    from pg_class relation
    join pg_namespace namespace
      on namespace.oid = relation.relnamespace
    where namespace.nspname = 'public'
      and relation.relname = 'payments'
      and relation.relkind = 'r'
  ) then
    execute 'alter table public.payments enable row level security';
    execute 'grant select, insert, update, delete on public.payments to authenticated';

    execute 'drop policy if exists payments_select_own on public.payments';
    execute $policy$
      create policy payments_select_own
        on public.payments
        for select
        to authenticated
        using (auth.uid() = user_id)
    $policy$;

    execute 'drop policy if exists payments_insert_own on public.payments';
    execute $policy$
      create policy payments_insert_own
        on public.payments
        for insert
        to authenticated
        with check (auth.uid() = user_id)
    $policy$;

    execute 'drop policy if exists payments_update_own on public.payments';
    execute $policy$
      create policy payments_update_own
        on public.payments
        for update
        to authenticated
        using (auth.uid() = user_id)
        with check (auth.uid() = user_id)
    $policy$;

    execute 'drop policy if exists payments_delete_own on public.payments';
    execute $policy$
      create policy payments_delete_own
        on public.payments
        for delete
        to authenticated
        using (auth.uid() = user_id)
    $policy$;
  end if;
end
$$;

do $$
declare
  payment_slips_kind "char";
begin
  select relation.relkind
    into payment_slips_kind
  from pg_class relation
  join pg_namespace namespace
    on namespace.oid = relation.relnamespace
  where namespace.nspname = 'public'
    and relation.relname = 'payment_slips'
  limit 1;

  if exists (
    select 1
    from pg_class relation
    join pg_namespace namespace
      on namespace.oid = relation.relnamespace
    where namespace.nspname = 'public'
      and relation.relname = 'payments'
      and relation.relkind = 'r'
  ) then
    execute $view$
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
        on package_record.id = booking.package_id
    $view$;
  elsif payment_slips_kind is not null then
    if payment_slips_kind = 'r' then
      execute 'drop view if exists public.payment_purchase_details';
      execute '
        create view public.payment_purchase_details
        as
        select * from public.payment_slips
      ';
    else
      execute '
        create or replace view public.payment_purchase_details
        as
        select * from public.payment_slips
      ';
    end if;
  end if;

  if exists (
    select 1
    from pg_class relation
    join pg_namespace namespace
      on namespace.oid = relation.relnamespace
    where namespace.nspname = 'public'
      and relation.relname = 'payment_purchase_details'
      and relation.relkind in ('v', 'm')
  ) then
    execute 'grant select on public.payment_purchase_details to authenticated';
  end if;

  if exists (
    select 1
    from pg_class relation
    join pg_namespace namespace
      on namespace.oid = relation.relnamespace
    where namespace.nspname = 'public'
      and relation.relname = 'payment_slips'
      and relation.relkind in ('r', 'v', 'm')
  ) then
    execute 'grant select on public.payment_slips to authenticated';
  end if;

  if exists (
    select 1
    from pg_class relation
    join pg_namespace namespace
      on namespace.oid = relation.relnamespace
    where namespace.nspname = 'public'
      and relation.relname = 'account_history'
      and relation.relkind in ('r', 'v', 'm')
  ) then
    execute 'grant select on public.account_history to authenticated';
  end if;
end
$$;
