# App Workflow And Packages

This document explains how SparkleWash boots, how data moves through the app, how each module works, and what every package in `pubspec.yaml` is used for.

## 1. Bootstrap Flow

App startup is defined in [`main.dart`](/home/abdullah/carwash/backup/carwash/lib/main.dart:1).

Initialization order:

1. Flutter binding is created.
2. `.env` is loaded through `flutter_dotenv`.
3. Shared services are registered with GetX:
   - `StorageService`
   - `SupabaseService`
   - `StripeService`
   - `ApiService`
   - `AuthService`
   - `LocationService`
4. `GetMaterialApp` starts with `AppRoutes.splash`.
5. `ScreenUtilInit` configures the responsive design size `390 x 844`.

## 2. Route And Screen Flow

Routes are declared in [`app_routes.dart`](/home/abdullah/carwash/backup/carwash/lib/app/routes/app_routes.dart:1) and registered in [`app_pages.dart`](/home/abdullah/carwash/backup/carwash/lib/app/routes/app_pages.dart:1).

High-level user journey:

1. `Splash`
   - Waits two seconds.
   - If the user session exists, opens `Home`.
   - Otherwise opens `Onboarding`.
2. `Onboarding`
   - Introduces the service and routes to auth.
3. `Login` / `Register`
   - Uses Supabase auth via repositories/providers.
4. `Home`
   - Loads greeting, reward summary, current location, and nearby stations.
5. `Explore`
   - Searches locations, fetches nearby service stations, previews routes, and pre-fills booking.
6. `Booking Flow`
   - `Select Service`
   - `Pick Location`
   - `Schedule`
   - `Payment`
   - `Confirmed`
7. `Tracking`
   - Shows route preview for the active booking.
   - In direction mode, follows the moving user position with a triangle-style navigation marker.
8. `Bookings`
   - Shows booking history and lets the user reopen tracking or review.
9. `Rewards`
   - Reuses the reward summary from the home data source.
10. `Profile`
   - Manages account data, vehicles, saved addresses, payment methods, payment slips, and account history.

## 3. Architecture Pattern

The app follows GetX + MVC-style separation:

- View
  - UI rendering only.
  - Uses `GetView<Controller>` and `Obx`.
- Controller
  - Owns reactive state and user actions.
  - Talks to repositories and services.
- Repository
  - Defines the feature-facing contract.
  - Shields controllers from provider or backend details.
- Provider / Service
  - Executes Supabase, Stripe, location, storage, or HTTP work.

Typical data flow:

`View -> Controller -> Repository -> Provider/Service -> Backend / Device APIs`

## 4. Core Services

### `StorageService`

File: [`storage_service.dart`](/home/abdullah/carwash/backup/carwash/lib/app/core/services/storage_service.dart:1)

- Wraps `GetStorage` and initializes Hive.
- Stores lightweight persistent values such as the access token.

### `SupabaseService`

File: [`supabase_service.dart`](/home/abdullah/carwash/backup/carwash/lib/app/core/services/supabase_service.dart:1)

- Reads Supabase environment variables.
- Initializes `supabase_flutter`.
- Exposes the active `SupabaseClient`.
- Falls back gracefully when the backend is not configured.

### `ApiService`

File: [`api_service.dart`](/home/abdullah/carwash/backup/carwash/lib/app/core/services/api_service.dart:1)

- Owns the shared `Dio` client.
- Attaches the stored auth token to requests.
- Normalizes REST paths and maps network errors into typed app exceptions.

### `AuthService`

File: [`auth_service.dart`](/home/abdullah/carwash/backup/carwash/lib/app/core/services/auth_service.dart:1)

- Tracks the current signed-in user.
- Syncs Supabase session changes into local app state.
- Persists and clears the access token.

### `LocationService`

File: [`location_service.dart`](/home/abdullah/carwash/backup/carwash/lib/app/core/services/location_service.dart:1)

- Reads the device location.
- Reverse geocodes coordinates into readable labels.
- Searches addresses.
- Fetches route polylines from OSRM.
- Fetches nearby service stations from Overpass/OpenStreetMap.
- Streams live location updates for active tracking.

### `StripeService`

File: [`stripe_service.dart`](/home/abdullah/carwash/backup/carwash/lib/app/core/services/stripe_service.dart:1)

- Initializes Stripe with the publishable key.
- Presents PaymentSheet for card checkout.

### `PaymentSlipExportService`

File: [`payment_slip_export_service.dart`](/home/abdullah/carwash/backup/carwash/lib/app/core/services/payment_slip_export_service.dart:1)

- Generates payment slip PDFs.
- Captures slip widgets as PNG files.
- Shares exported files using native share flows.

