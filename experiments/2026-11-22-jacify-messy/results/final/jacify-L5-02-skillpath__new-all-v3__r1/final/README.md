# Skillpath

A learning planner. Each user signs up and keeps their own catalogue of topics: what each topic
is about, how many hours it takes, its tags, and which topics must be learned before it. Users mark
topics as learned and attach study resources. The app works out what to study next and in what
order, finds related topics, and a language model plans study sessions and answers questions about
the learning plan.

## Architecture

A single Jac web app (`jac.toml`, `kind = "web-app"`). The server and client live in the same
project and run as one process on `:8000`.

- `catalog.jac`: topics, their tags, progress and resources. `Topic` is a graph node kept under
  each user's own `root`, so `[root -->][?:Topic]` is that user's catalogue and every function is
  automatically scoped to the caller (`:protect`). `Resource` and the `TopicSummary`/`TopicView`
  DTOs live here too.
- `paths.jac`: the prerequisite graph. `Requires` is a typed edge between `Topic` nodes
  (`topic +>:Requires:+> first` means `topic` needs `first`). Breadth-first search over that edge
  answers what a topic needs within some number of steps, the study order (topological sort of
  what is left to learn) and what is ready to learn; tag overlap ranks related topics.
- `ai.jac`: the two model features, written with byLLM. `plan_for(...) -> Plan by plan_llm();` has
  no body — the model fills it in. `ask` likewise answers `by ask_llm(tools=[needs_first])`, where
  `needs_first` is a plain Jac function the model can call mid-answer. `plan_llm` and `ask_llm` are
  `MockLLM`s by default (offline demo mode); point them at a real model to go live.
- `components/`: small shared client components (`TopicList`, `TagLinks`, `NameLine`).
- `pages/`: file-based routes — `/login`, and under the `(auth)` group (redirects to `/login` when
  signed out) `/`, `/topics`, `/topics/:id`, `/tags/:tag` and `/ready`. `pages/layout.jac` is the
  shared header/log-out shell.
- `main.jac`: imports every server module (so it is served) and exports the client root.

There is no separate database, auth service or AI microservice: Jac's own account system resolves
`root` to the signed-in user, and the model calls run in-process against `plan_llm`/`ask_llm`.

## Running

```
jac check .
jac build
jac run main.jac       # http://localhost:8000
```
