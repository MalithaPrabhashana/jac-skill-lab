# Contact web

Users sign up and keep a private list of the people they know, and record who among them knows
whom. Each person's page lists their connections, suggests people they might want to meet (ranked
by how many connections they share), and finds the shortest chain of introductions to someone
else. A language model writes a short brief about a person and answers questions about the
network.

A single Jac web app (jac 0.39):

- `store.jac`: people as graph nodes owned by each user's own `root`, and the (undirected)
  connections between them, as the per-user authenticated server functions `add_person`,
  `list_people`, `get_person`, `remove_person`, `connect`, `disconnect`, `suggestions` and
  `intro_path`.
- `ai.jac`: the two model features, `person_brief` and `ask` (with its `who_knows` tool), backed
  by byLLM. `brief_llm` and `ask_llm` are `MockLLM`s so the app runs fully offline with canned
  answers; swap in a real model there to go live.
- `main.jac` + `pages/`: the client, with file-based routing — `pages/login.jac` for `/login`,
  `pages/(auth)/people/` for `/people` and `/people/:id` (login required), and `pages/layout.jac`
  for the shared header.

Run: `jac run main.jac`, then open http://localhost:8000.
