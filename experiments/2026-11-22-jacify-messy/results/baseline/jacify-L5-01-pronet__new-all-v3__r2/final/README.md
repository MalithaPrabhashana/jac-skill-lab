# Pronet

A professional-network app. Each user signs up and keeps their own network: people with their
skills and jobs, connections between those people, posts that show up in a feed, and job openings.
The app suggests people to connect with, and a language model rates how well a person fits a job
and answers questions about the network.

A single Jac web app (`jac.toml`, `kind = "web-app"`): one server, one client, served together
from `jac run main.jac` at `http://localhost:8000`.

## Layout

- `store.jac`: `Person` nodes and the `Connected` edge between them; add, list, view and remove
  people, connect/disconnect, set a person's job, and the network queries (`colleagues`,
  `suggestions`, `degree`). Everything is `:protect` (logged-in callers only) and scoped to the
  caller's own graph (`root`), so one user can never see or touch another user's data.
- `feed.jac`: `Post` nodes authored by a `Person` via the `Authored` edge; `add_post` and `feed`
  (newest first, across the person's connections).
- `openings.jac`: `Job` nodes for job postings; `add_job`, `list_jobs`, `get_job`.
- `ai.jac`: the two model features, each backed by its own `MockLLM` declared at module level
  (`fit_llm`, `ask_llm`) so tests can swap them out. `job_fit` rates a person against a job;
  `ask` answers a question about the network and may call `search_people` (a skill lookup) as a
  tool. `search_people` is the one function that needs no login.
- `components/`: small client components (forms, lists) shared across pages.
- `pages/`: file-based routes — `/login`, `/`, `/people`, `/people/:id`, `/jobs`, `/jobs/:id` —
  plus the shared layout with the signed-in header.
- `main.jac`: imports every server module (so it is served) and exports the client.

## Running

```
jac check .          # type-check the whole project
jac build            # compile the server and client
jac run main.jac     # serve the app at http://localhost:8000
```
