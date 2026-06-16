# Backend API Map

Use this file when creating a fresh Supabase database or debugging app screens.

## Fresh Database Setup

Run the SQL files in this order:

1. `supabase/sql/01_profiles.sql`
2. `supabase/sql/02_public_catalog.sql`
3. `supabase/sql/03_customer_data.sql`
4. `supabase/sql/05_live_booking_flow.sql`
5. `supabase/sql/07_booking_flow_schema_backfill.sql`
6. `supabase/sql/08_nearby_washers_geography.sql`
7. `supabase/sql/09_reward_summary.sql`
8. `supabase/sql/10_profile_sections.sql`
9. `supabase/sql/11_payments_purchase_history.sql`

Required app `.env` values:

- `SUPABASE_URL`: Supabase project URL.
- `SUPABASE_ANON_KEY`: Supabase anon key.
- `SUPABASE_REST_URL`: optional; defaults to `${SUPABASE_URL}/rest/v1`.
- `STRIPE_PUBLISHABLE_KEY`: Stripe publishable key used by the Flutter app.
- `STRIPE_CURRENCY`: optional; defaults to `usd`.
- `ONESIGNAL_APP_ID`: OneSignal app ID used by the Flutter app.

Required Supabase Edge Function:

- Function name: `create-payment-intent`
- Source: not present in this repo; deploy your project’s Stripe payment function to this name
- Required Supabase secret: `STRIPE_SECRET_KEY`
- Function name: `stripe-payment-slip`
- Source: not present in this repo; deploy your project’s Stripe receipt function to this name
- Required Supabase secret: `STRIPE_SECRET_KEY`
- Function name: `send-notification`
- Source: `supabase/functions/send-notification/index.ts`
- Required Supabase secrets:
  `FIREBASE_SERVICE_ACCOUNT_JSON` or
  `FIREBASE_PROJECT_ID`, `FIREBASE_CLIENT_EMAIL`, `FIREBASE_PRIVATE_KEY`
- Function name: `send-booking-reminders`
- Source: `supabase/functions/send-booking-reminders/index.ts`
- Required Supabase secrets:
  `SUPABASE_URL`,
  `SUPABASE_SERVICE_ROLE_KEY`,
  `ONESIGNAL_APP_ID`,
  `ONESIGNAL_REST_API_KEY`
- Legacy fallback secret name also supported:
  `ONESIGNAL_API_KEY`
- Optional reminder tuning secrets:
  `BOOKING_REMINDER_LEAD_MINUTES`,
  `BOOKING_REMINDER_WINDOW_MINUTES`

Deploy/update the payment function after linking or selecting the project:

```sh
supabase secrets set STRIPE_SECRET_KEY=sk_test_your_key --project-ref your-project-ref
supabase functions deploy create-payment-intent --project-ref your-project-ref
supabase functions deploy stripe-payment-slip --project-ref your-project-ref
supabase secrets set \
  FIREBASE_PROJECT_ID=your-project-id \
  FIREBASE_CLIENT_EMAIL=firebase-adminsdk@your-project-id.iam.gserviceaccount.com \
  FIREBASE_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\\n...\\n-----END PRIVATE KEY-----\\n" \
  --project-ref your-project-ref
supabase functions deploy send-notification --project-ref your-project-ref
supabase secrets set \
  SUPABASE_URL=https://your-project-ref.supabase.co \
  SUPABASE_SERVICE_ROLE_KEY=your-service-role-key \
  ONESIGNAL_APP_ID=your-onesignal-app-id \
  ONESIGNAL_REST_API_KEY=your-onesignal-rest-api-key \
  BOOKING_REMINDER_LEAD_MINUTES=60 \
  BOOKING_REMINDER_WINDOW_MINUTES=5 \
  --project-ref your-project-ref
supabase functions deploy send-booking-reminders --project-ref your-project-ref
```

The Flutter app invokes exactly `create-payment-intent`. A 404 response with
`Requested function was not found` means this function has not been deployed to
the Supabase project configured by `SUPABASE_URL`.

Quick deployment check:

```sh
curl -i -X OPTIONS "$SUPABASE_URL/functions/v1/create-payment-intent"
```

Expected deployed response: `200 OK`. A `404` with `NOT_FOUND` means deploy the
function to the same project used by the app `.env`.

Example invocation for the notification function:

```sh
curl -X POST "$SUPABASE_URL/functions/v1/send-notification" \
  -H "Authorization: Bearer $SUPABASE_ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "token": "DEVICE_FCM_TOKEN",
    "title": "Booking confirmed",
    "body": "Your washer is on the way.",
    "data": {
      "booking_id": "BK-1024",
      "screen": "tracking"
    }
  }'
```

Device registration and reminder migration:

- Run `supabase/migrations/20260506121500_booking_notifications.sql`.
- Run `supabase/migrations/20260507133000_booking_reminder_scheduler.sql`.
- Store Vault secrets `booking_reminder_project_url` and
  `booking_reminder_anon_key` before enabling the cron scheduler.
- The Flutter app now syncs OneSignal player IDs into
  `auth.users.raw_user_meta_data.onesignal_player_id`.
- Booking reminders query `bookings.scheduled_at`, not the UI-only `schedule`
  label, so new bookings must include `scheduled_at` and preserve `schedule`
  as the customer's local display label.

