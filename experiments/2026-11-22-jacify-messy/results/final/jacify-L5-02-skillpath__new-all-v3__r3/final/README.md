# Skillpath

A learning planner. Each user signs up and keeps their own catalogue of topics: what each topic
is about, how many hours it takes, its tags, and which topics must be learned before it. Users mark
topics as learned and attach study resources. The app works out what to study next and in what
order, finds related topics, and a language model plans study sessions and answers questions about
the learning plan.

A single Jac web app (`jac run main.jac`, served at http://localhost:8000): the server-side
modules hold the data on a per-user graph and are served as the API, byLLM provides the two model
features, and the client pages call them directly.

## Layout

- `catalog.jac`: the `Topic` node (name, summary, hours, learned, tags, resources), the `Requires`
  edge between topics, and the topic catalogue functions (`add_topic`, `list_topics`, `get_topic`,
  `remove_topic`, `set_learned`, `add_resource`, `tagged`). Each runs against the logged-in caller's
  own `root`, so one user's topics are never visible to another.
- `paths.jac`: questions about the `Requires` graph — `add_prerequisite`/`remove_prerequisite`
  (refusing self-loops and cycles), `prerequisites` (within a number of steps), `study_order`,
  `related` (by shared tags) and `ready`. `needs_first` is public (no login required) since byLLM
  calls it as a tool while answering a question.
- `ai.jac`: the two model features, each backed by its own `MockLLM` declared at module level
  (`plan_llm`, `ask_llm`) so tests can swap them. `study_plan` asks the model to plan study
  sessions for a topic (returning `None` for an unknown topic or an unparseable answer); `ask`
  answers a free-form question about the learning plan and may call `needs_first` as a tool.
- `components.jac`: small shared pieces of client UI (a topic list, a tag line, a resource list)
  reused by more than one page.
- `main.jac` + `pages/`: file-based routes — `/login`, `/topics`, `/topics/:id`, `/tags/:tag`,
  `/ready` — behind the built-in sign-up/log-in/log-out flow.

## Running

```
jac check .      # type-check every module
jac build        # produce dist/skillpath.jab
jac run main.jac # serve the app at http://localhost:8000
```
