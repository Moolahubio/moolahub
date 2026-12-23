import assert from "node:assert/strict";
import { test } from "node:test";

import { buildApp } from "../src/app.ts";

test("GET /healthz answers ok", async (t) => {
  const app = buildApp({ logger: false });
  t.after(() => app.close());

  const response = await app.inject({ method: "GET", url: "/healthz" });

  assert.equal(response.statusCode, 200);
  assert.deepEqual(response.json(), { status: "ok" });
});

test("an unknown path is not found", async (t) => {
  const app = buildApp({ logger: false });
  t.after(() => app.close());

  const response = await app.inject({ method: "GET", url: "/wallets" });

  assert.equal(response.statusCode, 404);
});

test("the health check does not accept writes", async (t) => {
  const app = buildApp({ logger: false });
  t.after(() => app.close());

  const response = await app.inject({ method: "POST", url: "/healthz", payload: {} });

  assert.equal(response.statusCode, 404);
});

// The skeleton must stay a skeleton. Adding any route fails this test, so a
// new endpoint is a deliberate, reviewed change to this list.
test("the health check is the only route", async (t) => {
  const app = buildApp({ logger: false });
  t.after(() => app.close());
  await app.ready();

  const routes = app
    .printRoutes({ commonPrefix: false })
    .split("\n")
    .map((line) => line.replace(/^[\s│├└─]+/u, "").trim())
    .filter((line) => line !== "");

  assert.deepEqual(routes, ["/healthz (GET, HEAD)"]);
});
