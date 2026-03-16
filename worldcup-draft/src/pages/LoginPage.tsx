import { useState, FormEvent } from 'react'
import { Link, useNavigate, useLocation } from 'react-router-dom'
import { supabase } from '@/lib/supabase'
import '@/styles/auth.css'

export default function LoginPage() {
  const navigate = useNavigate()
  const location = useLocation()
  const from = (location.state as { from?: { pathname: string } })?.from?.pathname ?? '/'

  const [email, setEmail]       = useState('')
  const [password, setPassword] = useState('')
  const [error, setError]       = useState('')
  const [loading, setLoading]   = useState(false)

  async function handleSubmit(e: FormEvent) {
    e.preventDefault()
    setError('')
    setLoading(true)
    const { error } = await supabase.auth.signInWithPassword({ email, password })
    if (error) {
      setError(error.message)
      setLoading(false)
    } else {
      navigate(from, { replace: true })
    }
  }

  return (
    <div className="auth-page">
      <div className="auth-brand">
        <div className="auth-brand-inner">
          <div className="auth-logo">🏆</div>
          <h1 className="auth-headline">WORLD<br />CUP<br />DRAFT</h1>
          <p className="auth-subline">2026 · Fantasy Tournament</p>
          <div className="auth-brand-stats">
            <div className="auth-stat">
              <span className="auth-stat-num">48</span>
              <span className="auth-stat-label">Teams</span>
            </div>
            <div className="auth-stat-divider" />
            <div className="auth-stat">
              <span className="auth-stat-num">104</span>
              <span className="auth-stat-label">Matches</span>
            </div>
            <div className="auth-stat-divider" />
            <div className="auth-stat">
              <span className="auth-stat-num">∞</span>
              <span className="auth-stat-label">Bragging rights</span>
            </div>
          </div>
        </div>
        <div className="auth-brand-grid" aria-hidden="true" />
      </div>

      <div className="auth-form-panel">
        <div className="auth-form-inner">
          <div className="auth-form-header">
            <span className="accent-line" />
            <h2 className="auth-form-title">Sign in</h2>
            <p className="auth-form-sub">
              New here? <Link to="/register">Create an account</Link>
            </p>
          </div>

          <form onSubmit={handleSubmit} noValidate>
            <div className="field">
              <label className="label" htmlFor="email">Email</label>
              <input
                id="email" type="email" className="input"
                placeholder="you@example.com"
                value={email} onChange={e => setEmail(e.target.value)}
                autoComplete="email" required
              />
            </div>
            <div className="field">
              <label className="label" htmlFor="password">Password</label>
              <input
                id="password" type="password" className="input"
                placeholder="••••••••"
                value={password} onChange={e => setPassword(e.target.value)}
                autoComplete="current-password" required
              />
            </div>

            {error && (
              <div className="auth-error" role="alert">
                <span className="auth-error-icon">!</span>
                {error}
              </div>
            )}

            <button
              type="submit"
              className="btn btn-primary btn-full btn-lg"
              disabled={loading || !email || !password}
            >
              {loading ? <span className="spinner spinner-sm" /> : 'Sign in'}
            </button>
          </form>

          <div className="auth-form-footer">
            <p className="text-muted text-sm">
              May the best drafter win.
            </p>
          </div>
        </div>
      </div>
    </div>
  )
}
