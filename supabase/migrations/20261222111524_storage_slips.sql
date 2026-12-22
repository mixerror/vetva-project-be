insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('slips', 'slips', false, 5242880, array['image/jpeg', 'image/png']);

create policy "team upload own slip" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'slips'
    and (storage.foldername(name))[1] = (select id::text from teams where user_id = auth.uid())
    and can_submit_slip((select id from teams where user_id = auth.uid()))
  );

create policy "team read own slips" on storage.objects
  for select to authenticated
  using (
    bucket_id = 'slips'
    and (storage.foldername(name))[1] =  (select id::text from teams where user_id = auth.uid())
  );

create policy "staff read slips" on storage.objects
  for select to authenticated
  using (bucket_id = 'slips'
    and is_staff()
  );