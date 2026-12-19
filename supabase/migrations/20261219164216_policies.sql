grant select, insert on teams to authenticated;

create policy "see own" on teams
  for select to authenticated
  using (user_id = auth.uid());

create policy "create own" on teams
  for insert to authenticated
  with check (user_id = auth.uid());

grant select, insert on members to authenticated;

create policy "see own" on members
  for select to authenticated
  using (exists (select 1 from teams where teams.id = members.team_id 
    and teams.user_id = auth.uid()));

create policy "create own" on members
  for insert to authenticated
  with check (exists (select 1 from teams where teams.id = members.team_id and teams.user_id = auth.uid()));

