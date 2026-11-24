# Linked notes

Users sign up and keep notes. Notes link to each other, each note page shows the notes related to
it through those links, and a language model summarizes a note and answers questions about the
notes.

A single Jac web app:

- `store.jac`: notes and the links between them, as graph nodes and edges under each user's own
  root. `add_note`, `list_notes`, `get_note`, `delete_note`, `link`, `unlink` and `related` are
  authenticated functions scoped to the logged-in user.
- `ai.jac`: the two model features. `note_insight` summarizes a note and suggests tags;
  `ask` answers a question about the user's notes, calling `find_notes` as a tool. `insight_llm`
  and `ask_llm` are demo-mode `MockLLM`s so the app works offline.
- `main.jac`: the client entry point, wrapping the file-based routes in `pages/`.
- `pages/`: `login.jac` (signup/login), `(auth)/notes/index.jac` (the note list and the question
  box), `(auth)/notes/[id].jac` (one note, its links, insight and deletion), `layout.jac` (the
  log-out button) and `[...rest].jac` (sends anything else to `/notes`). Everything under
  `(auth)/` requires login and bounces to `/login` otherwise.

Run: `jac run main.jac`, then open http://localhost:8000.
