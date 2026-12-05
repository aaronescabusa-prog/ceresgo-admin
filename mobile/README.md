# CeresGo Bohol — Passenger Mobile App

Flutter client for the **User (passenger)** role of the CeresGo Bohol system.
It targets the Laravel REST API documented under `/api/v1` and is built
**offline-first**: reference data is cached on the device, and community
reports can be queued while offline and submitted later.

> Only two roles exist in CeresGo: **Administrator** and **User**. Public
> registration in this app always creates a **User** account. Administrator
> access is provisioned separately and is never self-assigned.

## Features

- **Home** — announcements, nearby/popular routes, and quick actions.
- **Find Route** — search published routes by name, stop, origin, and
  destination, with ordered-stop matching.
- **Route details** — ordered stops, published schedules, community reports,
  and one-tap fare estimation.
- **Schedules** — active departure schedules for published routes.
- **Fare Estimate** — estimates only from **approved, effective-dated** fare
  rules. If no rule matches, the app says so instead of inventing a fare.
- **Bus Reports** — passenger-submitted sightings/seat reports, clearly
  labelled as community data (not official GPS), with source and freshness.
  Supports an offline submission queue.
- **Notifications** and **Profile** — account details, favorites, and sign-out.
- **Favorites** and **authentication** — guest browsing is read-only; signing
  in enables favorites and report submission.

## Visual direction

A restrained transportation interface using navy/blue, white, and neutral
gray with accessible contrast. It does **not** use official Ceres logos or
trademarks.

## Getting started

Flutter is expected at `C:\flutter\src\flutter\bin\flutter.bat` on this
machine (not necessarily on `PATH`).

```powershell
cd mobile
C:\flutter\src\flutter\bin\flutter.bat pub get
C:\flutter\src\flutter\bin\flutter.bat run
```

### Demo credentials

The app runs against bundled demonstration data by default. A seeded
passenger account is available:

```
Email:    maria.delacruz@example.test
Password: ceresgo123
```

You can also create a new passenger account from the sign-in screen. Demo
accounts and sessions are stored on the device using `shared_preferences`
with SHA-256 password hashes; this is **demonstration-only** authentication.
Production sign-in is intended to use Laravel Sanctum with server-side role
checks.

## API mode

Offline-first demo mode is the default:

```powershell
C:\flutter\src\flutter\bin\flutter.bat run
```

To request published routes and fare rules from the Laravel API instead:

```powershell
C:\flutter\src\flutter\bin\flutter.bat run --dart-define=CERESGO_API_MODE=live
```

The base URL defaults to the Android-emulator host bridge
`http://10.0.2.2:8000/api/v1`. Override it for a physical device or another
environment:

```powershell
C:\flutter\src\flutter\bin\flutter.bat run `
  --dart-define=CERESGO_API_MODE=live `
  --dart-define=CERESGO_API_BASE_URL=http://192.168.1.20:8000/api/v1
```

In live mode the client currently consumes `GET /api/v1/routes` and
`GET /api/v1/fare-rules`. Schedules, announcements, and reports fall back to
the bundled demonstration data until those endpoints are implemented in the
backend.

## Testing and analysis

```powershell
cd mobile
C:\flutter\src\flutter\bin\flutter.bat analyze
C:\flutter\src\flutter\bin\flutter.bat test
```

The test suite covers the fare estimator (approved-rule-only behavior),
model parsing, and app state (initialization, registration, seeded sign-in,
account-scoped favorites, and the offline report queue).

## Data disclaimer

All bundled routes, schedules, fares, announcements, and community reports
are **illustrative demonstration data**. Validate them with an authorized
source before operational use. Community reports are passenger observations,
not official GPS data, and may be delayed, inaccurate, or expired. Fare
estimates are shown only when an approved, effective-dated rule matches the
selected trip.
