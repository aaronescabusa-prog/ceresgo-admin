export const initialBuses = [
  { id: 'BUS-024', plate: 'BOH 4821', model: 'Higer KLQ6119', capacity: 48, type: 'Air-conditioned', registration: '2027-06-14', status: 'Available' },
  { id: 'BUS-031', plate: 'BOH 7750', model: 'Yutong ZK6122', capacity: 48, type: 'Air-conditioned', registration: '2027-09-02', status: 'Assigned' },
  { id: 'BUS-018', plate: 'BOH 2194', model: 'Hino RK8J', capacity: 44, type: 'Non-air-conditioned', registration: '2027-02-18', status: 'Available' },
  { id: 'BUS-042', plate: 'BOH 9012', model: 'Higer KLQ6119', capacity: 48, type: 'Air-conditioned', registration: '2028-05-30', status: 'Under Maintenance' },
  { id: 'BUS-011', plate: 'BOH 4408', model: 'Yutong ZK6122', capacity: 48, type: 'Air-conditioned', registration: '2026-12-09', status: 'Inactive' },
  { id: 'BUS-027', plate: 'BOH 6583', model: 'Hino RK8J', capacity: 44, type: 'Non-air-conditioned', registration: '2027-08-21', status: 'Available' },
  { id: 'BUS-036', plate: 'BOH 8105', model: 'Higer KLQ6119', capacity: 48, type: 'Air-conditioned', registration: '2028-01-11', status: 'Assigned' },
]

export const initialRoutes = [
  { id: 'RTE-001', name: 'Tagbilaran – Carmen', origin: 'Tagbilaran City', destination: 'Carmen', stops: ['Tagbilaran', 'Corella', 'Sikatuna', 'Carmen'], distance: '42 km', duration: '1 hr 25 min', status: 'Active' },
  { id: 'RTE-002', name: 'Tagbilaran – Tubigon', origin: 'Tagbilaran City', destination: 'Tubigon', stops: ['Tagbilaran', 'Maribojoc', 'Loon', 'Tubigon'], distance: '52 km', duration: '1 hr 40 min', status: 'Active' },
  { id: 'RTE-003', name: 'Tagbilaran – Jagna', origin: 'Tagbilaran City', destination: 'Jagna', stops: ['Tagbilaran', 'Albuquerque', 'Loay', 'Garcia Hernandez', 'Jagna'], distance: '63 km', duration: '2 hr 05 min', status: 'Active' },
  { id: 'RTE-004', name: 'Tagbilaran – Ubay', origin: 'Tagbilaran City', destination: 'Ubay', stops: ['Tagbilaran', 'Bilar', 'Carmen', 'Trinidad', 'Ubay'], distance: '108 km', duration: '3 hr 10 min', status: 'Review' },
  { id: 'RTE-005', name: 'Tagbilaran – Anda', origin: 'Tagbilaran City', destination: 'Anda', stops: ['Tagbilaran', 'Dimiao', 'Valencia', 'Anda'], distance: '98 km', duration: '2 hr 50 min', status: 'Inactive' },
]

export const initialUsers = [
  { id: 'USR-1048', name: 'Maria Dela Cruz', email: 'maria.delacruz@example.test', role: 'User', registered: '2025-10-21', status: 'Active' },
  { id: 'USR-1032', name: 'Ramon Santos', email: 'ramon.santos@example.test', role: 'User', registered: '2025-08-03', status: 'Active' },
  { id: 'USR-1017', name: 'Ana Garcia', email: 'ana.garcia@example.test', role: 'User', registered: '2025-06-14', status: 'Active' },
  { id: 'USR-0994', name: 'Paolo Mendoza', email: 'paolo.mendoza@example.test', role: 'User', registered: '2025-03-08', status: 'Suspended' },
  { id: 'USR-0971', name: 'Juan Reyes', email: 'juan.reyes@example.test', role: 'Administrator', registered: '2025-01-12', status: 'Active' },
]

export const initialAnnouncements = [
  { id: 'ANN-001', title: 'Demo service notice', content: 'Sample announcement text. Confirm all service information with an authorized source before publishing.', targetRole: 'All users', status: 'Draft', publishedAt: '' },
]

