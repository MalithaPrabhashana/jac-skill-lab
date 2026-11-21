# Area: jacify

Convert an existing polyglot repo (a Python server, a JavaScript or TypeScript client, an LLM
call) into one Jac web app that uses Jac's own features in place of the glue code. Asked for by
Jason (2026-11-21): a top-level skill on how to jacify, which points down to the area skills
(graph, byLLM, web app, multi-file) for detail.

Grading has two parts, reported per check:

- Behaviour: the hidden `jac test` tests and the browser checks of the matching combined task,
  rewritten to use only the public functions, so they do not dictate the data model.
- Jacify checks (`grader/ui_checks.sh`, names start with `jacify:`): no Python, JavaScript or
  TypeScript source left; no SQL or database driver; no hand-written HTTP calls or token handling;
  notes and links are nodes and edges; model calls use `by llm` with no hand-parsed JSON.

Our own working definition of "properly jacified"; Jason has not confirmed it. Line count against
the original is recorded in the notes, not graded.

| Task | Size | Original | Reference |
|---|---|---|---|
| tuning/jacify-L4-01-linkednotes | original 736 lines in 12 source files | FastAPI + SQLite server with bearer tokens, a hand-written tool-calling loop, React + react-router client | the combined linked-notes reference, about 400 lines in 8 Jac files |

Wrong solutions, each passing every behaviour check and failing only its jacify checks:
`wraps-python` (Jac endpoints calling the original Python store), `line-by-line` (the SQLite code
in Jac syntax), `keeps-fetch` (one page calls the server with `fetch` and the stored token).
The `by llm` check has no wrong solution yet.
