import { useEffect } from 'react'
import { useForm } from 'react-hook-form'
import Modal from '../ui/Modal'

function Field({ field, register, errors }) {
  const commonProps = { id: field.name, ...register(field.name, { required: field.required ? `${field.label} is required` : false, min: field.min !== undefined ? { value: field.min, message: `Must be at least ${field.min}` } : undefined, pattern: field.type === 'email' ? { value: /^\S+@\S+\.\S+$/, message: 'Enter a valid email address' } : undefined }) }
  return <label className={`form-field ${field.wide ? 'form-field-wide' : ''}`} htmlFor={field.name}>
    <span>{field.label}{field.required && <i> *</i>}</span>
    {field.type === 'select' ? <select {...commonProps}><option value="">Select {field.label.toLowerCase()}</option>{field.options.map((option) => <option key={option} value={option}>{option}</option>)}</select>
      : field.type === 'textarea' ? <textarea rows={3} placeholder={field.placeholder ?? ''} {...commonProps} />
        : <input type={field.type ?? 'text'} placeholder={field.placeholder ?? ''} min={field.min} {...commonProps} />}
    {errors[field.name] && <small className="field-error">{errors[field.name].message}</small>}
  </label>
}

export default function RecordFormModal({ title, description, fields, initialValues, onClose, onSubmit, submitLabel = 'Save changes' }) {
  const { register, handleSubmit, reset, formState: { errors, isSubmitting } } = useForm({ defaultValues: initialValues ?? {} })
  useEffect(() => { reset(initialValues ?? {}) }, [initialValues, reset])

  return <Modal title={title} description={description} onClose={onClose} size="large">
    <form onSubmit={handleSubmit(onSubmit)}>
      <div className="form-grid">{fields.map((field) => <Field key={field.name} field={field} register={register} errors={errors} />)}</div>
      <div className="form-demo-note">Demo workspace · Saving updates this browser session only.</div>
      <div className="modal-actions"><button type="button" className="button button-secondary" onClick={onClose}>Cancel</button><button disabled={isSubmitting} className="button button-primary" type="submit">{submitLabel}</button></div>
    </form>
  </Modal>
}
