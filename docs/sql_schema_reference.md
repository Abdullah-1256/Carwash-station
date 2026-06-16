# SQL Schema Reference

Use this file when rebuilding the Supabase schema from scratch.

The canonical SQL bootstrap files live in `supabase/sql/`:

1. `01_profiles.sql`
2. `02_public_catalog.sql`
3. `03_customer_data.sql`
4. `05_live_booking_flow.sql`
5. `07_booking_flow_schema_backfill.sql`
6. `08_nearby_washers_geography.sql`
7. `09_reward_summary.sql`
8. `10_profile_sections.sql`
9. `11_payments_purchase_history.sql`

## Required Payloads

### `bookings.insert`

Required by app:

- `status`
- `schedule`
- `address`
- `amount`
- `vehicle`
- `badges`

Optional but supported:

- `package_id`
- `washer_id`
- `payment_method_id`
- `payment_status`
- `vehicle_plate`
- `notes`
- `latitude`
- `longitude`
- `scheduled_at`
- `stripe_payment_intent_id`

Notes:

- `schedule` should keep the customer-facing local label chosen in the app.
- `scheduled_at` should store the same booking instant in UTC.

Server/default:

- `id`
- `user_id`
- `created_at`
- `updated_at`

### `vehicles.insert`

Required by app:

- `name`
- `plate`
- `color`
- `icon_key`
- `is_primary`

Server/default:

- `id`
- `user_id`
- `created_at`
- `updated_at`

### `saved_addresses.insert` / `saved_addresses.update`

Required by app:

- `label`
- `address_line`
- `city`
- `state`
- `postal_code`
- `is_default`

Optional but supported:

- `latitude`
- `longitude`

Server/default:

- `id`
- `user_id`
- `created_at`
- `updated_at`

### `customer_locations.upsert`

Required by app:

- `user_id`
- `label`
- `latitude`
- `longitude`
- `accuracy`

Server/default:

- `captured_at`
- `updated_at`

## Required Columns

### `profiles`

- `id`
- `email`
- `name`
- `phone`
- `avatar_url`
- `tier`
- `created_at`
- `updated_at`

### `payments`

- `id`
- `user_id`
- `booking_id`
- `payment_intent_id`
- `amount`
- `currency`
- `status`
- `slip_url`
- `receipt_url`
- `card_brand`
- `card_last4`
- `payment_method_type`
- `issued_at`
- `created_at`
- `updated_at`

### `payment_purchase_details` / `payment_slips`

- `id`
- `booking_id`
- `amount`
- `currency`
- `status`
- `slip_url`
- `package_id`
- `package_name`
- `package_description`
- `payment_intent_id`
- `receipt_url`
- `card_brand`
- `card_last4`
- `payment_method_type`
- `schedule`
- `location`
- `vehicle`
- `vehicle_plate`
- `booking_status`
- `booking_payment_status`
- `issued_at`

## RPC Signatures

- `nearby_washers(user_lat double precision, user_lng double precision, radius_meters integer default 1000)`
- `reward_summary()`
- `register_user_device(p_fcm_token text, p_device_name text default null, p_platform text default null)`
- `remove_user_device(p_fcm_token text)`
- `claim_due_booking_reminders(p_window_start timestamptz, p_window_end timestamptz, p_claimed_at timestamptz default now(), p_limit integer default 100)`
