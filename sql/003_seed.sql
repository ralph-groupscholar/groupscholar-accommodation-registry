set search_path = gs_accommodation_registry;

delete from communication_log
where request_id in (
  select id from accommodation_requests
  where scholar_id in ('SCH-2025-014', 'SCH-2025-027', 'SCH-2024-119', 'SCH-2023-301', 'SCH-2025-041')
);

delete from follow_up_tasks
where request_id in (
  select id from accommodation_requests
  where scholar_id in ('SCH-2025-014', 'SCH-2025-027', 'SCH-2024-119', 'SCH-2023-301', 'SCH-2025-041')
);

delete from accommodations
where request_id in (
  select id from accommodation_requests
  where scholar_id in ('SCH-2025-014', 'SCH-2025-027', 'SCH-2024-119', 'SCH-2023-301', 'SCH-2025-041')
);

delete from request_tags
where request_id in (
  select id from accommodation_requests
  where scholar_id in ('SCH-2025-014', 'SCH-2025-027', 'SCH-2024-119', 'SCH-2023-301', 'SCH-2025-041')
);

delete from accommodation_requests
where scholar_id in ('SCH-2025-014', 'SCH-2025-027', 'SCH-2024-119', 'SCH-2023-301', 'SCH-2025-041');

insert into tags (name) values
  ('accessibility'),
  ('housing'),
  ('academic'),
  ('transportation'),
  ('wellbeing')
on conflict (name) do nothing;

with request_rows as (
  insert into accommodation_requests (
    scholar_id,
    scholar_name,
    program,
    request_type,
    description,
    submitted_at,
    status,
    priority,
    desired_by,
    assigned_to,
    decision_at,
    decision_notes
  ) values
    (
      'SCH-2025-014',
      'Maya Thompson',
      'STEM Pathways',
      'testing accommodations',
      'Needs extended time and quiet testing space for upcoming certification exam.',
      '2026-01-10 09:15:00+00',
      'approved',
      'high',
      '2026-02-01',
      'Jordan Lee',
      '2026-01-18 14:00:00+00',
      'Approved with documentation on file.'
    ),
    (
      'SCH-2025-027',
      'Carlos Rivera',
      'Opportunity Scholars',
      'transport support',
      'Requires transit stipend and ride-share credits for internship commute.',
      '2026-01-22 11:45:00+00',
      'pending',
      'urgent',
      '2026-02-05',
      'Avery Brooks',
      null,
      null
    ),
    (
      'SCH-2024-119',
      'Zoe Patel',
      'First-Gen Launch',
      'housing support',
      'Temporary housing assistance during summer bridge program.',
      '2026-01-05 16:30:00+00',
      'approved',
      'medium',
      '2026-01-25',
      'Jordan Lee',
      '2026-01-12 10:00:00+00',
      'Coordinating with housing partner.'
    ),
    (
      'SCH-2023-301',
      'Noah Kim',
      'Graduate Success',
      'assistive technology',
      'Requests screen reader license and onboarding support.',
      '2025-12-18 09:00:00+00',
      'fulfilled',
      'low',
      '2026-01-10',
      'Riley Chen',
      '2025-12-22 12:00:00+00',
      'License provisioned and training completed.'
    ),
    (
      'SCH-2025-041',
      'Amina Yusuf',
      'STEM Pathways',
      'note-taking support',
      'Requesting peer note-taking support and lecture capture access.',
      '2026-01-28 10:30:00+00',
      'denied',
      'medium',
      '2026-02-07',
      'Jordan Lee',
      '2026-02-02 15:00:00+00',
      'Denied due to insufficient documentation; offered alternative supports.'
    )
  returning id, scholar_name, request_type
)
select 1;

with request_lookup as (
  select id, scholar_name, status from accommodation_requests
),
accommodations_insert as (
  insert into accommodations (request_id, accommodation_type, details, start_date, end_date, status)
  select
    r.id,
    case
      when r.scholar_name = 'Maya Thompson' then 'testing environment'
      when r.scholar_name = 'Zoe Patel' then 'short-term housing'
      when r.scholar_name = 'Noah Kim' then 'assistive technology'
      else 'transportation support'
    end,
    case
      when r.scholar_name = 'Maya Thompson' then 'Quiet room + 50% extended time.'
      when r.scholar_name = 'Zoe Patel' then 'Housing voucher for 6 weeks.'
      when r.scholar_name = 'Noah Kim' then 'JAWS license + onboarding session.'
      else 'Transit stipend + ride-share credits.'
    end,
    '2026-01-20',
    null,
    case when r.scholar_name = 'Noah Kim' then 'completed' else 'active' end
  from request_lookup r
  where r.status != 'denied'
)
select 1;

with request_lookup as (
  select id, scholar_name from accommodation_requests
),
follow_up_insert as (
  insert into follow_up_tasks (request_id, task_owner, due_date, status, notes)
  select
    r.id,
    case
      when r.scholar_name = 'Carlos Rivera' then 'Avery Brooks'
      when r.scholar_name = 'Maya Thompson' then 'Jordan Lee'
      when r.scholar_name = 'Amina Yusuf' then 'Jordan Lee'
      else 'Riley Chen'
    end,
    case
      when r.scholar_name = 'Carlos Rivera' then date '2026-01-25'
      when r.scholar_name = 'Maya Thompson' then date '2026-01-15'
      when r.scholar_name = 'Amina Yusuf' then date '2026-02-05'
      else date '2026-02-10'
    end,
    case
      when r.scholar_name = 'Carlos Rivera' then 'open'
      when r.scholar_name = 'Maya Thompson' then 'in_progress'
      when r.scholar_name = 'Amina Yusuf' then 'complete'
      else 'open'
    end,
    'Confirm vendor availability and share next steps.'
  from request_lookup r
)
select 1;

with request_lookup as (
  select id, scholar_name from accommodation_requests
),
comms_insert as (
  insert into communication_log (request_id, channel, direction, summary, staff_member, created_at)
  select
    r.id,
    'email',
    'outbound',
    case
      when r.scholar_name = 'Carlos Rivera' then 'Shared draft transportation support plan and asked for preferred pickup times.'
      when r.scholar_name = 'Maya Thompson' then 'Confirmed testing accommodations and documented exam details.'
      when r.scholar_name = 'Zoe Patel' then 'Reviewed housing options and sent partner referral.'
      when r.scholar_name = 'Amina Yusuf' then 'Shared decision outcome and alternative learning supports.'
      else 'Confirmed assistive technology delivery timeline.'
    end,
    'Jordan Lee',
    '2026-01-23 13:00:00+00'
  from request_lookup r
)
select 1;

with tag_map as (
  select id, name from tags
),
request_map as (
  select id, scholar_name from accommodation_requests
)
insert into request_tags (request_id, tag_id)
select r.id, t.id
from request_map r
join tag_map t on
  (r.scholar_name = 'Maya Thompson' and t.name in ('accessibility', 'academic')) or
  (r.scholar_name = 'Carlos Rivera' and t.name in ('transportation', 'wellbeing')) or
  (r.scholar_name = 'Zoe Patel' and t.name in ('housing')) or
  (r.scholar_name = 'Noah Kim' and t.name in ('accessibility')) or
  (r.scholar_name = 'Amina Yusuf' and t.name in ('academic'))
on conflict do nothing;
