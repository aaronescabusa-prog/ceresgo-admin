import { Link, useParams } from 'react-router-dom'
import { ArrowLeft, BusFront, CalendarDays, MapPin, UserRound } from 'lucide-react'
import PageHeader from '../components/ui/PageHeader'
import StatusBadge from '../components/ui/StatusBadge'
import { useAdminData } from '../services/AdminDataContext'

export default function RecordDetailPage({ type }) {
  const { recordId } = useParams()
  const { routes, trips, buses, employees } = useAdminData()
  const record = type === 'route' ? routes.find((item) => item.id === recordId) : trips.find((item) => item.id === recordId)
  const title = type === 'route' ? 'Route details' : 'Trip details'
  if (!record) return <div className="empty-detail"><h1>Record not found</h1><p>This item may have been removed from the demo workspace.</p><Link className="button button-secondary" to={type === 'route' ? '/routes' : '/trips'}><ArrowLeft size={15} /> Back to {type === 'route' ? 'routes' : 'trips'}</Link></div>
  const bus = type === 'trip' ? buses.find((item) => item.id === record.bus) : null
  const conductor = type === 'trip' ? employees.find((item) => item.name === record.conductor) : null

  return <>
    <PageHeader title={title} description={`${record.id} · Demo workspace`} action={<Link to={type === 'route' ? '/routes' : '/trips'} className="button button-secondary"><ArrowLeft size={15} /> Back to list</Link>} />
    <div className="demo-data-note"><span className="demo-note-dot" /><span><b>Demo data</b> · Route, schedule, and assignment details are illustrative.</span></div>
    <div className="detail-page-grid">
      <section className="panel detail-main-card"><div className="detail-card-heading"><div className="detail-leading-icon">{type === 'route' ? <MapPin size={20} /> : <CalendarDays size={20} />}<span>{type === 'route' ? record.id : record.route}</span></div>{type === 'trip' && <StatusBadge status={record.status} />}</div>
        <h2>{type === 'route' ? record.name : `Trip ${record.id}`}</h2><p className="muted-copy">{type === 'route' ? `${record.origin} to ${record.destination}` : record.route}</p>
        {type === 'route' ? <><div className="detail-metrics"><div><span>Distance</span><b>{record.distance}</b></div><div><span>Estimated duration</span><b>{record.duration}</b></div><div><span>Route status</span><StatusBadge status={record.status} /></div></div><div className="stops-section"><h3>Stops in order <span>{record.stops.length} stops</span></h3><ol className="stop-list">{record.stops.map((stop, index) => <li key={`${stop}-${index}`}><span className={`stop-dot ${index === 0 || index === record.stops.length - 1 ? 'terminal' : ''}`}>{index + 1}</span><span><b>{stop}</b><small>{index === 0 ? 'Origin' : index === record.stops.length - 1 ? 'Destination' : 'Intermediate stop'}</small></span></li>)}</ol></div></> : <div className="detail-metrics trip-detail-metrics"><div><span>Service date</span><b>{record.date}</b></div><div><span>Departure</span><b>{record.departure}</b></div><div><span>Estimated arrival</span><b>{record.arrival}</b></div></div>}
      </section>
      {type === 'trip' && <section className="panel assignment-card"><h3>Trip assignments</h3><div className="assignment-row"><span className="assignment-icon"><BusFront size={17} /></span><span><small>Assigned bus</small><b>{bus?.id ?? record.bus}</b><small>{bus?.plate ?? 'Vehicle record'}</small></span><StatusBadge status={bus?.status ?? 'Assigned'} /></div><div className="assignment-row"><span className="assignment-icon"><UserRound size={17} /></span><span><small>Conductor</small><b>{record.conductor}</b><small>{conductor?.id ?? 'Employee record'}</small></span></div><div className="demo-inline-note">This screen is administrator-only. Employee dashboards are outside this application.</div></section>}
    </div>
  </>
}
