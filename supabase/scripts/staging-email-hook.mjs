import { createHmac, timingSafeEqual } from 'node:crypto';
import { createServer } from 'node:http';
import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { monitorBudgetAlerts } from './staging-budget-alerts.mjs';

const api = 'http://127.0.0.1:55321';
const inbox = 'http://127.0.0.1:55324';
const serviceKey = process.env.LAURUM_STAGING_SERVICE_KEY;
const secret = Buffer.from(process.env.LAURUM_STAGING_HOOK_KEY ?? '', 'base64');
const externalRecipient = process.env.LAURUM_STAGING_EMAIL_RECIPIENT?.toLowerCase();
const gmailEnabled = Boolean(externalRecipient && process.env.LAURUM_STAGING_GMAIL_USER &&
  process.env.LAURUM_STAGING_GMAIL_APP_PASSWORD);
if (!serviceKey || secret.length !== 32) throw new Error('Missing staging credentials');
const gmailBudgetAlerts = process.env.LAURUM_STAGING_GMAIL_BUDGET_ALERTS === '1';
if (gmailBudgetAlerts && !gmailEnabled) throw new Error('Missing staging Gmail configuration');

function sendGmail(email, content, timeout = 4000) {
  return new Promise((resolve) => {
    const script = fileURLToPath(new URL('staging-gmail.py', import.meta.url));
    const smtp = spawn('python', [script], {
      stdio: ['pipe', 'ignore', 'inherit'],
      windowsHide: true,
      timeout,
    });
    smtp.on('error', (error) => {
      console.error(`Staging Gmail process failed: ${error.code ?? 'unknown'}`);
      resolve(false);
    });
    smtp.on('close', (code) => resolve(code === 0));
    smtp.stdin.on('error', () => resolve(false));
    smtp.stdin.end(JSON.stringify({ email, ...content }));
  });
}

function verified(headers, body) {
  const id = headers['webhook-id'];
  const timestamp = headers['webhook-timestamp'];
  const signatures = headers['webhook-signature'];
  if (!id || !/^\d+$/.test(timestamp) || !signatures) return false;
  if (Math.abs(Date.now() / 1000 - Number(timestamp)) > 300) return false;
  const expected = createHmac('sha256', secret).update(`${id}.${timestamp}.`).update(body).digest();
  return signatures.split(' ').some((signature) => {
    if (!signature.startsWith('v1,')) return false;
    const actual = Buffer.from(signature.slice(3), 'base64');
    return actual.length === expected.length && timingSafeEqual(actual, expected);
  });
}

const headers = { 'Content-Type': 'application/json' };
function reply(response, status, message) {
  response.writeHead(status, headers).end(JSON.stringify(message
    ? { error: { http_code: status, message } }
    : {}));
}

createServer(async (request, response) => {
  if (request.method !== 'POST' || request.url !== '/auth-email') {
    return reply(response, 404, 'Not found');
  }
  try {
    const chunks = [];
    let size = 0;
    for await (const chunk of request) {
      size += chunk.length;
      if (size > 32768) return reply(response, 413, 'Request too large');
      chunks.push(chunk);
    }
    const body = Buffer.concat(chunks);
    if (!verified(request.headers, body)) return reply(response, 401, 'Invalid hook signature');
    const { user, email_data: mail } = JSON.parse(body);
    const email = user?.email ?? '';
    const localFixture = /^[-\w.]+@example\.test$/i.test(email);
    const externalFixture = !localFixture && gmailEnabled && email.toLowerCase() === externalRecipient;
    if (!localFixture && !externalFixture) return reply(response, 400, 'Fixture email required');
    let content;
    if (mail?.email_action_type === 'signup' &&
        typeof mail.token_hash === 'string' && /^[\w-]+$/.test(mail.token_hash)) {
      if (externalFixture && !process.env.LAURUM_STAGING_PUBLIC_API) {
        return reply(response, 503, 'Staging HTTPS required');
      }
      const link = new URL('/auth/v1/verify', externalFixture
        ? process.env.LAURUM_STAGING_PUBLIC_API : api);
      if (externalFixture && link.protocol !== 'https:') {
        return reply(response, 503, 'Staging HTTPS required');
      }
      link.search = new URLSearchParams({ token: mail.token_hash, type: 'signup' });
      if (['laurum-staging://auth-callback', 'laurum-staging-beta://auth-callback'].includes(mail.redirect_to)) {
        link.searchParams.set('redirect_to', mail.redirect_to);
      }
      content = { Subject: 'Konfirmasi pendaftaran Laurum staging', Text: link.href };
    } else if (mail?.email_action_type === 'recovery' && /^\d{6}$/.test(mail.token)) {
      content = { Subject: 'Reset sandi Laurum staging', Text: `Kode reset: ${mail.token}` };
    } else {
      return reply(response, 400, 'Unsupported staging email');
    }
    const reservation = await fetch(`${api}/rest/v1/rpc/reserve_auth_email`, {
      method: 'POST',
      headers: { ...headers, apikey: serviceKey, Authorization: `Bearer ${serviceKey}` },
      body: '{}',
      signal: AbortSignal.timeout(1500),
    });
    if (!reservation.ok) return reply(response, 503, 'Quota unavailable');
    if (await reservation.json() !== true) {
      // Pass a terminal decision to Auth without asking it to retry the hook.
      return response.writeHead(200, headers).end(JSON.stringify({
        error: { http_code: 429, message: 'Email quota reached' },
      }));
    }
    if (externalFixture) {
      if (!await sendGmail(email, content)) return reply(response, 503, 'Email delivery failed');
      return reply(response, 200);
    }
    const delivery = await fetch(`${inbox}/api/v1/send`, {
      method: 'POST',
      headers,
      body: JSON.stringify({ From: { Email: 'laurum@example.test' }, To: [{ Email: email }], ...content }),
      signal: AbortSignal.timeout(1500),
    });
    if (!delivery.ok) return reply(response, 503, 'Email delivery failed');
    reply(response, 200);
  } catch {
    reply(response, 503, 'Staging email unavailable');
  }
}).listen(55328, '0.0.0.0', () => {
  console.log('Laurum staging email hook ready');
  void monitorBudgetAlerts(gmailBudgetAlerts
    ? (message) => sendGmail(externalRecipient, message, 30_000)
    : undefined);
});
