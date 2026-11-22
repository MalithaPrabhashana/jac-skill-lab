# Skillpath

A learning planner. Each user signs up and keeps their own catalogue of topics: what each topic
is about, how many hours it takes, its tags, and which topics must be learned before it. Users mark
topics as learned and attach study resources. The app works out what to study next and in what
order, finds related topics, and a language model plans study sessions and answers questions about
the learning plan.

A single Jac web app (`jac.toml`, `kind = "web-app"`): one server, one client, one process.

## Layout

- `catalog.jac`: topics, tags, learned status and resources, scoped to the logged-in user's own
  graph (`root`). `Topic` and `ResourceItem` are graph nodes; `TopicSummary`, `TopicView` and
  `Resource` are the DTOs returned to callers.
- `paths.jac`: the prerequisite graph (`Requires` edges between `Topic` nodes) — adding and
  removing prerequisites (refusing loops), what a topic needs within a number of steps, study
  order, related topics and what is ready to learn.
- `ai.jac`: the two model features — `study_plan` (a `Plan` of study sessions) and `ask` (answers
  a question, and may call the `needs_first` tool to see what a topic still needs). Each feature
  calls a module-level `MockLLM` (`plan_llm`, `ask_llm`) that stands in for a real model in this
  environment.
- `main.jac`: imports every server module (so it is served) and exports the client app.
- `pages/`: file-based routes — `/login`, `/` (redirects to `/topics`), `/topics`, `/topics/:id`,
  `/tags/:tag`, `/ready` — plus the shared `layout.jac` shell (nav + log out).
- `components/`: the client's reusable pieces (forms, lists, panels).

Every server function except `needs_first` requires login (`:protect`) and only ever sees the
calling user's own topics, via their own `root`; `needs_first` is `:pub` so the model's tool call
never needs its own credentials.

## Running

```
jac check .
jac build
jac run main.jac   # http://localhost:8000
```