export const initialCommunityReports = [
  { id: 'RPT-001', type: 'Bus sighting', bus: 'BUS-024', reportedAt: '2026-11-20 09:42', location: 'Tagbilaran terminal', seatAvailability: 'Not reported', source: 'Community report', status: 'Pending Review', notes: 'Sample report; not official GPS data.' },
  { id: 'RPT-002', type: 'Seat availability', bus: 'BUS-031', reportedAt: '2026-11-20 08:16', location: 'Tubigon', seatAvailability: 'Seats available', source: 'Community report', status: 'Visible', notes: 'Sample report; may be stale.' },
]

export const initialSchedules = [
  { id: 'SCH-001', route: 'Tagbilaran – Carmen', departure: '08:00', operatingDays: 'Daily', status: 'Active' },
  { id: 'SCH-002', route: 'Tagbilaran – Tubigon', departure: '07:30', operatingDays: 'Daily', status: 'Active' },
  { id: 'SCH-003', route: 'Tagbilaran – Jagna', departure: '10:00', operatingDays: 'Mon, Wed, Fri', status: 'Active' },
  { id: 'SCH-004', route: 'Tagbilaran – Ubay', departure: '05:30', operatingDays: 'Tue, Thu, Sat', status: 'Inactive' },
  { id: 'SCH-005', route: 'Tagbilaran – Tubigon', departure: '12:00', operatingDays: 'Daily', status: 'Active' },
]

export const initialFareRules = [
  { id: 'FAR-001', route: 'Tagbilaran – Carmen', from: 'Tagbilaran', to: 'Corella', regular: 36, student: 30, senior: 29, pwd: 29, effective: '2026-11-01', status: 'Demo' },
  { id: 'FAR-002', route: 'Tagbilaran – Carmen', from: 'Tagbilaran', to: 'Sikatuna', regular: 54, student: 43, senior: 43, pwd: 43, effective: '2026-11-01', status: 'Demo' },
  { id: 'FAR-003', route: 'Tagbilaran – Carmen', from: 'Tagbilaran', to: 'Carmen', regular: 82, student: 66, senior: 66, pwd: 66, effective: '2026-11-01', status: 'Demo' },
  { id: 'FAR-004', route: 'Tagbilaran – Carmen', from: 'Corella', to: 'Carmen', regular: 62, student: 50, senior: 50, pwd: 50, effective: '2026-11-01', status: 'Demo' },
  { id: 'FAR-005', route: 'Tagbilaran – Tubigon', from: 'Tagbilaran', to: 'Tubigon', regular: 74, student: 59, senior: 59, pwd: 59, effective: '2026-11-01', status: 'Demo' },
  { id: 'FAR-006', route: 'Tagbilaran – Tubigon', from: 'Maribojoc', to: 'Tubigon', regular: 55, student: 44, senior: 44, pwd: 44, effective: '2026-11-01', status: 'Demo' },
]

export const initialActivities = [
  { id: 1, action: 'Fare matrix updated', user: 'Juan Reyes', category: 'Fare Management', target: 'Tagbilaran – Carmen · Regular', time: 'Today, 10:14 AM' },
  { id: 3, action: 'Schedule updated', user: 'Juan Reyes', category: 'Schedule Management', target: 'SCH-001 · Tagbilaran – Carmen', time: 'Today, 8:30 AM' },
  { id: 4, action: 'User account created', user: 'Juan Reyes', category: 'User Accounts', target: 'USR-1048 · Maria Dela Cruz', time: 'Yesterday, 4:18 PM' },
  { id: 5, action: 'Bus status changed', user: 'Juan Reyes', category: 'Bus Management', target: 'BUS-042 · Under Maintenance', time: 'Yesterday, 2:05 PM' },
]

export const initialNotifications = [
  { id: 2, title: 'Bus maintenance reminder', detail: 'BUS-042 is scheduled for service today.', category: 'Fleet', time: '1 hr ago', read: false },
  { id: 3, title: 'Schedule updated', detail: 'SCH-001 · Tagbilaran – Carmen · 8:00 AM', category: 'Schedule', time: '2 hr ago', read: false },
  { id: 4, title: 'Fare rule awaiting approval', detail: 'Tagbilaran – Carmen · Student category', category: 'Fare', time: 'Yesterday', read: true },
  { id: 5, title: 'User account created', detail: 'Maria Dela Cruz · User', category: 'User', time: 'Nov 18, 2026', read: true },
]

