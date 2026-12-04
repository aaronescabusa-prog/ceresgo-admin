# CeresGo Backend

Laravel 13 REST API for CeresGo Bohol. The local development configuration uses SQLite; production can use MySQL through Laravel's database configuration.

## Current API

- `GET /api/v1/routes` — paginated active routes, optionally filtered with `search`.
- `GET /api/v1/routes/{route}` — one active route with its ordered stops.
- `GET /api/v1/routes/{route}/fare-matrix` — fares for a category and effective date. Missing approved fare rules return unavailable cells with `fare: null`.
- `GET /api/v1/fare-rules` — paginated approved rules effective on the requested date.

The initial schema covers routes, stops, route stop order, fare categories, and effective-dated fare rules. The seeder creates category references only; it does not create routes, fares, or schedules. Operational records require authorized validation before entry. No write endpoints are exposed until staff authentication and authorization are in place.

## Local setup

```powershell
composer install
Copy-Item .env.example .env
New-Item -ItemType File database/database.sqlite
php artisan key:generate
php artisan migrate --seed
php artisan serve
```
