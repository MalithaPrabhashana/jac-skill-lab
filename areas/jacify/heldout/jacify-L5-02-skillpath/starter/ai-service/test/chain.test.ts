import assert from "node:assert/strict";
import { test } from "node:test";
import { OutputParserException } from "../src/chain/outputParser";
import { PromptTemplate } from "../src/chain/promptTemplate";
import { planParser, planStudy } from "../src/features/plan";
import { DemoChatModel } from "../src/llm/demoChat";

const req = {
  topic: { name: "Calculus", summary: "Rates of change", hours: 4173 },
  still_to_learn: ["Algebra", "Trigonometry"],
};

test("the template fills placeholders, joins lists and refuses missing values", () => {
  const t = new PromptTemplate("Learn {topic} after {before}");
  assert.deepEqual(t.variables, ["topic", "before"]);
  assert.equal(t.format({ topic: "Calculus", before: ["a", "b"] }), "Learn Calculus after a, b");
  assert.throws(() => t.format({ topic: "x" }), /before/);
});

test("the parser reads fenced and bare JSON and rejects the wrong shape", () => {
  assert.deepEqual(planParser.parse('```json\n{"sessions": ["a"], "hours": 7}\n```'), { sessions: ["a"], hours: 7 });
  assert.deepEqual(planParser.parse('Plan: {"sessions": [], "hours": 1}'), { sessions: [], hours: 1 });
  assert.throws(() => planParser.parse("sorry"), OutputParserException);
  assert.throws(() => planParser.parse('{"sessions": [], "hours": "lots"}'), OutputParserException);
});

test("planStudy sends the instruction, the hours description and every input", async () => {
  const model = new DemoChatModel(['{"sessions": ["One."], "hours": 42}']);
  assert.deepEqual(await planStudy(model, req, 2), { sessions: ["One."], hours: 42 });
  const sent = JSON.stringify(model.seen[0]);
  for (const want of ["Plan the study sessions for learning a topic.", "Total hours of study the plan needs.",
    "Calculus", "Rates of change", "4173", "Algebra, Trigonometry"]) {
    assert.ok(sent.includes(want), want);
  }
});

test("planStudy retries a bad answer, then gives up with OutputParserException", async () => {
  const fixed = new DemoChatModel(["nope", '{"sessions": [], "hours": 5}']);
  assert.equal((await planStudy(fixed, req, 2)).hours, 5);
  assert.equal(fixed.seen.length, 2);
  const broken = new DemoChatModel(["nope"]);
  await assert.rejects(planStudy(broken, req, 2), OutputParserException);
  assert.equal(broken.seen.length, 3);
});
