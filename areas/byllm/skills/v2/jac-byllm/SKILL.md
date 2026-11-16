---
name: jac-byllm
description: Write Jac functions implemented by a model with byLLM (`by llm`) on jac 0.39 - sem descriptions, enum/obj returns, tools, conversations, errors, and MockLLM for offline runs and tests. Load before writing any `by llm` code.
---

# Jac byLLM API sheet (jac 0.39)

Jac is not Python: blocks use `{ }`, statements end with `;`, every parameter, return and `has` field is typed.

- Import: `import from jaclang.byllm.lib { MockLLM, MockToolCall, OutputConversionError }`.
- Model: one module-level `glob llm = MockLLM(outputs=[]);` offline, or `Model(model_name="gpt-4o")` for real.
- A model-implemented function is a declaration with no body ending in `by llm();`, for example `def triage(ticket: str) -> Triage by llm();`.
- Describe the function, each parameter and each obj field with separate `sem` lines after the declaration: `sem triage = "...";`, `sem triage.ticket = "...";`, `sem Triage.summary = "...";`.
- Tools: `by llm(tools=[km_to_miles])`, passing function references; give each tool its own `sem`.
- `sem` is what the model sees. One plain string per `sem`; `sem X = ("a" "b");` does not parse. Docstrings and comments are not sent.
- Return types can be `str`, `int`, `bool`, enums, `obj`s, `list[...]`, and `T | None`.
- Method form: `def advise(q: str) -> str by llm(tools=[self.deposit]);` inside an `obj`; the object's fields are sent as context.
- Multi-turn: `def chat(m: str) -> str by llm(conversation=history, system_prompt="...");` where `history` is a caller-owned list, appended in place.
- A typed answer that cannot be converted raises `OutputConversionError` after retries. Catch that, not `Exception`.
- A `by llm` function has no body; never write both.

MockLLM:
- `outputs` are used in order, one per model call. For a typed return, queue the value itself: `Priority.HIGH`, `Triage(priority=Priority.LOW, summary="x")`.
- A tool call is `MockToolCall(tool=km_to_miles, args={"km": 10.0})`, followed by the final answer.
- Inspect what was sent: `llm.seen` (one entry per call), `llm.sent("tools")`, `llm.exhausted()`.
- Tests can swap the model: `import main; main.llm = MockLLM(outputs=[...]);`

Check with `jac check main.jac`, then `jac run main.jac`.
