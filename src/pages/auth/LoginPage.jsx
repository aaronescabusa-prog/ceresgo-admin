import { useForm } from 'react-hook-form'
import { useNavigate } from 'react-router-dom'
import toast from 'react-hot-toast'
import { ArrowRight, LockKeyhole, ShieldCheck } from 'lucide-react'
import { useAuth } from '../../services/AuthContext'

export default function LoginPage() {
  const navigate = useNavigate()
  const { login } = useAuth()
  const { register, handleSubmit, formState: { errors, isSubmitting } } = useForm({ defaultValues: { email: 'juan.reyes@example.test', password: '' } })

  function onSubmit() {
    login()
    toast.success('Signed in to the CeresGo demo workspace.')
    navigate('/', { replace: true })
  }

  return <main className="login-page"><section className="login-brand-panel"><div className="login-brand"><span className="brand-mark">c</span><span>Ceres<span>Go</span></span></div><div className="login-brand-message"><span className="login-kicker">BOHOL OPERATIONS</span><h1>Keep your operation<br />moving forward.</h1><p>Manage buses, routes, schedules, fares, announcements, and community reports from one administrator workspace.</p></div><div className="login-legal">CeresGo Administrator Console <span>·</span> Demo environment</div></section><section className="login-form-panel"><div className="login-form-wrap"><div className="login-icon"><LockKeyhole size={19} /></div><h2>Administrator sign in</h2><p>Enter your account details to continue to the admin console.</p><form onSubmit={handleSubmit(onSubmit)}><label className="form-field"><span>Email address</span><input type="email" autoComplete="username" {...register('email', { required: 'Email is required', pattern: { value: /^\S+@\S+\.\S+$/, message: 'Enter a valid email address' } })} />{errors.email && <small className="field-error">{errors.email.message}</small>}</label><label className="form-field"><span>Password</span><input type="password" autoComplete="current-password" placeholder="Enter your password" {...register('password', { required: 'Password is required', minLength: { value: 6, message: 'Enter at least 6 characters' } })} />{errors.password && <small className="field-error">{errors.password.message}</small>}</label><button disabled={isSubmitting} type="submit" className="button button-primary login-submit">Sign in <ArrowRight size={16} /></button></form><div className="login-demo-note"><ShieldCheck size={16} /><span><b>Demo sign-in</b><small>This frontend uses mock authentication. Any valid email and a 6+ character password will continue.</small></span></div></div><div className="login-footer">Secure administrator access <span>·</span> CeresGo independent demo project</div></section></main>
}
