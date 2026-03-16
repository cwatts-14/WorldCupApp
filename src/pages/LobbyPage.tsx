import { useAuth } from '@/lib/auth/AuthProvider'
import '@/styles/lobby.css'

export default function LobbyPage() {
  const { profile } = useAuth()

  return (
    <div className="lobby-page">
      <div className="container">
        <div className="lobby-hero">
          <span className="accent-line" />
          <h1 className="lobby-title">
            Welcome back,<br />
            <span className="lobby-title-name">{profile?.display_name ?? profile?.username ?? '...'}</span>
          </h1>
          <p className="lobby-subtitle">
            Your leagues will appear here. Phase 3 coming next.
          </p>
        </div>

        <div className="lobby-empty">
          <div className="lobby-empty-icon">⚽</div>
          <h3>No leagues yet</h3>
          <p>Create a league or join one with an invite code to get started.</p>
          <div className="flex gap-1" style={{ justifyContent: 'center', marginTop: '1.5rem' }}>
            <button className="btn btn-primary" disabled>Create league</button>
            <button className="btn btn-ghost" disabled>Join with code</button>
          </div>
          <p className="text-xs text-muted" style={{ marginTop: '1rem' }}>
            League management coming in Phase 3
          </p>
        </div>
      </div>
    </div>
  )
}
