create table winners (
  id uuid primary key default gen_random_uuid(),
  team_id uuid unique not null references teams(id) on delete cascade,
  team_name text not null,
  award text not null,
  sort_order int not null,
  created_at timestamptz not null default now()
);

grant select on winners to anon, authenticated;
grant insert, update, delete on winners to authenticated;

create policy "admin insert winners" on winners
  for insert to authenticated
  with check (is_admin());

create policy "admin update winners" on winners
  for update to authenticated
  using (is_admin())
  with check (is_admin());
 
create policy "admin read winners" on winners
  for select to authenticated
  using (is_admin());

create policy "admin delete winners" on winners
  for delete to authenticated
  using (is_admin());

create policy "read published winners" on winners
  for select to anon, authenticated
  using ((select value from settings where key = 'winners_published') = 'true'::jsonb);

insert into settings (key, value) values ('winners_published', 'false');