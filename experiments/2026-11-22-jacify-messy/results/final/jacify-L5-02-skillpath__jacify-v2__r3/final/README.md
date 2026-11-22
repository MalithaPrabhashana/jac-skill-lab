# Skillpath

A learning planner. Each user signs up and keeps their own catalogue of topics: what each topic
is about, how many hours it takes, its tags, and which topics must be learned before it. Users mark
topics as learned and attach study resources. The app works out what to study next and in what
order, finds related topics, and a language model plans study sessions and answers questions about
the learning plan.

A single Jac web app (`jac.toml`, `kind = "web-app"`): one server, one client, one process.

## Layout

- `catalog.jac`: topics as graph nodes (`Topic`) attached to each user's own root, their tags,
  learned status and resources. `TopicSummary`/`TopicView`/`Resource` are the DTOs returned to
  callers. Endpoints: `add_topic`, `list_topics`, `get_topic`, `remove_topic`, `set_learned`,
  `add_resource`, `tagged`.
- `paths.jac`: the prerequisite graph, as a `Requires` edge between `Topic` nodes. Endpoints:
  `add_prerequisite`, `remove_prerequisite` (refusing loops and repeats), `prerequisites` (what a
  topic needs within a number of steps), `study_order`, `related`, `ready`. `needs_first` is a
  plain helper (not an HTTP endpoint) used by the `ask` model tool.
- `ai.jac`: the two model features. `plan_llm` and `ask_llm` are `MockLLM`s by default (no network
  access, no API key needed); swap them for a real model to go live. Endpoints: `study_plan`,
  `ask`.
- `main.jac`: imports the server modules so they're served, and exports the client shell.
- `pages/`: file-based routes — `/login`, `/` (redirects to `/topics`), `/topics`, `/topics/:id`,
  `/tags/:tag`, `/ready`. `pages/layout.jac` is the shared shell (nav + log out, shown once signed
  in).
- `components/views.jac`: small presentational pieces (`TopicListView`, `TagLinksView`,
  `NameLineView`, `ResourceListView`) shared across pages.

Every function except `needs_first` requires being logged in (401 otherwise), and each works only
on the data of the user who is logged in — there is no separate per-request owner id, since a
user's topics live on their own graph root.

## Running

```
jac check .
jac build
jac run main.jac      # serves the app at http://localhost:8000
```
