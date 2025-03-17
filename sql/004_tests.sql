set search_path = gs_accommodation_registry;

do $$
declare
  request_count int;
  overdue_count int;
  carlos_in_sla int;
  maya_comms int;
begin
  select count(*) into request_count from accommodation_requests;
  if request_count < 4 then
    raise exception 'Expected at least 4 accommodation requests, found %', request_count;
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
end $$;
