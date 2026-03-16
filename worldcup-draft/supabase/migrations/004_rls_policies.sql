-- ============================================================
-- Migration 004: Row Level Security
-- Ensures users can only read/write their own data
-- ============================================================

-- Enable RLS on all tables
alter table public.profiles            enable row level security;
alter table public.leagues             enable row level security;
alter table public.league_memberships  enable row level security;
alter table public.drafts              enable row level security;
alter table public.draft_picks         enable row level security;
alter table public.matches             enable row level security;
alter table public.team_point_events   enable row level security;
alter table public.player_standings    enable row level security;
alter table public.wc_teams            enable row level security;

-- ============================================================
-- wc_teams — public read, no writes from client
-- ============================================================
create policy "wc_teams: anyone can read"
  on public.wc_teams for select using (true);

-- ============================================================
-- profiles
-- ============================================================
create policy "profiles: public read"
  on public.profiles for select using (true);

create policy "profiles: own write"
  on public.profiles for update
  using (auth.uid() = id);

-- ============================================================
-- leagues
-- ============================================================
-- Anyone logged in can read leagues they are a member of,
-- plus open leagues (so they can browse to join)
create policy "leagues: members can read"
  on public.leagues for select
  using (
    status = 'open'
    or exists (
      select 1 from public.league_memberships lm
      where lm.league_id = id and lm.user_id = auth.uid()
    )
  );

create policy "leagues: authenticated users can create"
  on public.leagues for insert
  with check (auth.uid() = commissioner_id);

create policy "leagues: commissioner can update"
  on public.leagues for update
  using (auth.uid() = commissioner_id);

-- ============================================================
-- league_memberships
-- ============================================================
create policy "memberships: members can read"
  on public.league_memberships for select
  using (
    user_id = auth.uid()
    or exists (
      select 1 from public.league_memberships lm2
      where lm2.league_id = league_id and lm2.user_id = auth.uid()
    )
  );

create policy "memberships: join own"
  on public.league_memberships for insert
  with check (auth.uid() = user_id);

create policy "memberships: leave own"
  on public.league_memberships for delete
  using (auth.uid() = user_id);

-- ============================================================
-- drafts
-- ============================================================
create policy "drafts: league members can read"
  on public.drafts for select
  using (
    exists (
      select 1 from public.league_memberships lm
      where lm.league_id = drafts.league_id and lm.user_id = auth.uid()
    )
  );
-- Writes to drafts happen via service role only (API functions)

-- ============================================================
-- draft_picks
-- ============================================================
create policy "draft_picks: league members can read"
  on public.draft_picks for select
  using (
    exists (
      select 1 from public.league_memberships lm
      where lm.league_id = draft_picks.league_id and lm.user_id = auth.uid()
    )
  );
-- Inserts happen via service role only (API validates pick legality)

-- ============================================================
-- matches — public read
-- ============================================================
create policy "matches: anyone can read"
  on public.matches for select using (true);

-- ============================================================
-- team_point_events — public read
-- ============================================================
create policy "team_point_events: anyone can read"
  on public.team_point_events for select using (true);

-- ============================================================
-- player_standings
-- ============================================================
create policy "player_standings: league members can read"
  on public.player_standings for select
  using (
    exists (
      select 1 from public.league_memberships lm
      where lm.league_id = player_standings.league_id and lm.user_id = auth.uid()
    )
  );
