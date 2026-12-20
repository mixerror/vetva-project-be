create table sponsor_tiers (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  sort_order int not null
);


insert into sponsor_tiers (name, sort_order) values
  ('Gold', 1),
  ('Silver', 2),
  ('Bronze', 3);


grant select on sponsor_tiers to anon, authenticated;
grant insert, update, delete on sponsor_tiers to authenticated;

create policy "select sponsor_tiers" on sponsor_tiers
  for select to anon, authenticated
  using (true);

create policy "insert sponsor_tiers" on sponsor_tiers
  for insert to authenticated
  with check (is_admin());

create policy "delete sponsor_tiers" on sponsor_tiers
  for delete to authenticated
  using (is_admin());

create policy "update sponsor_tiers" on sponsor_tiers
  for update to authenticated
  using (is_admin())
  with check (is_admin());

create table sponsors (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  logo_path text not null,
  website_url text,
  tier_id uuid not null references sponsor_tiers(id),
  sort_order int not null default(0),
  created_at timestamptz not null default now()
);

grant select on sponsors to anon, authenticated;
grant insert, update, delete on sponsors to authenticated;


create policy "select sponsors" on sponsors
  for select to anon, authenticated
  using (true);

create policy "insert sponsors" on sponsors
  for insert to authenticated
  with check (is_admin());

create policy "delete sponsors" on sponsors
  for delete to authenticated
  using (is_admin());

create policy "update sponsors" on sponsors
  for update to authenticated
  using (is_admin())
  with check (is_admin());

