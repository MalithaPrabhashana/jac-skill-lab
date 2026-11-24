# Linked notes

Users sign up and keep notes. Notes link to each other, each note page shows the notes related to
it through those links, and a language model summarizes a note and answers questions about the
notes.

A single Jac web app (`jac.toml` kind `web-app`):

- `store.jac`: notes and the links between them, as graph nodes and edges under each user's own
  `root` (`:protect` functions, so the framework's built-in sign-up/log-in scope every call to the
  logged-in user and return 401 for anyone else).
- `ai.jac`: the two model features, backed by byLLM. `insight_llm` and `ask_llm` are `MockLLM`s
  that give canned demo answers offline; swap them for a real model to use a live LLM.
- `main.jac`: imports the server modules so they're served, and exports the client app.
- `pages/`: file-based routes — `login.jac` (`/login`), `(auth)/index.jac` (`/`, redirects to
  `/notes`), `(auth)/notes/index.jac` (`/notes`), `(auth)/notes/[id].jac` (`/notes/:id`) — plus
  `layout.jac` for the shared "Log out" header.

Run: `jac run main.jac`, then open http://localhost:8000.
