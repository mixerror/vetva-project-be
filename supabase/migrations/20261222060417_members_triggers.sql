create function limit_team_size() returns trigger
language plpgsql as $$
declare
  v_count int;
begin
  select count(*) into v_count from members where team_id = new.team_id;
  if v_count >= 4 then
    raise exception 'ทีมมีสมาชิกครบ 4 คนแล้ว ไม่สามารถเพิ่มสมาชิกได้อีก' using hint = 'team_full';
  end if;
  return new;
end;
$$;

create trigger members_limit_team_size
  before insert on members
  for each row
  execute function limit_team_size();

create function lock_member_fields() returns trigger
language plpgsql security definer
set search_path = public
as $$
declare
  v_submitted boolean;
begin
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

create trigger members_lock_fields
  before update on members
  for each row
  execute function lock_member_fields();