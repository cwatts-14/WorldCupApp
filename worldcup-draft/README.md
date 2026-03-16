# World Cup Draft 2026 ⚽🏆

A real-time fantasy draft game for the 2026 FIFA World Cup.
Pick teams, score points, beat your league.

## Tech Stack

| Layer | Technology |
|---|---|
| Frontend | React 18 + TypeScript + Vite |
| Routing | React Router v6 |
| State | Zustand |
| Backend | Vercel Serverless Functions (Node/TypeScript) |
| Database | Supabase (PostgreSQL) |
| Auth | Supabase Auth |
| Real-time | Supabase Realtime |
| Hosting | Vercel + Supabase |

---

## Getting Started

### 1. Clone & install

```bash
git clone https://github.com/your-org/worldcup-draft.git
cd worldcup-draft
npm install
```

### 2. Create a Supabase project

1. Go to [supabase.com](https://supabase.com) → New project
2. Note your **Project URL** and **anon key** from Settings → API
3. Also grab your **service role key** (keep this secret)

### 3. Set up environment variables

```bash
cp .env.example .env.local
```

Fill in `.env.local`:

```
VITE_SUPABASE_URL=https://your-ref.supabase.co
VITE_SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
FOOTBALL_DATA_API_KEY=your-key   # free at football-data.org
```

### 4. Run database migrations

**Option A — Supabase CLI (recommended)**

```bash
# Install CLI
npm install -g supabase

# Link to your project
supabase login
supabase link --project-ref your-project-ref

# Push all migrations
supabase db push
```

**Option B — Supabase SQL Editor**

Run each file in order in the Supabase dashboard SQL Editor:
1. `supabase/migrations/001_core_schema.sql`
2. `supabase/migrations/002_draft_schema.sql`
3. `supabase/migrations/003_matches_scoring.sql`
4. `supabase/migrations/004_rls_policies.sql`
5. `supabase/migrations/005_seed_teams.sql`

### 5. Generate TypeScript types (optional but recommended)

```bash
npm run db:types
```

This overwrites `src/types/database.ts` with fully generated types from your schema.

### 6. Start the dev server

```bash
npm run dev
# → http://localhost:3000
```

---

## Project Structure

```
worldcup-draft/
├── api/                        # Vercel serverless functions
│   ├── _lib/
│   │   └── supabaseAdmin.ts    # Server-side Supabase client
│   ├── leagues/                # League CRUD endpoints
│   ├── draft/                  # Draft engine endpoints
│   ├── scoring/                # Score recalculation
│   └── matches/                # Match result ingestion
│
├── src/
│   ├── components/
│   │   ├── auth/               # Login, Register forms
│   │   ├── league/             # Lobby, league cards
│   │   ├── draft/              # Draft room, pick board, timer
│   │   ├── dashboard/          # My teams, standings
│   │   └── shared/             # Nav, ProtectedRoute, UI primitives
│   ├── pages/                  # Route-level page components
│   ├── hooks/                  # Custom React hooks
│   ├── lib/
│   │   ├── supabase.ts         # Supabase client singleton
│   │   └── auth/
│   │       └── AuthProvider.tsx
│   ├── types/
│   │   └── database.ts         # DB types (auto-generated)
│   └── styles/
│       └── globals.css
│
├── supabase/
│   ├── config.toml
│   └── migrations/
│       ├── 001_core_schema.sql
│       ├── 002_draft_schema.sql
│       ├── 003_matches_scoring.sql
│       ├── 004_rls_policies.sql
│       └── 005_seed_teams.sql
│
├── .env.example
├── vercel.json
├── vite.config.ts
└── package.json
```

---

## Database Schema

```
profiles          ← extends auth.users
wc_teams          ← 48 WC 2026 teams (seeded)
leagues           ← fantasy leagues
league_memberships← who's in each league
drafts            ← draft state machine (one per league)
draft_picks       ← immutable pick log
matches           ← WC match schedule + results
team_point_events ← per-team point log (win, draw, advance...)
player_standings  ← cached leaderboard (refreshed after each match)
```

### Scoring Rules

| Event | Points |
|---|---|
| Win | 3 |
| Draw | 1 |
| Loss | 0 |
| Advance (any round) | 1 |
| Championship victory | 2 |

---

## Deployment

### Deploy to Vercel

```bash
npm install -g vercel
vercel

# Set environment variables in Vercel dashboard:
# VITE_SUPABASE_URL
# VITE_SUPABASE_ANON_KEY
# SUPABASE_SERVICE_ROLE_KEY
# FOOTBALL_DATA_API_KEY
```

### Enable Supabase Realtime

In your Supabase dashboard → Database → Replication:
- Enable `drafts` table
- Enable `draft_picks` table
- Enable `player_standings` table

---

## Build Phases

- [x] **Phase 1** — Scaffold, Supabase setup, DB schema ← *you are here*
- [ ] **Phase 2** — Auth: register, login, sessions
- [ ] **Phase 3** — League management
- [ ] **Phase 4** — Snake draft engine + real-time room
- [ ] **Phase 5** — Match ingestion + scoring engine
- [ ] **Phase 6** — Dashboard + standings UI
- [ ] **Phase 7** — Deploy + harden

---

## License

MIT
