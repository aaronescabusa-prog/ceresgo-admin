export const initialBuses = [
  { id: 'BUS-024', plate: 'BOH 4821', model: 'Higer KLQ6119', capacity: 48, type: 'Air-conditioned', registration: '2027-06-14', status: 'Available' },
  { id: 'BUS-031', plate: 'BOH 7750', model: 'Yutong ZK6122', capacity: 48, type: 'Air-conditioned', registration: '2027-09-02', status: 'Assigned' },
  { id: 'BUS-018', plate: 'BOH 2194', model: 'Hino RK8J', capacity: 44, type: 'Ordinary', registration: '2027-02-18', status: 'Available' },
  { id: 'BUS-042', plate: 'BOH 9012', model: 'Higer KLQ6119', capacity: 48, type: 'Air-conditioned', registration: '2028-05-30', status: 'Under Maintenance' },
  { id: 'BUS-011', plate: 'BOH 4408', model: 'Yutong ZK6122', capacity: 48, type: 'Air-conditioned', registration: '2026-12-09', status: 'Inactive' },
  { id: 'BUS-027', plate: 'BOH 6583', model: 'Hino RK8J', capacity: 44, type: 'Ordinary', registration: '2027-08-21', status: 'Available' },
  { id: 'BUS-036', plate: 'BOH 8105', model: 'Higer KLQ6119', capacity: 48, type: 'Air-conditioned', registration: '2028-01-11', status: 'Assigned' },
]

export const initialRoutes = [
  { id: 'RTE-001', name: 'Tagbilaran – Carmen', origin: 'Tagbilaran City', destination: 'Carmen', stops: ['Tagbilaran', 'Corella', 'Sikatuna', 'Carmen'], distance: '42 km', duration: '1 hr 25 min', status: 'Active' },
  { id: 'RTE-002', name: 'Tagbilaran – Tubigon', origin: 'Tagbilaran City', destination: 'Tubigon', stops: ['Tagbilaran', 'Maribojoc', 'Loon', 'Tubigon'], distance: '52 km', duration: '1 hr 40 min', status: 'Active' },
  { id: 'RTE-003', name: 'Tagbilaran – Jagna', origin: 'Tagbilaran City', destination: 'Jagna', stops: ['Tagbilaran', 'Albuquerque', 'Loay', 'Garcia Hernandez', 'Jagna'], distance: '63 km', duration: '2 hr 05 min', status: 'Active' },
  { id: 'RTE-004', name: 'Tagbilaran – Ubay', origin: 'Tagbilaran City', destination: 'Ubay', stops: ['Tagbilaran', 'Bilar', 'Carmen', 'Trinidad', 'Ubay'], distance: '108 km', duration: '3 hr 10 min', status: 'Review' },
  { id: 'RTE-005', name: 'Tagbilaran – Anda', origin: 'Tagbilaran City', destination: 'Anda', stops: ['Tagbilaran', 'Dimiao', 'Valencia', 'Anda'], distance: '98 km', duration: '2 hr 50 min', status: 'Inactive' },
]

export const initialEmployees = [
  { id: 'EMP-1048', name: 'Maria Dela Cruz', email: 'maria.delacruz@example.test', phone: '+63 917 555 0148', role: 'Inspector', registered: '2025-10-21', status: 'Active' },
  { id: 'EMP-1032', name: 'Ramon Santos', email: 'ramon.santos@example.test', phone: '+63 918 555 0132', role: 'Conductor', registered: '2025-08-03', status: 'Active' },
  { id: 'EMP-1017', name: 'Ana Garcia', email: 'ana.garcia@example.test', phone: '+63 919 555 0117', role: 'Inspector', registered: '2025-06-14', status: 'Active' },
  { id: 'EMP-0994', name: 'Paolo Mendoza', email: 'paolo.mendoza@example.test', phone: '+63 917 555 0994', role: 'Conductor', registered: '2025-03-08', status: 'On Leave' },
  { id: 'EMP-0971', name: 'Juan Reyes', email: 'juan.reyes@example.test', phone: '+63 918 555 0971', role: 'Administrator', registered: '2025-01-12', status: 'Active' },
]

