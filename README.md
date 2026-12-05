# CeresGo Administrator Console

Responsive administrator-only interface for the proposed CeresGo Bohol transportation information system. It follows system documentation v1.2, which defines Administrator and User as the only account roles.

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

Dashboard, Bohol road map, bus management, route management, user accounts, schedule management, fare configuration, community report moderation, announcements, reports and analytics, notifications, activity logs, and settings. The sign-in screen is mock authentication for the UI demo.

Forms and changes use browser local storage only. They do not create backend transactions. Operational examples—including routes, schedules, buses, community sightings, and fare amounts—are illustrative data and must be verified with authorized sources before operational use. Community reports are separate from official GPS data. Ticketing, fare collection, and inspection workflows are outside v1.2 scope.

The Laravel API scaffold is in `backend/`. Its current route and fare endpoints are read-only; administrator authentication and write operations are not yet connected to this frontend.
