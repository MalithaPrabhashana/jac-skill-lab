# Skillpath

A learning planner. Each user signs up and keeps their own catalogue of topics: what each topic
is about, how many hours it takes, its tags, and which topics must be learned before it. Users mark
topics as learned and attach study resources. The app works out what to study next and in what
order, finds related topics, and a language model plans study sessions and answers questions about
the learning plan.

## Architecture

A single Jac web app (`kind = "web-app"` in `jac.toml`). There is no separate server, AI service or
client build: every user's topics live as nodes on their own `root`, the model features are plain
Jac functions, and the pages call those functions directly.

- `catalog.jac`: the `Topic` node and `Requires` edge, the `TopicSummary` / `TopicView` / `Resource`
  DTOs, and the endpoints for adding, listing, viewing, removing and tagging topics, marking a
  topic learned, and adding resources.
- `paths.jac`: questions about the prerequisite graph — adding and removing prerequisites (refusing
  loops), what a topic needs within a number of steps, study order, related topics, and the topics
  ready to learn. `needs_first` (used as a tool by the model) lives here too.
- `ai.jac`: the two model features — `study_plan` (sessions and hours for a topic) and `ask` (a
  question about the learning plan, which may call `needs_first`). `plan_llm` and `ask_llm` are
  `MockLLM`s so the app runs fully offline; swap them for a real model to go live.
- `main.jac`: imports every endpoint module (so they are served) and exports the client app.
- `pages/`: file-based routes — `/login`, `/topics`, `/topics/:id`, `/tags/:tag`, `/ready` — plus a
  shared layout with the signed-in header.
- `components/`: small client-side pieces (`TopicList`, `TagLinks`, `NameLine`, `ResourceList`)
  shared across pages.

Every endpoint except `needs_first` requires a login (`def:protect`); each user's topics live under
their own `root`, so one user never sees or changes another's data.

## Running

```
jac check .
jac build
jac run main.jac    # serves the app at http://localhost:8000
```