export const initialTrips = [
  { id: 'TRP-26041', route: 'Tagbilaran – Carmen', bus: 'BUS-024', conductor: 'Ramon Santos', departure: '08:00 AM', arrival: '09:25 AM', date: '2026-11-20', status: 'Ongoing' },
  { id: 'TRP-26040', route: 'Tagbilaran – Tubigon', bus: 'BUS-031', conductor: 'Paolo Mendoza', departure: '07:30 AM', arrival: '09:10 AM', date: '2026-11-20', status: 'Ongoing' },
  { id: 'TRP-26039', route: 'Tagbilaran – Jagna', bus: 'BUS-018', conductor: 'Ramon Santos', departure: '10:00 AM', arrival: '12:05 PM', date: '2026-11-20', status: 'Scheduled' },
  { id: 'TRP-26038', route: 'Tagbilaran – Carmen', bus: 'BUS-036', conductor: 'Paolo Mendoza', departure: '06:00 AM', arrival: '07:25 AM', date: '2026-11-20', status: 'Completed' },
  { id: 'TRP-26037', route: 'Tagbilaran – Ubay', bus: 'BUS-027', conductor: 'Ramon Santos', departure: '05:30 AM', arrival: '08:40 AM', date: '2026-11-20', status: 'Cancelled' },
  { id: 'TRP-26036', route: 'Tagbilaran – Tubigon', bus: 'BUS-031', conductor: 'Paolo Mendoza', departure: '12:00 PM', arrival: '01:40 PM', date: '2026-11-20', status: 'Scheduled' },
]

export const initialFareRules = [
  { id: 'FAR-001', route: 'Tagbilaran – Carmen', from: 'Tagbilaran', to: 'Corella', regular: 36, student: 30, senior: 29, pwd: 29, effective: '2026-11-01', status: 'Demo' },
  { id: 'FAR-002', route: 'Tagbilaran – Carmen', from: 'Tagbilaran', to: 'Sikatuna', regular: 54, student: 43, senior: 43, pwd: 43, effective: '2026-11-01', status: 'Demo' },
  { id: 'FAR-003', route: 'Tagbilaran – Carmen', from: 'Tagbilaran', to: 'Carmen', regular: 82, student: 66, senior: 66, pwd: 66, effective: '2026-11-01', status: 'Demo' },
  { id: 'FAR-004', route: 'Tagbilaran – Carmen', from: 'Corella', to: 'Carmen', regular: 62, student: 50, senior: 50, pwd: 50, effective: '2026-11-01', status: 'Demo' },
  { id: 'FAR-005', route: 'Tagbilaran – Tubigon', from: 'Tagbilaran', to: 'Tubigon', regular: 74, student: 59, senior: 59, pwd: 59, effective: '2026-11-01', status: 'Demo' },
  { id: 'FAR-006', route: 'Tagbilaran – Tubigon', from: 'Maribojoc', to: 'Tubigon', regular: 55, student: 44, senior: 44, pwd: 44, effective: '2026-11-01', status: 'Demo' },
]

export const initialTickets = [
  { id: 'TKT-985104', trip: 'TRP-26038', bus: 'BUS-036', conductor: 'Paolo Mendoza', from: 'Tagbilaran', to: 'Corella', category: 'Regular', amount: 36, time: '07:14 AM', date: '2026-11-20' },
  { id: 'TKT-985103', trip: 'TRP-26038', bus: 'BUS-036', conductor: 'Paolo Mendoza', from: 'Tagbilaran', to: 'Carmen', category: 'Student', amount: 66, time: '07:08 AM', date: '2026-11-20' },
  { id: 'TKT-985102', trip: 'TRP-26040', bus: 'BUS-031', conductor: 'Paolo Mendoza', from: 'Maribojoc', to: 'Tubigon', category: 'Regular', amount: 55, time: '06:55 AM', date: '2026-11-19' },
  { id: 'TKT-985101', trip: 'TRP-26038', bus: 'BUS-036', conductor: 'Paolo Mendoza', from: 'Sikatuna', to: 'Carmen', category: 'Senior citizen', amount: 48, time: '06:51 AM', date: '2026-11-19' },
  { id: 'TKT-985100', trip: 'TRP-26040', bus: 'BUS-031', conductor: 'Paolo Mendoza', from: 'Tagbilaran', to: 'Loon', category: 'PWD', amount: 61, time: '06:43 AM', date: '2026-11-18' },
  { id: 'TKT-985099', trip: 'TRP-26038', bus: 'BUS-036', conductor: 'Paolo Mendoza', from: 'Corella', to: 'Sevilla', category: 'Regular', amount: 44, time: '06:39 AM', date: '2026-11-18' },
]

