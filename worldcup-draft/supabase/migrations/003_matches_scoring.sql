-- ============================================================
-- Migration 003: Matches & scoring schema
-- World Cup matches, results, and per-player point totals
-- ============================================================

create type public.match_stage as enum (
  'group',          -- Group stage match
  'round_of_32',    -- Round of 32 (2026 has 48 teams → extra round)
  'round_of_16',
  'quarterfinal',
  'semifinal',
  'third_place',
  'final'
);

create type public.match_status as enum (
  'scheduled',
  'live',
  'finished',
  'postponed',
  'cancelled'
);

-- ============================================================
-- MATCHES
-- Every World Cup match, populated by the ingestion service
-- ============================================================
create table public.matches (
  id              uuid primary key default uuid_generate_v4(),
  external_id     text unique,    -- ID from football-data.org
  home_team_id    uuid references public.wc_teams(id) on delete set null,
  away_team_id    uuid references public.wc_teams(id) on delete set null,
  stage           public.match_stage not null,
  group_name      char(1),        -- only for group stage
  scheduled_at    timestamptz not null,
  status          public.match_status not null default 'scheduled',
  home_score      int,
  away_score      int,
  -- Penalty shootout (used in knockout only)
  home_penalties  int,
  away_penalties  int,
  -- Which team advanced (knockout rounds)
  winner_team_id  uuid references public.wc_teams(id) on delete set null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);

comment on table public.matches is
  'All 2026 World Cup matches. Ingested from external API.';

create index idx_matches_home_team on public.matches(home_team_id);
create index idx_matches_away_team on public.matches(away_team_id);
create index idx_matches_stage on public.matches(stage);
create index idx_matches_status on public.matches(status);

create trigger set_matches_updated_at
  before update on public.matches
  for each row execute procedure public.set_updated_at();

-- ============================================================
-- TEAM POINTS LOG
-- Per-team, per-match point events. Source of truth for scoring.
-- ============================================================
create type public.point_event_type as enum (
  'win',
  'draw',
  'loss',
  'advance_group',    -- team advances from group stage
  'advance_r32',      -- advances from round of 32
  'advance_r16',
  'advance_qf',
  'advance_sf',
  'championship'      -- wins the World Cup
);

create table public.team_point_events (
  id            uuid primary key default uuid_generate_v4(),
  wc_team_id    uuid not null references public.wc_teams(id) on delete cascade,
  match_id      uuid references public.matches(id) on delete cascade,
  event_type    public.point_event_type not null,
  points        int not null,
  occurred_at   timestamptz not null default now()
);

comment on table public.team_point_events is
  'Immutable log of every point event per WC team. Sum = team total.';

create index idx_team_point_events_team on public.team_point_events(wc_team_id);

-- ============================================================
-- PLAYER STANDINGS
-- Materialized per-league, per-user totals.
-- Recalculated by scoring service after each match result.
-- ============================================================
create table public.player_standings (
  id            uuid primary key default uuid_generate_v4(),
  league_id     uuid not null references public.leagues(id) on delete cascade,
  user_id       uuid not null references public.profiles(id) on delete cascade,
  total_points  int not null default 0,
  rank          int,              -- computed and stored for fast leaderboard reads
  last_updated  timestamptz not null default now(),
  unique (league_id, user_id)
);

comment on table public.player_standings is
  'Cached leaderboard row per player per league. Refreshed by scoring job.';

create index idx_player_standings_league on public.player_standings(league_id, rank);

-- ============================================================
-- POINT CONSTANTS VIEW
-- Single source of truth for the scoring rules.
-- Change values here and the scoring service picks them up.
-- ============================================================
create view public.scoring_rules as
select *
from (values
  ('win'::public.point_event_type,         3),
  ('draw'::public.point_event_type,        1),
  ('loss'::public.point_event_type,        0),
  ('advance_group'::public.point_event_type, 1),
  ('advance_r32'::public.point_event_type,   1),
  ('advance_r16'::public.point_event_type,   1),
  ('advance_qf'::public.point_event_type,    1),
  ('advance_sf'::public.point_event_type,    1),
  ('championship'::public.point_event_type,  2)
) as t(event_type, points);

comment on view public.scoring_rules is
  'Canonical point values per event type. Scoring service reads these.';

-- ============================================================
-- FUNCTION: calculate_player_points
-- Returns total points for a user in a league by summing
-- point events for all of that user's drafted teams.
-- ============================================================
create or replace function public.calculate_player_points(
  p_league_id uuid,
  p_user_id   uuid
)
returns int language sql stable as $$
  select coalesce(sum(tpe.points), 0)::int
  from public.draft_picks dp
  join public.team_point_events tpe on tpe.wc_team_id = dp.wc_team_id
  where dp.league_id = p_league_id
    and dp.user_id   = p_user_id;
$$;

-- ============================================================
-- FUNCTION: refresh_league_standings
-- Recalculates and upserts all player_standings for a league.
-- Called by the scoring service after each match result.
-- ============================================================
create or replace function public.refresh_league_standings(p_league_id uuid)
returns void language plpgsql as $$
begin
  -- Upsert totals
  insert into public.player_standings (league_id, user_id, total_points, last_updated)
  select
    p_league_id,
    lm.user_id,
    public.calculate_player_points(p_league_id, lm.user_id),
    now()
  from public.league_memberships lm
  where lm.league_id = p_league_id
  on conflict (league_id, user_id)
  do update set
    total_points = excluded.total_points,
    last_updated = excluded.last_updated;

  -- Update ranks (dense rank, ties share a rank)
  update public.player_standings ps
  set rank = ranked.new_rank
  from (
    select
      user_id,
      dense_rank() over (order by total_points desc) as new_rank
    from public.player_standings
    where league_id = p_league_id
  ) ranked
  where ps.league_id = p_league_id
    and ps.user_id = ranked.user_id;
end;
$$;