## 5. Feature Module Responsibilities

### Auth

- Controllers validate form data and trigger auth repository actions.
- Repositories/providers call Supabase auth methods.

### Home

- `HomeController` loads reward summary, greeting, live location, and nearby washers/stations.
- `ExploreController` handles search, map state, route preview, and station selection.
- Rewards and Home now share the same metric-card widget for points display.

### Booking

- `BookingController` manages package, location, time, payment, review, and booking history state.
- `TrackingController` manages route preview, live direction updates, camera follow, ETA, and distance.

### Profile

- `ProfileController` loads and mutates profile data, vehicles, addresses, payment slips, and account history.
- Payment slips can be exported as PDF or image.

### Splash / Onboarding

- Splash decides whether to go to auth or directly to home.
- Onboarding is the unauthenticated introduction flow.

## 6. Shared Widgets

Important reusable UI surfaces live in `lib/app/widgets/`:

- `AppButton`
- `AppTextField`
- `AppLoader`
- `AppSnackbar`
- `AppDialog`
- `AppImage`
- `AppEmptyState`
- `AppErrorState`
- `AppBadge`
- `AppAvatar`
- `AppMetricCard`
- `MapCanvas`
- `AppViewport`

## 7. Package Inventory

### Runtime Dependencies

| Package | Why it is in the app | Current usage |
| --- | --- | --- |
| `flutter` | Core Flutter SDK | All UI and app runtime |
| `cupertino_icons` | iOS-style icon pack | Installed, not directly referenced in `lib/` right now |
| `flutter_screenutil` | Responsive width/height/font scaling | Used across almost every screen and widget |
| `get` | Routing, dependency injection, reactive state | Controllers, bindings, routes, services |
| `dio` | HTTP client and interceptors | `ApiService`, `LocationService` |
| `get_storage` | Lightweight local key-value storage | `StorageService` for token persistence |
| `hive_flutter` | Local structured storage bootstrap | Initialized in `StorageService` for future/offline storage needs |
| `cached_network_image` | Cached remote image rendering | `AppImage` |
| `flutter_svg` | SVG asset rendering | Installed for asset support, not directly referenced in `lib/` right now |
| `intl` | Formatting dates, time, and currency | Booking and helper formatting |
| `equatable` | Value equality for models | Most app data models |
| `logger` | Structured logging | `Helpers.logger` and service/provider logging |
| `shimmer` | Skeleton loading effects | Installed for richer loading states, not currently referenced in `lib/` |
| `lottie` | JSON motion animations | Installed for animated empty/loading states, not currently referenced in `lib/` |
| `image_picker` | Picking profile/media images | Profile avatar handling |
| `permission_handler` | Runtime permission utilities | Installed, but current location permission flow uses `geolocator` directly |
| `connectivity_plus` | Network connectivity observation | Installed for future network state handling, not currently referenced in `lib/` |
| `flutter_dotenv` | Loads `.env` configuration | `main.dart`, API and backend services |
| `supabase_flutter` | Auth and backend data client | Auth, bookings, profile, catalog providers |
| `google_fonts` | App typography | `AppTheme` uses Noto Sans |
| `geolocator` | GPS, permissions, live location stream, distance math | `LocationService`, tracking heading/distance math |
| `flutter_map` | OpenStreetMap map widget | Explore, tracking, address selection maps |
| `latlong2` | Lat/Lng data structures for maps | Map and route models/controllers |
| `flutter_stripe` | Stripe PaymentSheet integration | `StripeService` |
| `pdf` | Build payment slip PDFs | `PaymentSlipExportService` |
| `printing` | Share and print PDF documents | `PaymentSlipExportService` |
| `share_plus` | Native share dialogs | PNG payment slip sharing |

### Dev Dependencies

| Package | Why it is in the app |
| --- | --- |
| `flutter_test` | Flutter unit/widget testing |
| `flutter_lints` | Static analysis and lint rules |
| `build_runner` | Code generation support when generated models/tools are added |

## 8. Backend Notes

- Supabase setup and required edge functions are documented in [backend_api_map.md](backend_api_map.md).
- The app can fall back to local/seeded behavior for some flows when Supabase is not configured.
- Nearby station discovery does not come from Supabase; it uses OpenStreetMap services through `LocationService`.

## 9. Current Map And Tracking Behavior

- Explore map markers for stations are green and selectable.
- The selected station is shown below the map with booking CTA.
- Tracking preview still shows the full route.
- Once the user taps `Start Direction`, the route switches to active follow mode:
  - the current marker becomes a direction triangle,
  - heading is derived from the device/live movement,
  - auto-follow stops fighting the user with repeated zoom-in/zoom-out route fitting.
