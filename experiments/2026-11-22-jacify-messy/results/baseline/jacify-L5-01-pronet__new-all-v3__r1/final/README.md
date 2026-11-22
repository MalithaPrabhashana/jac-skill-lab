# Pronet

A professional-network app. Each user signs up and keeps their own network: people with their
skills and jobs, connections between those people, posts that show up in a feed, and job openings.
The app suggests people to connect with, and a language model rates how well a person fits a job
and answers questions about the network.

## Architecture

A single Jac web app (`jac.toml`, `kind = "web-app"`) serving both the API and the client from one
process, at `http://localhost:8000`.

- `store.jac`: people, connections and jobs on the graph (`Person`, `Company`, `Post` nodes;
  `Connected`, `WorksAt`, `Authored` edges), each hanging off the logged-in user's own `root` so
  one user's data is never visible to another. Holds the `PersonSummary`/`PersonView` DTOs and the
  person/network functions (`add_person`, `list_people`, `get_person`, `remove_person`, `connect`,
  `disconnect`, `set_job`, `colleagues`, `suggestions`, `degree`).
- `feed.jac`: posts and the feed (`PostView`, `add_post`, `feed`), built on `store.jac`'s graph.
- `openings.jac`: job openings (`Job` node, `JobSummary`/`JobView` DTOs, `add_job`, `list_jobs`,
  `get_job`).
- `ai.jac`: the two model features, each backed by a `MockLLM` declared at module level
  (`fit_llm`, `ask_llm`) so the app runs with no real model configured. `job_fit` rates how well a
  person fits a job; `ask` answers a question about the network and can call the `search_people`
  tool (the only unauthenticated function — it works on whichever user's data is in scope).
- `main.jac`: exports the client app and imports every server module so its functions are served.
- `pages/`: file-based routing — `/login`, `/`, and, behind a login check, `/people`,
  `/people/:id`, `/jobs`, `/jobs/:id`.

Every function except `search_people` requires a logged-in user (`:protect`) and works only on
that user's own data — there is no owner argument, `root` is scoped to the caller automatically.

## Running

```bash
jac check .          # type-check the whole project
jac build            # compile the server and bundle the client
jac run main.jac      # serve the app at http://localhost:8000
```
