grant update on teams to authenticated;

create policy "update own team" on teams
  for update to authenticated
  using (user_id = auth.uid() and submitted_at is null)
  with check (user_id = auth.uid() and submitted_at is null);

drop policy "create own" on teams;

create policy "create own team" on teams
  for insert to authenticated
  with check (user_id = auth.uid() and teams.submitted_at is null);

drop policy "create own" on members;

create policy "create own member" on members
  for insert to authenticated
  with check (exists (select 1 from teams where teams.id = members.team_id and teams.user_id = auth.uid()
    and teams.submitted_at is null));

grant delete, update on members to authenticated;

create policy "delete own member" on members
  for delete to authenticated
  using (exists (select 1 from teams where teams.id = members.team_id and teams.user_id = auth.uid()
    and teams.submitted_at is null));

create policy "update own member" on members
  for update to authenticated
  using (exists (select 1 from teams where teams.id = members.team_id and teams.user_id = auth.uid()))
  with check (exists (select 1 from teams where teams.id = members.team_id and teams.user_id = auth.uid()));
