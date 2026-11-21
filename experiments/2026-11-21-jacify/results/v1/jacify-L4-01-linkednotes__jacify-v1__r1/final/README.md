# Linked notes

Users sign up and keep notes. Notes link to each other, each note page shows the notes related to
it through those links, and a language model summarizes a note and answers questions about the
notes.

A single Jac web app (jac 0.39): `store.jac` holds notes and links on the graph, `ai.jac` holds
the two model features (backed by `MockLLM` in this offline build), `main.jac` wires up the
server modules and the client, and `pages/` holds the login, notes and note pages via file-based
routing.

Run: `jac run main.jac`, then open http://localhost:8000.
