# Linked notes

Users sign up and keep notes. Notes link to each other, each note page shows the notes related to
it through those links, and a language model summarizes a note and answers questions about the
notes.

A single Jac web app, not a server + client pair:

- `store.jac`: notes and links. Each signed-in user gets an isolated `root` node from the
  framework's own auth system; notes are `Note` nodes hanging off it, links are `LinksTo` edges
  between notes. `add_note`, `list_notes`, `get_note`, `delete_note`, `link`, `unlink` and
  `related` are `:protect` functions, so the server answers them only for a signed-in caller and
  serves them at `/function/<name>`.
- `ai.jac`: the two model features. `insight_llm` and `ask_llm` are `MockLLM`s that stand in for a
  real model offline; `note_insight` summarizes one note, `ask` answers a question and may call
  `find_notes` (a `:pub` helper, not itself authenticated) as a tool.
- `main.jac`: the entry point. Pulls `store` and `ai` into the server's module graph and wraps
  every routed page with a shell that shows a Log out button once signed in.
- `pages/`: file-based routes - `login.jac` (`/login`), `index.jac` (`/`, redirects to `/notes`),
  and `(auth)/notes/index.jac` + `(auth)/notes/[id].jac` (`/notes` and `/notes/:id`, guarded by the
  framework's `AuthGuard` since they sit under the `(auth)` group). `pages/components/api.jac`
  wraps the `store`/`ai` function endpoints for the pages to call.

Run: `jac run main.jac`, then open http://localhost:8000.
