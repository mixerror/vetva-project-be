create policy "admin update members" on members
  for update to authenticated
  using (is_admin())
  with check (is_admin());

create function log_member_edited() returns trigger
language plpgsql security definer
set search_path = public
as $$
begin
  if (not is_admin()) then
    return new;
  end if;

  if (to_jsonb(new) is not distinct from to_jsonb(old)) then
    return new;
  end if;

  insert into activity_log (actor_id, action, team_id, details)
  values (
    auth.uid(),
    'member_edited',
    new.team_id,
    jsonb_build_object(
                        'before', to_jsonb(old),
                        'after', to_jsonb(new))
  );
  return new;
end;
$$;

create trigger members_log_member_edited
  after update on members
  for each row
  execute function log_member_edited();
 
alter policy "admin delete" on selections rename to "admin delete selections";
alter policy "admin update" on selections rename to "admin update selections";