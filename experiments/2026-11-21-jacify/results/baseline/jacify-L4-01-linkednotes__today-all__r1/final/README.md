# Linked notes

Users sign up and keep notes. Notes link to each other, each note page shows the notes related to
it through those links, and a language model summarizes a note and answers questions about the
notes.

A single Jac web app: `store.jac` holds the `Note` graph and its CRUD/link/related endpoints,
`ai.jac` holds the two model features (a `MockLLM`-backed demo mode by default), and `pages/` holds
the login, notes and note pages via Jac's file-based client routing.

Run: `jac run main.jac`, then open `http://localhost:8000`.
