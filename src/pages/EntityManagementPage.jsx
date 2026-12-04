import { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import toast from 'react-hot-toast'
import DataTable from '../components/tables/DataTable'
import RecordFormModal from '../components/forms/RecordFormModal'
import ConfirmDialog from '../components/ui/ConfirmDialog'
import Modal from '../components/ui/Modal'
import PageHeader from '../components/ui/PageHeader'
import { useAdminData } from '../services/AdminDataContext'
import { moduleConfigs } from '../data/moduleConfigs'

function makeId(prefix) {
  const random = Math.floor(10000 + Math.random() * 89999)
  return `${prefix}-${random}`
}

export default function EntityManagementPage({ moduleKey }) {
  const config = moduleConfigs[moduleKey]
  const adminData = useAdminData()
  const navigate = useNavigate()
  const rows = adminData[config.dataKey]
  const setRows = adminData[`set${config.dataKey[0].toUpperCase()}${config.dataKey.slice(1)}`]
  const [formOpen, setFormOpen] = useState(false)
  const [editing, setEditing] = useState(null)
  const [viewing, setViewing] = useState(null)
  const [confirming, setConfirming] = useState(null)

  function openCreate() { setEditing(null); setFormOpen(true) }
  function openEdit(row) { setEditing(row); setFormOpen(true) }
  function saveRecord(values) {
    let normalized = config.normalize ? config.normalize(values) : values
    const nowDate = new Date().toLocaleDateString('en-US', { month: 'short', day: '2-digit', year: 'numeric' })
    if (moduleKey === 'announcements' && normalized.status === 'Published') {
      normalized = { ...normalized, publishedAt: normalized.publishedAt || nowDate }
    }
    if (moduleKey === 'users' && editing?.role === 'Administrator' && editing.status === 'Active' && (normalized.role !== 'Administrator' || normalized.status !== 'Active') && rows.filter((row) => row.role === 'Administrator' && row.status === 'Active').length <= 1) {
      toast.error('Keep at least one active administrator account.')
      return
    }
    if (editing) {
      setRows(rows.map((row) => row.id === editing.id ? { ...row, ...normalized } : row))
      toast.success(`${config.title.replace(' Management', '')} updated in this demo.`)
    } else {
      const newRecord = { ...normalized, id: makeId(config.idPrefix ?? 'REC'), registered: normalized.registered ?? nowDate }
      setRows([newRecord, ...rows])
      toast.success(`${config.title.replace(' Management', '')} added to this demo.`)
    }
    adminData.setActivities([{ id: Date.now(), user: 'Juan Reyes', action: editing ? 'Record updated' : 'Record created', category: config.title, target: editing?.id ?? config.title, time: 'Just now' }, ...adminData.activities])
    setFormOpen(false)
    setEditing(null)
  }

  function toggleStatus(row) {
    const currentStatus = row.status
    if (moduleKey === 'users' && row.role === 'Administrator' && currentStatus === 'Active' && rows.filter((item) => item.role === 'Administrator' && item.status === 'Active').length <= 1) {
      toast.error('Keep at least one active administrator account.')
      setConfirming(null)
      return
    }
    if (['Assigned', 'Ongoing', 'Completed'].includes(currentStatus)) {
      toast.error('Resolve the active service assignment before changing this status.')
      setConfirming(null)
      return
    }
    const isDisabled = ['Inactive', 'Cancelled', 'Suspended'].includes(currentStatus)
    const restoredStatus = moduleKey === 'buses' ? 'Available' : 'Active'
    const nextStatus = isDisabled ? (moduleKey === 'users' ? 'Active' : restoredStatus) : (moduleKey === 'users' ? 'Suspended' : 'Inactive')
    setRows(rows.map((item) => item.id === row.id ? { ...item, status: nextStatus } : item))
    adminData.setActivities([{ id: Date.now(), user: 'Juan Reyes', action: 'Account status updated', category: config.title, target: `${row.id} · ${nextStatus}`, time: 'Just now' }, ...adminData.activities])
    toast.success(`${row.id} marked ${nextStatus.toLowerCase()} in this demo.`)
    setConfirming(null)
  }

  function viewRecord(row) {
    if (moduleKey === 'routes') return navigate(`/routes/${row.id}`)
    setViewing(row)
  }

  return <>
    <PageHeader title={config.title} description={config.description} />
    <div className="demo-data-note"><span className="demo-note-dot" /><span><b>Demo data</b> · Illustrative records only. Changes are saved to this browser, not the live system.</span></div>
    <DataTable title={config.title} description={`${rows.length} records in this workspace`} rows={rows} columns={config.columns} filterOptions={config.filters} facets={config.facets} addLabel={config.addLabel} onAdd={config.readOnly ? undefined : openCreate} onView={viewRecord} onEdit={config.readOnly && !config.moderatable ? undefined : openEdit} onToggleStatus={config.readOnly || moduleKey === 'announcements' ? undefined : setConfirming} emptyMessage={`No ${config.title.toLowerCase()} match your search.`} />
    {formOpen && <RecordFormModal title={editing ? `Edit ${config.title.replace(' Management', '').toLowerCase()}` : config.addLabel} description="Complete the record details. Required fields are marked with an asterisk." fields={config.fields} initialValues={editing ? (config.formValues ? config.formValues(editing) : editing) : undefined} onClose={() => setFormOpen(false)} onSubmit={saveRecord} submitLabel={editing ? 'Save changes' : `Add ${config.addLabel.replace(/^(Add|Schedule)\s+/i, '').toLowerCase()}`} />}
    {viewing && <Modal title={`${config.title.replace(' Management', '')} details`} description={`Record ${viewing.id}`} onClose={() => setViewing(null)}><div className="detail-grid">{Object.entries(viewing).map(([key, value]) => <div key={key}><span>{key.replaceAll(/([A-Z])/g, ' $1').replaceAll('_', ' ').toUpperCase()}</span><b>{Array.isArray(value) ? value.join(' · ') : String(value)}</b></div>)}</div><div className="modal-actions"><button className="button button-secondary" onClick={() => setViewing(null)}>Close</button></div></Modal>}
    {confirming && <ConfirmDialog title={`${['Inactive', 'Cancelled', 'Suspended'].includes(confirming.status) ? 'Activate' : 'Deactivate'} record?`} message={`${confirming.id} will be marked ${['Inactive', 'Cancelled', 'Suspended'].includes(confirming.status) ? (moduleKey === 'buses' ? 'available' : 'active') : 'inactive'} in this demo workspace. You can change this again later.`} confirmLabel={`${['Inactive', 'Cancelled', 'Suspended'].includes(confirming.status) ? 'Activate' : 'Deactivate'} record`} danger={!['Inactive', 'Cancelled', 'Suspended'].includes(confirming.status)} onCancel={() => setConfirming(null)} onConfirm={() => toggleStatus(confirming)} />}
  </>
}
