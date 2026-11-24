# Pronet

A professional-network app. Each user signs up and keeps their own network: people with their
skills and jobs, connections between those people, posts that show up in a feed, and job openings.
The app suggests people to connect with, and a language model rates how well a person fits a job
and answers questions about the network.

A single Jac web app (`jac.toml`, `kind = "web-app"`): one server, one client, one process.

## Layout

- `store.jac`: people, connections, companies/jobs-held and the shape of the network (colleagues,
  suggestions, degrees of separation). `Person`/`Company` nodes under the logged-in user's own
  root; `Connection`/`Employment` edges between them.
- `feed.jac`: posts and the feed of a person's connections. `Post` nodes reached from their author
  by an `Authored` edge.
- `openings.jac`: job openings.
- `ai.jac`: the two model features (`job_fit`, `ask`) and the `search_people` tool `ask` can call.
  `fit_llm` and `ask_llm` are `MockLLM`s in demo mode; swap them for a real model to go live.
- `main.jac` + `pages/`: the client, using file-based routing. `pages/login.jac` is `/login`;
  everything under `pages/(auth)/` requires login and redirects to `/login` otherwise.

Every server function except `search_people` requires login (`def:protect`); each works on the
data of the calling user only, since each user has their own root in the graph.

## Running

```
jac check .
jac build
jac run main.jac      # http://localhost:8000
```
