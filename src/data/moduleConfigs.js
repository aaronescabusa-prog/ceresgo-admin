const routeOptions = ['Tagbilaran – Carmen', 'Tagbilaran – Tubigon', 'Tagbilaran – Jagna', 'Tagbilaran – Ubay', 'Tagbilaran – Anda']
const busOptions = ['BUS-024', 'BUS-031', 'BUS-018', 'BUS-042', 'BUS-027', 'BUS-036']
const employeeOptions = ['Ramon Santos', 'Paolo Mendoza']
const formatDate = (value) => value ? new Intl.DateTimeFormat('en-PH', { month: 'short', day: '2-digit', year: 'numeric', timeZone: 'UTC' }).format(new Date(`${value}T00:00:00`)) : '—'

export const moduleConfigs = {
  buses: {
    title: 'Bus Management', description: 'Manage fleet records, registration, and operational availability.', addLabel: 'Add bus', idPrefix: 'BUS', dataKey: 'buses', filters: ['Available', 'Assigned', 'Under Maintenance', 'Inactive'], facets: [{ key: 'type', label: 'Bus type', options: ['Air-conditioned', 'Ordinary'] }],
    columns: [{ key: 'id', label: 'BUS ID', strong: true }, { key: 'plate', label: 'PLATE NUMBER' }, { key: 'model', label: 'MODEL' }, { key: 'capacity', label: 'CAPACITY', render: (value) => `${value} seats` }, { key: 'type', label: 'BUS TYPE' }, { key: 'registration', label: 'REGISTRATION EXPIRY', render: formatDate }, { key: 'status', label: 'STATUS' }],
    fields: [{ name: 'plate', label: 'Plate number', required: true }, { name: 'model', label: 'Bus model', required: true }, { name: 'capacity', label: 'Passenger capacity', type: 'number', required: true, min: 1 }, { name: 'type', label: 'Bus type', type: 'select', required: true, options: ['Air-conditioned', 'Ordinary'] }, { name: 'registration', label: 'Registration expiry', type: 'date', required: true }, { name: 'status', label: 'Operational status', type: 'select', required: true, options: ['Available', 'Assigned', 'Under Maintenance', 'Inactive'] }],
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
  employees: {
    title: 'Employee Management', description: 'Manage staff profiles and account access by assigned role.', addLabel: 'Add employee', idPrefix: 'EMP', dataKey: 'employees', filters: ['Active', 'On Leave', 'Inactive'], facets: [{ key: 'role', label: 'Role', options: ['Administrator', 'Conductor', 'Inspector'] }],
    columns: [{ key: 'id', label: 'EMPLOYEE ID', strong: true }, { key: 'name', label: 'EMPLOYEE' }, { key: 'email', label: 'EMAIL' }, { key: 'phone', label: 'CONTACT' }, { key: 'role', label: 'ROLE' }, { key: 'registered', label: 'REGISTERED', render: formatDate }, { key: 'status', label: 'STATUS' }],
    fields: [{ name: 'name', label: 'Full name', required: true }, { name: 'email', label: 'Email address', type: 'email', required: true }, { name: 'phone', label: 'Contact number', required: true }, { name: 'role', label: 'Assigned role', type: 'select', required: true, options: ['Administrator', 'Conductor', 'Inspector'] }, { name: 'registered', label: 'Date registered', type: 'date', required: true }, { name: 'status', label: 'Employment status', type: 'select', required: true, options: ['Active', 'On Leave', 'Inactive'] }],
  },
  trips: {
    title: 'Trip Management', description: 'Schedule service, assign fleet and conductors, and review trip history.', addLabel: 'Schedule trip', idPrefix: 'TRP', dataKey: 'trips', filters: ['Scheduled', 'Ongoing', 'Completed', 'Cancelled'], facets: [{ key: 'route', label: 'Route', options: routeOptions }],
    columns: [{ key: 'id', label: 'TRIP ID', strong: true }, { key: 'route', label: 'ROUTE' }, { key: 'bus', label: 'BUS' }, { key: 'conductor', label: 'CONDUCTOR' }, { key: 'date', label: 'SERVICE DATE', render: formatDate }, { key: 'departure', label: 'DEPARTURE' }, { key: 'arrival', label: 'ARRIVAL' }, { key: 'status', label: 'STATUS' }],
    fields: [{ name: 'route', label: 'Route', type: 'select', options: routeOptions, required: true }, { name: 'bus', label: 'Assigned bus', type: 'select', options: busOptions, required: true }, { name: 'conductor', label: 'Assigned conductor', type: 'select', options: employeeOptions, required: true }, { name: 'date', label: 'Service date', type: 'date', required: true }, { name: 'departure', label: 'Departure time', placeholder: '08:00 AM', required: true }, { name: 'arrival', label: 'Estimated arrival', placeholder: '09:25 AM', required: true }, { name: 'status', label: 'Trip status', type: 'select', options: ['Scheduled', 'Ongoing', 'Completed', 'Cancelled'], required: true }],
  },
  tickets: {
    title: 'Ticket Management', description: 'Review ticket transactions and fare collection summaries.', dataKey: 'tickets', filters: [], readOnly: true,
    columns: [{ key: 'id', label: 'TICKET NUMBER', strong: true }, { key: 'trip', label: 'TRIP ID' }, { key: 'bus', label: 'BUS' }, { key: 'conductor', label: 'CONDUCTOR' }, { key: 'from', label: 'BOARDING' }, { key: 'to', label: 'DESTINATION' }, { key: 'category', label: 'CATEGORY' }, { key: 'amount', label: 'FARE', render: (value) => `₱ ${Number(value).toFixed(2)}` }, { key: 'time', label: 'TIME' }],
  },
  inspections: {
    title: 'Inspection Management', description: 'Monitor inspection records, findings, and review status.', dataKey: 'inspections', filters: ['Submitted', 'Pending Review', 'Reviewed'], readOnly: true,
    columns: [{ key: 'id', label: 'INSPECTION ID', strong: true }, { key: 'inspector', label: 'INSPECTOR' }, { key: 'bus', label: 'BUS' }, { key: 'trip', label: 'TRIP' }, { key: 'conductor', label: 'CONDUCTOR' }, { key: 'result', label: 'RESULT' }, { key: 'status', label: 'REVIEW STATUS' }],
  },
  activity: {
    title: 'Activity Logs', description: 'A traceable record of administrative actions across modules.', dataKey: 'activities', filters: [], readOnly: true,
    columns: [{ key: 'user', label: 'USER' }, { key: 'action', label: 'ACTION', strong: true }, { key: 'category', label: 'MODULE' }, { key: 'target', label: 'DESCRIPTION' }, { key: 'time', label: 'TIMESTAMP' }],
  },
}
