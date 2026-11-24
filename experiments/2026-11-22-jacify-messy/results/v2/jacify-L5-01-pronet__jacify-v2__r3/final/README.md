# Pronet

A professional-network app. Each user signs up and keeps their own network: people with their
skills and jobs, connections between those people, posts that show up in a feed, and job openings.
The app suggests people to connect with, and a language model rates how well a person fits a job
and answers questions about the network.

A single Jac web app (`jac.toml`, `kind = "web-app"`): one server, one client, served together at
`http://localhost:8000`.

## Layout

- `store.jac`: `Person` and `Company` nodes, `Connected`/`WorksAt` edges, and `Post` nodes with the
  `Wrote` edge; the people, connections, jobs-on-a-person and network functions
  (`add_person`, `list_people`, `get_person`, `remove_person`, `connect`, `disconnect`, `set_job`,
  `colleagues`, `suggestions`, `degree`). Everything a user creates hangs off their own `root`, so
  there is no owner id anywhere and one user can never reach another's data.
- `feed.jac`: posts and the feed (`add_post`, `feed`), built on `store`'s `Person`/`Post` nodes.
- `openings.jac`: job openings (`Job` node, `add_job`, `list_jobs`, `get_job`).
- `ai.jac`: the two model features. `fit_llm` and `ask_llm` are `MockLLM`s that stand in for a real
  model; `job_fit` rates how well a person fits a job, `ask` answers a question about the network
  and can call the `search_people` tool (the only function that works without being logged in).
- `main.jac`: exports the client app and imports every server module so it is served.
- `pages/`: file-based routes — `/login`, `/people`, `/people/:id`, `/jobs`, `/jobs/:id` — plus a
  shared layout with the signed-in header.

## Running

```
jac run main.jac   # serves the app at http://localhost:8000
```

Check and build with `jac check .` and `jac build`.
