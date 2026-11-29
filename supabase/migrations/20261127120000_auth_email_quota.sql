create table private.auth_email_quota (
  singleton boolean primary key default true check (singleton),
  hour_start timestamp not null,
  day_start timestamp not null,
  month_start timestamp not null,
  hour_count integer not null,
  day_count integer not null,
  month_count integer not null
);

alter table private.auth_email_quota enable row level security;
revoke all on private.auth_email_quota from public, anon, authenticated, service_role;

-- Reserve before contacting the provider. Failed or uncertain sends still
-- consume quota, since a provider may charge for an accepted attempt.
create function public.reserve_auth_email()
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  utc_now timestamp;
  current_hour timestamp;
  current_day timestamp;
  current_month timestamp;
  meter private.auth_email_quota%rowtype;
begin
  insert into private.auth_email_quota
    values (true, '-infinity', '-infinity', '-infinity', 0, 0, 0)
    on conflict (singleton) do nothing;

  select * into strict meter from private.auth_email_quota
    where singleton for update;

  utc_now := clock_timestamp() at time zone 'UTC';
  current_hour := date_trunc('hour', utc_now);
  current_day := date_trunc('day', utc_now);
  current_month := date_trunc('month', utc_now);
  if meter.hour_start < current_hour then meter.hour_count := 0; end if;
  if meter.day_start < current_day then meter.day_count := 0; end if;
  if meter.month_start < current_month then meter.month_count := 0; end if;

  if meter.hour_count >= 30 or meter.day_count >= 100 or meter.month_count >= 2000 then
    return false;
  end if;

  update private.auth_email_quota
    set hour_start = greatest(hour_start, current_hour),
        day_start = greatest(day_start, current_day),
        month_start = greatest(month_start, current_month),
        hour_count = meter.hour_count + 1,
        day_count = meter.day_count + 1,
        month_count = meter.month_count + 1
    where singleton;
  return true;
end;
$$;

revoke all on function public.reserve_auth_email() from public, anon, authenticated;
grant execute on function public.reserve_auth_email() to service_role;
