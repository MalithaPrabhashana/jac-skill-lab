# Contact web

Users sign up and keep a private list of the people they know, and record who among them knows
whom. Each person's page lists their connections, suggests people they might want to meet (ranked
by how many connections they share), and finds the shortest chain of introductions to someone
else. A language model writes a short brief about a person and answers questions about the
network.

A single Jac web app:

- `store.jac`: `Person` nodes and `Connection` edges attached to each user's own root, and the
  people/connections functions (`add_person`, `list_people`, `get_person`, `remove_person`,
  `connect`, `disconnect`, `suggestions`, `intro_path`).
- `ai.jac`: the two model features (`person_brief`, `ask`) and the `who_knows` tool, backed by
  `brief_llm` and `ask_llm` (`MockLLM`s in demo mode, since there is no real model configured).
- `main.jac` + `pages/`: the server entry point and the login, people and person pages
  (file-based routing).

Run: `jac run main.jac`, then open http://localhost:8000.
