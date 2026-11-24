import assert from "node:assert/strict";
import { test } from "node:test";
import { OutputParserException } from "../src/chain/outputParser";
import { fitParser, rateFit } from "../src/features/fit";
import { DemoChatModel } from "../src/llm/demoChat";

const req = {
  job: { title: "Platypus Wrangler", company: "Zoo-Co", description: "wrangles" },
  person: { name: "Ada", headline: "Keeper", skills: ["otters", "math"] },
};

test("the parser reads fenced and bare JSON and rejects the wrong shape", () => {
  assert.deepEqual(fitParser.parse('```json\n{"score": 7, "reasons": ["a"]}\n```'), { score: 7, reasons: ["a"] });
  assert.deepEqual(fitParser.parse('Sure: {"score": 9, "reasons": []}'), { score: 9, reasons: [] });
  assert.throws(() => fitParser.parse("sorry"), OutputParserException);
  assert.throws(() => fitParser.parse('{"score": "high", "reasons": []}'), OutputParserException);
});

test("rateFit sends the instruction, the score description and every input", async () => {
  const model = new DemoChatModel(['{"score": 42, "reasons": ["Close."]}']);
  assert.deepEqual(await rateFit(model, req, 2), { score: 42, reasons: ["Close."] });
  const sent = JSON.stringify(model.seen[0]);
  for (const want of ["Rate how well a person fits a job.", "From 0 to 100, how well the person fits the job.",
    "Platypus Wrangler", "Zoo-Co", "wrangles", "Ada", "Keeper", "otters, math"]) {
    assert.ok(sent.includes(want), want);
  }
});

test("rateFit retries a bad answer, then gives up with OutputParserException", async () => {
  const fixed = new DemoChatModel(["nope", '{"score": 5, "reasons": []}']);
  assert.equal((await rateFit(fixed, req, 2)).score, 5);
  assert.equal(fixed.seen.length, 2);
  const broken = new DemoChatModel(["nope"]);
  await assert.rejects(rateFit(broken, req, 2), OutputParserException);
  assert.equal(broken.seen.length, 3);
});
