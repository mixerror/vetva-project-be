create table pitch_slots (
  id uuid primary key default gen_random_uuid(),
  team_id uuid unique not null references teams(id) on delete cascade,
  room int not null check (room in (1,2)),
  position int not null check (position>0),
  starts_at timestamptz not null,
  status text not null default 'waiting' check (status in ('waiting', 'pitching', 'done', 'forfeited')),
  created_at timestamptz not null default now(),
  unique (room, position)
);

create function my_room() returns int
language sql security definer stable
set search_path = public
as $$
  select ps.room
  from pitch_slots ps
  join teams t on t.id = ps.team_id
  where t.user_id = auth.uid()
$$;

grant execute on function my_room() to authenticated;

grant select, insert, update, delete on pitch_slots to authenticated;

create policy "admin insert pitch_slots" on pitch_slots
  for insert to authenticated
  with check (is_admin());

create policy "admin update pitch_slots" on pitch_slots
  for update to authenticated
  using (is_admin())
  with check (is_admin());
 
create policy "staff read pitch_slots" on pitch_slots
  for select to authenticated
  using (is_staff());

create policy "admin delete pitch_slots" on pitch_slots
  for delete to authenticated
  using (is_admin());

create policy "team read pitch_slots" on pitch_slots
  for select to authenticated
  using (room = my_room());

insert into settings (key, value) values
  ('pitch_config', '{"starts_at": null, "pitch_minutes": null, "buffer_minutes": null, "breaks": []}');