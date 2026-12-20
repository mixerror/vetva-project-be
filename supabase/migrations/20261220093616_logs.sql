create table email_log (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references teams(id) on delete cascade,
  to_email text not null, 
  kind text not null check (kind in (
    'registration_confirmed',
    'round1_video_confirmed',
    'payment_slip_confirmed',
    'round2_confirmed',
    'round2_incomplete',
    'reminder_round1',
    'reminder_round2',
    'payment_result'
    )),
  ok boolean not null,
  error text,
  created_at timestamptz not null default now()
);


grant select on email_log to authenticated;

create policy "select email_log" on email_log
  for select to authenticated
  using (is_staff());
