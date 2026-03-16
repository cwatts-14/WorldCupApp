import { useState, FormEvent } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { supabase } from '@/lib/supabase'
import '@/styles/auth.css'

export default function RegisterPage() {
  const navigate = useNavigate()

  const [email, setEmail]         = useState('')
  const [username, setUsername]   = useState('')
  const [password, setPassword]   = useState('')
  const [confirm, setConfirm]     = useState('')
  const [error, setError]         = useState('')
  const [loading, setLoading]     = useState(false)

  function validate() {
    if (!email || !username || !password) return 'All fields are required.'
    if (username.length < 3) return 'Username must be at least 3 characters.'
    if (!/^[a-zA-Z0-9_]+$/.test(username)) return 'Username can only contain letters, numbers, and underscores.'
    if (password.length < 8) return 'Password must be at least 8 characters.'
    if (password !== confirm) return 'Passwords do not match.'
    return null
  }

  async function handleSubmit(e: FormEvent) {
    e.preventDefault()
    setError('')
    const validationError = validate()
    if (validationError) { setError(validationError); return }

    setLoading(true)

    // Check username availability
    const { data: existing } = await supabase
      .from('profiles')
      .select('id')
      .eq('username', username.toLowerCase())
      .maybeSingle()

    if (existing) {
      setError('That username is already taken.')
      setLoading(false)
      return
    }

    const { error: signUpError } = await supabase.auth.signUp({
      email,
      password,
      options: {
        data: { username: username.toLowerCase() },
      },
    })

    if (signUpError) {
      setError(signUpError.message)
      setLoading(false)
      return
    }

    // Update the auto-created profile with the chosen username
    const { data: { user } } = await supabase.auth.getUser()
    if (user) {
      await supabase
        .from('profiles')
        .update({ username: username.toLowerCase(), display_name: username })
        .eq('id', user.id)
    }

    navigate('/', { replace: true })
  }

  const passwordsMatch = confirm.length > 0 && password === confirm

  return (
    <div className="auth-page">
      <div className="auth-brand">
        <div className="auth-brand-inner">
          <div className="auth-logo">🏆</div>
          <h1 className="auth-headline">JOIN<br />THE<br />DRAFT</h1>
          <p className="auth-subline">2026 · Fantasy Tournament</p>
          <div className="auth-checklist">
            <div className="auth-check">
              <span className="auth-check-icon">⚽</span>
              <span>Snake draft — pick your teams</span>
            </div>
            <div className="auth-check">
              <span className="auth-check-icon">📈</span>
              <span>Score points as your teams advance</span>
            </div>
            <div className="auth-check">
              <span className="auth-check-icon">🥇</span>
              <span>Win your league, claim glory</span>
            </div>
          </div>
        </div>
        <div className="auth-brand-grid" aria-hidden="true" />
      </div>

      <div className="auth-form-panel">
        <div className="auth-form-inner">
          <div className="auth-form-header">
            <span className="accent-line" />
            <h2 className="auth-form-title">Create account</h2>
            <p className="auth-form-sub">
              Already have one? <Link to="/login">Sign in</Link>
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
              <label className="label" htmlFor="username">Username</label>
              <input
                id="username" type="text" className="input"
                placeholder="e.g. golazo_king"
                value={username} onChange={e => setUsername(e.target.value)}
                autoComplete="username" required
              />
              <span className="text-xs text-muted" style={{ marginTop: '4px' }}>
                Letters, numbers, underscores only. This is your public name.
              </span>
            </div>

            <div className="field">
              <label className="label" htmlFor="password">Password</label>
              <input
                id="password" type="password" className="input"
                placeholder="Min. 8 characters"
                value={password} onChange={e => setPassword(e.target.value)}
                autoComplete="new-password" required
              />
            </div>

            <div className="field">
              <label className="label" htmlFor="confirm">
                Confirm password
                {confirm.length > 0 && (
                  <span style={{ marginLeft: '8px', color: passwordsMatch ? 'var(--green)' : 'var(--red)', fontSize: '11px' }}>
                    {passwordsMatch ? '✓ match' : '✗ no match'}
                  </span>
                )}
              </label>
              <input
                id="confirm" type="password" className="input"
                placeholder="••••••••"
                value={confirm} onChange={e => setConfirm(e.target.value)}
                autoComplete="new-password" required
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
              disabled={loading || !email || !username || !password || !confirm}
            >
              {loading ? <span className="spinner spinner-sm" /> : 'Create account'}
            </button>
          </form>

          <div className="auth-form-footer">
            <p className="text-muted text-sm">
              Free to play. No ads. Pure competition.
            </p>
          </div>
        </div>
      </div>
    </div>
  )
}
