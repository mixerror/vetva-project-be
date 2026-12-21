create table mentor_appointments (
  id uuid primary key default gen_random_uuid(),
  team_id uuid unique not null references teams(id) on delete cascade,
  mentor_name text not null,
  meeting_at timestamptz not null,
  meeting_url text check (meeting_url ~* '^https://'),
  created_at timestamptz not null default now()
);

grant select, insert, update, delete on mentor_appointments to authenticated;

create policy "admin insert mentor_appointments" on mentor_appointments
  for insert to authenticated
  with check (is_admin());

create policy "admin update mentor_appointments" on mentor_appointments
  for update to authenticated
  using (is_admin())
  with check (is_admin());
 
create policy "admin read mentor_appointments" on mentor_appointments
  for select to authenticated
  using (is_admin());

create policy "admin delete mentor_appointments" on mentor_appointments
  for delete to authenticated
  using (is_admin());

create policy "read own mentor_appointments" on mentor_appointments
  for select to authenticated
  using (exists (select 1 from teams
    where teams.id = mentor_appointments.team_id
    and teams.user_id = auth.uid()));