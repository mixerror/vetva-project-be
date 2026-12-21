create table payments (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references teams(id) on delete cascade,
  slip_path text not null,
  status text not null default 'waiting' check (status in (
    'waiting',
    'approved',
    'rejected'
  )),
  reject_reason text check (status <> 'rejected' or reject_reason is not null),
  reference_no text,
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at  timestamptz,
  created_at timestamptz not null default now()
);

create unique index payments_reference_no_unique
    on payments (reference_no) where status = 'approved';

grant select, insert on payments to authenticated;

create policy "read own payments" on payments
  for select to authenticated
  using (exists (select 1 from teams
    where teams.id = payments.team_id
    and teams.user_id = auth.uid()));

create policy "staff read payments" on payments
  for select to authenticated
  using (is_staff());


create policy "insert payments" on payments
  for insert to authenticated
    with check (status = 'waiting' 
    and reference_no is null
    and reviewed_by is null
    and reviewed_at is null
    and reject_reason is null
    and exists (select 1 from teams
    where teams.id = payments.team_id
    and teams.user_id = auth.uid()));