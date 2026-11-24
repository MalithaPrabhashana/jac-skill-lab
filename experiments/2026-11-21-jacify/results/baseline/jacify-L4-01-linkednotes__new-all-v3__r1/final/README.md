# Linked notes

Users sign up and keep notes. Notes link to each other, each note page shows the notes related to
it through those links, and a language model summarizes a note and answers questions about the
notes.

A single Jac web app:

- `store.jac`: notes and links, modeled as graph nodes and a typed edge under each user's own
  `root`, so one user's notes are never visible to another.
- `ai.jac`: the two model features (`note_insight`, `ask`) backed by byLLM, with `insight_llm` and
  `ask_llm` demo models so the app works offline.
- `main.jac` + `pages/`: the client, using file-based routing (`/login`, `/notes`, `/notes/:id`).

Run: `jac run main.jac`, then open http://localhost:8000.
