type Config = {
  url: string;
  publicKey: string;
  serviceKey: string;
  evolutionUrl: string;
  evolutionKey: string;
};

type Row = { instance_id: string };

const UUID = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i;
const INSTANCE = /^[A-Za-z0-9][A-Za-z0-9._-]{0,119}$/;

// Owner-initiated unlink: logout the Evolution instance, then stamp the row
// through the service-role RPC. Upstream details never reach the client.
export function createHandler(config: Config, request: typeof fetch = fetch) {
  return async (req: Request): Promise<Response> => {
    const reply = (status: number, payload: Record<string, unknown>) =>
      Response.json(payload, { status });
    if (req.method !== "POST") return reply(405, { code: "method_not_allowed" });
    const authorization = req.headers.get("authorization") ?? "";
    if (!/^Bearer \S+$/i.test(authorization)) {
      return reply(401, { code: "authentication_required" });
    }
    if (!config.url || !config.publicKey || !config.serviceKey ||
        !config.evolutionUrl || !config.evolutionKey) {
      return reply(503, { code: "unavailable" });
    }

    const admin = {
      apikey: config.serviceKey,
      Authorization: `Bearer ${config.serviceKey}`,
      "Content-Type": "application/json",
    };

    try {
      const verified = await request(`${config.url}/auth/v1/user`, {
        headers: { apikey: config.publicKey, Authorization: authorization },
        signal: AbortSignal.timeout(15000),
      });
      if (!verified.ok) {
        return reply(verified.status >= 500 ? 503 : 401, {
          code: verified.status >= 500 ? "unavailable" : "authentication_required",
        });
      }
      const user = await verified.json();
      if (typeof user?.id !== "string" || !UUID.test(user.id)) {
        return reply(401, { code: "authentication_required" });
      }

      const listed = await request(
        `${config.url}/rest/v1/wa_connections?owner_id=eq.${user.id}` +
          `&deleted_at=is.null&select=instance_id&limit=1`,
        { headers: admin, signal: AbortSignal.timeout(15000) },
      );
      if (!listed.ok) return reply(503, { code: "unavailable" });
      const rows = await listed.json();
      const row: Row | null = Array.isArray(rows) && rows.length > 0 ? rows[0] : null;
      if (!row) return reply(200, { code: "no_connection", status: "belum" });
      if (!INSTANCE.test(row.instance_id)) return reply(503, { code: "unavailable" });

      const closed = await request(
        `${config.evolutionUrl}/instance/logout/${row.instance_id}`,
        {
          method: "DELETE",
          headers: { apikey: config.evolutionKey },
          signal: AbortSignal.timeout(20000),
        },
      );
      if (!closed.ok && closed.status !== 404) {
        return reply(503, { code: "unavailable" });
      }

      const updated = await request(`${config.url}/rest/v1/rpc/set_wa_connection_status`, {
        method: "POST",
        headers: admin,
        body: JSON.stringify({ p_instance_id: row.instance_id, p_status: "terputus" }),
        signal: AbortSignal.timeout(15000),
      });
      if (!updated.ok) return reply(503, { code: "unavailable" });
      const result = await updated.json();
      if (result?.code !== "updated") return reply(503, { code: "unavailable" });
      return reply(200, { code: "ok", status: "terputus" });
    } catch {
      return reply(503, { code: "unavailable" });
    }
  };
}
