# Pronet

A professional-network app, built as a single Jac web app. Each user signs up and keeps their own
network: people with their skills and jobs, connections between those people, posts that show up
in a feed, and job openings. The app suggests people to connect with, and a language model rates
how well a person fits a job and answers questions about the network.

## Layout

- `store.jac`: `Person` and `Post` nodes, `Connected`/`Authored` edges, and the people, connection
  and job-assignment functions (`add_person`, `list_people`, `get_person`, `remove_person`,
  `connect`, `disconnect`, `set_job`, `colleagues`, `suggestions`, `degree`). Each user's people
  live under their own `root`, so there is no owner argument and no cross-user access.
- `feed.jac`: posts and the feed (`add_post`, `feed`), built on the `Person`/`Post` graph from
  `store.jac`.
- `openings.jac`: job openings (`add_job`, `list_jobs`, `get_job`).
- `ai.jac`: the two model features. `fit_llm` and `ask_llm` are `MockLLM`s so the app runs with no
  real model configured; `job_fit` rates how well a person fits a job, `ask` answers a question
  about the network and may call the `search_people` tool.
- `main.jac`: imports the modules above (so they are served) and exports the client app.
- `pages/`: file-based routes — `login.jac` (`/login`), `layout.jac` (the header, shown once
  signed in), and under `(auth)/`: `people/index.jac` (`/people`), `people/[id].jac`
  (`/people/:id`), `jobs/index.jac` (`/jobs`), `jobs/[id].jac` (`/jobs/:id`).

Every function above except `search_people` requires a logged-in caller (401 otherwise).

## Running

```
jac check .
jac build
jac run main.jac   # http://localhost:8000
```
