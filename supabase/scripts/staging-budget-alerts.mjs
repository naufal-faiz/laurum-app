import { execFile } from 'node:child_process';
import { readFile, rename, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { setTimeout } from 'node:timers/promises';
import { pathToFileURL } from 'node:url';
import { promisify } from 'node:util';

const directory = process.env.LAURUM_STAGING_ALERT_STATE_DIR;
if (!directory) throw new Error('Missing staging alert state directory');
const channel = process.env.LAURUM_STAGING_GMAIL_BUDGET_ALERTS === '1' ? 'gmail' : 'mailpit';
const statePath = join(directory, channel === 'gmail'
  ? 'email-budget-alerts-gmail.json'
  : 'email-budget-alerts.json');
const run = promisify(execFile);
const windows = [['jam', 30], ['hari', 100], ['bulan', 2000]];
const thresholds = [50, 80, 95];

async function loadState(statePath) {
  try {
    return JSON.parse(await readFile(statePath, 'utf8'));
  } catch (error) {
    if (error.code === 'ENOENT') return {};
    throw error;
  }
}

async function poll(deliver) {
  const { stdout } = await run('docker', ['exec', 'supabase_db_laurum-staging',
    'psql', '-X', '-U', 'postgres', '-d', 'postgres', '-v', 'ON_ERROR_STOP=1', '-Atc',
    `select date_trunc('hour', utc_now) as hour_window,
            date_trunc('day', utc_now) as day_window,
            date_trunc('month', utc_now) as month_window,
            case when hour_start = date_trunc('hour', utc_now) then hour_count else 0 end,
            case when day_start = date_trunc('day', utc_now) then day_count else 0 end,
            case when month_start = date_trunc('month', utc_now) then month_count else 0 end
       from private.auth_email_quota
       cross join (select statement_timestamp() at time zone 'UTC' as utc_now) now_utc
      where singleton`], { timeout: 5000, windowsHide: true });
  if (!stdout.trim()) return;
  await sendBudgetAlerts(stdout.trim().split('|'), statePath, deliver);
}

async function deliverToMailpit(message) {
  const response = await fetch('http://127.0.0.1:55324/api/v1/send', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      From: { Email: 'laurum@example.test' },
      To: [{ Email: 'budget-alerts@example.test' }],
      ...message,
    }),
    signal: AbortSignal.timeout(5000),
  });
  return response.ok;
}

export async function sendBudgetAlerts(fields, statePath, deliver = deliverToMailpit) {
  const state = await loadState(statePath);
  for (const [index, [period, limit]] of windows.entries()) {
    const start = fields[index];
    const count = Number(fields[index + 3]);
    if (state[period]?.start !== start) state[period] = { start, sent: [] };
    for (const percent of thresholds) {
      if (count * 100 < limit * percent || state[period].sent.includes(percent)) continue;
      const delivered = await deliver({
        Subject: `Kuota email Laurum staging: ${period} ${percent}%`,
        Text: `Reservasi: ${count}/${limit}. Periode UTC mulai ${start}.`,
      });
      if (!delivered) throw new Error('Budget alert delivery failed');
      state[period].sent.push(percent);
      await writeFile(`${statePath}.tmp`, JSON.stringify(state), 'utf8');
      await rename(`${statePath}.tmp`, statePath);
    }
  }
}

export async function monitorBudgetAlerts(deliver) {
  for (;;) {
    try {
      await poll(deliver);
    } catch (error) {
      console.error(`Staging budget alert check failed: ${error.code ?? error.message}`);
    }
    await setTimeout(30_000);
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  if (process.argv.includes('--once')) await poll();
  else await monitorBudgetAlerts();
}
