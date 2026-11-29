create table private.auth_email_budget_alerts (
  period text not null,
  window_start timestamp not null,
  threshold smallint not null,
  reserved integer not null,
  quota integer not null,
  claimed_at timestamptz not null default now(),
  sent_at timestamptz,
  primary key (period, window_start, threshold)
);
alter table private.auth_email_budget_alerts enable row level security;
revoke all on private.auth_email_budget_alerts from public, anon, authenticated, service_role;

create function public.claim_auth_email_budget_alerts()
returns table (period text, window_start timestamp, threshold smallint,
               reserved integer, quota integer, claimed_at timestamptz)
language sql
security definer
set search_path = ''
as $$
  with clock_utc as (
    select statement_timestamp() at time zone 'UTC' as utc_now
  ), eligible as (
    select w.period, w.window_start, t.threshold, w.reserved, w.quota
    from private.auth_email_quota q cross join clock_utc c
    cross join lateral (values
      ('jam', q.hour_start, q.hour_count, 30, date_trunc('hour', c.utc_now)),
      ('hari', q.day_start, q.day_count, 100, date_trunc('day', c.utc_now)),
      ('bulan', q.month_start, q.month_count, 2000, date_trunc('month', c.utc_now))
    ) w(period, window_start, reserved, quota, active_start)
    cross join (values (50::smallint), (80::smallint), (95::smallint)) t(threshold)
    where q.singleton and w.window_start = w.active_start
      and w.reserved * 100 >= w.quota * t.threshold
  ), claimed as (
    insert into private.auth_email_budget_alerts as a
      (period, window_start, threshold, reserved, quota)
    select * from eligible
    on conflict (period, window_start, threshold) do update
      set claimed_at = now(), reserved = excluded.reserved
      where a.sent_at is null and a.claimed_at < now() - interval '5 minutes'
    returning a.period, a.window_start, a.threshold, a.reserved, a.quota, a.claimed_at
  )
  select * from claimed order by period, threshold;
$$;

create function public.complete_auth_email_budget_alert(
  alert_period text, alert_window timestamp, alert_threshold smallint, alert_claim timestamptz
) returns void
language sql
security definer
set search_path = ''
as $$
  update private.auth_email_budget_alerts
  set sent_at = now()
  where period = alert_period and window_start = alert_window and threshold = alert_threshold
    and claimed_at = alert_claim and sent_at is null;
$$;

revoke all on function public.claim_auth_email_budget_alerts() from public, anon, authenticated;
revoke all on function public.complete_auth_email_budget_alert(text,timestamp,smallint,timestamptz)
  from public, anon, authenticated;
grant execute on function public.claim_auth_email_budget_alerts() to service_role;
grant execute on function public.complete_auth_email_budget_alert(text,timestamp,smallint,timestamptz)
  to service_role;
