import { createContext, useContext } from 'react'
import { usePersistentState } from '../hooks/usePersistentState'
import {
  initialActivities,
  initialBuses,
  initialEmployees,
  initialFareRules,
  initialInspections,
  initialNotifications,
  initialRoutes,
  initialTickets,
  initialTrips,
} from '../data/mockData'

const AdminDataContext = createContext(null)

export function AdminDataProvider({ children }) {
  const [buses, setBuses] = usePersistentState('ceresgo.buses', initialBuses)
  const [routes, setRoutes] = usePersistentState('ceresgo.routes', initialRoutes)
  const [employees, setEmployees] = usePersistentState('ceresgo.employees', initialEmployees)
  const [trips, setTrips] = usePersistentState('ceresgo.trips', initialTrips)
  const [tickets, setTickets] = usePersistentState('ceresgo.tickets', initialTickets)
  const [fareRules, setFareRules] = usePersistentState('ceresgo.fareRules', initialFareRules)
  const [inspections, setInspections] = usePersistentState('ceresgo.inspections', initialInspections)
  const [activities, setActivities] = usePersistentState('ceresgo.activities', initialActivities)
  const [notifications, setNotifications] = usePersistentState('ceresgo.notifications', initialNotifications)
  const value = { buses, setBuses, routes, setRoutes, employees, setEmployees, trips, setTrips, fareRules, setFareRules, tickets, setTickets, inspections, setInspections, activities, setActivities, notifications, setNotifications }

  return <AdminDataContext.Provider value={value}>{children}</AdminDataContext.Provider>
}

// eslint-disable-next-line react-refresh/only-export-components
export function useAdminData() {
  const context = useContext(AdminDataContext)
  if (!context) throw new Error('useAdminData must be used within AdminDataProvider')
  return context
}
