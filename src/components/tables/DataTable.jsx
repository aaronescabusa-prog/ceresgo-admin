import { useMemo, useState } from 'react'
import { ChevronDown, ChevronLeft, ChevronRight, Download, MoreHorizontal, Search } from 'lucide-react'
import StatusBadge from '../ui/StatusBadge'
import { downloadCsv } from '../../utils/exportCsv'

export default function DataTable({ title, description, rows, columns, searchPlaceholder = 'Search records...', filterOptions = [], facets = [], onAdd, addLabel = 'Add record', onView, onEdit, onToggleStatus, onDelete, selectable = false, emptyMessage = 'No matching records found.' }) {
  const [search, setSearch] = useState('')
  const [statusFilter, setStatusFilter] = useState('All statuses')
  const [facetValues, setFacetValues] = useState({})
  const [page, setPage] = useState(1)
  const [openMenu, setOpenMenu] = useState(null)
  const pageSize = 6
  const filteredRows = useMemo(() => rows.filter((row) => {
    const matchesSearch = Object.values(row).join(' ').toLowerCase().includes(search.toLowerCase())
    const status = row.status ?? row.result ?? ''
    const matchesStatus = statusFilter === 'All statuses' || status === statusFilter
    const matchesFacets = facets.every((facet) => !facetValues[facet.key] || row[facet.key] === facetValues[facet.key])
    return matchesSearch && matchesStatus && matchesFacets
  }), [rows, search, statusFilter, facets, facetValues])
  const pageCount = Math.max(1, Math.ceil(filteredRows.length / pageSize))
  const shownRows = filteredRows.slice((page - 1) * pageSize, page * pageSize)

  function updateSearch(value) { setSearch(value); setPage(1) }
  function exportRows() {
    downloadCsv(title || 'ceresgo-records', columns.map((column) => column.label), filteredRows.map((row) => columns.map((column) => row[column.key] ?? '')))
  }

  const reactivatableStatuses = ['Inactive', 'Cancelled', 'Suspended']

  return <section className="panel table-panel">
    {(title || description) && <div className="panel-title-row"><div><h2>{title}</h2>{description && <p>{description}</p>}</div></div>}
    <div className="table-toolbar">
      <label className="search-field"><Search size={16} /><input value={search} onChange={(event) => updateSearch(event.target.value)} placeholder={searchPlaceholder} /></label>
      <div className="table-toolbar-actions">
        {facets.map((facet) => <label className="select-field" key={facet.key}><select aria-label={facet.label} value={facetValues[facet.key] ?? ''} onChange={(event) => { setFacetValues({ ...facetValues, [facet.key]: event.target.value }); setPage(1) }}><option value="">All {facet.label.toLowerCase()}s</option>{facet.options.map((option) => <option key={option}>{option}</option>)}</select><ChevronDown size={14} /></label>)}
        {filterOptions.length > 0 && <label className="select-field"><select value={statusFilter} onChange={(event) => { setStatusFilter(event.target.value); setPage(1) }}><option>All statuses</option>{filterOptions.map((item) => <option key={item}>{item}</option>)}</select><ChevronDown size={14} /></label>}
        <button className="button button-secondary" onClick={exportRows}><Download size={15} /><span>Export</span></button>
        {onAdd && <button className="button button-primary" onClick={onAdd}><span className="plus">+</span>{addLabel}</button>}
      </div>
    </div>
    <div className="table-scroll"><table className="data-table"><thead><tr>{selectable && <th className="check-cell"><input type="checkbox" aria-label="Select all rows" /></th>}{columns.map((column) => <th key={column.key}>{column.label}</th>)}{(onView || onEdit || onToggleStatus || onDelete) && <th className="actions-head">ACTIONS</th>}</tr></thead>
      <tbody>{shownRows.map((row) => <tr key={row.id}>{selectable && <td className="check-cell"><input type="checkbox" aria-label={`Select ${row.id}`} /></td>}{columns.map((column) => <td className={column.strong ? 'cell-strong' : ''} key={column.key}>{column.render ? column.render(row[column.key], row) : column.key === 'status' || column.key === 'result' ? <StatusBadge status={row[column.key]} /> : row[column.key]}</td>)}{(onView || onEdit || onToggleStatus || onDelete) && <td className="actions-cell"><div className="row-menu-wrap"><button className="icon-button row-menu-button" aria-label={`Actions for ${row.id}`} onClick={() => setOpenMenu(openMenu === row.id ? null : row.id)}><MoreHorizontal size={18} /></button>{openMenu === row.id && <div className="row-menu">{onView && <button onClick={() => { setOpenMenu(null); onView(row) }}>View details</button>}{onEdit && <button onClick={() => { setOpenMenu(null); onEdit(row) }}>Edit record</button>}{onToggleStatus && <button className="danger-text" onClick={() => { setOpenMenu(null); onToggleStatus(row) }}>{reactivatableStatuses.includes(row.status) ? 'Activate' : 'Deactivate'}</button>}{onDelete && <button className="danger-text" onClick={() => { setOpenMenu(null); onDelete(row) }}>Remove record</button>}</div>}</div></td>}</tr>)}
        {shownRows.length === 0 && <tr><td className="empty-cell" colSpan={columns.length + (selectable ? 1 : 0) + (onView || onEdit || onToggleStatus || onDelete ? 1 : 0)}>{emptyMessage}</td></tr>}
      </tbody></table></div>
    <div className="table-footer"><span>Showing {filteredRows.length ? (page - 1) * pageSize + 1 : 0}–{Math.min(page * pageSize, filteredRows.length)} of {filteredRows.length} records</span><div className="pagination"><button disabled={page === 1} aria-label="Previous page" onClick={() => setPage((current) => Math.max(1, current - 1))}><ChevronLeft size={16} /></button><span>Page {page} of {pageCount}</span><button disabled={page === pageCount} aria-label="Next page" onClick={() => setPage((current) => Math.min(pageCount, current + 1))}><ChevronRight size={16} /></button></div></div>
  </section>
}
