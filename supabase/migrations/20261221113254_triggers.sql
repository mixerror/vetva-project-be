create function set_updated_at() returns trigger
language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger submissions_set_updated_at
  before update on submissions
  for each row
  execute function set_updated_at();
  
create trigger scores_set_updated_at
  before update on scores
  for each row
  execute function set_updated_at();

create function set_reviewed_by() returns trigger
language plpgsql as $$
begin
  new.reviewed_by = auth.uid();
  return new;
end;
$$;

create function set_reviewed_at() returns trigger
language plpgsql as $$
begin
  new.reviewed_at = now();
  return new;
end;
$$;

create trigger submission_reviews_set_reviewed_by
  before insert or update on submission_reviews
  for each row
  execute function set_reviewed_by();

create trigger submission_reviews_set_reviewed_at
  before insert or update on submission_reviews
  for each row
  execute function set_reviewed_at();