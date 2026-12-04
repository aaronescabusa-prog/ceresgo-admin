import { Link, useParams } from 'react-router-dom'
import { ArrowLeft, MapPin } from 'lucide-react'
import PageHeader from '../components/ui/PageHeader'
import StatusBadge from '../components/ui/StatusBadge'
import { useAdminData } from '../services/AdminDataContext'

export default function RecordDetailPage() {
  const { recordId } = useParams()
  const { routes } = useAdminData()
  const record = routes.find((item) => item.id === recordId)
  const title = 'Route details'
  if (!record) return <div className="empty-detail"><h1>Record not found</h1><p>This item may have been removed from the demo workspace.</p><Link className="button button-secondary" to="/routes"><ArrowLeft size={15} /> Back to routes</Link></div>

  return <>
    <PageHeader title={title} description={`${record.id} · Demo workspace`} action={<Link to="/routes" className="button button-secondary"><ArrowLeft size={15} /> Back to routes</Link>} />
    <div className="demo-data-note"><span className="demo-note-dot" /><span><b>Demo data</b> · Route, schedule, and assignment details are illustrative.</span></div>
    <div className="detail-page-grid">
      <section className="panel detail-main-card"><div className="detail-card-heading"><div className="detail-leading-icon"><MapPin size={20} /><span>{record.id}</span></div></div>
        <h2>{record.name}</h2><p className="muted-copy">{record.origin} to {record.destination}</p>
        <><div className="detail-metrics"><div><span>Distance</span><b>{record.distance}</b></div><div><span>Estimated duration</span><b>{record.duration}</b></div><div><span>Route status</span><StatusBadge status={record.status} /></div></div><div className="stops-section"><h3>Stops in order <span>{record.stops.length} stops</span></h3><ol className="stop-list">{record.stops.map((stop, index) => <li key={`${stop}-${index}`}><span className={`stop-dot ${index === 0 || index === record.stops.length - 1 ? 'terminal' : ''}`}>{index + 1}</span><span><b>{stop}</b><small>{index === 0 ? 'Origin' : index === record.stops.length - 1 ? 'Destination' : 'Intermediate stop'}</small></span></li>)}</ol></div></>
      </section>
    </div>
  </>
}
