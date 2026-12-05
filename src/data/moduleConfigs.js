const routeOptions = ['Tagbilaran – Carmen', 'Tagbilaran – Tubigon', 'Tagbilaran – Jagna', 'Tagbilaran – Ubay', 'Tagbilaran – Anda']
const formatDate = (value) => value ? new Intl.DateTimeFormat('en-PH', { month: 'short', day: '2-digit', year: 'numeric', timeZone: 'UTC' }).format(new Date(`${value}T00:00:00`)) : '—'

export const moduleConfigs = {
  buses: {
    title: 'Bus Management', description: 'Manage fleet records and classify each bus as air-conditioned or non-air-conditioned.', addLabel: 'Add bus', idPrefix: 'BUS', dataKey: 'buses', filters: ['Available', 'Assigned', 'Under Maintenance', 'Inactive'], facets: [{ key: 'type', label: 'Bus type', options: ['Air-conditioned', 'Non-air-conditioned'] }],
    columns: [{ key: 'id', label: 'BUS ID', strong: true }, { key: 'plate', label: 'PLATE NUMBER' }, { key: 'model', label: 'MODEL' }, { key: 'capacity', label: 'CAPACITY', render: (value) => `${value} seats` }, { key: 'type', label: 'BUS TYPE' }, { key: 'registration', label: 'REGISTRATION EXPIRY', render: formatDate }, { key: 'status', label: 'STATUS' }],
    fields: [{ name: 'plate', label: 'Plate number', required: true }, { name: 'model', label: 'Bus model', required: true }, { name: 'capacity', label: 'Passenger capacity', type: 'number', required: true, min: 1 }, { name: 'type', label: 'Bus type', type: 'select', required: true, options: ['Air-conditioned', 'Non-air-conditioned'] }, { name: 'registration', label: 'Registration expiry', type: 'date', required: true }, { name: 'status', label: 'Operational status', type: 'select', required: true, options: ['Available', 'Assigned', 'Under Maintenance', 'Inactive'] }],
  },
  routes: {
    title: 'Route Management', description: 'Maintain route corridors, ordered stops, and service availability.', addLabel: 'Add route', idPrefix: 'RTE', dataKey: 'routes', filters: ['Active', 'Review', 'Inactive'],
    columns: [{ key: 'id', label: 'ROUTE ID', strong: true }, { key: 'name', label: 'ROUTE NAME' }, { key: 'origin', label: 'ORIGIN' }, { key: 'destination', label: 'DESTINATION' }, { key: 'distance', label: 'DISTANCE' }, { key: 'duration', label: 'EST. DURATION' }, { key: 'status', label: 'STATUS' }],
    fields: [{ name: 'name', label: 'Route name', required: true }, { name: 'origin', label: 'Origin', required: true }, { name: 'destination', label: 'Destination', required: true }, { name: 'stopsText', label: 'Stops in order', placeholder: 'Tagbilaran, Corella, Sikatuna, Carmen', required: true, wide: true }, { name: 'distance', label: 'Distance', placeholder: '42 km', required: true }, { name: 'duration', label: 'Estimated duration', placeholder: '1 hr 25 min', required: true }, { name: 'status', label: 'Route status', type: 'select', required: true, options: ['Active', 'Review', 'Inactive'] }],
    normalize: (values) => {
      const { stopsText, ...rest } = values
      return { ...rest, stops: stopsText.split(',').map((stop) => stop.trim()).filter(Boolean) }
    },
    formValues: (row) => ({ ...row, stopsText: row.stops.join(', ') }),
  },
  users: {
    title: 'User Accounts', description: 'Manage accounts and assign one of the two supported roles.', addLabel: 'Add user', idPrefix: 'USR', dataKey: 'users', filters: ['Active', 'Suspended'], facets: [{ key: 'role', label: 'Role', options: ['Administrator', 'User'] }],
    columns: [{ key: 'id', label: 'USER ID', strong: true }, { key: 'name', label: 'NAME' }, { key: 'email', label: 'EMAIL' }, { key: 'role', label: 'ROLE' }, { key: 'registered', label: 'REGISTERED', render: formatDate }, { key: 'status', label: 'ACCOUNT STATUS' }],
    fields: [{ name: 'name', label: 'Full name', required: true }, { name: 'email', label: 'Email address', type: 'email', required: true }, { name: 'role', label: 'Role', type: 'select', required: true, options: ['Administrator', 'User'] }, { name: 'registered', label: 'Date registered', type: 'date', required: true }, { name: 'status', label: 'Account status', type: 'select', required: true, options: ['Active', 'Suspended'] }],
  },
  schedules: {
    title: 'Schedule Management', description: 'Maintain planned departures and operating days for each route.', addLabel: 'Add schedule', idPrefix: 'SCH', dataKey: 'schedules', filters: ['Active', 'Inactive'], facets: [{ key: 'route', label: 'Route', options: routeOptions }],
    columns: [{ key: 'id', label: 'SCHEDULE ID', strong: true }, { key: 'route', label: 'ROUTE' }, { key: 'departure', label: 'DEPARTURE' }, { key: 'operatingDays', label: 'OPERATING DAYS' }, { key: 'status', label: 'STATUS' }],
    fields: [{ name: 'route', label: 'Route', type: 'select', options: routeOptions, required: true }, { name: 'departure', label: 'Departure time', type: 'time', required: true }, { name: 'operatingDays', label: 'Operating days', placeholder: 'Daily or Mon, Wed, Fri', required: true }, { name: 'status', label: 'Schedule status', type: 'select', options: ['Active', 'Inactive'], required: true }],
  },
  announcements: {
    title: 'Announcements', description: 'Draft and publish service updates for users.', addLabel: 'Create announcement', idPrefix: 'ANN', dataKey: 'announcements', filters: ['Draft', 'Published', 'Archived'],
    columns: [{ key: 'id', label: 'ID', strong: true }, { key: 'title', label: 'TITLE' }, { key: 'targetRole', label: 'AUDIENCE' }, { key: 'publishedAt', label: 'PUBLISHED' }, { key: 'status', label: 'STATUS' }],
    fields: [{ name: 'title', label: 'Title', required: true }, { name: 'content', label: 'Message', type: 'textarea', required: true, wide: true }, { name: 'targetRole', label: 'Audience', type: 'select', options: ['All users', 'User', 'Administrator'], required: true }, { name: 'status', label: 'Status', type: 'select', options: ['Draft', 'Published', 'Archived'], required: true }],
  },
  communityReports: {
    title: 'Community Reports', description: 'Review and moderate user-submitted bus sightings and seat reports.', dataKey: 'communityReports', filters: ['Pending Review', 'Visible', 'Hidden', 'Expired'], readOnly: true, moderatable: true,
    columns: [{ key: 'id', label: 'REPORT ID', strong: true }, { key: 'type', label: 'TYPE' }, { key: 'bus', label: 'BUS' }, { key: 'reportedAt', label: 'REPORTED AT' }, { key: 'location', label: 'LOCATION' }, { key: 'seatAvailability', label: 'SEAT REPORT' }, { key: 'source', label: 'SOURCE' }, { key: 'status', label: 'MODERATION' }],
    fields: [{ name: 'status', label: 'Moderation status', type: 'select', options: ['Pending Review', 'Visible', 'Hidden', 'Expired'], required: true }, { name: 'notes', label: 'Moderator notes', type: 'textarea', wide: true }],
  },
  activity: {
    title: 'Activity Logs', description: 'A traceable record of administrative actions across modules.', dataKey: 'activities', filters: [], readOnly: true,
    columns: [{ key: 'user', label: 'USER' }, { key: 'action', label: 'ACTION', strong: true }, { key: 'category', label: 'MODULE' }, { key: 'target', label: 'DESCRIPTION' }, { key: 'time', label: 'TIMESTAMP' }],
  },
}
