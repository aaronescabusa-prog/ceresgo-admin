import { useState } from 'react'
import { Bar, BarChart, CartesianGrid, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts'
import { Download, FileBarChart, Printer, TrendingUp } from 'lucide-react'
import PageHeader from '../../components/ui/PageHeader'
import StatCard from '../../components/dashboard/StatCard'
import { downloadCsv } from '../../utils/exportCsv'
import { revenueSeries } from '../../data/mockData'

const reportTypes = ['Revenue Reports', 'Trip Reports', 'Ticket Reports', 'Bus Utilization Reports', 'Employee Reports', 'Inspection Reports', 'Fare Discrepancy Reports']
const reportValues = {
  'Revenue Reports': { title: 'Revenue', suffix: '₱', values: revenueSeries.map((item) => item.revenue), total: '₱2.91M', change: '+8.4%' },
  'Trip Reports': { title: 'Completed trips', suffix: '', values: [142, 158, 171, 166, 184, 192, 180, 206, 198, 215, 224, 238], total: '2,274', change: '+10.2%' },
  'Ticket Reports': { title: 'Tickets issued', suffix: '', values: [10200, 10850, 11400, 11100, 12050, 12600, 12150, 13400, 13050, 14100, 14800, 15600], total: '149,200', change: '+12.6%' },
  'Bus Utilization Reports': { title: 'Fleet utilization', suffix: '%', values: [68, 71, 73, 70, 76, 79, 77, 82, 80, 84, 86, 88], total: '78%', change: '+4.1%' },
  'Employee Reports': { title: 'Active employees', suffix: '', values: [42, 42, 43, 43, 44, 45, 45, 46, 46, 47, 48, 48], total: '48', change: '+6.7%' },
  'Inspection Reports': { title: 'Inspections', suffix: '', values: [68, 72, 75, 77, 81, 86, 82, 91, 94, 98, 104, 112], total: '1,040', change: '+14.3%' },
  'Fare Discrepancy Reports': { title: 'Discrepancies', suffix: '', values: [8, 7, 9, 6, 8, 5, 7, 6, 4, 5, 3, 4], total: '72', change: '−18.2%' },
}

export default function ReportsPage() {
  const [reportType, setReportType] = useState(reportTypes[0])
  const [range, setRange] = useState('This year')
  const dataSet = reportValues[reportType]
  const fullSeries = revenueSeries.slice(0, 11).map((item, index) => ({ month: item.month, value: dataSet.values[index] }))
  const chartData = range === 'Last 30 days' ? fullSeries.slice(-1) : range === 'Last 90 days' ? fullSeries.slice(-3) : fullSeries
  const tableRows = chartData.map((row) => ({ ...row, display: `${dataSet.suffix === '₱' ? '₱ ' : ''}${Number(row.value).toLocaleString('en-PH')}${dataSet.suffix === '%' ? '%' : ''}` }))

  function exportReport() {
    downloadCsv(reportType, ['Period', dataSet.title], tableRows.map((row) => [row.month, row.display]))
  }

  return <>
    <PageHeader title="Reports & Analytics" description="Explore operational performance and export administrator reports." action={<div className="report-actions"><button className="button button-secondary" onClick={() => window.print()}><Printer size={15} />Export PDF</button><button className="button button-primary" onClick={exportReport}><Download size={15} />Export CSV</button></div>} />
    <div className="demo-data-note"><span className="demo-note-dot" /><span><b>Demo analytics</b> · Sample values are for interface demonstration and are not verified operating results.</span></div>
    <section className="report-filters panel"><label className="form-field"><span>Report category</span><select value={reportType} onChange={(event) => setReportType(event.target.value)}>{reportTypes.map((type) => <option key={type}>{type}</option>)}</select></label><label className="form-field"><span>Date range</span><select value={range} onChange={(event) => setRange(event.target.value)}><option>This year</option><option>Last 90 days</option><option>Last 30 days</option></select></label><div className="report-filter-summary"><span>Reporting period</span><b>{range === 'This year' ? 'Jan 01 – Dec 31, 2026' : range === 'Last 90 days' ? 'Sep 01 – Nov 30, 2026' : 'Nov 01 – Nov 30, 2026'}</b></div></section>
    <div className="report-summary-grid"><StatCard label={dataSet.title} value={dataSet.total} icon={FileBarChart} change={dataSet.change} note="vs. previous period" tint="yellow" /><StatCard label="Reporting period" value={range === 'This year' ? '12 months' : range === 'Last 90 days' ? '90 days' : '30 days'} icon={TrendingUp} note="sample period" tint="blue" /><StatCard label="Records included" value={tableRows.length} icon={Download} note="aggregated periods" tint="green" /></div>
    <section className="panel report-chart-panel"><div className="panel-title-row"><div><h2>{reportType}</h2><p>{dataSet.title} by month · sample reporting data</p></div><span className="report-generated-label">Generated just now</span></div><div className="report-chart"><ResponsiveContainer width="100%" height="100%"><BarChart data={chartData} margin={{ top: 14, right: 12, left: -4, bottom: 0 }}><CartesianGrid vertical={false} stroke="#edf0f4" strokeDasharray="3 5" /><XAxis dataKey="month" tickLine={false} axisLine={false} tick={{ fill: '#94a3b8', fontSize: 11 }} /><YAxis tickLine={false} axisLine={false} tick={{ fill: '#94a3b8', fontSize: 10 }} /><Tooltip contentStyle={{ border: '1px solid #e2e8f0', borderRadius: 8, fontSize: 12 }} formatter={(value) => [`${dataSet.suffix === '₱' ? '₱ ' : ''}${Number(value).toLocaleString('en-PH')}${dataSet.suffix === '%' ? '%' : ''}`, dataSet.title]} /><Bar dataKey="value" fill="#f3cf12" radius={[5, 5, 0, 0]} maxBarSize={38} /></BarChart></ResponsiveContainer></div></section>
    <section className="panel report-data-panel"><div className="panel-title-row"><div><h2>Report breakdown</h2><p>Monthly totals included in this report.</p></div><button className="button button-secondary" onClick={exportReport}><Download size={14} />Download CSV</button></div><div className="table-scroll"><table className="data-table"><thead><tr><th>PERIOD</th><th>{dataSet.title.toUpperCase()}</th><th>CHANGE</th><th>REPORT SOURCE</th></tr></thead><tbody>{tableRows.map((row, index) => <tr key={row.month}><td className="cell-strong">{row.month} 2026</td><td>{row.display}</td><td><span className={dataSet.change.startsWith('−') ? 'report-negative' : 'report-positive'}>{index === 0 ? '—' : dataSet.change}</span></td><td><span className="demo-rule-badge">Demo aggregation</span></td></tr>)}</tbody></table></div></section>
  </>
}
