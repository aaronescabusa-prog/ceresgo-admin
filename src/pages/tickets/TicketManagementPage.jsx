import { useMemo, useState } from 'react'
import { BadgeCheck, Coins, Ticket, TrendingUp } from 'lucide-react'
import DataTable from '../../components/tables/DataTable'
import Modal from '../../components/ui/Modal'
import PageHeader from '../../components/ui/PageHeader'
import StatCard from '../../components/dashboard/StatCard'
import { useAdminData } from '../../services/AdminDataContext'

function dateWithinRange(date, filter) {
  if (filter === 'All dates') return true
  const ticketDate = new Date(`${date}T00:00:00`)
  const today = new Date('2026-11-20T00:00:00')
  const days = filter === 'Today' ? 0 : filter === 'Last 7 days' ? 7 : 30
  const elapsed = today.getTime() - ticketDate.getTime()
  return elapsed >= 0 && elapsed <= days * 86400000
}

export default function TicketManagementPage() {
  const { tickets, trips } = useAdminData()
  const [dateFilter, setDateFilter] = useState('Last 7 days')
  const [routeFilter, setRouteFilter] = useState('All routes')
  const [conductorFilter, setConductorFilter] = useState('All conductors')
  const [selected, setSelected] = useState(null)
  const routes = [...new Set(trips.map((trip) => trip.route))]
  const conductors = [...new Set(tickets.map((ticket) => ticket.conductor))]
  const rows = useMemo(() => tickets.map((ticket) => ({ ...ticket, route: trips.find((trip) => trip.id === ticket.trip)?.route ?? 'Route unavailable' })).filter((ticket) => dateWithinRange(ticket.date, dateFilter) && (routeFilter === 'All routes' || ticket.route === routeFilter) && (conductorFilter === 'All conductors' || ticket.conductor === conductorFilter)), [tickets, trips, dateFilter, routeFilter, conductorFilter])
  const revenue = rows.reduce((total, ticket) => total + Number(ticket.amount), 0)
  const columns = [
    { key: 'id', label: 'TICKET NUMBER', strong: true }, { key: 'trip', label: 'TRIP ID' }, { key: 'route', label: 'ROUTE' },
    { key: 'bus', label: 'BUS' }, { key: 'conductor', label: 'CONDUCTOR' }, { key: 'from', label: 'BOARDING' },
    { key: 'to', label: 'DESTINATION' }, { key: 'category', label: 'CATEGORY' },
    { key: 'amount', label: 'FARE', render: (value) => `₱ ${Number(value).toFixed(2)}` }, { key: 'time', label: 'TIME' },
  ]

  return <>
    <PageHeader title="Ticket Management" description="Review ticket transactions, route activity, and collection summaries." action={<button className="button button-secondary" onClick={() => window.print()}>Print report</button>} />
    <div className="demo-data-note"><span className="demo-note-dot" /><span><b>Demo transactions</b> · Ticket, conductor, and fare values are illustrative and do not represent live collections.</span></div>
    <div className="ticket-summary-grid"><StatCard label="Transactions" value={rows.length} icon={Ticket} note="in selected period" tint="yellow" /><StatCard label="Gross collections" value={`₱ ${revenue.toLocaleString('en-PH', { minimumFractionDigits: 2 })}`} icon={Coins} note="demo transactions" tint="green" /><StatCard label="Average ticket" value={`₱ ${rows.length ? (revenue / rows.length).toFixed(2) : '0.00'}`} icon={TrendingUp} note="per transaction" tint="blue" /><StatCard label="Categories" value={new Set(rows.map((row) => row.category)).size} icon={BadgeCheck} note="represented in sample" tint="violet" /></div>
    <section className="panel ticket-filter-panel"><div className="filter-strip"><span>Filter transactions</span><label className="select-field"><select value={dateFilter} onChange={(event) => setDateFilter(event.target.value)}><option>All dates</option><option>Today</option><option>Last 7 days</option><option>Last 30 days</option></select></label><label className="select-field"><select value={routeFilter} onChange={(event) => setRouteFilter(event.target.value)}><option>All routes</option>{routes.map((route) => <option key={route}>{route}</option>)}</select></label><label className="select-field"><select value={conductorFilter} onChange={(event) => setConductorFilter(event.target.value)}><option>All conductors</option>{conductors.map((conductor) => <option key={conductor}>{conductor}</option>)}</select></label></div>
      <DataTable title="Ticket transactions" description="Review each sample ticket and fare record." rows={rows} columns={columns} onView={setSelected} emptyMessage="No transactions match the current filters." />
    </section>
    {selected && <Modal title="Ticket transaction" description={`${selected.id} · Demo record`} onClose={() => setSelected(null)}><div className="detail-grid ticket-detail-grid">{[['Ticket number', selected.id], ['Trip', selected.trip], ['Route', trips.find((trip) => trip.id === selected.trip)?.route], ['Bus', selected.bus], ['Conductor', selected.conductor], ['Boarding point', selected.from], ['Destination', selected.to], ['Passenger category', selected.category], ['Fare amount', `₱ ${Number(selected.amount).toFixed(2)}`], ['Transaction time', `${selected.date} · ${selected.time}`]].map(([label, value]) => <div key={label}><span>{label}</span><b>{value}</b></div>)}</div><div className="ticket-history"><h3>Transaction history</h3><div><i />Ticket issued by {selected.conductor}<small>{selected.date} · {selected.time}</small></div><div><i />Fare recorded in demo transaction log<small>Sample data only</small></div></div><div className="modal-actions"><button className="button button-secondary" onClick={() => setSelected(null)}>Close details</button></div></Modal>}
  </>
}
