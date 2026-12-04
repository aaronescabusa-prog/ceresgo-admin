import { Link } from 'react-router-dom'
import { ArrowRight, BadgeDollarSign, BusFront, CalendarDays, Map, Users } from 'lucide-react'
import PageHeader from '../../components/ui/PageHeader'
import StatCard from '../../components/dashboard/StatCard'
import StatusBadge from '../../components/ui/StatusBadge'
import { useAdminData } from '../../services/AdminDataContext'

export default function DashboardPage() {
  const { buses, routes, schedules, users, fareRules, activities } = useAdminData()
  const activeSchedules = schedules.filter((schedule) => schedule.status === 'Active')

  return <>
    <PageHeader eyebrow="OVERVIEW" title="Dashboard" description="Manage CeresGo reference data and administrator activity." />
    <div className="demo-data-note"><span className="demo-note-dot" /><span><b>Demo workspace</b> · Sample records are illustrative. Validate routes, schedules, fares, and fleet details with authorized sources before use.</span></div>
    <div className="stats-grid">
      <StatCard label="Buses" value={buses.length} icon={BusFront} note="sample fleet records" tint="yellow" />
      <StatCard label="Routes" value={routes.length} icon={Map} note="sample route records" tint="blue" />
      <StatCard label="Active schedules" value={activeSchedules.length} icon={CalendarDays} note={`of ${schedules.length} sample schedules`} tint="green" />
      <StatCard label="User accounts" value={users.length} icon={Users} note={`${users.filter((user) => user.role === 'Administrator').length} administrator accounts`} tint="violet" />
      <StatCard label="Fare rules" value={fareRules.length} icon={BadgeDollarSign} note="sample fare records" tint="orange" />
    </div>

    <div className="dashboard-bottom-grid">
      <section className="panel chart-card"><div className="panel-title-row"><div><h2>Upcoming departures</h2><p>Departure times from the sample schedule list.</p></div><Link to="/schedules" className="table-link">View schedules <ArrowRight size={14} /></Link></div><div className="table-scroll"><table className="data-table compact-table"><thead><tr><th>ROUTE</th><th>DEPARTURE</th><th>OPERATING DAYS</th><th>STATUS</th></tr></thead><tbody>{activeSchedules.slice(0, 5).map((schedule) => <tr key={schedule.id}><td><b>{schedule.route}</b><small className="table-secondary-line">{schedule.id}</small></td><td>{schedule.departure}</td><td>{schedule.operatingDays}</td><td><StatusBadge status={schedule.status} /></td></tr>)}</tbody></table></div><div className="dashboard-table-footer"><Link to="/schedules">Open schedule management <ArrowRight size={13} /></Link></div></section>
      <section className="panel chart-card"><div className="panel-title-row"><div><h2>Recent activity</h2><p>Latest sample administrator actions.</p></div><Link to="/activity-logs" className="table-link">View logs <ArrowRight size={14} /></Link></div><div className="activity-feed">{activities.slice(0, 5).map((item) => <div className="feed-row" key={item.id}><span className="feed-avatar">{item.user.split(' ').map((part) => part[0]).slice(0, 2).join('')}</span><div><b>{item.action}</b><small>{item.user} · {item.target}</small></div><time>{item.time}</time></div>)}</div></section>
    </div>
    <div className="page-footnote">CeresGo Administrator Console <span>·</span> Demo data for interface preview</div>
  </>
}
