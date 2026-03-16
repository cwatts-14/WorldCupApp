import { ReactNode } from 'react'
import { Link, useNavigate, useLocation } from 'react-router-dom'
import { useAuth } from '@/lib/auth/AuthProvider'
import '@/styles/shell.css'

interface AppShellProps {
  children: ReactNode
}

export function AppShell({ children }: AppShellProps) {
  const { profile, signOut } = useAuth()
  const navigate = useNavigate()
  const location = useLocation()

  async function handleSignOut() {
    await signOut()
    navigate('/login')
  }

  return (
    <div className="shell">
      <header className="shell-header">
        <div className="shell-header-inner">
          {/* Logo */}
          <Link to="/" className="shell-logo">
            <span className="shell-logo-icon">🏆</span>
            <span className="shell-logo-text">WC Draft <span className="shell-logo-year">2026</span></span>
          </Link>

          {/* Nav links */}
          <nav className="shell-nav">
            <NavLink to="/" label="Leagues" active={location.pathname === '/'} />
          </nav>

          {/* User menu */}
          <div className="shell-user">
            <div className="shell-avatar">
              {profile?.display_name?.[0]?.toUpperCase() ?? '?'}
            </div>
            <span className="shell-username">
              {profile?.username ?? '...'}
            </span>
            <button
              className="btn btn-ghost btn-sm"
              onClick={handleSignOut}
            >
              Sign out
            </button>
          </div>
        </div>
      </header>

      <main className="shell-main">
        {children}
      </main>

      <footer className="shell-footer">
        <div className="shell-footer-inner">
          <span className="text-muted text-xs">
            World Cup Draft 2026 · For entertainment purposes
          </span>
          <span className="text-muted text-xs">
            ⚽ Built with Supabase + React
          </span>
        </div>
      </footer>
    </div>
  )
}

function NavLink({ to, label, active }: { to: string; label: string; active: boolean }) {
  return (
    <Link to={to} className={`shell-nav-link ${active ? 'shell-nav-link--active' : ''}`}>
      {label}
    </Link>
  )
}
