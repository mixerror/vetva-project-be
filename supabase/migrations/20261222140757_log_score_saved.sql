create function log_score_saved() returns trigger
language plpgsql security definer
set search_path = public
as $$
begin
  if (tg_op = 'UPDATE' and new.score is not distinct from old.score) then
    return new;
  end if;

  insert into activity_log (actor_id, action, team_id, details)
  values (
    auth.uid(),
    'score_saved',
    new.team_id,
    jsonb_build_object('team_id', new.team_id,
                        'score_criteria_id', new.score_criteria_id,
                        'judge_no', new.judge_no,
                        'old_score', case when tg_op = 'UPDATE' then old.score end,
                        'score', new.score,
                        'operation', case when tg_op = 'INSERT' then 'insert' else 'update' end)
  );
  return new;
end;
$$;

create trigger scores_log_score_saved
  after insert or update on scores
  for each row
  execute function log_score_saved();
 