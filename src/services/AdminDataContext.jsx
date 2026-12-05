import { createContext, useContext, useEffect } from 'react'
import { usePersistentState } from '../hooks/usePersistentState'
import { initialActivities, initialAnnouncements, initialBuses, initialCommunityReports, initialFareRules, initialNotifications, initialRoutes, initialSchedules, initialUsers } from '../data/mockData'

const AdminDataContext = createContext(null)

export function AdminDataProvider({ children }) {
  const [buses, setBuses] = usePersistentState('ceresgo.buses', initialBuses)
  const [routes, setRoutes] = usePersistentState('ceresgo.routes', initialRoutes)
  const [users, setUsers] = usePersistentState('ceresgo.users', initialUsers)
  const [announcements, setAnnouncements] = usePersistentState('ceresgo.announcements', initialAnnouncements)
  const [communityReports, setCommunityReports] = usePersistentState('ceresgo.communityReports', initialCommunityReports)
  const [schedules, setSchedules] = usePersistentState('ceresgo.schedules', initialSchedules)
  const [fareRules, setFareRules] = usePersistentState('ceresgo.fareRules', initialFareRules)
  const [activities, setActivities] = usePersistentState('ceresgo.v1_2.activities', initialActivities)
  const [notifications, setNotifications] = usePersistentState('ceresgo.v1_2.notifications', initialNotifications)

  useEffect(() => {
    if (buses.some((bus) => bus.type === 'Ordinary')) {
      setBuses(buses.map((bus) => bus.type === 'Ordinary'
        ? { ...bus, type: 'Non-air-conditioned' }
        : bus))
    }
  }, [buses, setBuses])

  const value = { buses, setBuses, routes, setRoutes, users, setUsers, announcements, setAnnouncements, communityReports, setCommunityReports, schedules, setSchedules, fareRules, setFareRules, activities, setActivities, notifications, setNotifications }

  return <AdminDataContext.Provider value={value}>{children}</AdminDataContext.Provider>
}

// eslint-disable-next-line react-refresh/only-export-components
export function useAdminData() {
  const context = useContext(AdminDataContext)
  if (!context) throw new Error('useAdminData must be used within AdminDataProvider')
  return context
}
