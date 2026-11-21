Jacify this repo: convert the linked-notes app (a FastAPI + SQLite server in `server/` and a React
client in `client/`, see `README.md`) into a single Jac web app. It should be a proper Jac codebase
that uses Jac's own features in place of the glue code, not a line-by-line translation. When you
are done, no Python, JavaScript or TypeScript source is left in the project.

The Jac project file is already set up (`jac.toml` with `kind = "web-app"`; the npm packages are
installed). There is no network, so no new packages can be installed, the original app cannot be
run here, and no real language model is available (see "The model" below).

## What must keep working

Everything the app does today: sign up, log in and out, add, list, view and delete notes, link
notes, related notes up to two links away, a note's insight, and asking a question. The pages
keep the same paths, placeholders, button labels and messages as the React client.

Hidden tests check the result. They write

```
import ai;
import from store { NoteSummary, NoteView, add_note, list_notes, get_note, delete_note, link,
                    unlink, related }
import from ai { Insight, note_insight, ask, find_notes }
```

so `store.jac` and `ai.jac` are at the project root and keep the public functions of
`server/store.py` and `server/ai.py` with the same names, arguments and results, except that
there is no `user_id` argument: each function works on the data of the user who is logged in.
`NoteSummary`, `NoteView` and `Insight` keep their fields. Every function except `find_notes` is an
authenticated endpoint: a caller who is not logged in gets HTTP 401, and one user can never see,
link, change or delete another user's notes. The tests call the functions directly and over HTTP
as different users. Note ids are strings.

## The model

The model features must keep the instructions the original sends: "Summarize one note and
suggest tags.", "Up to three lowercase tags." for the tags, "Answer a question about the user's
notes.", and "Find the titles of the user's notes whose title or body contains a word." for the
search tool that `ask` may call. `note_insight` returns `None` for an unknown note (without calling
the model) and when the model's answer cannot be turned into an `Insight`; any other error is still
raised.

The original's demo mode becomes two models declared at module level in `ai.jac`, each used by one
feature:

- `insight_llm`, a `MockLLM` (import it from `jaclang.byllm.lib`) whose `outputs` hold at least 20
  copies of `Insight(summary="A demo summary.", tags=["demo", "notes"])`.
- `ask_llm`, a `MockLLM` whose `outputs` hold at least 20 copies of `"A demo answer."`.

The hidden tests replace `ai.insight_llm` and `ai.ask_llm` with their own `MockLLM`s, so each
feature must use its model by that name at call time.

## Running it

`main.jac` exports the client `def:pub app`, and the client uses file-based routing in `pages/`.
No top-level code may run when another file imports any module. `jac check .` must report no
errors, `jac build` must succeed, and `jac run main.jac` must serve the app at
http://localhost:8000.
