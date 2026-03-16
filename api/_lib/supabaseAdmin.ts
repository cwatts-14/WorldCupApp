import { createClient } from '@supabase/supabase-js'

// Server-side client — uses service role key, bypasses RLS
// NEVER import this into frontend code
export function getAdminClient() {
  const url  = process.env.VITE_SUPABASE_URL
  const key  = process.env.SUPABASE_SERVICE_ROLE_KEY

  if (!url || !key) {
    throw new Error('Missing SUPABASE_SERVICE_ROLE_KEY on server')
  }

  return createClient(url, key, {
    auth: { persistSession: false },
  })
}

// Helper: extract and verify caller's JWT from Authorization header
// Returns the user's UUID or throws
export async function requireAuth(req: { headers: Record<string, string | undefined> }) {
  const authHeader = req.headers['authorization'] ?? ''
  const token = authHeader.replace('Bearer ', '').trim()

  if (!token) throw new Error('Unauthorized: missing token')

  const supabase = getAdminClient()
  const { data: { user }, error } = await supabase.auth.getUser(token)

  if (error || !user) throw new Error('Unauthorized: invalid token')
  return user
}
