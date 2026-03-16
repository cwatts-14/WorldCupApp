-- ============================================================
-- Migration 005: Seed — 2026 World Cup teams
-- All 48 qualified teams (2026 expanded to 48 teams)
-- Groups will be updated after the official draw
-- ============================================================

insert into public.wc_teams (name, country_code, fifa_ranking) values
  -- CONCACAF
  ('United States',    'USA', 11),
  ('Mexico',           'MEX', 15),
  ('Canada',           'CAN', 49),
  ('Honduras',         'HND', 72),
  ('Panama',           'PAN', 43),
  ('Costa Rica',       'CRC', 54),
  ('Jamaica',          'JAM', 47),
  ('Guatemala',        'GTM', 90),
  ('El Salvador',      'SLV', 78),
  ('Trinidad & Tobago','TTO', 91),
  ('Cuba',             'CUB', 120),
  ('Haiti',            'HTI', 85),

  -- CONMEBOL
  ('Brazil',           'BRA', 5),
  ('Argentina',        'ARG', 1),
  ('Colombia',         'COL', 9),
  ('Uruguay',          'URY', 17),
  ('Ecuador',          'ECU', 34),
  ('Venezuela',        'VEN', 30),

  -- UEFA
  ('England',          'ENG', 4),
  ('France',           'FRA', 2),
  ('Spain',            'ESP', 8),
  ('Germany',          'GER', 16),
  ('Portugal',         'POR', 6),
  ('Netherlands',      'NED', 7),
  ('Belgium',          'BEL', 3),
  ('Italy',            'ITA', 10),
  ('Croatia',          'CRO', 12),
  ('Switzerland',      'SUI', 19),
  ('Serbia',           'SRB', 33),
  ('Denmark',          'DEN', 21),
  ('Austria',          'AUT', 25),
  ('Poland',           'POL', 26),
  ('Ukraine',          'UKR', 20),
  ('Scotland',         'SCO', 35),
  ('Turkey',           'TUR', 29),
  ('Hungary',          'HUN', 37),
  ('Slovakia',         'SVK', 48),
  ('Czechia',          'CZE', 36),
  ('Slovenia',         'SVN', 55),
  ('Greece',           'GRE', 46),
  ('Romania',          'ROU', 40),
  ('Albania',          'ALB', 66),
  ('Georgia',          'GEO', 75),
  ('Wales',            'WAL', 62),

  -- CAF
  ('Morocco',          'MAR', 13),
  ('Senegal',          'SEN', 18),
  ('Egypt',            'EGY', 31),
  ('Nigeria',          'NGA', 28),
  ('South Africa',     'RSA', 58),
  ('Cameroon',         'CMR', 44),
  ('Mali',             'MLI', 53),
  ('Ivory Coast',      'CIV', 50),
  ('Tunisia',          'TUN', 32),
  ('Ghana',            'GHA', 61),
  ('DR Congo',         'COD', 51),
  ('Algeria',          'ALG', 38),
  ('Guinea',           'GIN', 76),
  ('Zambia',           'ZAM', 80),
  ('Tanzania',         'TAN', 96),
  ('Comoros',          'COM', 107),

  -- AFC
  ('Japan',            'JPN', 22),
  ('Iran',             'IRN', 23),
  ('South Korea',      'KOR', 24),
  ('Saudi Arabia',     'KSA', 56),
  ('Australia',        'AUS', 23),
  ('Qatar',            'QAT', 37),
  ('Iraq',             'IRQ', 57),
  ('Jordan',           'JOR', 68),
  ('Uzbekistan',       'UZB', 63),
  ('Oman',             'OMA', 77),
  ('Bahrain',          'BHR', 82),
  ('China',            'CHN', 86),

  -- OFC
  ('New Zealand',      'NZL', 95)

on conflict (country_code) do update set
  fifa_ranking = excluded.fifa_ranking;
