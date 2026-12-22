revoke execute on function review_payment(uuid, text, text, text) from public, anon;
revoke execute on function submit_registration() from public, anon;
revoke execute on function can_submit_slip(uuid) from public, anon;
revoke execute on function can_submit_round2(uuid) from public, anon;
revoke execute on function my_room() from public, anon;
revoke execute on function is_admin() from public, anon;
revoke execute on function is_staff() from public, anon;

revoke execute on function validate_score() from public, anon, authenticated;
revoke execute on function limit_team_size() from public, anon, authenticated;
revoke execute on function lock_member_fields() from public, anon, authenticated;
revoke execute on function log_member_edited() from public, anon, authenticated;
revoke execute on function log_score_saved() from public, anon, authenticated;
revoke execute on function set_reviewed_at() from public, anon, authenticated;
revoke execute on function set_reviewed_by() from public, anon, authenticated;
revoke execute on function set_updated_at() from public, anon, authenticated;

alter function set_updated_at() set search_path = public;
alter function set_reviewed_by() set search_path = public;
alter function set_reviewed_at() set search_path = public;
alter function limit_team_size() set search_path = public;

alter default privileges in schema public revoke execute on functions from public, anon;