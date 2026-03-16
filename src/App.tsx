import { Routes, Route, Navigate } from 'react-router-dom'
import { AuthProvider } from '@/lib/auth/AuthProvider'
import { ProtectedRoute } from '@/components/shared/ProtectedRoute'

// Pages (filled in during Phase 2+)
import LoginPage from '@/pages/LoginPage'
import RegisterPage from '@/pages/RegisterPage'
import LobbyPage from '@/pages/LobbyPage'
import LeaguePage from '@/pages/LeaguePage'
import DraftRoomPage from '@/pages/DraftRoomPage'
import DashboardPage from '@/pages/DashboardPage'

export default function App() {
  return (
    <AuthProvider>
      <Routes>
        {/* Public routes */}
        <Route path="/login"    element={<LoginPage />} />
        <Route path="/register" element={<RegisterPage />} />

        {/* Protected routes — require login */}
        <Route element={<ProtectedRoute />}>
          <Route path="/"                        element={<LobbyPage />} />
          <Route path="/league/:leagueId"        element={<LeaguePage />} />
          <Route path="/league/:leagueId/draft"  element={<DraftRoomPage />} />
          <Route path="/league/:leagueId/dashboard" element={<DashboardPage />} />
        </Route>

        {/* Catch-all */}
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </AuthProvider>
  )
}
