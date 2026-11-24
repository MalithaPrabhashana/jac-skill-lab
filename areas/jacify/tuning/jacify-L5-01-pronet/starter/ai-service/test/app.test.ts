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

const fitBody = JSON.stringify({
  job: { title: "Dev", company: "Acme", description: "" },
  person: { name: "Ada", headline: "", skills: [] },
});

test("demo mode answers with the canned fit and answer", async () => {
  await withServer({}, async (base) => {
    const fit = await fetch(`${base}/v1/fit`, { method: "POST", headers, body: fitBody });
    assert.deepEqual(await fit.json(), { score: 80, reasons: ["Demo reason."] });
    const ask = await fetch(`${base}/v1/ask`, { method: "POST", headers, body: JSON.stringify({ question: "hi" }) });
    assert.deepEqual(await ask.json(), { answer: "A demo answer." });
  });
});

test("an unparseable fit is a 422 output_parse_error; no token is a 403", async () => {
  await withServer({ fitModel: new DemoChatModel(["sorry"]) }, async (base) => {
    const resp = await fetch(`${base}/v1/fit`, { method: "POST", headers, body: fitBody });
    assert.equal(resp.status, 422);
    assert.equal(((await resp.json()) as any).error, "output_parse_error");
    const anon = await fetch(`${base}/v1/fit`, { method: "POST", body: fitBody, headers: { "Content-Type": "application/json" } });
    assert.equal(anon.status, 403);
  });
});

test("ask runs the search_people tool against the API and sends the result back", async () => {
  const model = new DemoChatModel([
    { content: "", toolCalls: [{ id: "c1", name: "search_people", arguments: { skill: "narwhal" } }] },
    "Found them.",
  ]);
  const calls: string[] = [];
  const fetcher = async (url: string, init: { headers: Record<string, string> }) => {
    calls.push(`${url} owner=${init.headers["X-Owner-Id"]}`);
    return new Response(JSON.stringify({ names: ["tool-target"] }), { status: 200 });
  };
  await withServer({ askModel: model, fetcher }, async (base) => {
    const resp = await fetch(`${base}/v1/ask`, { method: "POST", headers, body: JSON.stringify({ question: "Who?" }) });
    assert.deepEqual(await resp.json(), { answer: "Found them." });
  });
  assert.deepEqual(calls, ["http://localhost:8001/internal/people/search?skill=narwhal owner=7"]);
  assert.ok(JSON.stringify(model.seen[1]).includes("tool-target"));
  assert.ok(JSON.stringify(model.seenTools[0]).includes("who have a skill"));
  assert.ok(JSON.stringify(model.seen[0]).includes("Answer a question about the user's network."));
});
