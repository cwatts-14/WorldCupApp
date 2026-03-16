-- ============================================================
-- Migration 002: Draft schema
-- Tracks every pick made during the snake draft
-- ============================================================

create type public.draft_status as enum (
  'pending',    -- not yet started (waiting for scheduled time)
  'active',     -- currently running
  'paused',     -- commissioner paused
  'complete'    -- all picks made
);

-- ============================================================
-- DRAFTS
-- One draft per league. Created when commissioner starts it.
-- ============================================================
create table public.drafts (
  id              uuid primary key default uuid_generate_v4(),
  league_id       uuid not null unique references public.leagues(id) on delete cascade,
  status          public.draft_status not null default 'pending',
  current_round   int not null default 1,
  current_pick    int not null default 1,   -- position within round (1-based)
  -- Which membership ID is on the clock right now
  on_the_clock_membership_id uuid references public.league_memberships(id),
  pick_deadline   timestamptz,              -- when current pick expires
  started_at      timestamptz,
  completed_at    timestamptz,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);

comment on table public.drafts is
  'State machine for a league draft. One row per league.';

create trigger set_drafts_updated_at
  before update on public.drafts
  for each row execute procedure public.set_updated_at();

-- ============================================================
-- DRAFT PICKS
-- Immutable record of every pick made
-- ============================================================
create table public.draft_picks (
  id              uuid primary key default uuid_generate_v4(),
  draft_id        uuid not null references public.drafts(id) on delete cascade,
  league_id       uuid not null references public.leagues(id) on delete cascade,
  membership_id   uuid not null references public.league_memberships(id) on delete cascade,
  user_id         uuid not null references public.profiles(id) on delete cascade,
  wc_team_id      uuid not null references public.wc_teams(id) on delete restrict,
  round           int not null,
  pick_number     int not null,  -- overall pick number (1, 2, 3, ...)
  was_auto_pick   boolean not null default false,
  picked_at       timestamptz not null default now(),
  -- Each team can only be drafted once per draft
  unique (draft_id, wc_team_id),
  -- Each player can't hold the same pick slot twice
  unique (draft_id, pick_number)
);

comment on table public.draft_picks is
  'Immutable log of every pick. Snake order reconstructable from round + pick_number.';

-- Index for "show me all picks for this league/user"
create index idx_draft_picks_league on public.draft_picks(league_id);
create index idx_draft_picks_user on public.draft_picks(user_id);
create index idx_draft_picks_team on public.draft_picks(wc_team_id);

-- ============================================================
-- HELPER: compute who picks next in snake order
--
-- Snake draft order for N players:
--   Round 1: 1, 2, 3, ..., N
--   Round 2: N, N-1, ..., 1
--   Round 3: 1, 2, ..., N   (etc.)
--
-- Given current_round and current_pick (position within round),
-- returns the draft_position of the next picker.
-- ============================================================
create or replace function public.snake_draft_position(
  p_round int,
  p_pick_in_round int
)
returns int language sql immutable as $$
  -- Odd rounds go forward, even rounds go backward
  -- p_pick_in_round is always 1-based
  select p_pick_in_round;
  -- Note: the actual reversal is handled by the API service which
  -- queries memberships ordered by draft_position asc/desc per round.
$$;
