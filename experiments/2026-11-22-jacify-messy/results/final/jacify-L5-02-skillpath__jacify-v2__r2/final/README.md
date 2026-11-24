# Skillpath

A learning planner. Each user signs up and keeps their own catalogue of topics: what each topic
is about, how many hours it takes, its tags, and which topics must be learned before it. Users mark
topics as learned and attach study resources. The app works out what to study next and in what
order, finds related topics, and a language model plans study sessions and answers questions about
the learning plan.

## Architecture

A single Jac web app (`jac.toml`, `kind = "web-app"`). The server and the model features are
plain Jac modules at the project root; the client is file-based pages under `pages/`.

- `catalog.jac`: the `Topic` node and `Requires` edge, the `TopicSummary`/`TopicView`/`Resource`
  types, and the topic endpoints (add, list, view, remove, mark learned, add a resource, topics
  with a tag).
- `paths.jac`: prerequisite graph questions — add/remove a prerequisite (refusing loops), topics
  needed within a number of steps, study order, related topics, topics ready to learn.
- `ai.jac`: the two model features (`study_plan`, `ask`) and the `needs_first` tool `ask` can call;
  `plan_llm` and `ask_llm` are the demo models, swappable by name.
- `components/topic_list.jac`: the shared topic-list widget used by several pages.
- `pages/`: `/login`, `/topics`, `/topics/:id`, `/tags/:tag`, `/ready`, behind a shared layout that
  shows the header only while signed in.
- `tests/`: a `jac test` smoke test exercising the endpoints as a logged-in user over HTTP.

Every function except `needs_first` requires a login (401 otherwise) and works only on the
logged-in user's own data — there is no owner argument; it comes from who is signed in.

## Running

```
jac check .
jac build
jac run main.jac   # http://localhost:8000
```

Tests: `jac test tests/test_smoke.jac`.
