import { Activity, BadgeDollarSign, Bell, BusFront, ClipboardCheck, LayoutDashboard, Route, Settings, Ticket, Users, ChartNoAxesCombined, CalendarDays } from 'lucide-react'

export const adminNavGroups = [
  { label: 'OVERVIEW', items: [{ label: 'Dashboard', path: '/', icon: LayoutDashboard }] },
  { label: 'OPERATIONS', items: [
    { label: 'Bus Management', path: '/buses', icon: BusFront },
    { label: 'Route Management', path: '/routes', icon: Route },
    { label: 'Employee Management', path: '/employees', icon: Users },
    { label: 'Trip Management', path: '/trips', icon: CalendarDays },
    { label: 'Fare Management', path: '/fares', icon: BadgeDollarSign },
    { label: 'Ticket Management', path: '/tickets', icon: Ticket },
    { label: 'Inspection Management', path: '/inspections', icon: ClipboardCheck },
  ] },
  { label: 'INSIGHTS', items: [
    { label: 'Reports & Analytics', path: '/reports', icon: ChartNoAxesCombined },
    { label: 'Notifications', path: '/notifications', icon: Bell },
    { label: 'Activity Logs', path: '/activity-logs', icon: Activity },
  ] },
  { label: 'PREFERENCES', items: [{ label: 'Settings', path: '/settings', icon: Settings }] },
]
