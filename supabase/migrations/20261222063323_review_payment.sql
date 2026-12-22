create function review_payment(
  p_payment_id uuid,
  p_decision text,            -- 'approved' หรือ 'rejected'
  p_reference_no text default null,
  p_reason text default null
) returns void
language plpgsql security definer
set search_path = public
as $$
declare
  v_pay payments%rowtype;
  v_team_name text;
begin
  -- 1. ต้องเป็น Admin
  if not is_admin() then
    raise exception 'เฉพาะแอดมินเท่านั้น'
    using hint = 'not_admin';
  end if;
  -- 2. ล็อกและหาสลิป (for update) ไม่เจอ -> error
  select * into v_pay from payments
    where id = p_payment_id for update;
 if not found then
    raise exception 'ไม่พบสลิป'
    using hint = 'not_found';
  end if;
  -- 3. สลิปต้องยัง 'waiting' ไม่งั้น -> ตัดสินไปแล้ว
  if v_pay.status <> 'waiting' then
    raise exception 'สลิปนี้ถูกรีวิวไปแล้ว'
    using hint = 'already_reviewed';
  end if; 
  -- 4. p_decision ต้องเป็น 'approved' หรือ 'rejected'

  if p_decision not in ('approved', 'rejected') then
    raise exception 'ผลการตรวจต้องเป็น approved หรือ rejected' 
    using hint = 'invalid_decision';
  end if;
  if p_decision = 'approved' then
    -- ต้องมี p_reference_no (ไม่ว่าง)
    if (nullif(trim(p_reference_no), '') is null) then
        raise exception 'กรุณากรอก reference number บนสลิปก่อนกดผ่าน'
        using hint = 'reference_required';
    end if;
    -- ต้องไม่ซ้ำกับสลิปที่ approved แล้ว (exists ... id <> p_payment_id)
    if exists (select 1 from payments
                where reference_no = trim(p_reference_no)
                and status = 'approved'
                and id <> p_payment_id) then
        raise exception 'reference number นี้ซ้ำกับสลิปที่ผ่านการตรวจแล้ว'
        using hint = 'reference_duplicate';
    end if;
  else
    -- ต้องมี p_reason (ไม่ว่าง)
    if (nullif(trim(p_reason), '') is null) then
        raise exception 'กรุณาใส่เหตุผลที่สลิปไม่ผ่าน'
        using hint = 'reason_required';
    end if;
  end if;

  -- 5. หา team_name จาก teams
  select name into v_team_name from teams where id = v_pay.team_id;
  -- 6. update payments: status, reference_no (เฉพาะกรณีผ่าน), reject_reason (เฉพาะกรณีไม่ผ่าน), reviewed_by, reviewed_at
  update payments
    set status = p_decision,
        reference_no = case when p_decision = 'approved' then trim(p_reference_no) end,
        reject_reason = case when p_decision = 'rejected' then trim(p_reason) end,
        reviewed_by = auth.uid(),
        reviewed_at = now()
    where id = p_payment_id;
  -- 7. insert activity_log: action 'payment_approved' หรือ 'payment_rejected'
  insert into activity_log (actor_id, action, team_id, details)
  --    details ใส่ team_name, reference_no หรือ reason
  values (
    auth.uid(),
    case when p_decision = 'approved' then 'payment_approved' else 'payment_rejected' end,
    v_pay.team_id,
    jsonb_build_object('team_name', v_team_name,
                        'reference_no' ,trim(p_reference_no),
                        'reason', trim(p_reason))
  );
end;
$$;

grant execute on function review_payment(uuid, text, text, text) to authenticated;