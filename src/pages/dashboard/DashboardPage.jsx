import { useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { Area, AreaChart, Bar, BarChart, CartesianGrid, Cell, Pie, PieChart, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts'
import { ArrowRight, BusFront, CalendarClock, ClipboardCheck, Coins, Ticket, Users } from 'lucide-react'
import PageHeader from '../../components/ui/PageHeader'
import StatCard from '../../components/dashboard/StatCard'
import StatusBadge from '../../components/ui/StatusBadge'
import { revenueSeries, ticketSeries, tripStats } from '../../data/mockData'
import { useAdminData } from '../../services/AdminDataContext'

const money = (value) => `₱${Number(value).toLocaleString('en-PH')}`

function ChartCard({ title, subtitle, action, children, className = '' }) {
  return <section className={`panel chart-card ${className}`}><div className="panel-title-row"><div><h2>{title}</h2><p>{subtitle}</p></div>{action}</div>{children}</section>
}

export default function DashboardPage() {
  const { buses, employees, trips, tickets, inspections, activities } = useAdminData()
  const [revenueRange, setRevenueRange] = useState('This year')
  const [ticketRange, setTicketRange] = useState('This week')
  const [tripFilter, setTripFilter] = useState('All trips')
  const revenueData = revenueRange === 'Last 30 days' ? revenueSeries.slice(-2, -1) : revenueRange === 'Last 90 days' ? revenueSeries.slice(-4, -1) : revenueSeries.slice(0, -1)
  const ticketData = ticketRange === 'This month' ? [
    { day: 'Wk 1', tickets: 2870 }, { day: 'Wk 2', tickets: 3140 }, { day: 'Wk 3', tickets: 2980 }, { day: 'Wk 4', tickets: 3360 },
  ] : ticketSeries
  const fleet = useMemo(() => [
    { name: 'Available', value: buses.filter((bus) => bus.status === 'Available').length, color: '#16a34a' },
    { name: 'Assigned', value: buses.filter((bus) => bus.status === 'Assigned').length, color: '#e7bf00' },
    { name: 'Maintenance', value: buses.filter((bus) => bus.status === 'Under Maintenance').length, color: '#f59e0b' },
    { name: 'Inactive', value: buses.filter((bus) => bus.status === 'Inactive').length, color: '#cbd5e1' },
  ], [buses])
  const upcoming = trips.filter((trip) => trip.status === 'Scheduled' || trip.status === 'Ongoing').filter((trip) => tripFilter === 'All trips' || trip.status === tripFilter).slice(0, 5)
  const issued = tickets.length.toLocaleString('en-PH')
  const activeTripStats = tripFilter === 'Today' ? [
    { name: 'Completed', value: 8, color: '#16a34a' }, { name: 'Ongoing', value: 2, color: '#2563eb' },
    { name: 'Scheduled', value: 5, color: '#f59e0b' }, { name: 'Cancelled', value: 1, color: '#dc2626' },
  ] : tripFilter === 'Last 7 days' ? [
    { name: 'Completed', value: 41, color: '#16a34a' }, { name: 'Ongoing', value: 8, color: '#2563eb' },
    { name: 'Scheduled', value: 16, color: '#f59e0b' }, { name: 'Cancelled', value: 3, color: '#dc2626' },
  ] : tripStats
  const revenue = tickets.reduce((sum, ticket) => sum + Number(ticket.amount), 0)

  return <>
    <PageHeader eyebrow="OVERVIEW" title="Dashboard" description="Good morning, Juan. Here’s your operations snapshot." action={<div className="date-chip"><CalendarClock size={15} />Friday, November 20, 2026</div>} />
    <div className="demo-data-note"><span className="demo-note-dot" /><span><b>Demo workspace</b> · All trips, fares, revenue, and fleet records shown here are illustrative sample data.</span></div>
    <div className="stats-grid">
      <StatCard label="Total buses" value={buses.length} icon={BusFront} change="+2.4%" note="vs. last month" tint="yellow" />
      <StatCard label="Active trips" value={trips.filter((trip) => trip.status === 'Ongoing').length} icon={CalendarClock} change="+8.1%" note="vs. yesterday" tint="blue" />
      <StatCard label="Total employees" value={employees.length} icon={Users} change="+1 this month" note="staff accounts" tint="violet" />
      <StatCard label="Tickets issued" value={issued} icon={Ticket} change="+12.6%" note="vs. last week" tint="green" />
      <StatCard label="Ticket revenue" value={money(revenue)} icon={Coins} change="+6.2%" note="today · demo" tint="orange" />
      <StatCard label="Pending inspections" value={inspections.filter((item) => item.status === 'Pending Review' || item.status === 'Submitted').length} icon={ClipboardCheck} change="2 need review" note="inspection records" tint="red" />
    </div>

    <div className="dashboard-chart-grid">
      <ChartCard className="chart-revenue" title="Revenue overview" subtitle="Monthly ticket revenue · demo values" action={<select className="chart-select" value={revenueRange} onChange={(event) => setRevenueRange(event.target.value)}><option>This year</option><option>Last 90 days</option><option>Last 30 days</option></select>}>
        <div className="chart-highlight"><b>₱2.60M</b><span className="metric-change up">↗ 8.4%</span><small>total revenue this year</small></div>
        <div className="chart-area"><ResponsiveContainer width="100%" height="100%"><AreaChart data={revenueData} margin={{ top: 8, right: 9, left: -16, bottom: 0 }}><defs><linearGradient id="revenueFill" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stopColor="#f3cf12" stopOpacity={0.26} /><stop offset="96%" stopColor="#f3cf12" stopOpacity={0.01} /></linearGradient></defs><CartesianGrid vertical={false} stroke="#edf0f4" strokeDasharray="3 5" /><XAxis dataKey="month" tickLine={false} axisLine={false} tick={{ fill: '#94a3b8', fontSize: 11 }} /><YAxis tickFormatter={(value) => `${Math.round(value / 1000)}k`} tickLine={false} axisLine={false} tick={{ fill: '#94a3b8', fontSize: 10 }} /><Tooltip formatter={(value) => [money(value), 'Revenue']} contentStyle={{ border: '1px solid #e2e8f0', borderRadius: 8, boxShadow: '0 8px 25px #17203312', fontSize: 12 }} /><Area type="monotone" dataKey="revenue" stroke="#c9a900" strokeWidth={2.5} fill="url(#revenueFill)" activeDot={{ r: 5, strokeWidth: 0 }} /></AreaChart></ResponsiveContainer></div>
      </ChartCard>
      <ChartCard title="Trip statistics" subtitle="Trip status distribution" action={<select className="chart-select" value={tripFilter} onChange={(event) => setTripFilter(event.target.value)}><option>All trips</option><option>Today</option><option>Last 7 days</option></select>}>
        <div className="donut-chart-wrap"><ResponsiveContainer width="100%" height={176}><PieChart><Pie data={activeTripStats} dataKey="value" nameKey="name" innerRadius={53} outerRadius={72} paddingAngle={3} stroke="none">{activeTripStats.map((entry) => <Cell key={entry.name} fill={entry.color} />)}</Pie><Tooltip contentStyle={{ border: '1px solid #e2e8f0', borderRadius: 8, fontSize: 12 }} /></PieChart></ResponsiveContainer><div className="donut-center"><b>{activeTripStats.reduce((sum, item) => sum + item.value, 0)}</b><small>{tripFilter.toLowerCase()}</small></div></div>
        <div className="legend-grid">{activeTripStats.map((stat) => <div key={stat.name}><i style={{ background: stat.color }} /><span>{stat.name}</span><b>{stat.value}</b></div>)}</div>
      </ChartCard>
      <ChartCard title="Ticket transactions" subtitle="Tickets issued by day · demo values" action={<select className="chart-select" value={ticketRange} onChange={(event) => setTicketRange(event.target.value)}><option>This week</option><option>This month</option></select>}>
        <div className="chart-area chart-area-short"><ResponsiveContainer width="100%" height="100%"><BarChart data={ticketData} margin={{ top: 10, right: 6, left: -18, bottom: 0 }}><CartesianGrid vertical={false} stroke="#edf0f4" strokeDasharray="3 5" /><XAxis dataKey="day" tickLine={false} axisLine={false} tick={{ fill: '#94a3b8', fontSize: 11 }} /><YAxis tickLine={false} axisLine={false} tick={{ fill: '#94a3b8', fontSize: 10 }} /><Tooltip contentStyle={{ border: '1px solid #e2e8f0', borderRadius: 8, fontSize: 12 }} /><Bar dataKey="tickets" name="Tickets" fill="#f3cf12" radius={[4, 4, 0, 0]} maxBarSize={28} /></BarChart></ResponsiveContainer></div>
      </ChartCard>
      <ChartCard title="Fleet status" subtitle="Operational state across the fleet">
        <div className="fleet-chart-body"><div className="fleet-donut"><ResponsiveContainer width="100%" height="100%"><PieChart><Pie data={fleet} dataKey="value" innerRadius={48} outerRadius={64} paddingAngle={3} stroke="none">{fleet.map((entry) => <Cell key={entry.name} fill={entry.color} />)}</Pie></PieChart></ResponsiveContainer><div className="fleet-donut-center"><b>{buses.length}</b><small>buses</small></div></div><div className="fleet-legend">{fleet.map((stat) => <div key={stat.name}><i style={{ background: stat.color }} /><span>{stat.name}</span><b>{stat.value}</b></div>)}</div></div>
      </ChartCard>
    </div>

    <div className="dashboard-bottom-grid">
      <section className="panel chart-card"><div className="panel-title-row"><div><h2>Upcoming trips</h2><p>Scheduled and ongoing services today.</p></div><Link to="/trips" className="table-link">View all <ArrowRight size={14} /></Link></div><div className="table-scroll"><table className="data-table compact-table"><thead><tr><th>TRIP / ROUTE</th><th>BUS</th><th>CONDUCTOR</th><th>DEPARTURE</th><th>STATUS</th></tr></thead><tbody>{upcoming.map((trip) => <tr key={trip.id}><td><Link className="table-primary-link" to={`/trips/${trip.id}`}>{trip.id}</Link><small className="table-secondary-line">{trip.route}</small></td><td>{trip.bus}</td><td>{trip.conductor}</td><td>{trip.departure}</td><td><StatusBadge status={trip.status} /></td></tr>)}</tbody></table></div><div className="dashboard-table-footer"><Link to="/trips">Open trip management <ArrowRight size={13} /></Link></div></section>
      <section className="panel chart-card"><div className="panel-title-row"><div><h2>Recent activity</h2><p>Latest administrative changes.</p></div><Link to="/activity-logs" className="table-link">View logs <ArrowRight size={14} /></Link></div><div className="activity-feed">{activities.slice(0, 5).map((item) => <div className="feed-row" key={item.id}><span className="feed-avatar">{item.user.split(' ').map((part) => part[0]).slice(0, 2).join('')}</span><div><b>{item.action}</b><small>{item.user} · {item.target}</small></div><time>{item.time}</time></div>)}</div></section>
    </div>
    <div className="page-footnote">CeresGo Administrator Console <span>·</span> Demo data for interface preview</div>
  </>
}
