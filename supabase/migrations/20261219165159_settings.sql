create table settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now()
);

insert into settings (key, value) values
  ('registration_open', 'false'),
  ('round1_deadline', '"2027-02-13T23:59:00+07:00"'),
  ('round1_announce_at', '"2027-03-07T00:00:00+07:00"'),
  ('round2_deadline', '"2027-03-20T23:59:00+07:00"'),
  ('round2_announce_at', '"2027-03-24T00:00:00+07:00"'),
  ('payment_deadline', '"2027-03-10T23:59:00+07:00"'),
  ('workshop_details', '{"starts_at": null, "location": null, "map_url": null, "prepare": null}'),
  ('final_details', '{"starts_at": null, "location": null, "map_url": null, "prepare": null}'),
  ('certificate_downloads', '{"online": false, "printed": false}');

grant select on settings to authenticated;

create policy "read settings" on settings
  for select to authenticated
  using (true);