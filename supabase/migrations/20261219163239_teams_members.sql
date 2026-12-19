create table teams (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id),
  name text not null,
  terms_accepted_at timestamptz,
  parents_accepted_at timestamptz,
  camera_accepted_at timestamptz,
  created_at timestamptz not null default now(),
  submitted_at timestamptz
);
create unique index teams_name_unique
  on teams (lower(trim(name)));

create table members (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references teams(id) on delete cascade,
  is_primary_contact boolean not null default false,
  name text not null,
  school text not null,
  grade text not null,
  tel text not null check (tel ~ '^[0-9]{9,10}$'),
  email text not null check (email like '%_@_%._%'),
  food_allergy text not null,
  parent_name text not null,
  parent_tel text not null check (parent_tel ~ '^[0-9]{9,10}$'),
  province text not null,
  travel_method text not null
);
create unique index members_one_primary_per_team
  on members (team_id) where is_primary_contact;
