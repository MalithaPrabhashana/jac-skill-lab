# Linked notes

Users sign up and keep notes. Notes link to each other, each note page shows the notes related to
it through those links, and a language model summarizes a note and answers questions about the
notes.

A single Jac web app:

- `store.jac`: notes and the links between them, as graph nodes and edges under each user's own
  root.
- `ai.jac`: the two model features (a note's insight, and asking a question), backed by `MockLLM`
  in this offline build.
- `main.jac`: imports the server modules and exports the client app.
- `pages/`: file-based routes — `login.jac` (`/login`), `(auth)/notes/index.jac` (`/notes`),
  `(auth)/notes/[id].jac` (`/notes/:id`).

Run: `jac run main.jac`, then open http://localhost:8000.
