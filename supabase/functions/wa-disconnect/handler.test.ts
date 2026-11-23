import { test } from "node:test";
import assert from "node:assert/strict";
import { createHandler } from "./handler.ts";

const owner = "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa";
const instance = "laurum-aaaaaaaa";
const config = {
  url: "http://local.test",
  publicKey: "test-public",
  serviceKey: "test-secret",
  evolutionUrl: "http://evolution.test",
  evolutionKey: "evolution-secret",
};

const input = () => new Request("http://local.test/wa-disconnect", {
  method: "POST",
  headers: { Authorization: "Bearer test-user-session" },
});

type Call = { url: string; method: string; body: any };

function fake(routes: (call: Call) => Response | undefined) {
  const calls: Call[] = [];
  const fetcher = async (url: string | URL | Request, init?: RequestInit) => {
    const call: Call = {
      url: String(url),
      method: init?.method ?? "GET",
      body: init?.body ? JSON.parse(String(init.body)) : undefined,
    };
    calls.push(call);
    const response = routes(call);
    if (!response) throw new Error(`unexpected ${call.method} ${call.url}`);
    return response;
  };
  return { calls, fetcher };
}

test("Requires POST, a verified owner and every secret", async () => {
  let calls = 0;
  const handler = createHandler(config, async () => { calls++; return new Response(null, { status: 401 }); });
  assert.equal((await handler(new Request("http://local.test/wa-disconnect"))).status, 405);
  assert.equal((await handler(new Request("http://local.test/wa-disconnect", { method: "POST" }))).status, 401);
  assert.equal(calls, 0);
  assert.equal((await handler(input())).status, 401);
  assert.equal(calls, 1);
});

test("An owner without a connection is already unlinked", async () => {
  const { calls, fetcher } = fake((call) => {
    if (call.url.endsWith("/auth/v1/user")) return Response.json({ id: owner });
    if (call.url.includes("/rest/v1/wa_connections?owner_id=")) return Response.json([]);
    return undefined;
  });
  const response = await createHandler(config, fetcher)(input());
  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), { code: "no_connection", status: "belum" });
  assert.ok(!calls.some((c) => c.url.includes("/instance/logout/")));
});

test("Logs out the instance and stamps the row as terputus", async () => {
  const { calls, fetcher } = fake((call) => {
    if (call.url.endsWith("/auth/v1/user")) return Response.json({ id: owner });
    if (call.url.includes("/rest/v1/wa_connections?owner_id=")) {
      return Response.json([{ instance_id: instance }]);
    }
    if (call.url.endsWith(`/instance/logout/${instance}`)) {
      return Response.json({ status: "SUCCESS" });
    }
    if (call.url.endsWith("/rest/v1/rpc/set_wa_connection_status")) {
      return Response.json({ code: "updated" });
    }
    return undefined;
  });
  const response = await createHandler(config, fetcher)(input());
  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), { code: "ok", status: "terputus" });
  const logout = calls.find((c) => c.url.includes("/instance/logout/"));
  assert.equal(logout?.method, "DELETE");
  assert.deepEqual(
    calls.find((c) => c.url.includes("/rpc/"))?.body,
    { p_instance_id: instance, p_status: "terputus" },
  );
});

test("A missing instance still stamps the row; upstream failures stay opaque", async () => {
  const missing = fake((call) => {
    if (call.url.endsWith("/auth/v1/user")) return Response.json({ id: owner });
    if (call.url.includes("/rest/v1/wa_connections?owner_id=")) {
      return Response.json([{ instance_id: instance }]);
    }
    if (call.url.endsWith(`/instance/logout/${instance}`)) return new Response(null, { status: 404 });
    if (call.url.endsWith("/rest/v1/rpc/set_wa_connection_status")) {
      return Response.json({ code: "updated" });
    }
    return undefined;
  });
  const ok = await createHandler(config, missing.fetcher)(input());
  assert.equal(ok.status, 200);
  assert.equal((await ok.json()).status, "terputus");

  const broken = fake((call) => {
    if (call.url.endsWith("/auth/v1/user")) return Response.json({ id: owner });
    if (call.url.includes("/rest/v1/wa_connections?owner_id=")) {
      return Response.json([{ instance_id: instance }]);
    }
    if (call.url.includes("/instance/logout/")) {
      return new Response("upstream-private-details", { status: 500 });
    }
    return undefined;
  });
  const failed = await createHandler(config, broken.fetcher)(input());
  assert.equal(failed.status, 503);
  assert.equal(await failed.text(), '{"code":"unavailable"}');
});
