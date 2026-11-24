# Linked notes

Users sign up and keep notes. Notes link to each other, each note page shows the notes related to
it through those links, and a language model summarizes a note and answers questions about the
notes.

A single-stack Jac web app:

- `store.jac`: notes as `Note` nodes under each user's own root, and `Link` edges between them.
- `ai.jac`: the two model features - `note_insight` (summary + tags) and `ask` (answers from the
  notes, with a `find_notes` tool) - backed by `insight_llm` / `ask_llm` (`MockLLM` in demo mode).
- `main.jac`: the client entry point.
- `pages/`: file-based routes - `login.jac` (public), `(auth)/notes/` (signed-in only).

Sign up, log in and out use Jac's built-in per-user accounts; there is no custom auth code.

Run: `jac run main.jac`, then open http://localhost:8000.
