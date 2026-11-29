type Email = { to: string; subject: string; text: string };
type Dependencies = {
  origin: string;
  verify: (payload: string, headers: Record<string, string>) => unknown;
  reserve: () => Promise<boolean>;
  send: (email: Email) => Promise<void>;
  monitorBudget?: () => Promise<void>;
};

const callbacks = new Set(["laurum://auth-callback", "laurum-staging-beta://auth-callback"]);

function response(status: number, message?: string) {
  return Response.json(message ? { error: { http_code: status, message } } : {}, { status });
}

export function createHandler({ origin, verify, reserve, send, monitorBudget }: Dependencies) {
  return async (request: Request): Promise<Response> => {
    if (request.method !== "POST") return response(405, "Method not allowed");
    let payload: {
      user?: { email?: string };
      email_data?: { email_action_type?: string; token?: string; token_hash?: string; redirect_to?: string };
    };
    try {
      const text = await request.text();
      if (text.length > 32768) return response(413, "Payload too large");
      payload = verify(text, Object.fromEntries(request.headers)) as typeof payload;
    } catch {
      return response(401, "Invalid hook signature");
    }
    if (new URL(request.url).pathname.endsWith("/budget-alerts")) {
      if (!monitorBudget) return response(503, "Budget monitoring unavailable");
      try {
        await monitorBudget();
        return response(200);
      } catch {
        return response(503, "Budget alert delivery unavailable");
      }
    }
    const to = payload?.user?.email;
    const data = payload?.email_data;
    if (!to || !/^[^\s,@<>]+@[^\s,@<>]+$/.test(to) || !data) {
      return response(400, "Invalid email payload");
    }
    const action = data.email_action_type;
    let content: Email;
    if (action === "recovery" && /^\d{6}$/.test(data.token ?? "")) {
      content = { to, subject: "Reset sandi Laurum", text: `Kode reset: ${data.token}` };
    } else if (
      (action === "signup" || action === "invite" || action === "magiclink") &&
      data.token_hash && /^[\w-]+$/.test(data.token_hash)
    ) {
      const url = new URL("/auth/v1/verify", origin);
      url.searchParams.set("type", action);
      url.searchParams.set("token", data.token_hash);
      if (data.redirect_to && callbacks.has(data.redirect_to)) {
        url.searchParams.set("redirect_to", data.redirect_to);
      }
      const subject = action === "signup" ? "Konfirmasi pendaftaran Laurum"
        : action === "invite" ? "Undangan Laurum" : "Tautan masuk Laurum";
      content = { to, subject, text: url.href };
    } else {
      return response(400, "Unsupported email action");
    }
    try {
      if (!await reserve()) {
        return Response.json({ error: { http_code: 429, message: "Email quota reached" } });
      }
      await send(content);
      return response(200);
    } catch {
      return response(503, "Email delivery unavailable");
    }
  };
}
