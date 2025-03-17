create extension if not exists pgcrypto;

create schema if not exists gs_accommodation_registry;
set search_path = gs_accommodation_registry;

create table if not exists accommodation_requests (
  id uuid primary key default gen_random_uuid(),
  scholar_id text not null,
  scholar_name text not null,
  program text not null,
  request_type text not null,
  description text not null,
  submitted_at timestamptz not null default now(),
  status text not null default 'pending',
  priority text not null default 'medium',
  desired_by date,
  assigned_to text,
  decision_at timestamptz,
  decision_notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint accommodation_requests_status_check
    check (status in ('pending', 'approved', 'denied', 'fulfilled', 'withdrawn')),
  constraint accommodation_requests_priority_check
    check (priority in ('low', 'medium', 'high', 'urgent'))
);

create table if not exists accommodations (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references accommodation_requests(id) on delete cascade,
  accommodation_type text not null,
  details text not null,
  start_date date,
  end_date date,
  status text not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint accommodations_status_check
    check (status in ('active', 'completed', 'cancelled'))
);

create table if not exists follow_up_tasks (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references accommodation_requests(id) on delete cascade,
  task_owner text not null,
  due_date date not null,
  status text not null default 'open',
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint follow_up_tasks_status_check
    check (status in ('open', 'in_progress', 'blocked', 'complete'))
);

create table if not exists communication_log (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references accommodation_requests(id) on delete cascade,
  channel text not null,
  direction text not null,
  summary text not null,
  staff_member text,
  created_at timestamptz not null default now(),
  constraint communication_log_direction_check
    check (direction in ('outbound', 'inbound')),
  constraint communication_log_channel_check
    check (channel in ('email', 'sms', 'call', 'zoom', 'in_person'))
);

create table if not exists tags (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  created_at timestamptz not null default now()
);

create table if not exists request_tags (
  request_id uuid not null references accommodation_requests(id) on delete cascade,
  tag_id uuid not null references tags(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (request_id, tag_id)
);

create index if not exists accommodation_requests_status_idx
  on accommodation_requests (status, priority);
create index if not exists accommodation_requests_scholar_idx
  on accommodation_requests (scholar_id);
create index if not exists follow_up_tasks_status_idx
  on follow_up_tasks (status, due_date);
create index if not exists communication_log_request_idx
  on communication_log (request_id, created_at desc);
