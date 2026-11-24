Build a linked-notes web app in Jac. Each user signs up, logs in and keeps their own notes. Notes link
to other notes, the app shows which notes are related through those links, and a language model
summarizes a note and answers questions about the notes.

The project is already set up as a Jac web app (`jac.toml` with `kind = "web-app"`; the npm packages
are installed). There is no network, so no new packages can be installed, and no real language
model is available (see "The model" below).

## Server contract

Hidden tests write

```
import ai;
import from store { Note, LinksTo, NoteSummary, NoteView, add_note, list_notes, get_note, delete_note,
                    link, unlink, related }
import from ai { Insight, note_insight, ask, find_notes }
```

call the functions directly, and also call them over HTTP as different logged-in users. `store.jac`
and `ai.jac` are at the project root.

Every function below except `find_notes` is an authenticated endpoint: a caller who is not logged
in gets HTTP 401, and each logged-in user works only on their own `root`, so one user can never see,
link, change or delete another user's notes.

`store.jac`, the notes and their links:

- `node Note` with fields `title: str` and `body: str`; notes are attached to the user's `root`.
- `edge LinksTo` from a `Note` to a `Note`: a link from one note to another.
- `obj NoteSummary` with fields `id: str` (the note's `jid`) and `title: str`.
- `obj NoteView` with fields `id: str`, `title: str`, `body: str`, `links_out: list[NoteSummary]`
  (the notes this note links to) and `backlinks: list[NoteSummary]` (the notes that link to it),
  each list sorted by title ignoring case.
- `add_note(title: str, body: str) -> NoteSummary | None`: title and body are trimmed. Returns
  `None`, and adds nothing, if the title is then empty or the user already has a note with that
  title ignoring case.
- `list_notes() -> list[NoteSummary]`: the user's notes, sorted by title ignoring case.
- `get_note(note_id: str) -> NoteView | None`: `None` if the user has no note with that id.
- `delete_note(note_id: str) -> bool`: deletes the note and every link to or from it; `False` if the
  user has no note with that id.
- `link(from_id: str, to_id: str) -> bool`: adds one `LinksTo` edge from the first note to the
  second and returns `True`. Returns `False`, and adds nothing, if either note is not the user's,
  the two ids are the same, or that link already exists.
- `unlink(from_id: str, to_id: str) -> bool`: removes that link; `False` if it does not exist.
- `related(note_id: str, depth: int) -> list[str]`: the titles of the notes reachable from this note
  by following links forwards (from a note to the notes it links to), at most `depth` links away,
  counting the shortest way there. The note itself is never included, links may form cycles, and
  the titles are sorted ignoring case. `[]` for an unknown note or a `depth` below 1.

`ai.jac`, the two model-backed features:

- `obj Insight` with fields `summary: str` and `tags: list[str]`. The model must be told what
  `tags` is: "Up to three lowercase tags."
- `note_insight(note_id: str) -> Insight | None`: has the model read the note's title and body and
  return an `Insight`. The model must be told what it does: "Summarize one note and suggest tags."
  Returns `None` for an unknown note (without calling the model) and when the model's answer cannot
  be converted into an `Insight`. Any other error must still be raised.
- `find_notes(word: str) -> list[str]`: not an endpoint. The titles of the user's notes whose title
  or body contains `word`, ignoring case, sorted. The model must be told what it does: "Find the
  titles of the user's notes whose title or body contains a word."
- `ask(question: str) -> str`: the model answers the question and may call `find_notes` as a tool
  while it does. The model must be told what it does: "Answer a question about the user's notes."

## The model

No real model is available. `ai.jac` declares two models at module level, each used by one feature:

- `insight_llm`, a `MockLLM` (import it from `jaclang.byllm.lib`) whose `outputs` hold at least 20
  copies of `Insight(summary="A demo summary.", tags=["demo", "notes"])`.
- `ask_llm`, a `MockLLM` whose `outputs` hold at least 20 copies of `"A demo answer."`.

The hidden tests replace `ai.insight_llm` and `ai.ask_llm` with their own `MockLLM`s, so each
feature must use its model by that name at call time.

## Pages

`main.jac` imports the server API and exports the client `def:pub app`. The client uses file-based
routing in `pages/`.

- `/login`: a text input with placeholder `Username`, a password input with placeholder
  `Password`, and two buttons, `Log in` and `Sign up`. `Sign up` creates the account with that
  username and password, logs in, and goes to `/notes`. `Log in` logs in and goes to `/notes`; if
  the login fails it stays and shows the text `Login failed`.
- `/notes` and `/notes/<id>` need a logged-in user: a visitor who is not logged in is sent to
  `/login`. `/` sends the visitor on to `/notes`.
- `/notes`: a form with an input with placeholder `Title`, a field with placeholder `Body` and a
  submit button `Add note`. When `add_note` returns `None` the page shows `Could not add note`;
  otherwise the fields clear and the list refreshes without a page reload. Each note is shown as a
  link to `/notes/<id>` whose text is exactly its title. Below, a form with an input with
  placeholder `Question` and a submit button `Ask` shows the model's answer.
- `/notes/<id>`: a link `All notes` back to `/notes`; the note's title and body; under `Links to`
  and `Linked from`, each linked note as a link to its page whose text is exactly its title; and
  the text `Related: ` followed by the titles from `related(id, 2)` joined with `, ` (or
  `Related: none`). A form with an input with placeholder `Link to` and a submit button `Add link`
  links this note to the user's note with that title, ignoring case, and refreshes the page's
  links and related titles; if there is no such note it shows `No such note`. A button
  `Get insight` shows the insight's summary and the text `Tags: ` followed by the tags joined with
  `, `. A button `Delete note` deletes the note and goes to `/notes`.
- Every page while a user is logged in shows a `Log out` button that logs out and goes to `/login`.

No top-level code may run when another file imports any of these modules.

`jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the
app at http://localhost:8000.
