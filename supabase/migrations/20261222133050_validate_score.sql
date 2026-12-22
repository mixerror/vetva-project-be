create function validate_score() returns trigger
language plpgsql security definer
set search_path = public
as $$
declare
  v_full_score int;
  v_round text;
  v_limit int;
begin
  select score_criteria.full_score, score_criteria.round into v_full_score, v_round from score_criteria where id = new.score_criteria_id;
  
  if (new.score>v_full_score) then
    raise exception 'คะแนนต้องไม่เกินคะแนนเต็มของเกณฑ์นี้ (คะแนนเต็ม %)', v_full_score
    using hint = 'score_over_max';
  end if;

  select (value ->> v_round)::int into v_limit from settings where key = 'judge_counts';

  
  if (v_limit is null) then
    raise exception 'Admin ยังไม่ได้ตั้งจำนวนกรรมการของรอบนี้'
    using hint = 'judge_count_missing';
  end if;

  if (new.judge_no > v_limit) then
    raise exception 'กรรมการคนที่ % เกินจำนวนที่กำหนดไว้สำหรับรอบนี้ (กำหนดไว้ %)', new.judge_no, v_limit
    using hint = 'judge_over_count';
  end if;


  return new;
end;
$$;

create trigger scores_validate_score
  before insert or update on scores
  for each row
  execute function validate_score();
  
insert into settings (key, value) values
  ('judge_counts', '{"round1": null, "round2": null, "final": null}');