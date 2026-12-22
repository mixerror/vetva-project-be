create or replace function lock_member_fields() returns trigger
language plpgsql security definer
set search_path = public
as $$
declare
  v_submitted boolean;
begin
  if (is_admin()) then
    return new;
  end if;

  select (submitted_at is not null) into v_submitted
    from teams where id = old.team_id;

  if v_submitted and (
        new.name          is distinct from old.name
    or new.school        is distinct from old.school
    or new.grade         is distinct from old.grade
    or new.parent_name   is distinct from old.parent_name
    or new.team_id       is distinct from old.team_id
    or new.is_primary_contact is distinct from old.is_primary_contact
    ) then
    raise exception 'ส่งใบสมัครแล้ว ไม่สามารถเปลี่ยนตัวสมาชิกหรือแก้ไขชื่อ โรงเรียน ชั้น และชื่อผู้ปกครองได้'
    using hint = 'roster_locked';
  end if;

  return new;
end;
$$;

create or replace function can_submit_slip(p_team_id uuid) returns boolean
language plpgsql security definer stable
set search_path = public
as $$
declare
  v_sel selections%rowtype;
  v_has_open boolean;       -- มีสลิป waiting หรือ approved
  v_has_rejected boolean;
  v_deadline timestamptz;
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
    if (v_sel.called_at is null) then
      return false;
    end if;
    v_deadline = (select (value #>> '{}')::timestamptz from settings where key = 'reserve_payment_deadline');
  elsif v_has_rejected then
    -- ทีมตัวจริงที่เคยถูกปฏิเสธ:
    v_deadline = (select (value #>> '{}')::timestamptz from settings where key = 'payment_resubmit_deadline');
  else
    -- ทีมตัวจริงส่งครั้งแรก: 
    v_deadline = (select (value #>> '{}')::timestamptz from settings where key = 'payment_deadline');
  end if;
  if (v_deadline is null or now() >= v_deadline) then
    return false;
  end if;
  return true;
end;
$$;


create unique index payments_team_id_unique
    on payments (team_id) where status in ('waiting', 'approved');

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
    and can_submit_slip(team_id)
    and slip_path like team_id::text || '/%');

