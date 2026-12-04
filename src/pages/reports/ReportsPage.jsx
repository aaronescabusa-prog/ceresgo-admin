import { useMemo, useState } from 'react'
import { Download, FileBarChart, Printer } from 'lucide-react'
import PageHeader from '../../components/ui/PageHeader'
import StatCard from '../../components/dashboard/StatCard'
import { useAdminData } from '../../services/AdminDataContext'
import { downloadCsv } from '../../utils/exportCsv'

const reportTypes = ['Routes', 'Schedules', 'Fare rules', 'Buses', 'User accounts']

export default function ReportsPage() {
  const [reportType, setReportType] = useState(reportTypes[0])
  const { routes, schedules, fareRules, buses, users } = useAdminData()
  const reportRows = useMemo(() => {
    const sources = {
      Routes: routes.map(({ id, name, origin, destination, status }) => ({ ID: id, Route: name, Origin: origin, Destination: destination, Status: status })),
      Schedules: schedules.map(({ id, route, departure, operatingDays, status }) => ({ ID: id, Route: route, Departure: departure, 'Operating days': operatingDays, Status: status })),
      'Fare rules': fareRules.map(({ id, route, from, to, regular, student, senior, pwd, effective, status }) => ({ ID: id, Route: route, Origin: from, Destination: to, Regular: regular, Student: student, Senior: senior, PWD: pwd, 'Effective date': effective, Status: status })),
      Buses: buses.map(({ id, plate, model, capacity, status }) => ({ ID: id, Plate: plate, Model: model, Capacity: capacity, Status: status })),
      'User accounts': users.map(({ id, name, email, role, registered, status }) => ({ ID: id, Name: name, Email: email, Role: role, Registered: registered, Status: status })),
    }
    return sources[reportType] ?? []
  }, [reportType, routes, schedules, fareRules, buses, users])
  const columns = reportRows.length ? Object.keys(reportRows[0]) : []

  function exportReport() {
    downloadCsv(`${reportType} report`, columns, reportRows.map((row) => columns.map((column) => row[column])))
  }

  return <>
    <PageHeader title="Reports & Analytics" description="Review and export current reference records from this demo workspace." action={<div className="report-actions"><button className="button button-secondary" onClick={() => window.print()}><Printer size={15} />Print report</button><button className="button button-primary" onClick={exportReport} disabled={!reportRows.length}><Download size={15} />Export CSV</button></div>} />
    <div className="demo-data-note"><span className="demo-note-dot" /><span><b>Demo data</b> · These reports use records saved in this browser and are not verified operational data.</span></div>
    <section className="report-filters panel"><label className="form-field"><span>Report category</span><select value={reportType} onChange={(event) => setReportType(event.target.value)}>{reportTypes.map((type) => <option key={type}>{type}</option>)}</select></label><div className="report-filter-summary"><span>Report source</span><b>Current browser workspace</b></div></section>
    <div className="report-summary-grid"><StatCard label={`${reportType} records`} value={reportRows.length} icon={FileBarChart} note="current workspace records" tint="yellow" /><StatCard label="Report columns" value={columns.length} icon={Download} note="available fields" tint="blue" /></div>
    <section className="panel report-data-panel"><div className="panel-title-row"><div><h2>{reportType} report</h2><p>Current records included in this export.</p></div><button className="button button-secondary" onClick={exportReport} disabled={!reportRows.length}><Download size={14} />Download CSV</button></div><div className="table-scroll"><table className="data-table"><thead><tr>{columns.map((column) => <th key={column}>{column.toUpperCase()}</th>)}</tr></thead><tbody>{reportRows.map((row, index) => <tr key={`${row.ID}-${index}`}>{columns.map((column) => <td key={column}>{String(row[column] ?? '—')}</td>)}</tr>)}{!reportRows.length && <tr><td colSpan={Math.max(columns.length, 1)}>No records are available in this report.</td></tr>}</tbody></table></div></section>
  </>
}
