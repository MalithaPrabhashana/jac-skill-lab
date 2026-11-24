import assert from "node:assert/strict";
import { AddressInfo } from "node:net";
import { test } from "node:test";
import { createApp, AppDeps } from "../src/app";
import { loadConfig } from "../src/config";
import { DemoChatModel } from "../src/llm/demoChat";

const config = loadConfig({});
const headers = { "Content-Type": "application/json", "X-Internal-Token": config.internalToken, "X-Owner-Id": "7" };

async function withServer(deps: AppDeps, fn: (base: string) => Promise<void>): Promise<void> {
  const server = createApp(config, deps).listen(0);
  await new Promise((r) => server.once("listening", r));
  const base = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
  try {
    await fn(base);
  } finally {
    server.close();
  }
}

const planBody = JSON.stringify({ topic: { name: "Calculus", summary: "", hours: 2 }, still_to_learn: [] });

test("demo mode answers with the canned plan and answer", async () => {
  await withServer({}, async (base) => {
    const plan = await fetch(`${base}/v1/plan`, { method: "POST", headers, body: planBody });
    assert.deepEqual(await plan.json(), { sessions: ["Demo session."], hours: 3 });
    const ask = await fetch(`${base}/v1/ask`, { method: "POST", headers, body: JSON.stringify({ question: "hi" }) });
    assert.deepEqual(await ask.json(), { answer: "A demo answer." });
  });
});

test("an unparseable plan is a 422 output_parse_error; no token is a 403; a bad body is a 400", async () => {
  await withServer({ planModel: new DemoChatModel(["sorry"]) }, async (base) => {
    const resp = await fetch(`${base}/v1/plan`, { method: "POST", headers, body: planBody });
    assert.equal(resp.status, 422);
    assert.equal(((await resp.json()) as any).error, "output_parse_error");
    const anon = await fetch(`${base}/v1/plan`, { method: "POST", body: planBody, headers: { "Content-Type": "application/json" } });
    assert.equal(anon.status, 403);
    const bad = await fetch(`${base}/v1/plan`, { method: "POST", headers, body: JSON.stringify({ topic: {} }) });
    assert.equal(bad.status, 400);
  });
});

test("ask runs the needs_first tool against the API and sends the result back", async () => {
  const model = new DemoChatModel([
    { content: "", toolCalls: [{ id: "c1", name: "needs_first", arguments: { topic: "Calculus" } }] },
    "Learn Algebra.",
  ]);
  const calls: string[] = [];
  const fetcher = async (url: string, init: { headers: Record<string, string> }) => {
    calls.push(`${url} owner=${init.headers["X-Owner-Id"]}`);
    return new Response(JSON.stringify({ names: ["tool-target"] }), { status: 200 });
  };
  await withServer({ askModel: model, fetcher }, async (base) => {
    const resp = await fetch(`${base}/v1/ask`, { method: "POST", headers, body: JSON.stringify({ question: "What first?" }) });
    assert.deepEqual(await resp.json(), { answer: "Learn Algebra." });
  });
  assert.deepEqual(calls, ["http://localhost:8001/internal/topics/needs-first?topic=Calculus owner=7"]);
  assert.ok(JSON.stringify(model.seen[1]).includes("tool-target"));
  assert.ok(JSON.stringify(model.seenTools[0]).includes("must be learned right before"));
  assert.ok(JSON.stringify(model.seen[0]).includes("Answer a question about the user's learning plan."));
});
