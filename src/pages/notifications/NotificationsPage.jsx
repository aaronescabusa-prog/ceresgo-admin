import { useState } from 'react'
import toast from 'react-hot-toast'
import { Bell, CheckCheck, CircleDot, ClipboardCheck, CreditCard, Truck, Users } from 'lucide-react'
import PageHeader from '../../components/ui/PageHeader'
import { useAdminData } from '../../services/AdminDataContext'

const notificationIcons = { Inspection: ClipboardCheck, Fleet: Truck, Trip: Bell, Fare: CreditCard, Employee: Users }

export default function NotificationsPage() {
  const { notifications, setNotifications } = useAdminData()
  const [filter, setFilter] = useState('All')
  const unreadCount = notifications.filter((notification) => !notification.read).length
  const shown = notifications.filter((notification) => filter === 'All' || (filter === 'Unread' ? !notification.read : notification.category === filter))

  function markRead(id) {
    setNotifications(notifications.map((notification) => notification.id === id ? { ...notification, read: true } : notification))
    toast.success('Notification marked as read.')
  }

  return <>
    <PageHeader title="Notifications" description="Stay up to date with important operational and administrative events." action={<button className="button button-secondary" disabled={!unreadCount} onClick={() => { setNotifications(notifications.map((notification) => ({ ...notification, read: true }))); toast.success('All notifications marked as read.') }}><CheckCheck size={15} />Mark all as read</button>} />
    <div className="demo-data-note"><span className="demo-note-dot" /><span>Notifications shown here are sample workspace activity.</span></div>
    <div className="notification-layout"><section className="panel notifications-panel"><div className="notification-tabs">{['All', 'Unread', 'Inspection', 'Fleet', 'Trip', 'Fare', 'Employee'].map((item) => <button key={item} className={filter === item ? 'active' : ''} onClick={() => setFilter(item)}>{item}{item === 'Unread' && unreadCount > 0 && <i>{unreadCount}</i>}</button>)}</div><div className="notification-list">{shown.map((notification) => { const Icon = notificationIcons[notification.category] ?? Bell; return <article className={`notification-item ${notification.read ? 'read' : 'unread'}`} key={notification.id}><span className={`notification-item-icon category-${notification.category.toLowerCase()}`}><Icon size={17} /></span><div className="notification-copy"><div className="notification-title-row"><b>{notification.title}</b>{!notification.read && <CircleDot size={11} className="unread-indicator" />}</div><p>{notification.detail}</p><div className="notification-meta"><span>{notification.category}</span><time>{notification.time}</time></div></div>{!notification.read && <button className="mark-read-button" onClick={() => markRead(notification.id)}>Mark read</button>}</article> })}{shown.length === 0 && <div className="notifications-empty"><Bell size={24} /><b>You’re all caught up</b><span>No notifications in this view.</span></div>}</div><div className="notification-footer">Showing {shown.length} of {notifications.length} notifications</div></section><aside className="panel notification-summary"><div className="notification-summary-icon"><Bell size={20} /></div><h2>Notification center</h2><p>Important updates from trips, fleet activity, and administrative reviews appear here.</p><div className="notification-count-row"><span>Unread</span><b>{unreadCount}</b></div><div className="notification-count-row"><span>Total notifications</span><b>{notifications.length}</b></div><div className="notification-summary-note">Demo mode · Changes to read status are saved to this browser only.</div></aside></div>
  </>
}
