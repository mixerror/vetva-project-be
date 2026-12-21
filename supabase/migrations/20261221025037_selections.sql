create table selections (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references teams(id) on delete cascade,
  stage text not null check (stage in ('top20', 'top50')),
  reserve_order int,
  called_at timestamptz,
  unique (team_id, stage),
  unique (stage, reserve_order),
  check ((stage = 'top50' or reserve_order is null)),
  check ((called_at is null or reserve_order is not null)),
  created_at timestamptz not null default now()
  );

insert into settings (key, value) values
  ('payment_resubmit_deadline', '"2027-03-11T12:00:00+07:00"'),
  ('reserve_payment_deadline', '"2027-03-12T18:00:00+07:00"');

grant select, insert, update, delete on selections to authenticated;

create policy "read own selections" on selections
  for select to authenticated
  using (exists (select 1 from teams
    where teams.id = selections.team_id
    and teams.user_id = auth.uid())
    and now() >= (select (value #>> '{}')::timestamptz
         from settings where key = 'round1_announce_at')
    and stage = 'top50'
    and (reserve_order is null or called_at is not null));


create policy "admin insert selections" on selections
  for insert to authenticated
  with check (is_admin());

create policy "admin update selections" on selections
  for update to authenticated
  using (is_admin())
  with check (is_admin());
 
create policy "admin delete selections" on selections
  for delete to authenticated
  using (is_admin());

create policy "staff read selections" on selections
  for select to authenticated
  using (is_staff());

