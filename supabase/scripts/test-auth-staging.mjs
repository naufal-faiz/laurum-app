import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { execFileSync } from 'node:child_process';

const api = 'http://127.0.0.1:55321';
const inbox = 'http://127.0.0.1:55324';
const key = process.env.LAURUM_STAGING_PUBLIC_KEY;
const admin = process.env.LAURUM_STAGING_SERVICE_KEY;
if (!key || !admin) throw new Error('Missing local staging credentials');

const token = { gotrue_meta_security: { captcha_token: 'XXXX.DUMMY.TOKEN.XXXX' } };
const email = `${randomUUID()}@example.test`;
const password = `A!9${randomUUID()}`;
const next = `B!9${randomUUID()}`;
const userIds = new Set();
async function call(path, body, { jwt, administrator = false, method = 'POST' } = {}) {
  const apikey = administrator ? admin : key;
  const res = await fetch(`${api}/auth/v1/${path}`, {
    method,
    headers: { apikey, Authorization: `Bearer ${jwt ?? apikey}`, 'Content-Type': 'application/json' },
    body: body == null ? undefined : JSON.stringify(body),
    signal: AbortSignal.timeout(15000),
  });
  const data = await res.json().catch(() => ({}));
  return {
    status: res.status,
    body: data,
    code: data.error_code ?? res.headers.get('x-sb-error-code') ?? data.code,
  };
}

async function messages(address, subject) {
  const query = new URLSearchParams({ query: `to:${address}` });
  const res = await fetch(`${inbox}/api/v1/search?${query}`, { signal: AbortSignal.timeout(5000) });
  assert.equal(res.status, 200, 'Mailpit search');
  return (await res.json()).messages.filter((item) => item.Subject === subject);
}

async function latest(subject) {
  for (let i = 0; i < 20; i++) {
    const mail = (await messages(email, subject))[0];
    if (mail) {
      const res = await fetch(`${inbox}/api/v1/message/${mail.ID}`, { signal: AbortSignal.timeout(5000) });
      assert.equal(res.status, 200, 'Mailpit message');
      return (await res.json()).Text;
    }
    await new Promise((resolve) => setTimeout(resolve, 250));
  }
  throw new Error('Expected staging email not delivered');
}

function sql(statement) {
  return execFileSync('docker', ['exec', 'supabase_db_laurum-staging', 'psql', '-X',
    '-U', 'postgres', '-d', 'postgres', '-v', 'ON_ERROR_STOP=1', '-Atqc', statement],
  { encoding: 'utf8' }).trim();
}

let previousCounts;
try {
  const unsigned = await call('signup', { email, password });
  assert.equal(unsigned.code, 'captcha_failed', 'Signup is gated by Turnstile');
  const signup = await call('signup', { email, password, ...token });
  assert.equal(signup.status, 200, `Signup (${signup.code ?? 'unknown'})`);
  const user = signup.body.user ?? signup.body;
  assert.ok(user.id, 'Fixture signup returned a user');
  userIds.add(user.id);
  const signupEmail = await latest('Konfirmasi pendaftaran Laurum staging');
  const hash = new URL(signupEmail.trim()).searchParams.get('token');
  assert.ok(hash, 'Registration email includes verification token');
  assert.equal((await call('verify', { token_hash: hash, type: 'signup' })).status, 200);

  const login = (secret, captcha = token) => call('token?grant_type=password',
    { email, password: secret, ...captcha });
  assert.equal((await login(password, {})).code, 'captcha_failed');
  assert.equal((await login(password)).status, 200);
  assert.equal((await call('recover', { email })).code, 'captcha_failed');
  assert.equal((await call('recover', { email, ...token })).status, 200);
  assert.equal((await call('recover', { email, ...token })).status, 429);
  const recovery = await latest('Reset sandi Laurum staging');
  const otp = recovery.match(/\b\d{6}\b/)?.[0];
  assert.ok(otp, 'Recovery email contains a six-digit code');
  const verify = () => call('verify', { email, token: otp, type: 'recovery' });
  const verified = await verify();
  assert.equal(verified.status, 200);
  assert.ok(verified.body.access_token);
  assert.equal((await verify()).code, 'otp_expired');
  assert.equal((await call('user', { password: next },
    { method: 'PUT', jwt: verified.body.access_token })).status, 200);
  assert.equal((await login(password)).code, 'invalid_credentials');
  assert.equal((await login(next)).status, 200);
  console.log('PASS Turnstile, signup, reset OTP, resend cooldown and password login');

  const budget = sql('select hour_count, day_count, month_count from private.auth_email_quota where singleton')
    .split('|').map(Number);
  assert.ok(budget.length === 3 && budget.every(Number.isInteger) && budget[0] >= 2,
    'Auth messages reserved quota');
  previousCounts = budget;
  const intervals = ['hour', 'day', 'month'];
  for (const [i, limit] of [30, 100, 2000].entries()) {
    const counts = budget.map((count, index) => index === i ? limit : count);
    const assignments = intervals.map((interval, index) => `${interval}_count=${counts[index]}`);
    sql(`update private.auth_email_quota set ${assignments.join(', ')} where singleton`);
    const blocked = `${randomUUID()}@example.test`;
    const denied = await call('signup', { email: blocked, password, ...token });
    const deniedUser = denied.body.user ?? denied.body;
    if (deniedUser.id) userIds.add(deniedUser.id);
    assert.equal(denied.status, 429, `${intervals[i]} quota rejection (${denied.code ?? 'unknown'})`);
    assert.equal((await messages(blocked, 'Konfirmasi pendaftaran Laurum staging')).length, 0);
  }
  console.log('PASS Auth quota blocks delivery at hourly, daily and monthly limits');

  if (process.env.LAURUM_STAGING_TEST_LOGIN_LIMIT === '1') {
    let limited = false;
    for (let i = 0; i < 40; i++) {
      const attempt = await login(next);
      if (attempt.status === 429) {
        limited = true;
        break;
      }
      assert.equal(attempt.status, 200, 'Known fixture password signs in before the limit');
    }
    assert.ok(limited, 'Staging login must return 429 once its IP bucket runs out');
    await new Promise((resolve) => setTimeout(resolve, 22000));
    assert.equal((await login(next)).status, 200, 'Login recovers after the bucket refills');
    console.log('PASS Password login returns 429 at the rate limit and recovers after refill');
  }
} finally {
  if (previousCounts) {
    const [hour, day, month] = previousCounts;
    sql(`update private.auth_email_quota set hour_count=${hour}, day_count=${day}, month_count=${month} where singleton`);
  }
  for (const id of userIds) {
    await call(`admin/users/${id}`, null, { method: 'DELETE', administrator: true });
  }
}
