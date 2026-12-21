create table score_criteria (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  full_score int not null check (full_score > 0),
  round text not null check (round in ('round1', 'round2', 'final')),
  sort_order int not null,
  created_at timestamptz not null default now(),
  unique (round, name)
);

create table scores (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references teams(id) on delete cascade,
  score_criteria_id uuid not null references score_criteria(id) on delete cascade,
  judge_no int not null,
  score numeric not null check (score >= 0),
  created_at timestamptz not null default now(),
  unique (team_id, score_criteria_id, judge_no),
  check (judge_no > 0),
  updated_at timestamptz not null default now()
);

grant select, insert, update, delete on score_criteria to authenticated;

create policy "admin insert score_criteria" on score_criteria
  for insert to authenticated
  with check (is_admin());

create policy "admin update score_criteria" on score_criteria
  for update to authenticated
  using (is_admin())
  with check (is_admin());
 
create policy "admin delete score_criteria" on score_criteria
  for delete to authenticated
  using (is_admin());

create policy "staff read score_criteria" on score_criteria
  for select to authenticated
  using (is_staff());

grant select, insert, update on scores to authenticated;

create policy "staff insert scores" on scores
  for insert to authenticated
  with check (is_staff());

create policy "staff update scores" on scores
  for update to authenticated
  using (is_staff())
  with check (is_staff());

create policy "staff read scores" on scores
  for select to authenticated
  using (is_staff());