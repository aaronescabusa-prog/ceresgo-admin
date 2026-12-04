import { useMemo, useState } from 'react'
import toast from 'react-hot-toast'
import { BadgePercent, CircleDollarSign, FileClock, Plus } from 'lucide-react'
import DataTable from '../../components/tables/DataTable'
import RecordFormModal from '../../components/forms/RecordFormModal'
import ConfirmDialog from '../../components/ui/ConfirmDialog'
import PageHeader from '../../components/ui/PageHeader'
import StatCard from '../../components/dashboard/StatCard'
import { useAdminData } from '../../services/AdminDataContext'

const fareFields = [
  { name: 'route', label: 'Route', type: 'select', required: true, options: [] },
  { name: 'from', label: 'Boarding point', required: true },
  { name: 'to', label: 'Destination', required: true },
  { name: 'regular', label: 'Regular fare (₱)', type: 'number', min: 1, required: true },
  { name: 'student', label: 'Student fare (₱)', type: 'number', min: 1, required: true },
  { name: 'senior', label: 'Senior citizen fare (₱)', type: 'number', min: 1, required: true },
  { name: 'pwd', label: 'PWD fare (₱)', type: 'number', min: 1, required: true },
  { name: 'effective', label: 'Effective date', type: 'date', required: true },
]

