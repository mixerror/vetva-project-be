update settings
set value = '{"participation": false, "top50": false}'
where key = 'certificate_downloads';

drop policy "read settings" on settings;

grant select on settings to anon;

create policy "read settings" on settings
  for select to anon, authenticated
  using (key not in ('workshop_details', 'final_details'));

create policy "staff read settings" on settings
  for select to authenticated
  using (is_staff());

grant insert, update on settings to authenticated;

create policy "admin insert settings" on settings
  for insert to authenticated
  with check (is_admin());

create policy "admin update settings" on settings
  for update to authenticated
  using (is_admin())
  with check (is_admin());

drop policy "read own selections" on selections;

grant select on selections to authenticated;

create policy "read own selections" on selections
  for select to authenticated
  using (exists (select 1 from teams where teams.id = selections.team_id and teams.user_id = auth.uid())
  and now() >= (select (value #>> '{}')::timestamptz from settings where key = case selections.stage
  when 'top50' then 'round1_announce_at'
  else 'round2_announce_at'
end));