# Pronet

A professional-network app, built as a single Jac web app. Each user signs up and keeps their own
network: people with their skills and jobs, connections between those people, posts that show up
in a feed, and job openings. The app suggests people to connect with, and a language model rates
how well a person fits a job and answers questions about the network.

## Layout

- `store.jac`: people, connections, job titles/companies and the shape of the network (colleagues,
  suggestions, degrees of separation). `Person` and `Company` nodes, `Connected` and `WorksAt`
  edges, all attached under the logged-in user's own `root`.
- `feed.jac`: posts and the feed of a person's connections. `Post` nodes linked from `Person` by
  an `Authored` edge.
- `openings.jac`: job openings (`Job` nodes).
- `ai.jac`: the two model features — rating a person's fit for a job (`job_fit`) and answering a
  question about the network (`ask`, which can call the `search_people` tool). `fit_llm` and
  `ask_llm` are `MockLLM`s that stand in for a real model in demo mode.
- `main.jac`: imports the modules above (so their endpoints are served) and exports the client app.
- `pages/`: file-based routes — `/login`, `/`, `/people`, `/people/:id`, `/jobs`, `/jobs/:id` — and
  the shared layout.
- `components/`: client UI pieces shared across pages (forms, lists, panels).

Every server function except `search_people` requires a login (`def:protect`); each works on the
data of the logged-in user, since `root` is that user's own root node.

## Running

```
jac check .
jac build
jac run main.jac      # serves the app at http://localhost:8000
```
