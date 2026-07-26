-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- Profiles table (extends Supabase Auth)
create table public.profiles (
  id uuid references auth.users on delete cascade primary key,
  name text not null,
  username text unique not null,
  email text unique not null,
  role text not null check (role in ('admin', 'volunteer')),
  active boolean default true,
  created_at timestamp with time zone default timezone('utc'::text, now())
);

-- Students table
create table public.students (
  id uuid default uuid_generate_v4() primary key,
  university_number text unique not null,
  full_name text not null,
  orientation_group text,
  selected_major text not null,
  volunteer_id uuid references public.profiles(id) not null,
  created_by uuid references public.profiles(id) default auth.uid(),
  updated_by uuid references public.profiles(id),
  created_at timestamp with time zone default timezone('utc'::text, now()),
  updated_at timestamp with time zone default timezone('utc'::text, now())
);

-- Indexes for performance
create index idx_students_university_number on public.students(university_number);
create index idx_students_volunteer_id on public.students(volunteer_id);
create index idx_students_major on public.students(selected_major);

-- Auto-update updated_at and updated_by
create or replace function public.handle_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  new.updated_by = auth.uid();
  return new;
end;
$$ language plpgsql;

create trigger students_updated_at
  before update on public.students
  for each row execute procedure public.handle_updated_at();

-- Block unauthorized signups: any new auth.users row that doesn't already
-- have a matching profile (i.e. wasn't created via the admin flow) gets an
-- inactive placeholder profile instead of a live account.
create or replace function public.handle_new_user()
returns trigger as $$
begin
  if not exists (select 1 from public.profiles where id = new.id) then
    insert into public.profiles (id, name, username, email, role, active)
    values (new.id, 'Unverified', new.email, new.email, 'volunteer', false);
  end if;
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Row Level Security
alter table public.profiles enable row level security;
alter table public.students enable row level security;

-- Profile policies
create policy "Profiles viewable by authenticated users"
  on public.profiles for select to authenticated using (true);

create policy "Only admins can manage profiles"
  on public.profiles for all to authenticated
  using (auth.uid() in (select id from public.profiles where role = 'admin' and active = true));

-- Students policies
create policy "Volunteers view own students, admins view all"
  on public.students for select to authenticated
  using (
    volunteer_id = auth.uid()
    or auth.uid() in (select id from public.profiles where role = 'admin')
  );

create policy "Volunteers insert their own students"
  on public.students for insert to authenticated
  with check (
    volunteer_id = auth.uid()
    and auth.uid() in (select id from public.profiles where active = true)
  );

create policy "Volunteers update own students"
  on public.students
  for update
  to authenticated
  using (
    volunteer_id = auth.uid()
    and auth.uid() in (select id from public.profiles where active = true)
  );

create policy "Admins full access to students"
  on public.students for all to authenticated
  using (auth.uid() in (select id from public.profiles where role = 'admin'));