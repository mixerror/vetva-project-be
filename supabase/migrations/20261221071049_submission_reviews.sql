create table submission_reviews (
  id uuid primary key default gen_random_uuid(),
  submission_id uuid unique not null references submissions(id) on delete cascade,
  status text not null check (status in ('ok', 'problem')),
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at  timestamptz not null default now(),
  created_at timestamptz not null default now()
);

grant select, insert, update on submission_reviews to authenticated;

create policy "admin insert submission_reviews" on submission_reviews
  for insert to authenticated
  with check (is_admin());

create policy "admin update submission_reviews" on submission_reviews
  for update to authenticated
  using (is_admin())
  with check (is_admin());
 
create policy "admin read submission_reviews" on submission_reviews
  for select to authenticated
  using (is_admin());
