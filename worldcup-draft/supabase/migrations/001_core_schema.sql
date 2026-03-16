-- ============================================================
-- Migration 001: Core schema
-- Users, leagues, world cup teams
-- ============================================================

-- Enable UUID generation
create extension if not exists "uuid-ossp";
create extension if not exists "pgcrypto";

-- ============================================================
-- PROFILES
-- Extends Supabase auth.users with app-specific fields
-- ============================================================
create table public.profiles (
  id           uuid primary key references auth.users(id) on delete cascade,
  username     text unique not null,
  display_name text,
  avatar_url   text,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

comment on table public.profiles is
  'App-level user profiles linked to Supabase auth.users.';

-- Auto-create profile on signup
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles (id, username, display_name)
  values (
    new.id,
    -- Default username: part of email before @
    split_part(new.email, '@', 1),
    split_part(new.email, '@', 1)
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- ============================================================
-- WORLD CUP TEAMS
-- The 32 teams in the 2026 World Cup (seeded at migration time)
-- ============================================================
create table public.wc_teams (
  id           uuid primary key default uuid_generate_v4(),
  name         text not null unique,
  country_code char(3) not null unique,  -- ISO 3166-1 alpha-3
  group_name   char(1),                  -- A–L (set when groups drawn)
  flag_url     text,
  fifa_ranking int,
  created_at   timestamptz not null default now()
);

comment on table public.wc_teams is
  '32 World Cup 2026 teams. group_name populated after draw.';

-- ============================================================
-- LEAGUES
-- A fantasy league that a commissioner creates
-- ============================================================
create type public.league_status as enum (
  'open',       -- accepting members, draft not started
  'drafting',   -- draft in progress
  'active',     -- tournament underway, scoring live
  'complete'    -- tournament over
);

create table public.leagues (
  id             uuid primary key default uuid_generate_v4(),
  name           text not null,
  invite_code    text not null unique default upper(substring(gen_random_uuid()::text, 1, 8)),
  commissioner_id uuid not null references public.profiles(id) on delete restrict,
  status         public.league_status not null default 'open',
  max_members    int not null default 8 check (max_members between 2 and 32),
  -- Draft settings
  draft_scheduled_at  timestamptz,
  draft_pick_timeout  int not null default 90,  -- seconds per pick
  teams_per_member    int not null default 4,   -- how many WC teams each player drafts
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

comment on table public.leagues is
  'A fantasy league. One commissioner, up to max_members players.';

-- ============================================================
-- LEAGUE MEMBERSHIPS
-- Players who have joined a league
-- ============================================================
create table public.league_memberships (
  id         uuid primary key default uuid_generate_v4(),
  league_id  uuid not null references public.leagues(id) on delete cascade,
  user_id    uuid not null references public.profiles(id) on delete cascade,
  draft_position int,   -- assigned when draft starts (1-based)
  joined_at  timestamptz not null default now(),
  unique (league_id, user_id),
  unique (league_id, draft_position)
);

comment on table public.league_memberships is
  'Tracks which users are in which leagues. draft_position set at draft start.';

-- ============================================================
-- Updated-at trigger (reusable)
-- ============================================================
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger set_profiles_updated_at
  before update on public.profiles
  for each row execute procedure public.set_updated_at();

create trigger set_leagues_updated_at
  before update on public.leagues
  for each row execute procedure public.set_updated_at();
