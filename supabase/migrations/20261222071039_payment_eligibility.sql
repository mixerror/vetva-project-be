create function can_submit_slip(p_team_id uuid) returns boolean
language plpgsql security definer stable
set search_path = public
as $$
declare
  v_sel selections%rowtype;
  v_has_open boolean;       -- มีสลิป waiting หรือ approved
  v_has_rejected boolean;
begin
  select * into v_sel from selections
    where team_id = p_team_id and stage = 'top50';
  if not found then
    return false;
  end if;

  select exists (select 1 from payments
    where team_id = p_team_id and status in ('waiting', 'approved'))
    into v_has_open;
  if v_has_open then
    return false;
  end if;

  select exists (select 1 from payments
    where team_id = p_team_id and status = 'rejected')
    into v_has_rejected;

  if v_sel.reserve_order is not null then
    -- ทีมสำรอง: 
    if (v_sel.called_at is null 
        or now()>=(select (value #>> '{}')::timestamptz from settings where key = 'reserve_payment_deadline')) then
        return false;
    end if;
  elsif v_has_rejected then
    -- ทีมตัวจริงที่เคยถูกปฏิเสธ:
    if (now() >= (select (value #>> '{}')::timestamptz from settings where key = 'payment_resubmit_deadline')) then
        return false;
    end if;
  else
    -- ทีมตัวจริงส่งครั้งแรก: 
    if (now() >= (select (value #>> '{}')::timestamptz from settings where key = 'payment_deadline')) then
        return false;
    end if;
  end if;
  return true;
end;
$$;

grant execute on function can_submit_slip(uuid) to authenticated;

drop policy "insert payments" on payments;

create policy "insert payments" on payments
  for insert to authenticated
  with check (status = 'waiting'
    and reference_no is null
    and reviewed_by is null
    and reviewed_at is null
    and reject_reason is null
    and exists (select 1 from teams
      where teams.id = payments.team_id
      and teams.user_id = auth.uid())
    and can_submit_slip(team_id));