set search_path = gs_accommodation_registry;

do $$
declare
  request_count int;
  overdue_count int;
  carlos_in_sla int;
  maya_comms int;
  decision_rows int;
  pending_rows int;
  active_accommodations int;
begin
  select count(*) into request_count from accommodation_requests;
  if request_count < 5 then
    raise exception 'Expected at least 5 accommodation requests, found %', request_count;
  end if;

  select count(*) into overdue_count from overdue_tasks;
  if overdue_count < 1 then
    raise exception 'Expected at least 1 overdue task, found %', overdue_count;
  end if;

  select count(*) into carlos_in_sla
  from sla_risk_queue
  where scholar_name = 'Carlos Rivera' and status = 'pending';
  if carlos_in_sla < 1 then
    raise exception 'Expected Carlos Rivera in SLA risk queue';
  end if;

  select coalesce(comms_count, 0) into maya_comms
  from request_activity_summary
  where scholar_name = 'Maya Thompson';
  if maya_comms < 1 then
    raise exception 'Expected Maya Thompson to have communication log entries';
  end if;

  select count(*) into decision_rows from decision_latency;
  if decision_rows < 2 then
    raise exception 'Expected decision latency rows, found %', decision_rows;
  end if;

  select count(*) into pending_rows
  from status_pipeline_summary
  where status = 'pending';
  if pending_rows < 1 then
    raise exception 'Expected pending requests in pipeline summary';
  end if;

  select count(*) into active_accommodations
  from accommodation_timeline
  where status = 'active';
  if active_accommodations < 1 then
    raise exception 'Expected active accommodations in timeline';
  end if;
end $$;
