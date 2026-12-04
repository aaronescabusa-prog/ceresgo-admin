import { Check, Clock3, CircleAlert, X, Minus } from 'lucide-react'

const toneMap = {
  Active: 'success', Available: 'success', Completed: 'success', Passed: 'success', Reviewed: 'success', Published: 'success',
  Assigned: 'info', Ongoing: 'info', 'On Trip': 'info',
  Scheduled: 'warning', Review: 'warning', 'Needs Review': 'warning', 'Pending Review': 'warning', Submitted: 'warning', 'On Leave': 'warning',
  Cancelled: 'danger', Inactive: 'neutral', 'Under Maintenance': 'danger', Draft: 'neutral',
}
const iconMap = { success: Check, info: Clock3, warning: CircleAlert, danger: X, neutral: Minus }

export default function StatusBadge({ status }) {
  const tone = toneMap[status] ?? 'neutral'
  const Icon = iconMap[tone]
  return <span className={`status-badge status-${tone}`}><Icon size={12} strokeWidth={2.3} />{status}</span>
}
