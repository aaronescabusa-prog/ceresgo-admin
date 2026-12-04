import { ArrowDownRight, ArrowUpRight } from 'lucide-react'

export default function StatCard({ label, value, icon: Icon, change, note, tint = 'yellow' }) {
  const isPositive = !String(change ?? '').startsWith('-')
  return <article className="stat-card">
    <div className={`stat-card-icon tint-${tint}`}><Icon size={19} strokeWidth={1.8} /></div>
    <div className="stat-card-label">{label}</div>
    <div className="stat-card-value">{value}</div>
    <div className="stat-card-foot">{change && <span className={`metric-change ${isPositive ? 'up' : 'down'}`}>{isPositive ? <ArrowUpRight size={13} /> : <ArrowDownRight size={13} />}{change}</span>}<span>{note}</span></div>
  </article>
}
