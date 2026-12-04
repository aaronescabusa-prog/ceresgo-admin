# CeresGo Administrator Console

Responsive administrator-only interface for the proposed CeresGo Bohol transportation management system.

## Frontend stack

- React 19 and Vite
- Tailwind CSS 4
- React Router DOM
- Lucide React
- Recharts
- React Hot Toast
- React Hook Form

## Run locally

```powershell
npm install
npm run dev
```

## Administrator modules

Dashboard, bus management, route management, employee accounts, trip management, fare configuration, ticket transactions, inspection monitoring, reports and analytics, notifications, activity logs, and settings. The sign-in screen is mock authentication for the UI demo.

Forms and changes use browser local storage only. They do not create backend transactions. Operational examples—including routes, schedules, passenger counts, revenue, and all fare amounts and discounts—are illustrative data and must be verified with authorized sources before operational use.

The Laravel API scaffold is in `backend/`. Its current route and fare endpoints are read-only; administrator authentication and write operations are not yet connected to this frontend.
