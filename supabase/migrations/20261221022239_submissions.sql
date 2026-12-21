create table submissions (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references teams(id) on delete cascade,
  round int not null check (round in (1, 2)),
  video_url text check (video_url ~* '^https://(www\.|m\.)?(youtube\.com|youtu\.be|drive\.google\.com)/'),
  video_public_confirmed boolean not null default false,
  proposal_url text,
  slides_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (team_id, round),
  check (round <> 1 or (video_url is not null and video_public_confirmed is true)),
  check (round <> 1 or (proposal_url is null and slides_url is null))
);
