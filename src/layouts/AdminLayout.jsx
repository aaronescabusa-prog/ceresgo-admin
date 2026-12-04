import { useMemo, useState } from 'react'
import { Link, NavLink, Outlet, useLocation, useNavigate } from 'react-router-dom'
import toast from 'react-hot-toast'
import { Bell, ChevronsLeft, ChevronsRight, ChevronDown, LogOut, Menu, Search, Settings, X } from 'lucide-react'
import { adminNavGroups } from '../routes/adminRoutes'
import { useAdminData } from '../services/AdminDataContext'
import { useAuth } from '../services/AuthContext'
import { usePersistentState } from '../hooks/usePersistentState'

export default function AdminLayout() {
  const [collapsed, setCollapsed] = useState(false)
  const [mobileOpen, setMobileOpen] = useState(false)
  const [search, setSearch] = useState('')
  const [searchOpen, setSearchOpen] = useState(false)
  const [profileOpen, setProfileOpen] = useState(false)
  const { notifications, buses, routes, employees, trips } = useAdminData()
  const { logout } = useAuth()
  const [profile] = usePersistentState('ceresgo.adminProfile', { name: 'Juan Reyes', email: 'juan.reyes@example.test', phone: '+63 918 555 0971', title: 'System Administrator' })
  const initials = profile.name.split(' ').map((part) => part[0]).slice(0, 2).join('')
  const location = useLocation()
  const navigate = useNavigate()
  const current = adminNavGroups.flatMap((group) => group.items).find((item) => item.path === location.pathname)
  const pageTitle = current?.label ?? (location.pathname.startsWith('/routes/') ? 'Route details' : location.pathname.startsWith('/trips/') ? 'Trip details' : 'Dashboard')
  const unread = notifications.filter((notification) => !notification.read).length
  const results = useMemo(() => {
    if (!search.trim()) return []
    const needle = search.toLowerCase()
    const links = adminNavGroups.flatMap((group) => group.items).filter((item) => item.label.toLowerCase().includes(needle)).map((item) => ({ label: item.label, description: 'Go to module', path: item.path }))
    const records = [
      ...buses.filter((item) => `${item.id} ${item.plate} ${item.model}`.toLowerCase().includes(needle)).map((item) => ({ label: item.id, description: `${item.plate} · Bus`, path: '/buses' })),
      ...routes.filter((item) => `${item.id} ${item.name}`.toLowerCase().includes(needle)).map((item) => ({ label: item.name, description: `${item.id} · Route`, path: `/routes/${item.id}` })),
      ...employees.filter((item) => `${item.name} ${item.email}`.toLowerCase().includes(needle)).map((item) => ({ label: item.name, description: `${item.id} · Employee`, path: '/employees' })),
      ...trips.filter((item) => `${item.id} ${item.route}`.toLowerCase().includes(needle)).map((item) => ({ label: item.id, description: `${item.route} · Trip`, path: `/trips/${item.id}` })),
    ]
    return [...links, ...records].slice(0, 7)
  }, [search, buses, routes, employees, trips])

  function chooseResult(path) { navigate(path); setSearch(''); setSearchOpen(false); setMobileOpen(false) }

  return <div className="admin-shell">
    {mobileOpen && <button className="mobile-scrim" aria-label="Close navigation" onClick={() => setMobileOpen(false)} />}
    <aside className={`sidebar ${collapsed ? 'sidebar-collapsed' : ''} ${mobileOpen ? 'sidebar-mobile-open' : ''}`}>
      <div className="brand-row"><Link to="/" className="brand-lockup" aria-label="CeresGo admin dashboard" onClick={() => setMobileOpen(false)}><span className="brand-mark">c</span>{!collapsed && <span className="brand-wordmark">Ceres<span>Go</span><small>ADMIN CONSOLE</small></span>}</Link><button className="collapse-button" aria-label={collapsed ? 'Expand sidebar' : 'Collapse sidebar'} title={collapsed ? 'Expand sidebar' : 'Collapse sidebar'} onClick={() => setCollapsed(!collapsed)}>{collapsed ? <ChevronsRight size={16} /> : <ChevronsLeft size={16} />}</button></div>
      {!collapsed && <button className="workspace-select" onClick={() => toast('Bohol workspace · Demo environment')}><span className="workspace-monogram">B</span><span><b>Bohol workspace</b><small>Administrator</small></span><ChevronDown size={14} /></button>}
      <nav className="sidebar-nav">{adminNavGroups.map((group) => <div className="nav-group" key={group.label}><div className="nav-group-label">{!collapsed ? group.label : <span className="nav-divider" />}</div>{group.items.map(({ label, path, icon: Icon }) => <NavLink key={path} to={path} end={path === '/'} onClick={() => setMobileOpen(false)} title={collapsed ? label : undefined} aria-label={collapsed ? label : undefined} className={({ isActive }) => `nav-link ${isActive ? 'active' : ''}`}><Icon size={18} strokeWidth={1.8} /><span>{label}</span>{label === 'Notifications' && unread > 0 && <i className="nav-unread">{unread}</i>}</NavLink>)}</div>)}</nav>
      <div className="sidebar-footer"><button className="nav-link sidebar-logout" title={collapsed ? 'Log out' : undefined} onClick={() => { logout(); navigate('/login'); toast.success('Signed out of the demo workspace.') }}><LogOut size={18} strokeWidth={1.8} /><span>Logout</span></button>{!collapsed && <div className="support-card"><span className="support-mark">?</span><b>Need help?</b><p>Visit the administration guide for workspace support.</p><button onClick={() => toast('The administration guide is not connected in this demo.')}>Open admin guide <span>↗</span></button></div>}<div className="sidebar-environment"><span className="environment-dot" />{!collapsed && <span>Demo workspace</span>}</div></div>
    </aside>

    <div className={`main-column ${collapsed ? 'main-column-expanded' : ''}`}>
      <header className="topbar"><div className="topbar-left"><button className="mobile-menu-button" onClick={() => setMobileOpen(true)} aria-label="Open navigation"><Menu size={20} /></button><div className="topbar-title"><span>Administration</span><b>{pageTitle}</b></div></div>
        <div className="topbar-right"><div className={`global-search ${searchOpen ? 'search-active' : ''}`}><Search size={16} /><input value={search} onFocus={() => setSearchOpen(true)} onChange={(event) => setSearch(event.target.value)} placeholder="Search anything..." aria-label="Global search" />{search && <button className="search-clear" onClick={() => setSearch('')} aria-label="Clear search"><X size={14} /></button>}{searchOpen && search && <div className="global-search-results">{results.length ? results.map((result, index) => <button key={`${result.path}-${result.label}-${index}`} onMouseDown={(event) => event.preventDefault()} onClick={() => chooseResult(result.path)}><Search size={14} /><span><b>{result.label}</b><small>{result.description}</small></span></button>) : <div className="search-no-results">No matching records found.</div>}</div>}</div><Link to="/notifications" className="top-icon-button" aria-label={`${unread} unread notifications`}><Bell size={18} />{unread > 0 && <i>{unread}</i>}</Link><div className="top-separator" /><div className="profile-menu-wrap"><button className="profile-trigger" onClick={() => setProfileOpen(!profileOpen)}><span className="profile-initials">{initials}</span><span className="profile-name"><b>{profile.name}</b><small>Administrator</small></span><ChevronDown size={14} /></button>{profileOpen && <div className="profile-dropdown"><Link to="/settings" onClick={() => setProfileOpen(false)}><Settings size={15} />Profile settings</Link><button onClick={() => { setProfileOpen(false); logout(); navigate('/login'); toast.success('Signed out of the demo workspace.') }}><LogOut size={15} />Log out</button></div>}</div></div>
      </header>
      {searchOpen && <button className="search-dismiss" aria-label="Close search results" onClick={() => setSearchOpen(false)} />}
      <main className="page-content" onClick={() => { if (profileOpen) setProfileOpen(false) }}><Outlet /></main>
    </div>
  </div>
}
