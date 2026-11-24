---
name: jac-byllm
description: Write Jac functions implemented by a model with byLLM (`by llm`) on jac 0.39 - sem descriptions, enum/obj returns, tools, conversations, errors, and MockLLM for offline runs and tests. Load before writing any `by llm` code.
---

# Jac byLLM API sheet (jac 0.39)

Jac is not Python: blocks use `{ }`, statements end with `;`, every parameter, return and `has` field is typed.

```jac
import from jaclang.byllm.lib { MockLLM, MockToolCall, OutputConversionError }

enum Priority { LOW, HIGH }
obj Triage { has priority: Priority; has summary: str; has owner: str | None = None; }
sem Triage.summary = "One sentence, under 20 words.";

# offline model, declared after the types its outputs use; a real one is Model(model_name="gpt-4o")
glob llm = MockLLM(outputs=[Triage(priority=Priority.LOW, summary="A demo.") for _ in range(20)]);

def triage(ticket: str) -> Triage by llm();          # no body: the model produces a Triage
sem triage = "Triage a customer support ticket.";
sem triage.ticket = "The ticket text.";

def km_to_miles(km: float) -> float { return km * 0.621371; }
sem km_to_miles = "Convert kilometres to miles.";
def ask(q: str) -> str by llm(tools=[km_to_miles]);  # tools are function references
```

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
- Count outputs before running: every model call takes one, a tool loop takes one per step, and a typed answer that fails conversion is retried up to 3 more times (`max_output_retries`), each retry taking another. "MockLLM has no queued output left for call N" means the queue ran short.
- Fill the queue in the `glob` itself, below the types, as above. A `glob` above `obj Triage` fails at run time. Do not fill it in `with entry:__main__ { }`: that runs only when the file is run directly, never when a web app or a test imports it, so the queue stays empty.
- Tests can swap the model: `import main; main.llm = MockLLM(outputs=[...]);` (`import from main { triage }` has no trailing semicolon).

Check with `jac check main.jac`, then `jac run main.jac`.
