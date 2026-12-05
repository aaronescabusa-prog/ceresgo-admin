import { Activity, BadgeDollarSign, Bell, BusFront, LayoutDashboard, Map, Megaphone, Route, Settings, Users, ChartNoAxesCombined, CalendarDays, MessageSquareWarning } from 'lucide-react'

export const adminNavGroups = [
  { label: 'OVERVIEW', items: [{ label: 'Dashboard', path: '/', icon: LayoutDashboard }, { label: 'Bohol Map', path: '/map', icon: Map }] },
  { label: 'OPERATIONS', items: [
    { label: 'Bus Management', path: '/buses', icon: BusFront },
    { label: 'Route Management', path: '/routes', icon: Route },
    { label: 'User Accounts', path: '/users', icon: Users },
    { label: 'Schedule Management', path: '/schedules', icon: CalendarDays },
    { label: 'Fare Management', path: '/fares', icon: BadgeDollarSign },
    { label: 'Community Reports', path: '/community-reports', icon: MessageSquareWarning },
    { label: 'Announcements', path: '/announcements', icon: Megaphone },
  ] },
  { label: 'INSIGHTS', items: [
    { label: 'Reports & Analytics', path: '/reports', icon: ChartNoAxesCombined },
    { label: 'Notifications', path: '/notifications', icon: Bell },
    { label: 'Activity Logs', path: '/activity-logs', icon: Activity },
  ] },
  { label: 'PREFERENCES', items: [{ label: 'Settings', path: '/settings', icon: Settings }] },
]