export default function FareManagementPage() {
  const { routes, fareRules, setFareRules, activities, setActivities } = useAdminData()
  const [routeId, setRouteId] = useState(routes[0]?.name ?? '')
  const [view, setView] = useState('matrix')
  const [editing, setEditing] = useState(null)
  const [formOpen, setFormOpen] = useState(false)
  const [pendingChange, setPendingChange] = useState(null)
  const [ruleToDelete, setRuleToDelete] = useState(null)
  const activeRules = useMemo(() => fareRules.filter((rule) => rule.route === routeId), [fareRules, routeId])
  const effectiveFields = fareFields.map((field) => field.name === 'route' ? { ...field, options: routes.map((route) => route.name) } : field)
  const columns = [
    { key: 'route', label: 'ROUTE', render: (value) => <span className="cell-primary">{value}</span> },
    { key: 'from', label: 'BOARDING' }, { key: 'to', label: 'DESTINATION' },
    { key: 'regular', label: 'REGULAR', render: (value) => `₱ ${Number(value).toFixed(2)}` },
    { key: 'student', label: 'STUDENT', render: (value) => `₱ ${Number(value).toFixed(2)}` },
    { key: 'senior', label: 'SENIOR', render: (value) => `₱ ${Number(value).toFixed(2)}` },
    { key: 'pwd', label: 'PWD', render: (value) => `₱ ${Number(value).toFixed(2)}` },
    { key: 'effective', label: 'EFFECTIVE FROM' }, { key: 'status', label: 'SOURCE' },
  ]

  function saveFare(values) {
    const normalized = { ...values, regular: Number(values.regular), student: Number(values.student), senior: Number(values.senior), pwd: Number(values.pwd), status: 'Demo' }
    setPendingChange({ ...normalized, id: editing?.id ?? `FAR-${String(Date.now()).slice(-5)}` })
  }

  function confirmFareChange() {
    const record = pendingChange
    setFareRules(editing ? fareRules.map((item) => item.id === editing.id ? record : item) : [record, ...fareRules])
    setActivities([{ id: Date.now(), user: 'Juan Reyes', action: editing ? 'Fare matrix updated' : 'Fare rule created', category: 'Fare Management', target: `${record.route} · ${record.from} to ${record.to}`, time: 'Just now' }, ...activities])
    toast.success('Fare rule saved in this demo workspace.')
    setPendingChange(null)
    setFormOpen(false)
    setEditing(null)
  }

  function requestDelete(row) { setRuleToDelete(row) }
  function deleteFareRule() {
    setFareRules(fareRules.filter((item) => item.id !== ruleToDelete.id))
    toast.success('Fare rule removed from this demo workspace.')
    setRuleToDelete(null)
  }

  const matrixRows = activeRules
  return <>
    <PageHeader title="Fare Management" description="Configure route fares, passenger categories, and effective dates." action={<button className="button button-primary" onClick={() => { setEditing(null); setFormOpen(true) }}><Plus size={16} />Add fare rule</button>} />
    <div className="demo-data-note"><span className="demo-note-dot" /><span><b>Illustrative fare data</b> · These sample amounts and discounts are not approved for operations. Verify all fare rules with authorized sources before publishing.</span></div>
    <div className="fare-summary-grid"><StatCard label="Fare rules" value={fareRules.length} icon={FileClock} note="sample route pairs" tint="yellow" /><StatCard label="Passenger categories" value="4" icon={BadgePercent} note="regular and concessionary" tint="blue" /><StatCard label="Routes configured" value={new Set(fareRules.map((rule) => rule.route)).size} icon={CircleDollarSign} note="demo fare matrix" tint="green" /></div>
    <section className="panel fare-management-panel"><div className="fare-tools"><div className="segmented-control"><button className={view === 'matrix' ? 'selected' : ''} onClick={() => setView('matrix')}>Fare matrix</button><button className={view === 'rules' ? 'selected' : ''} onClick={() => setView('rules')}>Fare rules</button></div><label className="select-field route-filter"><span>Route</span><select value={routeId} onChange={(event) => setRouteId(event.target.value)}>{routes.map((route) => <option key={route.id}>{route.name}</option>)}</select></label></div>
      {view === 'matrix' ? <div className="fare-matrix-wrap"><div className="matrix-context"><div><b>{routeId}</b><span>{routes.find((route) => route.name === routeId)?.stops.length ?? 0} stops · effective sample values</span></div><span className="matrix-effective"><FileClock size={14} />Effective Nov 01, 2026</span></div><div className="table-scroll"><table className="data-table fare-grid-table"><thead><tr><th>BOARDING POINT</th><th>DESTINATION</th><th>REGULAR</th><th>STUDENT</th><th>SENIOR CITIZEN</th><th>PWD</th><th>STATUS</th><th /></tr></thead><tbody>{matrixRows.map((row) => <tr key={row.id}><td><b>{row.from}</b></td><td>{row.to}</td><td>₱ {Number(row.regular).toFixed(2)}</td><td>₱ {Number(row.student).toFixed(2)}</td><td>₱ {Number(row.senior).toFixed(2)}</td><td>₱ {Number(row.pwd).toFixed(2)}</td><td><span className="demo-rule-badge">Demo</span></td><td><button className="table-edit-button" onClick={() => { setEditing(row); setFormOpen(true) }}>Edit</button></td></tr>)}{matrixRows.length === 0 && <tr><td className="empty-cell" colSpan="8">No sample fare rules for this route.</td></tr>}</tbody></table></div><div className="fare-matrix-footnote"><span>Discount values are examples only. Official eligibility and discount rules require validation.</span><button className="table-link" onClick={() => setView('rules')}>Manage all rules →</button></div></div> : <DataTable title="Fare rules" description={`${activeRules.length} fare rules for ${routeId}`} rows={activeRules} columns={columns} onAdd={() => { setEditing(null); setFormOpen(true) }} addLabel="Add fare rule" onEdit={(row) => { setEditing(row); setFormOpen(true) }} onView={(row) => toast(`${row.route}: ${row.from} to ${row.to} · sample values only`)} onDelete={requestDelete} />}
    </section>
    {formOpen && <RecordFormModal title={editing ? 'Edit fare rule' : 'Add fare rule'} description="Enter a fare for a route segment and each passenger category." fields={effectiveFields} initialValues={editing ?? { route: routeId, effective: '2026-11-01' }} onClose={() => { setFormOpen(false); setEditing(null) }} onSubmit={saveFare} submitLabel="Review fare changes" />}
    {pendingChange && <ConfirmDialog title="Confirm fare rule change" message={`${editing ? 'Update' : 'Add'} the sample fares for ${pendingChange.route}, ${pendingChange.from} to ${pendingChange.to}? This change will only be saved in this browser demo.`} confirmLabel="Confirm change" onCancel={() => setPendingChange(null)} onConfirm={confirmFareChange} />}
    {ruleToDelete && <ConfirmDialog title="Remove fare rule?" message={`Remove the demo fare for ${ruleToDelete.from} to ${ruleToDelete.to}? This only affects this browser session.`} confirmLabel="Remove rule" danger onCancel={() => setRuleToDelete(null)} onConfirm={deleteFareRule} />}
  </>
}
