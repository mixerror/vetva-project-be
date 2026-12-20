create policy "staff read all" on teams
  for select to authenticated
  using (is_staff());

create policy "staff read all" on members
  for select to authenticated
  using (is_staff());


grant update on teams to authenticated;

create policy "admin update" on teams
  for update to authenticated
  using (is_admin())
  with check (is_admin());