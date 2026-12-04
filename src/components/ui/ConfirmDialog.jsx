import { AlertTriangle } from 'lucide-react'
import Modal from './Modal'

export default function ConfirmDialog({ title, message, confirmLabel = 'Confirm', danger = false, onCancel, onConfirm }) {
  return <Modal title={title} onClose={onCancel} size="small">
    <div className="confirm-content"><span className={`confirm-icon ${danger ? 'danger' : ''}`}><AlertTriangle size={20} /></span><p>{message}</p></div>
    <div className="modal-actions"><button className="button button-secondary" onClick={onCancel}>Cancel</button><button className={`button ${danger ? 'button-danger' : 'button-primary'}`} onClick={onConfirm}>{confirmLabel}</button></div>
  </Modal>
}