export const initialInspections = [
  { id: 'INSP-2026-081', inspector: 'Maria Dela Cruz', bus: 'BUS-024', trip: 'TRP-26041', conductor: 'Ramon Santos', date: 'Nov 20, 2026 · 9:42 AM', result: 'Passed', findings: 'No discrepancies recorded', status: 'Submitted' },
  { id: 'INSP-2026-080', inspector: 'Ana Garcia', bus: 'BUS-031', trip: 'TRP-26040', conductor: 'Paolo Mendoza', date: 'Nov 20, 2026 · 8:16 AM', result: 'Needs Review', findings: 'Fare record variance noted', status: 'Pending Review' },
  { id: 'INSP-2026-079', inspector: 'Maria Dela Cruz', bus: 'BUS-018', trip: 'TRP-26039', conductor: 'Ramon Santos', date: 'Nov 19, 2026 · 2:10 PM', result: 'Passed', findings: 'Documentation complete', status: 'Reviewed' },
]

export const initialActivities = [
  { id: 1, action: 'Fare matrix updated', user: 'Juan Reyes', category: 'Fare Management', target: 'Tagbilaran – Carmen · Regular', time: 'Today, 10:14 AM' },
  { id: 2, action: 'Inspection submitted', user: 'Maria Dela Cruz', category: 'Inspection', target: 'INSP-2026-081 · BUS-024', time: 'Today, 9:42 AM' },
  { id: 3, action: 'Trip scheduled', user: 'Juan Reyes', category: 'Trip Management', target: 'TRP-26041 · Tagbilaran – Carmen', time: 'Today, 8:30 AM' },
  { id: 4, action: 'Employee account created', user: 'Juan Reyes', category: 'Employee Management', target: 'EMP-1048 · Maria Dela Cruz', time: 'Yesterday, 4:18 PM' },
  { id: 5, action: 'Bus status changed', user: 'Juan Reyes', category: 'Bus Management', target: 'BUS-042 · Under Maintenance', time: 'Yesterday, 2:05 PM' },
]

export const initialNotifications = [
  { id: 1, title: 'Inspection requires review', detail: 'INSP-2026-080 · BUS-031 · Fare variance', category: 'Inspection', time: '12 min ago', read: false },
  { id: 2, title: 'Bus maintenance reminder', detail: 'BUS-042 is scheduled for service today.', category: 'Fleet', time: '1 hr ago', read: false },
  { id: 3, title: 'New trip scheduled', detail: 'TRP-26041 · Tagbilaran – Carmen · 8:00 AM', category: 'Trip', time: '2 hr ago', read: false },
  { id: 4, title: 'Fare rule awaiting approval', detail: 'Tagbilaran – Carmen · Student category', category: 'Fare', time: 'Yesterday', read: true },
  { id: 5, title: 'Employee account created', detail: 'Maria Dela Cruz · Inspector', category: 'Employee', time: 'Nov 18, 2026', read: true },
]

export const revenueSeries = [
  { month: 'Jan', revenue: 184000, prior: 162000 }, { month: 'Feb', revenue: 196000, prior: 171000 },
  { month: 'Mar', revenue: 213000, prior: 183000 }, { month: 'Apr', revenue: 205000, prior: 189000 },
  { month: 'May', revenue: 231000, prior: 198000 }, { month: 'Jun', revenue: 248000, prior: 207000 },
  { month: 'Jul', revenue: 226000, prior: 218000 }, { month: 'Aug', revenue: 264000, prior: 221000 },
  { month: 'Sep', revenue: 252000, prior: 233000 }, { month: 'Oct', revenue: 281000, prior: 241000 },
  { month: 'Nov', revenue: 296000, prior: 251000 }, { month: 'Dec', revenue: 318000, prior: 263000 },
]

export const ticketSeries = [
  { day: 'Mon', tickets: 428 }, { day: 'Tue', tickets: 395 }, { day: 'Wed', tickets: 462 },
  { day: 'Thu', tickets: 514 }, { day: 'Fri', tickets: 558 }, { day: 'Sat', tickets: 492 }, { day: 'Sun', tickets: 356 },
]

export const tripStats = [
  { name: 'Completed', value: 184, color: '#16a34a' }, { name: 'Ongoing', value: 12, color: '#2563eb' },
  { name: 'Scheduled', value: 28, color: '#f59e0b' }, { name: 'Cancelled', value: 6, color: '#dc2626' },
]