## Screen To Backend Map

| Screen | Dart caller | Backend endpoint | Required params/body | RLS |
| --- | --- | --- | --- | --- |
| Login | `AuthProvider.login` | `supabase.auth.signInWithPassword` | `email`, `password` | Supabase Auth |
| Register | `AuthProvider.register` | `supabase.auth.signUp` | `email`, `password`, metadata `full_name` | Auth trigger creates `profiles` |
| Splash/session | `AuthProvider.currentUser` | Supabase current user | none | Supabase Auth |
| Home | `HomeController.fetchLiveLocation` | Device GPS + Nominatim reverse geocode | device permission, `lat`, `lon` internal | No Supabase write |
| Home | `BookingProvider.fetchRewardSummary` | RPC `reward_summary()` | authenticated user | reads own `bookings` |
| Home | `BookingProvider.fetchNearbyWashers` | RPC `nearby_washers(user_lat, user_lng, radius_meters)` | `user_lat`, `user_lng`, optional `radius_meters` | `washers` public read |
| Explore | `ExploreController` | same home location + nearby washers data | same as Home | same as Home |
| Booking package | `BookingProvider.fetchPackages` | table `service_packages` | none | public read |
| Pick location | `BookingProvider.fetchLocations` | table `service_locations` | none | public read |
| Schedule | `BookingProvider.fetchTimeSlots` | table `time_slots` | none | public read |
| Payment method | `BookingProvider.fetchPaymentMethods` | table `payment_methods` | none | public read |
| Stripe payment | `PaymentProvider.createPaymentIntent` | Edge Function `create-payment-intent` | `amount`, `currency`, `booking_reference`, `package_id` | authenticated function call |
| Payment slips | `ProfileProvider.fetchPaymentSlipDetails` | Edge Function `stripe-payment-slip` | `payment_intent_id` | authenticated function call + own payment row |
| Appointment submit | `BookingProvider.saveCustomerLocation` | table `customer_locations.upsert` | `user_id`, `label`, `latitude`, `longitude`, `accuracy` | own rows only |
| Appointment submit | `BookingProvider.createBooking` | table `bookings.insert` | booking payload below | own rows only |
| Bookings | `BookingProvider.fetchBookings` | table `bookings.select` | authenticated user | own rows only |
| Rewards | `BookingProvider.fetchRewardSummary` | RPC `reward_summary()` | authenticated user | reads own `bookings` |
| Profile | `ProfileProvider.fetchProfile` | table `profiles.select` | current `id` | own row only |
| Vehicles | `ProfileProvider.fetchVehicles` | table `vehicles.select` | authenticated user | own rows only |
| Add vehicle | `ProfileProvider.addVehicle` | table `vehicles.insert` | vehicle payload below | own rows only |
| Saved addresses | `ProfileProvider.fetchSavedAddresses` | table `saved_addresses.select` | authenticated user | own rows only |
| Saved addresses | `ProfileProvider.addSavedAddress` | table `saved_addresses.insert` | saved address payload below | own rows only |
| Saved addresses | `ProfileProvider.updateSavedAddress` | table `saved_addresses.update` | saved address payload below | own rows only |
| Payment history | `ProfileProvider.fetchPaymentSlips` | view `payment_purchase_details` then `payment_slips` | authenticated user | own payment rows only |
| Account history | `ProfileProvider.fetchAccountHistory` | view `account_history` | authenticated user | own payment rows only |
| Notifications | `NotificationService._syncTokenToCurrentUser` | `supabase.auth.updateUser` | metadata field `onesignal_player_id` | authenticated user only |
| Notifications | `NotificationService._removeTokenFromCurrentUser` | `supabase.auth.updateUser` | metadata field `onesignal_player_id=''` | authenticated user only |

## Required Parameters

For the exact table columns, insert/update payloads, and RPC signatures used by
the app, see [sql_schema_reference.md](sql_schema_reference.md).

## RLS Summary

- `profiles`: authenticated users can select/insert/update only `id = auth.uid()`.
- `vehicles`: authenticated users can select/insert/update/delete only `user_id = auth.uid()`.
- `saved_addresses`: authenticated users can select/insert/update/delete only `user_id = auth.uid()`.
- `bookings`: authenticated users can select/insert/update/delete only `user_id = auth.uid()`.
- `customer_locations`: authenticated users can select/insert/update only `user_id = auth.uid()`.
- `payments`: authenticated users can select/insert/update/delete only `user_id = auth.uid()`.
- `payment_purchase_details` / `payment_slips` / `account_history`: authenticated users only; rows are filtered by underlying `payments` RLS.
- `user_devices`: authenticated users can select only `user_id = auth.uid()`.
- `services`: anon and authenticated users can read.
- `washers`: anon and authenticated users can read.
- `service_packages`: anon and authenticated users can read.
- `service_locations`: anon and authenticated users can read.
- `time_slots`: anon and authenticated users can read.
- `payment_methods`: anon and authenticated users can read.

## Notes

- Home screen is intentionally limited to location, `reward_summary`, and `nearby_washers`.
- Seeded washers receive coordinates in `08_nearby_washers_geography.sql`; without coordinates, nearby search returns empty.
- Apply `09_reward_summary.sql` before using the home/rewards screens on a new database.
