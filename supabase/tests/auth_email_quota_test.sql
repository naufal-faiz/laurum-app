begin;
create extension if not exists pgtap with schema extensions;
set search_path = public, extensions;
select plan(9);

select ok(not has_function_privilege('anon', 'public.reserve_auth_email()', 'execute'),
  'Anon cannot reserve quota');
select ok(not has_function_privilege('authenticated', 'public.reserve_auth_email()', 'execute'),
  'Signed-in users cannot consume the email budget');
select ok(has_function_privilege('service_role', 'public.reserve_auth_email()', 'execute'),
  'Only the server caller can reserve');
select ok(not has_table_privilege('service_role', 'private.auth_email_quota', 'update'),
  'The server caller cannot overwrite the meter');

delete from private.auth_email_quota;
set local role service_role;
select is((select count(*) from generate_series(1, 30) where reserve_auth_email()),
  30::bigint, 'Thirty sends can be reserved in the same UTC hour');
select is(reserve_auth_email(), false, 'The next reservation exceeds the hourly quota');
reset role;

update private.auth_email_quota set hour_start = '-infinity', day_count = 100;
select is(reserve_auth_email(), false, 'A new hour cannot bypass the daily quota');

update private.auth_email_quota set day_start = '-infinity', month_count = 2000;
select is(reserve_auth_email(), false, 'A new day cannot bypass the monthly quota');

update private.auth_email_quota set month_start = '-infinity';
select is(reserve_auth_email(), true, 'A new month clears all expired windows');

select * from finish();
rollback;
