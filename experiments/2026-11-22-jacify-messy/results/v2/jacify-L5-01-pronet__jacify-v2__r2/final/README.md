# Pronet

A professional-network app. Each user signs up and keeps their own network: people with their
skills and jobs, connections between those people, posts that show up in a feed, and job openings.
The app suggests people to connect with, and a language model rates how well a person fits a job
and answers questions about the network.

A single Jac web app (`kind = "web-app"` in `jac.toml`).

## Architecture

- `store.jac`: the data model — `Person`, `Company`, `Post` nodes and the `Connected`, `Employed`
  and `Wrote` edges — plus people, connections and job-assignment functions (`add_person`,
  `list_people`, `get_person`, `remove_person`, `connect`, `disconnect`, `set_job`, `colleagues`,
  `suggestions`, `degree`). Every function is `def:protect`: it works on the logged-in user's own
  `root`, so one user's people are never visible to another.
- `feed.jac`: posts and the feed (`add_post`, `feed`), built on the `Post` node and `Wrote` edge
  from `store.jac`.
- `openings.jac`: job openings (`add_job`, `list_jobs`, `get_job`), backed by the `Job` node.
- `ai.jac`: the two model features. `fit_llm` and `ask_llm` are `MockLLM`s that stand in for a real
  model; `job_fit` rates how well a person fits a job, `ask` answers a question about the user's
  network with a `search_people` tool that looks up people by skill.
- `main.jac`: imports the server modules (so their functions are served) and exports the client app.
- `pages/`: file-based routes — `login.jac` (`/login`), `(auth)/index.jac` (`/`, redirects to
  `/people`), `(auth)/people/index.jac` (`/people`), `(auth)/people/[id].jac` (`/people/:id`),
  `(auth)/jobs/index.jac` (`/jobs`), `(auth)/jobs/[id].jac` (`/jobs/:id`). `layout.jac` wraps every
  page with the header (hidden on `/login`). Pages under `(auth)/` require a login, redirecting to
  `/login` otherwise.

## Running

```
jac check .
jac build
jac run main.jac   # http://localhost:8000
```
