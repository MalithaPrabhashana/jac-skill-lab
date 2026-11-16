---
name: jac
description: Write Jac code on jac 0.39 - graph code (nodes, typed edges, walkers, traversal, edge filters, deletion) and byLLM (`by llm` functions, sem, tools, MockLLM). Load before writing or fixing any Jac code.
---

# Jac rules (jac 0.39)

Jac is not Python: blocks use `{ }`, statements end with `;`, every parameter, return and `has` field is typed.
## Graph: nodes, edges, walkers


- Every edge names its endpoints with a double-dash arrow: `edge Follows: User --> User { has since: int = 0; }`. `edge E {}` is E2086; `User -> User` does not parse.
- Connect with a typed edge: `a +>:Follows(since=2020):+> b;`
- Out-neighbours `[a ->:Follows:->]`, in-neighbours `[a <-:Follows:<-]`.
- Filter on edge fields: `[a ->:Follows:since >= 2020:->]`. Several conditions are separated by commas, not `and`: `[a ->:Follows:active == True, since >= 2020:->]`. Compare booleans explicitly, `active == True`: the bare `:active:` form passes `jac check` but crashes `jac run`, even though warning W2075 suggests it.
- Narrow by node type with `[a -->][?:Post]`. Backtick filters like `(\`?Post)` and `-->:E:-->` are old syntax and do not parse.
- Edge objects: `[edge a ->:Follows:->]` (read `e.since`). Delete edges: `del [edge a ->:Follows:since < 2000:->];`
- Walker with cycle guard, then read its fields after spawning:
  `walker Reach { has seen: list[User] = []; can step with User entry { if here in self.seen { skip; } self.seen.append(here); visit [here ->:Follows:->]; } }`
  `w = Reach(); a spawn w; print(len(w.seen));`
- In a walker `here` is the current node and `self` the walker. `visit` takes nodes or edges, never names or strings.
- A walker ability on the root node is `with Root entry` (capital R); `root` is the value.
- Reserved words cannot be variable names: `walker`, `node`, `edge`, `root`, `here`, `visitor`, `visit`, `skip`, `spawn`.
- Imports: `import from main { User, feed }` has no trailing semicolon; `import os;` does.
- Parameterise generic types: `list[Task]`, `dict[str, int]`. Bare `list` or `dict` is E1036.
- Lambdas: `lambda (p: Post) -> int { return -p.ts; }`. Python's `lambda p: ...` does not parse.
- Optional fields: check before use, `if self.ticket is not None { here +>:Holds:+> self.ticket; }`.
- `root` persists between `jac run` calls (stored in `.jac/data`): anything you attach to `root` is still there next run. Build demo graphs on fresh nodes, or check for existing ones first.

### Worked example (runs as is)

```jac
node User { has name: str; }
node Post { has text: str; has ts: int; }
edge Follows: User --> User { has since: int = 0; has active: bool = True; }
edge Authored: User --> Post {}

walker Reach {
    has seen: list[User] = [];
    can step with User entry {
        if here in self.seen { skip; }
        self.seen.append(here);
        visit [here ->:Follows:->];
    }
}

def followers(u: User) -> list[str] {
    return sorted([f.name for f in [u <-:Follows:<-]]);
}

def feed(u: User) -> list[str] {
    posts: list[Post] = [];
    for f in [u ->:Follows:active == True:->] {
        posts.extend([f ->:Authored:->]);
    }
    return [p.text for p in sorted(posts, key=lambda (p: Post) -> int { return -p.ts; })];
}

def unfollow_old(u: User, year: int) -> int {
    n = len([edge u ->:Follows:since < year:->]);
    del [edge u ->:Follows:since < year:->];
    return n;
}

with entry:__main__ {
    a = User(name="a"); b = User(name="b"); c = User(name="c");
    a +>:Follows(since=2019):+> b;
    a +>:Follows(since=2022):+> c;
    c +>:Follows():+> a;                      # cycle
    b +>:Authored:+> Post(text="old", ts=1);
    c +>:Authored:+> Post(text="new", ts=2);
    print(feed(a));                           # ['new', 'old']
    print(followers(a));                      # ['c']
    w = Reach(); a spawn w;
    print(len(w.seen) - 1);                   # 2 reachable, cycle handled
    print(unfollow_old(a, 2020));             # 1
}
```

## byLLM: functions implemented by a model


```jac
import from jaclang.byllm.lib { MockLLM, MockToolCall, OutputConversionError }

glob llm = MockLLM(outputs=[]);   # offline model; a real one is Model(model_name="gpt-4o")

enum Priority { LOW, HIGH }
obj Triage { has priority: Priority; has summary: str; has owner: str | None = None; }
sem Triage.summary = "One sentence, under 20 words.";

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
- Fill the queue after the types exist: declare `glob llm = MockLLM(outputs=[]);` near the top, then set `llm.outputs = [Triage(...), ...];` inside `with entry:__main__ { }`. Putting `Triage(...)` in the glob above the `obj Triage` declaration fails at run time.
- Tests can swap the model: `import main; main.llm = MockLLM(outputs=[...]);` (`import from main { triage }` has no trailing semicolon).

Check with `jac check main.jac`, then `jac run main.jac`.
