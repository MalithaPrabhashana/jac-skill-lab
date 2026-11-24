# Linked notes

Users sign up and keep notes. Notes link to each other, each note page shows the notes related to
it through those links, and a language model summarizes a note and answers questions about the
notes.

A single Jac web app:

- `store.jac`: notes and the links between them, as a graph of `NoteNode`s per user, connected by
  `LinkedTo` edges. Each function runs against the logged-in caller's own notes.
- `ai.jac`: the two model features (`note_insight`, `ask`) and the `find_notes` search tool `ask`
  may call. `insight_llm` and `ask_llm` are `MockLLM`s that stand in for a real model.
- `main.jac`: the app entry point.
- `pages/`: file-based routes - `login.jac` (public), `(auth)/notes/` (protected: the notes list
  and a single note), `layout.jac` (the shell with the log-out button), plus the redirects for `/`
  and any unknown path.

Run: `jac run main.jac`, then open http://localhost:8000.
