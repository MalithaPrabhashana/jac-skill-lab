# Linked notes

Users sign up and keep notes. Notes link to each other, each note page shows the notes related to
it through those links, and a language model summarizes a note and answers questions about the
notes.

- `store.jac`: notes and links, modeled as a graph. Each signed-in user gets their own isolated
  `root`, so a note is a `Note` node hanging off the caller's root and a link is a typed edge
  between two notes - no explicit user id, ownership check or SQL needed.
- `ai.jac`: the two model features, each backed by a `MockLLM` in demo mode so the app works with
  no real model and no network.
- `main.jac`: the entry point, combining the server-side API with the client-side shell.
- `pages/`: file-based routes - `login.jac`, and `(auth)/notes/` for the notes list and note
  pages, which require login.

Run: `jac run main.jac`, then open http://localhost:8000.
