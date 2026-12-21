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


grant select, insert, update on submissions to authenticated;

create policy "read own submissions" on submissions
  for select to authenticated
  using (exists (select 1 from teams
    where teams.id = submissions.team_id
    and teams.user_id = auth.uid()));

create policy "insert own submissions" on submissions
  for insert to authenticated
  with check (round = 1
    and exists (select 1 from teams
    where teams.id = submissions.team_id
    and teams.user_id = auth.uid()) 
    and now() < (select (value #>> '{}')::timestamptz
         from settings where key = 'round1_deadline'));

create policy "update own submissions" on submissions
  for update to authenticated
  using (round = 1
    and exists (select 1 from teams
    where teams.id = submissions.team_id
    and teams.user_id = auth.uid()) 
    and now() < (select (value #>> '{}')::timestamptz
         from settings where key = 'round1_deadline'))
  with check (round = 1
    and exists (select 1 from teams
    where teams.id = submissions.team_id
    and teams.user_id = auth.uid()) 
    and now() < (select (value #>> '{}')::timestamptz
         from settings where key = 'round1_deadline'));


create policy "staff read submissions" on submissions
  for select to authenticated
  using (is_staff());

