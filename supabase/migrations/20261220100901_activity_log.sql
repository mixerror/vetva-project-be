create table activity_log (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references auth.users(id) on delete set null,
  action text not null check (action in (
    'member_edited',
    'payment_approved', 
    'payment_rejected',
    'score_saved',
    'pitch_randomized'
  )),
  team_id uuid references teams(id) on delete set null,
  details jsonb not null default '{}',
  created_at timestamptz not null default now()
);

grant select on activity_log to authenticated;

create policy "read activity_log" on activity_log
  for select to authenticated
  using (is_admin());