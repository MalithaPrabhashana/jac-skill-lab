# Contact web

Users sign up and keep a private list of the people they know, and record who among them knows
whom. Each person's page lists their connections, suggests people they might want to meet (ranked
by how many connections they share), and finds the shortest chain of introductions to someone
else. A language model writes a short brief about a person and answers questions about the
network.

A single Jac web app:

- `store.jac`: `Person` nodes and `Connected` edges on each user's own root, and the people and
  connections functions (`add_person`, `list_people`, `get_person`, `remove_person`, `connect`,
  `disconnect`, `suggestions`, `intro_path`).
- `ai.jac`: the two model features (`person_brief`, `ask`, `who_knows`), backed by `MockLLM`s in
  demo mode so the app works offline.
- `main.jac` + `pages/`: the client, with file-based routing — `pages/login.jac` (`/login`),
  `pages/(auth)/people/index.jac` (`/people`), `pages/(auth)/people/[id].jac` (`/people/:id`).

Run: `jac run main.jac`, then open http://localhost:8000.
