# Contact web

Users sign up and keep a private list of the people they know, and record who among them knows
whom. Each person's page lists their connections, suggests people they might want to meet (ranked
by how many connections they share), and finds the shortest chain of introductions to someone
else. A language model writes a short brief about a person and answers questions about the
network.

A single Jac web app (`jac.toml`, `kind = "web-app"`):

- `store.jac`: people (`Person` nodes) and the `Knows` edge between them, scoped to each signed-in
  user's own root. `add_person`, `list_people`, `get_person`, `remove_person`, `connect`,
  `disconnect`, `suggestions` and `intro_path`.
- `ai.jac`: the two model features, `person_brief` and `ask` (with the `who_knows` tool), backed by
  `brief_llm` and `ask_llm` — `MockLLM`s by default so the app works offline.
- `main.jac`: the server entry point and client shell.
- `pages/`: file-based routes — `login.jac` (`/login`), `(auth)/index.jac` (`/`, redirects to
  `/people`), `(auth)/people/index.jac` (`/people`), `(auth)/people/[id].jac` (`/people/:id`).

Run: `jac run main.jac`, then open http://localhost:8000.
