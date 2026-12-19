create function is_admin() returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select exists (
    select 1 from user_roles where user_id = auth.uid() and role='admin'
  )
$$;

create function is_staff() returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select exists (
    select 1 from user_roles where user_id = auth.uid() and role in ('admin', 'staff')
  )
$$;

grant execute on function is_admin() to authenticated;
grant execute on function is_staff() to authenticated;