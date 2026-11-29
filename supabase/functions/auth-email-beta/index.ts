import nodemailer from "npm:nodemailer@10.6.1";
import { Webhook } from "npm:standardwebhooks@1.0.0";
import { createHandler } from "./handler.ts";

const origin = Deno.env.get("SUPABASE_URL");
const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
const hookSecret = Deno.env.get("LAURUM_BETA_EMAIL_HOOK_SECRET");
const user = Deno.env.get("LAURUM_BETA_GMAIL_USER");
const pass = Deno.env.get("LAURUM_BETA_GMAIL_APP_PASSWORD");
const alertRecipient = Deno.env.get("LAURUM_BETA_BUDGET_ALERT_RECIPIENT");
if (!origin || !serviceKey || !hookSecret?.startsWith("v1,whsec_") || !user || !pass) {
  throw new Error("Missing Laurum beta email configuration");
}

const webhook = new Webhook(hookSecret.slice("v1,whsec_".length));
const transport = nodemailer.createTransport({
  host: "smtp.gmail.com",
  port: 465,
  secure: true,
  auth: { user, pass },
  connectionTimeout: 2500,
  greetingTimeout: 2000,
  socketTimeout: 3500,
});

async function rpc(name: string, payload: object): Promise<Response> {
  const response = await fetch(new URL(`/rest/v1/rpc/${name}`, origin), {
    method: "POST",
    headers: {
      apikey: serviceKey,
      Authorization: `Bearer ${serviceKey}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify(payload),
    signal: AbortSignal.timeout(1500),
  });
  if (!response.ok) throw new Error("Email quota RPC unavailable");
  return response;
}

async function sendBudgetAlerts(recipient: string) {
  const alerts = await (await rpc("claim_auth_email_budget_alerts", {})).json();
  for (const alert of alerts) {
    await transport.sendMail({
      from: { name: "Laurum", address: user },
      to: recipient,
      subject: `Kuota email Laurum One: ${alert.period} ${alert.threshold}%`,
      text: `Reservasi: ${alert.reserved}/${alert.quota}. Periode UTC mulai ${alert.window_start}.`,
      signal: AbortSignal.timeout(3500),
    });
    await rpc("complete_auth_email_budget_alert", {
      alert_period: alert.period,
      alert_window: alert.window_start,
      alert_threshold: alert.threshold,
      alert_claim: alert.claimed_at,
    });
  }
}

Deno.serve(createHandler({
  origin,
  verify: (payload, headers) => webhook.verify(payload, headers),
  monitorBudget: alertRecipient ? () => sendBudgetAlerts(alertRecipient) : undefined,
  reserve: async () => {
    const response = await rpc("reserve_auth_email", {});
    if (alertRecipient) {
      EdgeRuntime.waitUntil(sendBudgetAlerts(alertRecipient).catch(() => {
        console.error("Laurum budget alert delivery failed");
      }));
    }
    return await response.json() === true;
  },
  send: async (email) => {
    await transport.sendMail({
      from: { name: "Laurum", address: user },
      ...email,
      signal: AbortSignal.timeout(3500),
    });
  },
}));
