# Pronet

A professional-network app. Each user signs up and keeps their own network: people with their
skills and jobs, connections between those people, posts that show up in a feed, and job openings.
The app suggests people to connect with, and a language model rates how well a person fits a job
and answers questions about the network.

## Architecture

A single Jac web app (`jac.toml`, `kind = "web-app"`). There is no separate API server, AI
service or client build: one process serves the pages and the server functions they call.

- `store.jac`: people (`Person` nodes), their connections (`Connects` edges) and jobs (`Company`
  nodes, `WorksAt` edges), scoped to the logged-in user's own `root`. Also the network questions:
  colleagues, suggestions and degrees of separation.
- `feed.jac`: posts (`Post` nodes, attached to their author) and the feed of a person's
  connections' posts, newest first.
- `openings.jac`: job openings (`Job` nodes).
- `ai.jac`: the two model features, each backed by its own model declared at module level
  (`fit_llm`, `ask_llm`) — `job_fit` rates how well a person fits a job, and `ask` answers a
  question about the network, optionally calling the `search_people` tool. Both models are
  `MockLLM`s in this build (no real language model is configured), so answers are canned demo
  answers.
- `main.jac`: imports every server module (so their functions are served) and exports the client
  app.
- `pages/`: file-based routes — `/login`, `/`, `/people`, `/people/:id`, `/jobs`, `/jobs/:id` —
  plus a shared layout with the header shown while signed in.

Authentication, per-user data isolation and sessions are handled by the Jac web-app runtime
(`jacSignup`/`jacLogin`/`jacLogout`/`jacIsLoggedIn`, and `def:protect` on every endpoint except
`search_people`): there is no hand-written auth, token or ORM code.

## Running

```
jac check .
jac build
jac run main.jac    # serves the app at http://localhost:8000
```
