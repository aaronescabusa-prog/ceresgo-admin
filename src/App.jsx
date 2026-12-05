import { lazy, Suspense } from 'react'
import { BrowserRouter, Navigate, Route, Routes, useLocation } from 'react-router-dom'
import { Toaster } from 'react-hot-toast'
import AdminLayout from './layouts/AdminLayout'
import { AdminDataProvider } from './services/AdminDataContext'
import { AuthProvider, useAuth } from './services/AuthContext'
import './App.css'

const DashboardPage = lazy(() => import('./pages/dashboard/DashboardPage'))
const BoholMapPage = lazy(() => import('./pages/map/BoholMapPage'))
const EntityManagementPage = lazy(() => import('./pages/EntityManagementPage'))
const FareManagementPage = lazy(() => import('./pages/fares/FareManagementPage'))
const ReportsPage = lazy(() => import('./pages/reports/ReportsPage'))
const NotificationsPage = lazy(() => import('./pages/notifications/NotificationsPage'))
const SettingsPage = lazy(() => import('./pages/settings/SettingsPage'))
const RecordDetailPage = lazy(() => import('./pages/RecordDetailPage'))
const LoginPage = lazy(() => import('./pages/auth/LoginPage'))

function RequireAdmin({ children }) {
  const { authenticated } = useAuth()
  const location = useLocation()
  return authenticated ? children : <Navigate to="/login" replace state={{ from: location.pathname }} />
}

function NotFoundPage() {
  return <div className="not-found"><span>404</span><h1>Page not found</h1><p>The page may have moved or the address may be incorrect.</p><a className="button button-primary" href="/">Back to dashboard</a></div>
}

export default function App() {
  return <BrowserRouter><AuthProvider><AdminDataProvider><Suspense fallback={<div className="page-loading">Loading administrator workspace…</div>}><Routes>
    <Route path="/login" element={<LoginPage />} />
    <Route path="/" element={<RequireAdmin><AdminLayout /></RequireAdmin>}>
      <Route index element={<DashboardPage />} />
      <Route path="map" element={<BoholMapPage />} />
      <Route path="buses" element={<EntityManagementPage moduleKey="buses" />} />
      <Route path="routes" element={<EntityManagementPage moduleKey="routes" />} />
      <Route path="routes/:recordId" element={<RecordDetailPage />} />
      <Route path="users" element={<EntityManagementPage moduleKey="users" />} />
      <Route path="employees" element={<Navigate to="/users" replace />} />
      <Route path="schedules" element={<EntityManagementPage moduleKey="schedules" />} />
      <Route path="community-reports" element={<EntityManagementPage moduleKey="communityReports" />} />
      <Route path="announcements" element={<EntityManagementPage moduleKey="announcements" />} />
      <Route path="trips" element={<Navigate to="/schedules" replace />} />
      <Route path="trips/:recordId" element={<Navigate to="/schedules" replace />} />
      <Route path="fares" element={<FareManagementPage />} />
      <Route path="reports" element={<ReportsPage />} />
      <Route path="notifications" element={<NotificationsPage />} />
      <Route path="activity-logs" element={<EntityManagementPage moduleKey="activity" />} />
      <Route path="settings" element={<SettingsPage />} />
      <Route path="*" element={<NotFoundPage />} />
    </Route>
    <Route path="*" element={<Navigate to="/" replace />} />
  </Routes></Suspense><Toaster position="top-right" toastOptions={{ duration: 3000, className: 'app-toast' }} /></AdminDataProvider></AuthProvider></BrowserRouter>
}
