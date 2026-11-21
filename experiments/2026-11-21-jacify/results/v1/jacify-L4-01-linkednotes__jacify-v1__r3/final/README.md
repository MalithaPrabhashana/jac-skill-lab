# Linked notes

Users sign up and keep notes. Notes link to each other, each note page shows the notes related to
it through those links, and a language model summarizes a note and answers questions about the
notes.

A single Jac web app:

- `store.jac`: notes and the links between them, as nodes and a typed edge on each user's own
  graph root.
- `ai.jac`: the two model-backed features (a note's insight, and asking a question), each backed
  by a `MockLLM` for offline use.
- `main.jac`, `pages/`: the server entry point and the client pages (file-based routing).

Run: `jac run main.jac`, then open http://localhost:8000.
