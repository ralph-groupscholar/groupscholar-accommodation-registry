set search_path = gs_accommodation_registry;

create or replace view active_requests as
select
  r.id,
  r.scholar_id,
  r.scholar_name,
  r.program,
  r.request_type,
  r.status,
  r.priority,
  r.desired_by,
  r.assigned_to,
  r.submitted_at,
  r.created_at,
  date_part('day', now() - r.submitted_at)::int as days_open,
  count(t.id) filter (where t.status != 'complete') as open_tasks
from accommodation_requests r
left join follow_up_tasks t on t.request_id = r.id
where r.status in ('pending', 'approved')
group by r.id;

create or replace view overdue_tasks as
select
  t.id,
  t.request_id,
  r.scholar_name,
  r.program,
  t.task_owner,
  t.due_date,
  t.status,
  (current_date - t.due_date) as days_overdue
from follow_up_tasks t
join accommodation_requests r on r.id = t.request_id
where t.status != 'complete'
  and t.due_date < current_date;

create or replace view sla_risk_queue as
select
  r.id,
  r.scholar_id,
  r.scholar_name,
  r.program,
  r.request_type,
  r.priority,
  r.desired_by,
  r.status,
  (r.desired_by - current_date) as days_to_due
from accommodation_requests r
where r.status = 'pending'
  and r.desired_by is not null
  and r.desired_by <= current_date + interval '7 days';

create or replace view request_activity_summary as
select
  r.id,
  r.scholar_name,
  r.program,
  r.status,
  count(distinct c.id) as comms_count,
  max(c.created_at) as last_contact_at,
  count(distinct t.id) filter (where t.status != 'complete') as open_tasks
from accommodation_requests r
left join communication_log c on c.request_id = r.id
left join follow_up_tasks t on t.request_id = r.id
group by r.id;

create or replace view decision_latency as
select
  r.id,
  r.scholar_id,
  r.scholar_name,
  r.program,
  r.request_type,
  r.status,
  r.priority,
  r.submitted_at,
  r.decision_at,
  date_part('day', r.decision_at - r.submitted_at)::int as decision_days,
  r.decision_notes
from accommodation_requests r
where r.decision_at is not null;

create or replace view status_pipeline_summary as
select
  r.status,
  r.priority,
  count(*) as request_count
from accommodation_requests r
group by r.status, r.priority;

create or replace view accommodation_timeline as
select
  a.id,
  a.request_id,
  r.scholar_name,
  r.program,
  a.accommodation_type,
  a.status,
  a.start_date,
  a.end_date,
  (coalesce(a.end_date, current_date) - a.start_date) as active_days
from accommodations a
join accommodation_requests r on r.id = a.request_id;
