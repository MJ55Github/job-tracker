-- TRACK-2: create the applications table.
-- Run once in the Supabase SQL Editor. The design is in DESIGN.md.

begin;

create table public.applications (
  id              bigint generated always as identity primary key,
  user_id         uuid not null references auth.users (id) on delete cascade,

  -- The job
  position        text not null,
  company         text not null,
  location        text,
  is_remote       boolean not null default false,
  salary_min      numeric(10,2),
  salary_max      numeric(10,2),
  pay_period      text not null default 'yearly',
  job_link        text,
  job_description text,
  source          text,
  deadline        date,

  -- My application
  date_saved      date not null default current_date,
  date_applied    date,
  resume_version  text,
  status          text not null default 'Saved',
  interview_date  timestamptz,
  contact_name    text,
  contact_email   text,
  notes           text,
  followed_up_at  timestamptz,
  reopened_at     timestamptz,

  -- Bookkeeping
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),

  -- Text must contain at least one character that isn't a space, tab or new line
  constraint position_not_blank check (position ~ '\S'),
  constraint company_not_blank  check (company ~ '\S'),

  -- A check passes when the value is null, so an empty salary is allowed
  constraint salary_min_positive check (salary_min > 0),
  constraint salary_max_positive check (salary_max > 0),
  constraint salary_range_valid  check (salary_max >= salary_min),

  -- Fixed lists. These must match src/config/
  constraint pay_period_valid check (pay_period in ('yearly', 'hourly')),
  constraint source_valid check (source in
    ('LinkedIn', 'Indeed', 'Handshake', 'Company site', 'Referral', 'Other')),
  constraint status_valid check (status in
    ('Saved', 'Applied', 'Interviewing', 'Offer', 'Accepted',
     'Rejected', 'Ghosted', 'Withdrawn', 'Closed')),

  constraint applied_needs_date check (status <> 'Applied' or date_applied is not null)
);

-- Finds one user's applications without scanning the whole table
create index applications_user_id_idx on public.applications (user_id);

-- Keep updated_at correct on every change
create function public.set_updated_at() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger applications_set_updated_at
before update on public.applications
for each row execute function public.set_updated_at();

-- Security: RLS on with no policies, and only the server's secret key has access.
-- TRACK-6 adds policies for logged-in users.
alter table public.applications enable row level security;
revoke all on public.applications from anon, authenticated;
grant select, insert, update, delete on public.applications to service_role;

commit;
