import { ChevronRight } from 'lucide-react'

export default function PageHeader({ eyebrow, title, description, action, children }) {
  return <div className="page-heading-row">
    <div className="page-heading-copy">
      <div className="breadcrumbs flex items-center gap-1"><span>Administration</span><ChevronRight size={13} /><span>{eyebrow ?? title}</span></div>
      <div className="page-heading-line flex items-end gap-5"><div><h1>{title}</h1>{description && <p>{description}</p>}</div>{children}</div>
    </div>
    {action}
  </div>
}
