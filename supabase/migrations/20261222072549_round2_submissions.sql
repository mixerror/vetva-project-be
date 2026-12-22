create function can_submit_round2(p_team_id uuid) returns boolean
language plpgsql security definer stable
set search_path = public
as $$
declare
  v_in_top50 boolean;
  v_paid boolean;
  v_deadline timestamptz;
begin
  -- 1. ทีมอยู่ใน 50 ทีม
  select exists (select 1 from selections
    where team_id = p_team_id and stage = 'top50') into v_in_top50;

  -- 2. จ่ายเงินแล้ว
  select exists (select 1 from payments
    where team_id = p_team_id and status = 'approved') into v_paid;

  -- 3. deadline รอบสอง
  select (value #>> '{}')::timestamptz into v_deadline
    from settings where key = 'round2_deadline';

  return v_in_top50 and v_paid and v_deadline is not null and now() < v_deadline;
end;
$$;

grant execute on function can_submit_round2(uuid) to authenticated;

create policy "insert round2 submissions" on submissions
  for insert to authenticated
  with check (round = 2
    and exists (select 1 from teams
      where teams.id = submissions.team_id
      and teams.user_id = auth.uid())
    and can_submit_round2(team_id));

create policy "update round2 submissions" on submissions
  for update to authenticated
  using (round = 2
    and exists (select 1 from teams
      where teams.id = submissions.team_id
      and teams.user_id = auth.uid())
    and can_submit_round2(team_id))
  with check (round = 2
    and exists (select 1 from teams
      where teams.id = submissions.team_id
      and teams.user_id = auth.uid())
    and can_submit_round2(team_id));