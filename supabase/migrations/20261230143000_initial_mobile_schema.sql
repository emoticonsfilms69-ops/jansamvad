create table if not exists public.volunteer_profiles (
  auth_user_id uuid primary key references auth.users (id) on delete cascade,
  volunteer_id text not null unique
    check (volunteer_id ~ '^E2027-[0-9]{4}$'),
  display_name text not null,
  district text not null check (district in ('basti', 'gorakhpur')),
  ward integer not null check (
    (district = 'basti' and ward between 1 and 25)
    or (district = 'gorakhpur' and ward between 1 and 80)
  ),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.cases (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null references auth.users (id) on delete cascade,
  district text not null check (district in ('basti', 'gorakhpur')),
  ward integer not null check (
    (district = 'basti' and ward between 1 and 25)
    or (district = 'gorakhpur' and ward between 1 and 80)
  ),
  citizen_name text not null check (length(trim(citizen_name)) between 1 and 160),
  village text not null check (length(trim(village)) between 1 and 160),
  issue text not null check (length(trim(issue)) between 1 and 4000),
  category text not null check (
    category in (
      'ration', 'pension', 'ayushman', 'civic', 'electricity', 'aadhaar',
      'voter', 'bank', 'pan', 'education', 'employment', 'other'
    )
  ),
  status text not null default 'pending'
    check (status in ('pending', 'referred', 'resolved')),
  created_at timestamptz not null default now()
);

alter table public.volunteer_profiles enable row level security;
alter table public.cases enable row level security;

drop policy if exists "Volunteers can read their own profile"
  on public.volunteer_profiles;
create policy "Volunteers can read their own profile"
  on public.volunteer_profiles
  for select to authenticated
  using (auth_user_id = (select auth.uid()));

drop policy if exists "Volunteers can read their own cases" on public.cases;
create policy "Volunteers can read their own cases"
  on public.cases
  for select to authenticated
  using (created_by = (select auth.uid()));

revoke all on public.volunteer_profiles from anon, authenticated;
grant select on public.volunteer_profiles to authenticated;
revoke all on public.cases from anon, authenticated;
grant select on public.cases to authenticated;

create or replace function public.submit_case(
  p_citizen_name text,
  p_village text,
  p_issue text,
  p_category text
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_profile public.volunteer_profiles%rowtype;
  v_case_id uuid;
begin
  if auth.uid() is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  select *
    into v_profile
    from public.volunteer_profiles
    where auth_user_id = auth.uid()
      and is_active = true;

  if not found then
    raise exception 'Active volunteer profile not found' using errcode = '42501';
  end if;

  if p_citizen_name is null or length(trim(p_citizen_name)) not between 1 and 160
     or p_village is null or length(trim(p_village)) not between 1 and 160
     or p_issue is null or length(trim(p_issue)) not between 1 and 4000 then
    raise exception 'Invalid case details' using errcode = '22023';
  end if;

  if p_category is null or p_category not in (
    'ration', 'pension', 'ayushman', 'civic', 'electricity', 'aadhaar',
    'voter', 'bank', 'pan', 'education', 'employment', 'other'
  ) then
    raise exception 'Invalid case category' using errcode = '22023';
  end if;

  insert into public.cases (
    created_by, district, ward, citizen_name, village, issue, category
  ) values (
    auth.uid(), v_profile.district, v_profile.ward, trim(p_citizen_name),
    trim(p_village), trim(p_issue), p_category
  )
  returning id into v_case_id;

  return v_case_id;
end;
$$;

revoke all on function public.submit_case(text, text, text, text) from public;
grant execute on function public.submit_case(text, text, text, text)
  to authenticated;
