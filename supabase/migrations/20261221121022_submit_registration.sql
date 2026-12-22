create function submit_registration() returns void
language plpgsql security definer
set search_path = public
as $$
declare
  v_team teams%rowtype;
  v_count int;
  v_primary int;
begin

  select * into v_team from teams where user_id = auth.uid();
  if not found then
    raise exception 'ไม่พบทีมของคุณ'
    using hint = 'no_team';
  end if;

  if v_team.submitted_at is not null then
    raise exception 'ทีมของคุณส่งใบสมัครเรียบร้อยแล้ว'
    using hint = 'already_submitted';
  end if;

  if (select value from settings where key = 'registration_open')
       is distinct from 'true'::jsonb then
    raise exception 'ขณะนี้ปิดรับสมัครแล้ว'
    using hint = 'registration_closed';
  end if;

  select count(*) into v_count from members where team_id = v_team.id;
  if (v_count<3 or v_count>4) then
    raise exception 'ต้องมีสมาชิก 3-4 คน (ตอนนี้มี %)', v_count
    using hint = 'team_size';
  end if;

  select count(*) into v_primary
    from members where team_id = v_team.id and is_primary_contact;
  if (v_primary!=1) then
    raise exception 'ไม่พบผู้ติดต่อหลักของทีม'
    using hint = 'no_primary_contact';
  end if;

  if v_team.terms_accepted_at is null then
    raise exception 'ยังไม่ได้ยอมรับ Terms and Conditions'
    using hint = 'terms_missing';
  end if;
  
  if v_team.parents_accepted_at is null then
    raise exception 'กรุณายืนยันว่าผู้ปกครองของสมาชิกทุกคนรับทราบและอนุญาตแล้ว'
    using hint = 'parents_missing';
  end if;
  
  if v_team.camera_accepted_at is null then
    raise exception 'กรุณายินยอมให้ถ่ายรูปและวิดีโอระหว่างกิจกรรม'
    using hint = 'camera_missing';
  end if; 

  update teams set submitted_at = now() where id = v_team.id;
end;
$$;

grant execute on function submit_registration() to authenticated;